import 'package:aprslocus/domain/radio/aprs/aprs_ingest_queue.dart';
import 'package:aprslocus/domain/radio/aprs/aprs_line_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseAprsLine handles server, header, 3rd-party, position, status, telemetry, and message', () {
    final server = parseAprsLine('# logresp BG7LZG-9 verified', rf: false, source: 'aprsis');
    expect(server.isServerLine, isTrue);

    final pos = parseAprsLine(
      'BG7LZG-9>APALOC,WIDE1-1:!3904.25N/11624.44E>APRSlocus v2.3.8 Android Bat:88%',
      rf: true,
      source: 'tnc',
    );
    expect(pos.src, 'BG7LZG-9');
    expect(pos.toCall, 'APALOC');
    expect(pos.path, 'APALOC,WIDE1-1');
    expect(pos.type, 'position');
    expect(pos.position, isNotNull);
    expect(pos.position!.lat, closeTo(39.0708, 0.001));
    expect(pos.isAprslocus, isTrue);
    expect(pos.apPosInfo?['版本'], 'v2.3.8');
    expect(pos.apPosInfo?['平台'], 'Android');
    expect(pos.apPosInfo?['电量'], '88%');

    final thirdParty = parseAprsLine(
      'IGATE-1>APRS:}BG1AAA-1>APRS,TCPIP*:!3114.00N/12129.00E>relayed',
      rf: false,
      source: 'aprsis',
    );
    expect(thirdParty.relay, 'IGATE-1');
    expect(thirdParty.src, 'BG1AAA-1');
    expect(thirdParty.position, isNotNull);

    final fmoPos = parseAprsLine(
      'BG2FMO>APFMO:!3954.00N/11624.00EiFMO-V3,CN,北京,1.2.3.4 P8080 R100KM U5/20',
      rf: false,
      source: 'aprsis',
    );
    expect(fmoPos.isFmo, isTrue);
    expect(fmoPos.cleanedComment, '北京');
    expect(fmoPos.fmoPosInfo?['版本'], 'FMO-V3');
    expect(fmoPos.fmoPosInfo?['服务器'], '1.2.3.4:8080');
    expect(fmoPos.fmoPosInfo?['接收范围'], '100km');
    expect(fmoPos.fmoPosInfo?['用户'], '5/20');

    final fmoStatus = parseAprsLine(
      'BG2FMO>APFMO:>北京,运行中,12/30,测试节点',
      rf: false,
      source: 'aprsis',
    );
    expect(fmoStatus.type, 'status');
    expect(fmoStatus.statusText, '北京,运行中,12/30,测试节点');
    expect(fmoStatus.fmoStatus, {
      '地区': '北京',
      '状态': '运行中',
      '在线': '12',
      '峰值': '30',
      '描述': '测试节点',
    });

    final apStatus = parseAprsLine(
      'BG3IOS>APRS:>123456zAPRSlocus v2.3.8 iOS',
      rf: false,
      source: 'aprsis',
    );
    expect(apStatus.statusText, 'APRSlocus v2.3.8 iOS');
    expect(apStatus.apStatus, {
      '软件': 'APRSlocus',
      '版本': 'v2.3.8',
      '平台': 'iOS',
    });

    final tel = parseAprsLine(
      'BG4TEL>APRS:T#001,100,200,300,400,500,10101010',
      rf: false,
      source: 'aprsis',
    );
    expect(tel.type, 'telemetry');
    expect(tel.telemetry, isNotNull);
    expect(tel.telemetry!.sequence, '001');

    final meta = parseAprsLine(
      'BG4TEL>APRS::BG4TEL   :PARM.Vbat,Temp',
      rf: false,
      source: 'aprsis',
    );
    expect(meta.type, 'message');
    expect(meta.telemetryMeta, (to: 'BG4TEL', text: 'PARM.Vbat,Temp'));

    final msg = parseAprsLine(
      'BG5MSG>APRS::BG7LZG-9 :hello{12',
      rf: false,
      source: 'aprsis',
    );
    expect(msg.type, 'message');
    expect(msg.telemetryMeta, isNull);
  });

  test('AprsIngestQueue filters ignored calls, preserves priority, conflates by call+type, and counts drops', () {
    final q = AprsIngestQueue(maxPending: 2, batchSize: 10);
    q.setIgnoredCalls(['bg9bad']);

    final ignored = parseAprsLine(
      'BG9BAD>APRS:!3904.25N/11624.44E>skip',
      rf: false,
      source: 'aprsis',
    );
    expect(q.enqueue(ignored), isFalse);

    final rfIgnored = parseAprsLine(
      'BG9BAD>APRS:!3904.25N/11624.44E>keep-rf',
      rf: true,
      source: 'tnc',
    );
    expect(q.enqueue(rfIgnored), isTrue);

    q.enqueue(parseAprsLine(
      'BG1AAA>APRS:!3904.25N/11624.44E>p1',
      rf: false,
      source: 'aprsis',
    ));
    q.enqueue(parseAprsLine(
      'BG1AAA>APRS:!3905.25N/11625.44E>p2',
      rf: false,
      source: 'aprsis',
    ));
    q.enqueue(parseAprsLine(
      'BG1AAA>APRS:>status1',
      rf: false,
      source: 'aprsis',
    ));
    q.enqueue(parseAprsLine(
      'BG2BBB>APRS:!3906.25N/11626.44E>b1',
      rf: false,
      source: 'aprsis',
    ));
    expect(q.droppedCount, 1);

    q.enqueue(parseAprsLine(
      'BG3MSG>APRS::BG7LZG-9 :urgent{1',
      rf: false,
      source: 'aprsis',
    ));
    q.enqueue(parseAprsLine('# logresp BG7LZG-9 verified', rf: false, source: 'aprsis'));

    final batch = q.drainAll();
    expect(batch.where((e) => e.isServerLine).length, 1);
    expect(batch.where((e) => e.type == 'message').length, 1);
    expect(batch.where((e) => e.rf).length, 1);
    expect(
      batch.any((e) => e.src == 'BG1AAA' && e.type == 'status'),
      isTrue,
    );
    expect(
      batch.any((e) => e.src == 'BG2BBB' && e.type == 'position'),
      isTrue,
    );
    expect(
      batch.any((e) => e.src == 'BG1AAA' && e.type == 'position'),
      isFalse,
    );
  });
}
