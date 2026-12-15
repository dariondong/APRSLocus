import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/domain/radio/icom/icom_lan_pcm16.dart';
import 'package:aprslocus/domain/radio/icom/icom_lan_protocol.dart';
import 'package:aprslocus/domain/radio/icom/icom_lan_settings.dart';
import 'package:aprslocus/domain/radio/icom/icom_lan_tx_audio_packetizer.dart';

IcomLanConfig config({int? postTxDelayMs}) => IcomLanConfig(
      host: '192.168.59.1',
      username: 'ic705',
      password: 'password',
      postTxDelayMs: postTxDelayMs ?? IcomLanConfig.defaultPostTxDelayMs,
    );

int packetCount({required int trailingSilenceMs}) {
  final packetizer = IcomLanTxAudioPacketizer(senderId: 1, receiverId: 2);
  final datagrams = packetizer.packetize(
    Int16List(240)..fillRange(0, 240, 1000),
    trailingSilenceMs: trailingSilenceMs,
  );
  return datagrams.length;
}

void main() {
  test('默认后置延迟 200 ms', () {
    expect(IcomLanConfig.defaultPostTxDelayMs, 200);
    expect(config().postTxDelayMs, 200);
  });

  test('后置延迟按整包换成尾部静音，200 ms = 多 10 个包', () {
    final base = packetCount(
        trailingSilenceMs: IcomLanTxAudioPacketizer.defaultTrailingSilenceMs);
    final delayed = packetCount(
        trailingSilenceMs: IcomLanTxAudioPacketizer.defaultTrailingSilenceMs +
            IcomLanConfig.defaultPostTxDelayMs);
    expect(base, 7);
    expect(delayed, 17);
    expect(delayed - base, 10, reason: '200 ms / 20 ms 一包 = 10 包');
  });

  test('后置延迟 0 时只剩固定的 60 ms 尾部静音', () {
    expect(
      packetCount(
          trailingSilenceMs: IcomLanTxAudioPacketizer.defaultTrailingSilenceMs +
              0),
      7,
    );
  });

  test('尾部静音那几包真是静音', () {
    final packetizer = IcomLanTxAudioPacketizer(senderId: 1, receiverId: 2);
    final datagrams = packetizer.packetize(
      Int16List(240)..fillRange(0, 240, 1000),
      trailingSilenceMs: 260,
    );
    for (final datagram in datagrams.skip(datagrams.length - 10)) {
      final packet = IcomLanAudioCodec.decode(datagram);
      expect(packet.pcmPayload.every((byte) => byte == 0), isTrue);
      expect(decodePcm16LittleEndian(packet.pcmPayload).every((v) => v == 0),
          isTrue);
    }
  });

  test('序列化带走后置延迟，读回来不丢', () {
    final json = config(postTxDelayMs: 600).toJson();
    expect(json['postTxDelayMs'], 600);
    expect(IcomLanConfig.fromJson(json).postTxDelayMs, 600);
  });

  test('旧配置（没有这个字段）读回默认值', () {
    final json = config().toJson()..remove('postTxDelayMs');
    expect(IcomLanConfig.fromJson(json).postTxDelayMs,
        IcomLanConfig.defaultPostTxDelayMs);
  });

  test('越界值夹到 0..2000', () {
    expect(
      IcomLanConfig.fromJson(config().toJson()..['postTxDelayMs'] = -50)
          .postTxDelayMs,
      0,
    );
    expect(
      IcomLanConfig.fromJson(config().toJson()..['postTxDelayMs'] = 99999)
          .postTxDelayMs,
      IcomLanConfig.maxPostTxDelayMs,
    );
  });

  test('copyWith 能单独改后置延迟', () {
    final next = config(postTxDelayMs: 100).copyWith(postTxDelayMs: 450);
    expect(next.postTxDelayMs, 450);
    expect(next.host, '192.168.59.1');
  });
}
