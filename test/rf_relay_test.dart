import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/domain/radio/kiss_codec.dart';
import 'package:aprslocus/domain/radio/rf_relay_controller.dart';




void main() {
  test('fill-in preserves bytes and sets used H bit', () {
    final raw = Ax25.encodeUi(
      source: 'BG1AAA-7',
      dest: 'APRS',
      digis: ['WIDE1-1'],
      info: '!1234.56N/12345.67E>',
    );
    final out = RfRelay.fillIn(raw, 'BG2BBB-7')!;
    expect(out.sublist(0, 14), raw.sublist(0, 14));
    expect(out.sublist(21), raw.sublist(21));
    expect(out[20] & 0x81, 0x81);
    expect(Ax25.readAddress(out, 14), ('BG2BBB', 7, true));
    expect(RfRelay.fillIn(out, 'BG2BBB-7'), isNull);
    expect(RfRelay.fillIn(raw, 'BG1AAA-7'), isNull);
    final used = List<int>.of(raw)..[20] |= 0x80;
    expect(RfRelay.fillIn(used, 'BG2BBB-7'), isNull);
  });
  test('all valid WIDEn-N classes decrement exactly one hop', () {
    for (var n = 1; n <= 7; n++) {
      for (var remaining = 1; remaining <= n; remaining++) {
        final raw = Ax25.encodeUi(
          source: 'BG1AAA-7',
          dest: 'APRS-2',
          digis: ['WIDE$n-$remaining'],
          info: '!abc',
        );
        final result = RfRelay.digipeat(raw, 'BG2BBB-7', maxWide: 7)!;
        final path = remaining == 1
            ? 'BG2BBB-7*'
            : 'BG2BBB-7*,WIDE$n-${remaining - 1}';
        expect(Ax25.decodeToTnc2(result), 'BG1AAA-7>APRS-2,$path:!abc');
        expect(RfRelay.rfKey(result), RfRelay.rfKey(raw));
        expect(RfRelay.digipeat(result, 'BG2BBB-7', maxWide: 7), isNull);
        if (n > 1) expect(RfRelay.fillIn(raw, 'BG2BBB-7'), isNull);
      }
    }
  });

  test(
    'mixed path is consumed in order, retaining trace and remaining hops',
    () {
      final raw = Ax25.encodeTnc2('BG1AAA>APRS,WIDE1-1,WIDE2-2:!abc')!;
      final first = RfRelay.fillIn(raw, 'BG2BBB')!;
      expect(Ax25.decodeToTnc2(first), 'BG1AAA>APRS,BG2BBB*,WIDE2-2:!abc');
      expect(RfRelay.fillIn(first, 'BG3CCC'), isNull);
      final second = RfRelay.digipeat(first, 'BG3CCC', maxWide: 2)!;
      expect(
        Ax25.decodeToTnc2(second),
        'BG1AAA>APRS,BG2BBB*,BG3CCC*,WIDE2-1:!abc',
      );
      final third = RfRelay.digipeat(second, 'BG4DDD', maxWide: 2)!;
      expect(
        Ax25.decodeToTnc2(third),
        'BG1AAA>APRS,BG2BBB*,BG3CCC*,BG4DDD*:!abc',
      );
      expect(RfRelay.digipeat(third, 'BG5EEE', maxWide: 7), isNull);
    },
  );

  test('reject invalid, exhausted, out-of-order and oversize paths', () {
    List<int> frame(List<String> path, {String info = '!abc'}) =>
        Ax25.encodeUi(source: 'BG1AAA', dest: 'APRS', digis: path, info: info);
    for (final path in [
      <String>[],
      ['WIDE2'],
      ['WIDE1-2'],
      ['WIDE8-1'],
      ['WIDE2-1*'],
      ['OTHER', 'WIDE2-2'],
      ['WIDE2-2', 'TCPIP'],
      ['BG2BBB*', 'WIDE2-2'],
    ]) {
      expect(
        RfRelay.digipeat(frame(path), 'BG2BBB', maxWide: 7),
        isNull,
        reason: '$path',
      );
    }
    final malformed = frame(['WIDE2-2', 'OTHER'])..[27] |= 0x80;
    expect(RfRelay.digipeat(malformed, 'BG2BBB', maxWide: 7), isNull);
    final full = frame(['WIDE2-2', ...List.filled(7, 'WIDE1-1')]);
    expect(RfRelay.digipeat(full, 'BG2BBB', maxWide: 7), isNull);
    final long = frame(['WIDE2-2'], info: List.filled(105, 'a').join());
    expect(long.length, 128);
    expect(
      RfRelay.digipeat(long, 'BG2BBB', maxWide: 7, maxLength: 128),
      isNull,
    );
    expect(RfRelay.digipeat(long, 'BG2BBB', maxWide: 7), isNotNull);
    expect(
      RfRelay.digipeat(
        frame(['WIDE2-1'], info: '}third'),
        'BG2BBB',
        maxWide: 7,
      ),
      isNull,
    );
  });

  test('third-party wrapper does not copy IS path to outer RF header', () {
    expect(
      RfRelay.thirdParty('BG1AAA>APRS,TCPIP*,qAC,SERVER:!abc', 'BG2BBB'),
      'BG2BBB>APALOC:}BG1AAA>APRS,TCPIP,BG2BBB*:!abc',
    );
    expect(RfRelay.thirdParty('BG1AAA>APRS,NOGATE:!abc', 'BG2BBB'), isNull);
    expect(RfRelay.thirdParty('BG1AAA>APRS:}nested', 'BG2BBB'), isNull);
    expect(
      RfRelay.thirdParty(
        'BG1AAA>APRS,TCPIP*,qAC,SERVER:!abc',
        'BG2BBB',
        rfHeader: 'APDW15,WIDE1-1',
      ),
      'BG2BBB>APDW15,WIDE1-1:}BG1AAA>APRS,TCPIP,BG2BBB*:!abc',
    );
  });
  test('feedback needs remote RF ingress and exact payload', () {
    expect(
      RfRelay.receivingGate('BG1AAA>APRS,WIDE1*,qAR,BG3CCC:!abc', 'BG2BBB'),
      'BG3CCC',
    );
    expect(
      RfRelay.receivingGate('BG1AAA>APRS,qAr,BG3CCC:!abc', 'BG2BBB'),
      'BG3CCC',
    );
    expect(
      RfRelay.receivingGate('BG1AAA>APRS,TCPIP*,qAR,BG3CCC:!abc', 'BG2BBB'),
      isNull,
    );
    expect(
      RfRelay.receivingGate('BG1AAA>APRS,qAR,BG2BBB:!abc', 'BG2BBB'),
      isNull,
    );
    expect(
      RfRelay.key('BG1AAA>APRS,qAR,BG3CCC:!abc'),
      RfRelay.key('BG1AAA>APRS,WIDE1-1:!abc'),
    );
    expect(
      RfRelay.key('BG1AAA>APRS:!ABC'),
      isNot(RfRelay.key('BG1AAA>APRS:!abc')),
    );
  });
}
