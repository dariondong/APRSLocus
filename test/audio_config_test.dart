import 'package:aprslocus/model/device/audio_config.dart';
import 'package:aprslocus/data/radio/audio/audio_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AudioConfig backend/loopback JSON 往返', () {
    final c = AudioConfig(
      backend: AudioBackend.wasapi,
      inputLoopback: true,
      toCall: 'APDW15',
    );
    final back = AudioConfig.fromJson(c.toJson());
    expect(back.backend, AudioBackend.wasapi);
    expect(back.inputLoopback, isTrue);
    expect(back.toCall, 'APDW15');
  });

  test('旧配置没有新键时回退 auto/关闭回环', () {
    final back = AudioConfig.fromJson(<String, dynamic>{});
    expect(back.backend, AudioBackend.auto);
    expect(back.inputLoopback, isFalse);
  });

  test('非法 backend 字符串收敛到 auto', () {
    final back = AudioConfig.fromJson(<String, dynamic>{'backend': 'bogus'});
    expect(back.backend, AudioBackend.auto);
  });
}
