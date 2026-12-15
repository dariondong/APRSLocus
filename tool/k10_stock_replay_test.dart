import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:aprslocus/data/devices/k10/k10_aprs_cps.dart';
import 'package:aprslocus/model/device/k10_history.dart';
import 'package:aprslocus/model/device/k10_aprs_config.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/domain/radio/tnc_framing.dart';

String _hex(List<int> bytes) =>
    bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

void main() {
  final usb = Platform.environment['K10_STOCK_REPLAY_USB'] == '1';
  final port = int.tryParse(
    Platform.environment['K10_STOCK_REPLAY_PORT'] ?? '',
  );
  test(
    'current APRSLocus CPS against stock 8.01.49 instructions',
    () async {
      final socket = await Socket.connect(
        InternetAddress.loopbackIPv4,
        port!,
        timeout: const Duration(seconds: 10),
      );
      void send(Map<String, Object?> event) =>
          socket.writeln(jsonEncode(event));
      final cps = K10AprsCps(
        peer: () => 'offline-stock-emulator',
        send: (bytes) => send({'request': _hex(bytes)}),
        usb: () => usb,
      );
      final framing = UvK10Framing()
        ..usbCps = usb
        ..onCpsReply = cps.acceptReply;
      Completer<void>? selected;
      final subscription = socket
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
            final event = jsonDecode(line) as Map<String, dynamic>;
            if (event.containsKey('selected')) {
              selected!.complete();
            } else if (event['written'] case final int size) {
              cps.acceptWriteAck(size);
            } else {
              final encoded = event['reply'] as String;
              final bytes = Uint8List.fromList([
                for (var offset = 0; offset < encoded.length; offset += 2)
                  int.parse(encoded.substring(offset, offset + 2), radix: 16),
              ]);
              for (var offset = 0; offset < bytes.length; offset += 20) {
                framing.feed(
                  bytes.sublist(offset, (offset + 20).clamp(0, bytes.length)),
                );
              }
            }
          }, onDone: cps.linkClosed);

      void snapshot(String label, K10AprsSnapshot snapshot) => send({
        'snapshot': label,
        'bytes': _hex(snapshot.config.copyBytes()),
        'latitude': snapshot.config.value(K10AprsField.latitude),
        'longitude': snapshot.config.value(K10AprsField.longitude),
        'altitude': snapshot.config.value(K10AprsField.altitude),
        'source': snapshot.config.value(K10AprsField.source),
      });

      try {
        for (final entry in <(String, int, int)>[
          ('numeric_zero', 0, 0),
          ('numeric_one', 1, 1),
          ('ascii_ne', 78, 69),
          ('ascii_sw', 83, 87),
        ]) {
          cps.linkClosed();
          framing.reset();
          selected = Completer<void>();
          send({
            'select': entry.$1,
            'hemispheres': [entry.$2, entry.$3],
          });
          await selected.future.timeout(const Duration(seconds: 10));
          final original = await cps.read();
          expect(original.version, '8.01.49');
          expect(original.supportsTx, !usb);
          final prefix = entry.$1 == 'ascii_sw' ? '-' : '';
          expect(
            original.config.value(K10AprsField.latitude),
            '${prefix}31.205760',
          );
          expect(
            original.config.value(K10AprsField.longitude),
            '${prefix}120.817000',
          );
          expect(cps.lastSnapshot, same(original));
          snapshot('read', original);
          if (entry.$1 != 'numeric_zero') continue;
          final recovered = <K10HistoryEntry>[];
          await cps.readHistory(
            K10HistoryRing.values,
            onEntry: recovered.add,
            since: DateTime.fromMillisecondsSinceEpoch(1700000030000),
          );
          expect(recovered.map((entry) => entry.sequence), [0, 15, 3]);
          expect(recovered.map((entry) => entry.sender), everyElement('N0CALL-1'));
          expect(recovered[0].position?.lat, closeTo(45.2, 0.00001));
          expect(recovered[0].info, endsWith(List.filled(110, 'Z').join()));
          expect(recovered[1].message, 'stored hello');
          expect(recovered[2].addressee, 'N3ABC');
          if (usb) {
            final channel = await cps.readUsbChannel(original, 2);
            expect(channel.receive, isFalse);
            expect(
              await cps.saveUsbChannel(
                original,
                channel,
                receive: true,
                ptt: 2,
                preset: 3,
              ),
              isTrue,
            );
            final updatedChannel = await cps.readUsbChannel(original, 2);
            expect(updatedChannel.receive, isTrue);
            expect(updatedChannel.ptt, 2);
            expect(updatedChannel.preset, 3);
          }
          final fixed = await cps.save(original, {
            K10AprsField.latitude: '-32.408333',
            K10AprsField.longitude: '-121.125000',
            K10AprsField.altitude: '57',
            K10AprsField.source: '1',
          });
          expect(fixed.config.copyBytes()[0x20], 83);
          expect(fixed.config.copyBytes()[0x21], 87);
          snapshot('saved_fixed', fixed);
          await cps.rebootAfterSave(fixed);
          cps.linkClosed();
          framing.reset();
          final appliedFixed = await cps.read();
          expect(appliedFixed.config.copyBytes(), fixed.config.copyBytes());
          snapshot('applied_fixed', appliedFixed);
          final phone = await cps.save(appliedFixed, {
            K10AprsField.source: '2',
          });
          snapshot('saved_phone', phone);
          await cps.rebootAfterSave(phone);
          cps.linkClosed();
          framing.reset();
          final appliedPhone = await cps.read();
          expect(appliedPhone.config.copyBytes(), phone.config.copyBytes());
          snapshot('applied_phone', appliedPhone);
          await cps.syncPosition(
            appliedPhone,
            K10AprsPhoneFix(-31.205760, -120.817, 38),
          );
          snapshot('synced_phone', appliedPhone);
          final reread = await cps.read();
          expect(reread.config.copyBytes(), phone.config.copyBytes());
          snapshot('reread_after_sync', reread);
        }
        send({'complete': true});
        await socket.flush();
      } finally {
        await subscription.cancel();
        await socket.close();
      }
    },
    skip: port == null ? 'Run through tool/replay_k10_stock.py' : false,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
