import 'dart:async';
import 'dart:io';
import 'dart:typed_data';


import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/model/device/audio_config.dart';

import 'package:aprslocus/data/radio/audio/audio_link.dart';
import 'package:aprslocus/data/platform/link_diag.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/domain/radio/afsk_codec.dart';
import 'package:aprslocus/domain/radio/kiss_codec.dart';

class _FakeTransport implements AudioTransport {
  @override
  void setOutputDevice(int id) {}

  @override
  void setInputDevice(int id) {}

  @override
  bool get supportsLoopback => false;

  @override
  void setInputLoopback(bool value) {}

  @override
  Future<List<AudioDevice>> listOutputDevices() async => const [];

  @override
  Future<List<AudioDevice>> listInputDevices() async => const [];
  final List<int> played = [];
  int playCount = 0;

  @override
  bool get realtime => true;
  @override
  String get backendName => 'fake';
  @override
  bool get capturing => true;
  @override
  bool get playing => false;
  @override
  void Function(Uint8List pcm16le)? onPcm;
  @override
  void Function(String status)? onStatus;
  @override
  void Function()? onClosed;
  @override
  void Function()? onPlaybackDone;
  @override
  Future<bool> get supported async => true;
  @override
  Future<bool> requestPermissions() async => true;
  @override
  Future<String?> startCapture({required int sampleRate}) async => null;
  @override
  Future<void> stopCapture() async {}
  @override
  Future<String?> play(Uint8List pcm16le, {required int sampleRate}) async {
    playCount++;
    played.addAll(pcm16le);
    return null;
  }

  @override
  Future<void> stopPlayback() async {}
  @override
  Future<void> dispose() async {}
}

Int16List _pcm(Uint8List bytes) {
  final n = bytes.length ~/ 2;
  final out = Int16List(n);
  for (var i = 0; i < n; i++) {
    var v = bytes[i * 2] | (bytes[i * 2 + 1] << 8);
    if (v >= 0x8000) v -= 0x10000;
    out[i] = v;
  }
  return out;
}

void main() {
  const line = 'BG7LZQ-9>APALOC,WIDE1-1:>APRSlocus TX PATH TEST';

  test('等待 PTT 时撤销转发授权，不播放且一定释放 PTT', () async {
    final transport = _FakeTransport();
    final link = AudioLink(transport: transport);
    await link.connect();
    final key = Completer<bool>();
    var allowed = true;
    var released = false;
    link.onTxKey = () => key.future;
    link.onTxUnkey = () async => released = true;
    final frame = Ax25.encodeTnc2(line)!;
    expect(link.sendAx25(frame, allowed: () => allowed), isNull);
    allowed = false;
    key.complete(true);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(transport.playCount, 0);
    expect(released, isTrue);
    await link.disconnect();
  });

  test('中继原始帧保留信息字节，排队后取消授权不会播放', () async {
    final transport = _FakeTransport();
    final link = AudioLink(transport: transport);
    await link.connect();
    final frame = Ax25.encodeUi(
      source: 'N1ABC',
      dest: 'APRS',
      digis: ['N0CALL*'],
      info: '!raw',
    )..addAll([0xff, 0x81]);
    expect(link.sendAx25(frame), isNull);
    for (var attempt = 0; attempt < 60 && link.transmitting; attempt++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final received = AfskDemodulator(link.config.afsk)
        .feed(_pcm(Uint8List.fromList(transport.played)));
    expect(received.single, frame);
    expect(link.sendAx25(frame, allowed: () => false), isNull);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(transport.playCount, 1);
    await link.disconnect();
  });

  test('发射链路出口的音频能被解出（协议与流水线都没问题）', () async {
    final t = _FakeTransport();
    final link = AudioLink(transport: t);
    expect(await link.connect(), isTrue);
    expect(link.sendTnc2(line), isNull);
    for (var i = 0; i < 60 && link.transmitting; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(t.playCount, 1, reason: '一帧报文应当只播一次');
    expect(link.txFrames, 1);

    final pcm = _pcm(Uint8List.fromList(t.played));
    expect(pcm.length, greaterThan(0));
    final frames = AfskDemodulator(link.config.afsk).feed(pcm);
    expect(frames.length, 1, reason: '链路出口的采样必须能解出 1 帧');
    expect(frames.first, Ax25.encodeTnc2(line));

    expect(link.lastTxPeak, greaterThan(0.15));
    expect(link.lastTxClipped, isFalse);
    expect(link.lastTxPreamble, greaterThanOrEqualTo(4));

    await link.disconnect();
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('导出 WAV 前后自解一遍，导出文件能被独立解出', () async {
    final t = _FakeTransport();
    final link = AudioLink(transport: t);
    final (bytes, err) = await link.encodeWavBytes(line);
    expect(err, isNull);
    expect(bytes, isNotNull);

    final f = File('${Directory.systemTemp.path}/aprslocus_tx_path_test.wav');
    await f.writeAsBytes(bytes!, flush: true);
    final (lines, derr) = await link.decodeWavFile(f.path);
    expect(derr, isNull);
    final want = Ax25.decodeToTnc2(Ax25.encodeTnc2(line)!);
    expect(lines, [want]);
    await f.delete();
  });

  test('导出前的自解校验能拦住坏数据（防止写出一个解不出的 WAV）', () async {
    final link = AudioLink(transport: _FakeTransport());
    final (bytes, err) = await link.encodeWavBytes('缺尖括号和冒号');
    expect(bytes, isNull);
    expect(err, 'bad-format');
  });

  test('诊断音频采集测试结束会恢复原连接状态', () async {
    final t = _FakeTransport();
    final link = AudioLink(transport: t);
    final l = lookupAppLocalizations(const Locale('en'));
    Future<void>.delayed(const Duration(milliseconds: 20), () {
      t.onPcm?.call(Uint8List.fromList([1, 2, 3, 4]));
    });
    final res = await LinkDiag.audioCapture(
      l,
      link,
      window: const Duration(milliseconds: 80),
    );
    expect(res.ok, isTrue);
    expect(link.connected, isFalse);
  });

  test('诊断音频采集测试不会断开原本已连接的链路', () async {
    final t = _FakeTransport();
    final link = AudioLink(transport: t);
    final l = lookupAppLocalizations(const Locale('en'));
    expect(await link.connect(), isTrue);
    Future<void>.delayed(const Duration(milliseconds: 20), () {
      t.onPcm?.call(Uint8List.fromList([1, 2, 3, 4]));
    });
    final res = await LinkDiag.audioCapture(
      l,
      link,
      window: const Duration(milliseconds: 80),
    );
    expect(res.ok, isTrue);
    expect(link.connected, isTrue);
    await link.disconnect();
  });

  test('实时接收走后台解调 isolate 并能解出一帧', () async {
    final t = _FakeTransport();
    final link = AudioLink(transport: t);
    final lines = <String>[];
    final sub = link.lines.listen(lines.add);
    try {
      expect(await link.connect(), isTrue);
      final frame = Ax25.encodeTnc2(line)!;
      final pcm = AfskModulator(link.config.afsk).modulate(frame);
      final bytes = Uint8List.view(
        pcm.buffer,
        pcm.offsetInBytes,
        pcm.lengthInBytes,
      );
      t.onPcm?.call(bytes);
      for (var i = 0; i < 160 && link.rxFrames == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      expect(link.rxFrames, 1);
      expect(lines, isNotEmpty);
    } finally {
      await sub.cancel();
      await link.dispose();
    }
  }, timeout: const Timeout(Duration(minutes: 1)));
}
