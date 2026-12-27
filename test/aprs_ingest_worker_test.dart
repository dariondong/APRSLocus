import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aprslocus/data/radio/aprs/aprs_ingest_worker.dart';
import 'package:aprslocus/data/radio/aprs/aprs_io.dart';
import 'package:aprslocus/domain/radio/aprs/aprs_line_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AprsIngestWorker batches, filters ignored calls, and conflates in isolate', () async {
    final worker = createAprsIngestWorker(
      maxPending: 2,
      batchSize: 10,
      flushInterval: const Duration(seconds: 5),
    );
    final received = <ParsedAprsLine>[];
    final sub = worker.batches.listen(received.addAll);
    addTearDown(() async {
      await sub.cancel();
      await worker.dispose();
    });

    worker.setIgnoredCalls({'BG9IGN'});
    worker.enqueue(
      line: 'BG9IGN>APRS:!3904.25N/11624.44E>skip',
      rf: false,
      source: 'aprsis',
    );
    worker.enqueue(
      line: 'BG1AAA>APRS:!3904.25N/11624.44E>old',
      rf: false,
      source: 'aprsis',
    );
    worker.enqueue(
      line: 'BG1AAA>APRS:!3905.25N/11625.44E>new',
      rf: false,
      source: 'aprsis',
    );
    worker.enqueue(
      line: 'BG2MSG>APRS::BG7LZG-9 :hi{1',
      rf: false,
      source: 'aprsis',
    );

    await worker.flush();
    expect(received.any((e) => e.src == 'BG9IGN'), isFalse);
    expect(received.any((e) => e.type == 'message' && e.src == 'BG2MSG'), isTrue);
    final posItems = received.where((e) => e.src == 'BG1AAA').toList();
    expect(posItems.length, 1);
    expect(posItems.single.body, contains('>new'));
  });

  test('AprsIo frames split TCP chunks, decodes UTF-8/GBK, sends, and emits parsed batches', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final receivedFromClient = StringBuffer();
    final loginReceived = Completer<String>();
    final txReceived = Completer<String>();
    Socket? accepted;
    server.listen((sock) {
      accepted = sock;
      sock.listen((data) {
        receivedFromClient.write(utf8.decode(data));
        final text = receivedFromClient.toString();
        if (!loginReceived.isCompleted && text.contains('\r\n')) {
          loginReceived.complete(text.split('\r\n').first);
        }
        if (!txReceived.isCompleted && text.contains('BG7TX>APRS')) {
          txReceived.complete(text);
        }
      });
    });

    final connector = AprsIo()
      ..server = InternetAddress.loopbackIPv4.address
      ..port = server.port
      ..callsign = 'BG7LZG-9'
      ..passcode = '12345'
      ..filter = 'r/39.9/116.4/300'
      ..sourceTag = 'aprsis'
      ..fromAcn = false;
    connector.setIgnoredCalls({'BG9DROP'});

    final batches = <ParsedAprsLine>[];
    final gotAll = Completer<void>();
    final sub = connector.parsedBatches.listen((batch) {
      batches.addAll(batch);
      if (!gotAll.isCompleted && batches.any((e) => e.src == 'BG2GBK')) {
        gotAll.complete();
      }
    });

    addTearDown(() async {
      await sub.cancel();
      connector.dispose();
      accepted?.destroy();
      await server.close();
    });

    expect(await connector.connect(), isTrue);
    expect(await loginReceived.future, contains('user BG7LZG-9 pass 12345'));

    final sock = accepted!;
    sock.add(utf8.encode('# logresp BG7LZG-9 verified\r\nBG1SPL>APRS:!3904.'));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    sock.add(utf8.encode('25N/11624.44E>你好\r\n'));
    sock.add(utf8.encode('BG9DROP>APRS:!3904.25N/11624.44E>skip\r\n'));
    sock.add([
      ...utf8.encode('BG2GBK>APRS:>'),
      0xC4,
      0xE3,
      0xBA,
      0xC3,
      13,
      10,
    ]);
    await gotAll.future.timeout(const Duration(seconds: 5));

    expect(batches.any((e) => e.isServerLine), isTrue);
    expect(batches.any((e) => e.src == 'BG9DROP'), isFalse);
    final split = batches.singleWhere((e) => e.src == 'BG1SPL');
    expect(split.position, isNotNull);
    expect(split.cleanedComment, '你好');
    final gbk = batches.singleWhere((e) => e.src == 'BG2GBK');
    expect(gbk.statusText, '你好');
    expect(connector.rxCount, 4);

    expect(connector.send('BG7TX>APRS:>ping'), isTrue);
    expect(await txReceived.future.timeout(const Duration(seconds: 5)), contains('BG7TX>APRS:>ping'));

    connector.disconnect();
    expect(connector.connected, isFalse);
  });

  test('AprsIo 在服务端断开后可以重新连接', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final sockets = <Socket>[];
    final logins = <Completer<void>>[];
    server.listen((sock) {
      sockets.add(sock);
      final login = Completer<void>();
      logins.add(login);
      sock.listen((_) {
        if (!login.isCompleted) login.complete();
      });
    });

    final connector = AprsIo()
      ..server = InternetAddress.loopbackIPv4.address
      ..port = server.port
      ..callsign = 'BG7LZG-9'
      ..passcode = '12345'
      ..sourceTag = 'aprsis';
    final disconnected = Completer<void>();
    final sub = connector.disconnectedEvents.listen((_) {
      if (!disconnected.isCompleted) disconnected.complete();
    });
    addTearDown(() async {
      await sub.cancel();
      connector.dispose();
      for (final s in sockets) {
        s.destroy();
      }
      await server.close();
    });

    expect(await connector.connect(), isTrue);
    await logins.first.future.timeout(const Duration(seconds: 5));
    expect(connector.connected, isTrue);

    sockets.first.destroy();
    await disconnected.future.timeout(const Duration(seconds: 5));
    expect(connector.connected, isFalse);

    expect(await connector.connect(), isTrue);
    await logins.last.future.timeout(const Duration(seconds: 5));
    expect(connector.connected, isTrue);
  });
}
