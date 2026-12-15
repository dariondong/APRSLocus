library;

import 'dart:typed_data';

import 'icom_lan_audio_sequence_policy.dart';

enum IcomLanAudioDiscontinuityKind { gap, outOfOrder }

class IcomLanAudioDiscontinuity {
  const IcomLanAudioDiscontinuity({
    required this.kind,
    required this.expectedSequence,
    required this.actualSequence,
    required this.missingPacketCount,
  });

  final IcomLanAudioDiscontinuityKind kind;
  final int expectedSequence;
  final int actualSequence;
  final int missingPacketCount;
}

enum IcomLanAudioReceiveResult {
  accepted,
  buffered,
  duplicateDropped,
  outOfOrderDropped,
}

class IcomLanAudioReorderBuffer {
  IcomLanAudioReorderBuffer({
    required this.writeSamples,
    this.onDiscontinuity,
  });

  final void Function(Int16List samples) writeSamples;

  final void Function(IcomLanAudioDiscontinuity discontinuity)? onDiscontinuity;

  static const int minSaneObservedSamples = 1;
  static const int maxSaneObservedSamples = 480;

  int? _nextAudioSequence;
  int? _lastDeliveredSequence;
  final Map<int, Int16List> _pendingAudio = {};
  final List<int> _observedSampleCountsByParity = [0, 0];

  IcomLanAudioReceiveResult accept(int sequence, Int16List samples) {
    if (_lastDeliveredSequence == sequence || _pendingAudio.containsKey(sequence)) {
      return IcomLanAudioReceiveResult.duplicateDropped;
    }

    final expectedSequence = _nextAudioSequence;
    if (expectedSequence == null) {
      _deliver(sequence, samples);
      return IcomLanAudioReceiveResult.accepted;
    }

    final forwardDistance =
        icomLanAudioSequenceDistance(expectedSequence, sequence);
    if (forwardDistance == 0) {
      _deliver(sequence, samples);
      _drainContiguousPending();
      return IcomLanAudioReceiveResult.accepted;
    }
    if (forwardDistance >= kIcomLanAudioHalfSequenceSpace) {
      return IcomLanAudioReceiveResult.outOfOrderDropped;
    }
    if (forwardDistance > kIcomLanAudioMaxReorderPackets) {
      _reportGapAndDeliver(expectedSequence, sequence, samples);
      _drainContiguousPending();
      return IcomLanAudioReceiveResult.accepted;
    }
    _pendingAudio[sequence] = samples;
    if (_pendingAudio.length >= kIcomLanAudioMaxReorderPackets) {
      _releaseNearestPending(expectedSequence);
      return IcomLanAudioReceiveResult.accepted;
    }
    return IcomLanAudioReceiveResult.buffered;
  }

  void reset() {
    _nextAudioSequence = null;
    _lastDeliveredSequence = null;
    _pendingAudio.clear();
    _observedSampleCountsByParity[0] = 0;
    _observedSampleCountsByParity[1] = 0;
  }

  void _deliver(int sequence, Int16List samples, {int? observedSampleCount}) {
    writeSamples(samples);
    final observed = observedSampleCount ?? samples.length;
    if (observed >= minSaneObservedSamples &&
        observed <= maxSaneObservedSamples) {
      _observedSampleCountsByParity[sequence & 1] = observed;
    }
    _lastDeliveredSequence = sequence;
    _nextAudioSequence = incrementIcomLanAudioSequence(sequence);
  }

  void _drainContiguousPending() {
    while (true) {
      final expected = _nextAudioSequence;
      if (expected == null) return;
      final samples = _pendingAudio.remove(expected);
      if (samples == null) return;
      _deliver(expected, samples);
    }
  }

  void _releaseNearestPending(int expectedSequence) {
    int? bestSequence;
    var bestDistance = 0x10000;
    for (final sequence in _pendingAudio.keys) {
      final distance = icomLanAudioSequenceDistance(expectedSequence, sequence);
      if (distance < bestDistance) {
        bestDistance = distance;
        bestSequence = sequence;
      }
    }
    if (bestSequence == null) return;
    final samples = _pendingAudio.remove(bestSequence);
    if (samples == null) return;
    _reportGapAndDeliver(expectedSequence, bestSequence, samples);
    _drainContiguousPending();
  }

  void _reportGapAndDeliver(
      int expectedSequence, int actualSequence, Int16List samples) {
    final missingPacketCount =
        icomLanAudioSequenceDistance(expectedSequence, actualSequence);
    if (missingPacketCount <= kIcomLanAudioMaxConcealedPackets) {
      var concealedSampleCount = 0;
      for (var offset = 0; offset < missingPacketCount; offset++) {
        concealedSampleCount += _samplesForConcealment(
            (expectedSequence + offset) & 0xffff);
      }
      final concealed = Int16List(concealedSampleCount + samples.length);
      concealed.setRange(concealedSampleCount, concealed.length, samples);
      _deliver(actualSequence, concealed, observedSampleCount: samples.length);
      return;
    }
    onDiscontinuity?.call(IcomLanAudioDiscontinuity(
      kind: IcomLanAudioDiscontinuityKind.gap,
      expectedSequence: expectedSequence,
      actualSequence: actualSequence,
      missingPacketCount: missingPacketCount,
    ));
    _deliver(actualSequence, samples);
  }

  int _samplesForConcealment(int sequence) {
    final observed = _observedSampleCountsByParity[sequence & 1];
    return observed >= minSaneObservedSamples &&
            observed <= maxSaneObservedSamples
        ? observed
        : icomLanSamplesPerReceivePacket(sequence);
  }
}
