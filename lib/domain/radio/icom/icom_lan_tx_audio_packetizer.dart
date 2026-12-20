library;

import 'dart:typed_data';

import 'icom_lan_pcm16.dart';
import 'icom_lan_protocol.dart';

class IcomLanTxAudioPacketizer {
  IcomLanTxAudioPacketizer({
    required this.senderId,
    required this.receiverId,
    int initialOuterSequence = 1,
    int initialAudioSequence = 1,
    this.samplesPerPacket = IcomLanAudioCodec.samplesPerPacket,
  })  : _currentOuterSequence = initialOuterSequence & 0xffff,
        _currentAudioSequence = initialAudioSequence & 0xffff {
    if (samplesPerPacket <= 0) {
      throw ArgumentError('samplesPerPacket must be positive');
    }
  }

  static const int defaultPrimeSilenceMs = 60;
  static const int defaultTrailingSilenceMs = 60;

  final int senderId;
  final int receiverId;
  final int samplesPerPacket;

  int _currentOuterSequence;
  int _currentAudioSequence;

  int get outerSequence => _currentOuterSequence;
  int get audioSequence => _currentAudioSequence;

  List<Uint8List> packetize(
    Int16List samples, {
    int primeSilenceMs = defaultPrimeSilenceMs,
    int trailingSilenceMs = defaultTrailingSilenceMs,
    int sampleRateHz = IcomLanAudioCodec.sampleRateHz,
  }) {
    final primeSamples = (primeSilenceMs * sampleRateHz) ~/ 1000;
    final trailingSamples = (trailingSilenceMs * sampleRateHz) ~/ 1000;
    final totalRawSamples = primeSamples + samples.length + trailingSamples;

    final remainder = totalRawSamples % samplesPerPacket;
    final paddingNeeded =
        remainder == 0 ? 0 : samplesPerPacket - remainder;
    final totalSamples = totalRawSamples + paddingNeeded;

    final combined = Int16List(totalSamples);
    combined.setRange(primeSamples, primeSamples + samples.length, samples);

    final datagrams = <Uint8List>[];
    final chunk = Int16List(samplesPerPacket);
    for (var offset = 0; offset < totalSamples; offset += samplesPerPacket) {
      chunk.setRange(0, samplesPerPacket, combined, offset);
      datagrams.add(IcomLanAudioCodec.encode(
        sequence: _currentOuterSequence,
        senderId: senderId,
        receiverId: receiverId,
        audioSequence: _currentAudioSequence,
        pcmPayload: encodePcm16LittleEndian(chunk),
      ));
      _currentOuterSequence = (_currentOuterSequence + 1) & 0xffff;
      _currentAudioSequence = (_currentAudioSequence + 1) & 0xffff;
    }
    return datagrams;
  }
}
