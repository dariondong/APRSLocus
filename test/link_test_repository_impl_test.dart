import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/data/repositories/link_test_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LinkTestRepositoryImpl 生成测试帧并处理发送结果', () {
    var connected = false;
    var usingK10 = false;
    var dataSource = 'aprsis';
    String? failSrc;
    final sent = <String>[];
    final sentSrcs = <String>[];
    final audio = AudioLink();
    final tnc = TncLink();
    final repo = LinkTestRepositoryImpl(
      audio: audio,
      tnc: tnc,
      connected: () => connected,
      usingK10: () => usingK10,
      myFullCall: () => 'BV2AAA',
      txPath: () => 'APRS,TCPIP*',
      dataSource: () => dataSource,
      sendVia: (src, raw) => src == failSrc ? 'send-failed' : null,
      onSent: (raw, src) {
        sent.add(raw);
        sentSrcs.add(src);
      },
    );
    expect(repo.audio, same(audio));
    expect(repo.tnc, same(tnc));
    expect(repo.connected, isFalse);
    expect(repo.sendTestFrame(), 'not-connected');
    connected = true;
    expect(repo.sendTestFrame(), isNull);
    expect(sent, hasLength(1));
    expect(sent.first, contains('>APRS,TCPIP*:>APRSlocus TEST'));
    expect(sentSrcs.first, 'aprsis');
    failSrc = 'aprsis';
    expect(repo.sendTestFrame(), 'send-failed');
    expect(sent, hasLength(1));
    failSrc = null;
    usingK10 = true;
    expect(repo.sendTestFrame(), isNull);
    expect(sent, hasLength(1));
    repo.dispose();
  });
}
