library;

import 'dart:math' as math;
import 'dart:typed_data';

class AfskParams {
  final int sampleRate;

  final double baud;

  final double markHz;

  final double spaceHz;

  final int txDelayMs;

  final int tailFlags;

  final double amplitude;

  const AfskParams({
    this.sampleRate = 22050,
    this.baud = 1200,
    this.markHz = 1200,
    this.spaceHz = 2200,
    this.txDelayMs = 300,
    this.tailFlags = 2,
    this.amplitude = 0.6,
  });

  double get samplesPerBit => sampleRate / baud;

  int get preambleFlags {
    final n = (txDelayMs / 1000.0 * baud / 8).ceil();
    return n < 4 ? 4 : n;
  }

  AfskParams copyWith({
    int? sampleRate,
    double? baud,
    double? markHz,
    double? spaceHz,
    int? txDelayMs,
    int? tailFlags,
    double? amplitude,
  }) =>
      AfskParams(
        sampleRate: sampleRate ?? this.sampleRate,
        baud: baud ?? this.baud,
        markHz: markHz ?? this.markHz,
        spaceHz: spaceHz ?? this.spaceHz,
        txDelayMs: txDelayMs ?? this.txDelayMs,
        tailFlags: tailFlags ?? this.tailFlags,
        amplitude: amplitude ?? this.amplitude,
      );

  Map<String, dynamic> toJson() => {
        'sampleRate': sampleRate,
        'baud': baud,
        'markHz': markHz,
        'spaceHz': spaceHz,
        'txDelayMs': txDelayMs,
        'tailFlags': tailFlags,
        'amplitude': amplitude,
      };

  static AfskParams fromJson(Object? j) {
    if (j is! Map) return const AfskParams();
    double d(Object? v, double fallback) =>
        v is num ? v.toDouble() : fallback;
    int i(Object? v, int fallback) => v is num ? v.toInt() : fallback;
    return AfskParams(
      sampleRate: i(j['sampleRate'], 22050).clamp(8000, 192000),
      baud: d(j['baud'], 1200).clamp(300, 9600),
      markHz: d(j['markHz'], 1200).clamp(300, 4000),
      spaceHz: d(j['spaceHz'], 2200).clamp(300, 4000),
      txDelayMs: i(j['txDelayMs'], 300).clamp(0, 2550),
      tailFlags: i(j['tailFlags'], 2).clamp(1, 16),
      amplitude: d(j['amplitude'], 0.6).clamp(0.05, 1.0),
    );
  }
}

class Hdlc {
  Hdlc._();

  static const int flag = 0x7E;

  static int crc16X25(List<int> bytes, {int crc = 0xFFFF}) {
    for (var i = 0; i < bytes.length; i++) {
      crc ^= bytes[i] & 0xFF;
      for (var b = 0; b < 8; b++) {
        crc = (crc & 1) != 0 ? (crc >> 1) ^ 0x8408 : crc >> 1;
      }
    }
    return crc & 0xFFFF;
  }

  static bool checkFcs(List<int> frameWithFcs) =>
      crc16X25(frameWithFcs) == 0xF0B8;

  static List<int> appendFcs(List<int> payload) {
    final fcs = crc16X25(payload) ^ 0xFFFF;
    return <int>[...payload, fcs & 0xFF, (fcs >> 8) & 0xFF];
  }

  static List<int> bits(List<int> bytes) {
    final out = <int>[];
    for (final b in bytes) {
      for (var i = 0; i < 8; i++) {
        out.add((b >> i) & 1);
      }
    }
    return out;
  }

  static List<int> stuff(List<int> raw) {
    final out = <int>[];
    var ones = 0;
    for (final b in raw) {
      out.add(b);
      if (b == 1) {
        ones++;
        if (ones == 5) {
          out.add(0);
          ones = 0;
        }
      } else {
        ones = 0;
      }
    }
    return out;
  }

  static List<int> frameBits(
    List<int> payload, {
    required int preambleFlags,
    required int tailFlags,
  }) {
    final out = <int>[];
    for (var i = 0; i < preambleFlags; i++) {
      out.addAll(bits(const [flag]));
    }
    out.addAll(stuff(bits(appendFcs(payload))));
    for (var i = 0; i < tailFlags; i++) {
      out.addAll(bits(const [flag]));
    }
    return out;
  }
}

class HdlcDecoder {
  HdlcDecoder({this.onFrame});

  void Function(Uint8List frame)? onFrame;

  static const int minFrame = 16;

  static const int maxFrame = 512;

  int _shift = 0;
  int _ones = 0;
  int _byte = 0;
  int _bitCount = 0;
  final List<int> _buf = <int>[];
  bool _inFrame = false;

  bool get inFrame => _inFrame;

  void reset() {
    _shift = 0;
    _ones = 0;
    _byte = 0;
    _bitCount = 0;
    _buf.clear();
    _inFrame = false;
  }

  void feedBit(int bit) {
    final b = bit & 1;
    _shift = ((_shift >> 1) | (b << 7)) & 0xFF;
    if (_shift == Hdlc.flag) {
      if (_inFrame) _finish();
      _inFrame = true;
      _buf.clear();
      _ones = 0;
      _byte = 0;
      _bitCount = 0;
      return;
    }
    if (!_inFrame) return;
    if (_ones >= 6) {
      reset();
      return;
    }
    if (b == 0 && _ones == 5) {
      _ones = 0;
      return;
    }
    _ones = b == 1 ? _ones + 1 : 0;
    _byte = (_byte >> 1) | (b << 7);
    if (++_bitCount == 8) {
      _buf.add(_byte);
      _byte = 0;
      _bitCount = 0;
      if (_buf.length > maxFrame) reset();
    }
  }

  void feedBits(Iterable<int> bits) {
    for (final b in bits) {
      feedBit(b);
    }
  }

  void _finish() {
    final n = _buf.length;
    if (n - 2 < minFrame) return;
    final frame = Uint8List.fromList(_buf);
    if (!Hdlc.checkFcs(frame)) return;
    onFrame?.call(Uint8List.sublistView(frame, 0, n - 2));
  }
}

class AfskModulator {
  final AfskParams params;

  AfskModulator(this.params);

  Int16List modulate(List<int> ax25Frame) {
    final bits = Hdlc.frameBits(
      ax25Frame,
      preambleFlags: params.preambleFlags,
      tailFlags: params.tailFlags,
    );
    return modulateBits(bits);
  }

  Int16List modulateBits(List<int> hdlcBits) {
    final spb = params.samplesPerBit;
    final total = (hdlcBits.length * spb).round();
    if (total <= 0) return Int16List(0);
    final out = Int16List(total);
    final incMark = 2 * math.pi * params.markHz / params.sampleRate;
    final incSpace = 2 * math.pi * params.spaceHz / params.sampleRate;
    final amp = params.amplitude * 32767.0;
    const twoPi = 2 * math.pi;
    var tone = 1;
    var toneBit = -1;
    var phase = 0.0;
    for (var n = 0; n < total; n++) {
      final bi = (n / spb).floor();
      final bit = bi < hdlcBits.length ? hdlcBits[bi] : 1;
      if (bi != toneBit) {
        toneBit = bi;
        if (bit == 0) tone ^= 1;
      }
      phase += tone == 1 ? incMark : incSpace;
      if (phase >= twoPi) phase -= twoPi;
      out[n] = (math.sin(phase) * amp).round().clamp(-32768, 32767);
    }
    _applyEdgeRamp(out);
    return out;
  }

  void _applyEdgeRamp(Int16List s) {
    final ramp = (params.sampleRate * 0.005).round();
    if (ramp * 2 >= s.length) return;
    for (var i = 0; i < ramp; i++) {
      final w = 0.5 - 0.5 * math.cos(math.pi * i / ramp);
      s[i] = (s[i] * w).round();
      final j = s.length - 1 - i;
      s[j] = (s[j] * w).round();
    }
  }
}

class AfskDemodulator {
  AfskDemodulator(this.params, {this.onFrame}) {
    final sr = params.sampleRate.toDouble();
    _sps = params.samplesPerBit;
    if (_sps < 4) _sps = 4;

    final baud = params.baud;
    final lo = (params.markHz < params.spaceHz ? params.markHz : params.spaceHz) -
        0.155 * baud;
    final hi = (params.markHz > params.spaceHz ? params.markHz : params.spaceHz) +
        0.155 * baud;
    var preTaps = (10.42 * _sps).round();
    if (preTaps.isEven) preTaps++;
    if (preTaps < 31) preTaps = 31;
    _preTaps = preTaps;
    _preCoeffs = _bandpass(lo / sr, hi / sr, preTaps);
    _preRing = Float64List(preTaps);

    var rrcTaps = (2.80 * _sps).round();
    if (rrcTaps.isEven) rrcTaps++;
    if (rrcTaps < 9) rrcTaps = 9;
    _rrcTaps = rrcTaps;
    _rrcCoeffs = _rrcLowpass(2.8, 0.20, _sps);
    _mI = Float64List(rrcTaps);
    _mQ = Float64List(rrcTaps);
    _sI = Float64List(rrcTaps);
    _sQ = Float64List(rrcTaps);

    _mDelta = 2 * math.pi * params.markHz / sr;
    _sDelta = 2 * math.pi * params.spaceHz / sr;
    _hdlc = HdlcDecoder();
  }

  final AfskParams params;

  void Function(Uint8List frame)? onFrame;

  late final double _sps;
  late final int _preTaps;
  late final Float64List _preCoeffs;
  late final Float64List _preRing;
  late final int _rrcTaps;
  late final Float64List _rrcCoeffs;
  late final Float64List _mI, _mQ, _sI, _sQ;
  late final double _mDelta, _sDelta;

  int _preIdx = 0;
  int _rrcIdx = 0;
  double _mPhase = 0;
  double _sPhase = 0;
  late final HdlcDecoder _hdlc;

  double _mPeak = 0, _mValley = 0;
  double _sPeak = 0, _sValley = 0;

  double _phase = 0;
  int _lastSign = 0;
  int _lastTone = -1;
  bool _synced = false;
  int _goodRun = 0;
  int _badRun = 0;

  double _level = 0;
  double _peak = 0;
  int _frames = 0;
  int _badFrames = 0;

  double get level => _level;

  double get peak => _peak;

  int get frameCount => _frames;

  int get badFrameCount => _badFrames;

  bool get synced => _synced;

  void reset() {
    _preIdx = 0;
    _rrcIdx = 0;
    _mPhase = 0;
    _sPhase = 0;
    _mPeak = 0;
    _mValley = 0;
    _sPeak = 0;
    _sValley = 0;
    _phase = 0;
    _lastSign = 0;
    _lastTone = -1;
    _level = 0;
    _peak = 0;
    _synced = false;
    _goodRun = 0;
    _badRun = 0;
    _fill(_preRing, 0);
    _fill(_mI, 0);
    _fill(_mQ, 0);
    _fill(_sI, 0);
    _fill(_sQ, 0);
    _hdlc.reset();
  }

  List<Uint8List> feed(Int16List samples) {
    final out = <Uint8List>[];
    final prevOnFrame = _hdlc.onFrame;
    _hdlc.onFrame = (f) {
      _frames++;
      out.add(f);
      onFrame?.call(f);
    };
    try {
      for (var s = 0; s < samples.length; s++) {
        _processSample(samples[s] / 32768.0);
      }
    } finally {
      _hdlc.onFrame = prevOnFrame;
    }
    return out;
  }

  List<Uint8List> feedBytes(Uint8List bytes) {
    final n = bytes.length >> 1;
    final s = Int16List(n);
    for (var i = 0; i < n; i++) {
      var v = bytes[i * 2] | (bytes[i * 2 + 1] << 8);
      if (v >= 0x8000) v -= 0x10000;
      s[i] = v;
    }
    return feed(s);
  }

  void _processSample(double x) {
    var fsam = _convolveInto(_preRing, _preTaps, _preIdx, x, _preCoeffs);
    if (++_preIdx >= _preTaps) _preIdx = 0;

    final mCos = math.cos(_mPhase);
    final mSin = math.sin(_mPhase);
    final sCos = math.cos(_sPhase);
    final sSin = math.sin(_sPhase);
    _mPhase += _mDelta;
    if (_mPhase >= 2 * math.pi) _mPhase -= 2 * math.pi;
    _sPhase += _sDelta;
    if (_sPhase >= 2 * math.pi) _sPhase -= 2 * math.pi;

    final mI = _convolveInto(_mI, _rrcTaps, _rrcIdx, fsam * mCos, _rrcCoeffs);
    final mQ = _convolveInto(_mQ, _rrcTaps, _rrcIdx, fsam * mSin, _rrcCoeffs);
    final sI = _convolveInto(_sI, _rrcTaps, _rrcIdx, fsam * sCos, _rrcCoeffs);
    final sQ = _convolveInto(_sQ, _rrcTaps, _rrcIdx, fsam * sSin, _rrcCoeffs);
    if (++_rrcIdx >= _rrcTaps) _rrcIdx = 0;

    final mAmp = math.sqrt(mI * mI + mQ * mQ);
    final sAmp = math.sqrt(sI * sI + sQ * sQ);

    final lv = 2.0 * (mAmp > sAmp ? mAmp : sAmp);
    _level = lv > 1.0 ? 1.0 : lv;
    if (_level > _peak) {
      _peak = _level;
    } else {
      _peak *= 0.9995;
    }

    final mNorm = _agc(mAmp, _mPeak, _mValley);
    if (mAmp >= _mPeak) {
      _mPeak = mAmp * 0.70 + _mPeak * 0.30;
    } else {
      _mPeak = mAmp * 0.00009 + _mPeak * 0.99991;
    }
    if (mAmp <= _mValley) {
      _mValley = mAmp * 0.70 + _mValley * 0.30;
    } else {
      _mValley = mAmp * 0.00009 + _mValley * 0.99991;
    }
    final sNorm = _agc(sAmp, _sPeak, _sValley);
    if (sAmp >= _sPeak) {
      _sPeak = sAmp * 0.70 + _sPeak * 0.30;
    } else {
      _sPeak = sAmp * 0.00009 + _sPeak * 0.99991;
    }
    if (sAmp <= _sValley) {
      _sValley = sAmp * 0.70 + _sValley * 0.30;
    } else {
      _sValley = sAmp * 0.00009 + _sValley * 0.99991;
    }

    final demodOut = mNorm - sNorm;
    final sign = demodOut > 0 ? 1 : (demodOut < 0 ? -1 : 0);

    if (sign != 0 && _lastSign != 0 && sign != _lastSign) {
      var err = _phase - _sps / 2;
      if (err > _sps / 2) {
        err -= _sps;
      } else if (err < -_sps / 2) {
        err += _sps;
      }
      final gain = _synced ? 0.055 : 0.20;
      _phase -= err * gain;
      if (err.abs() < _sps * 0.18) {
        _goodRun++;
        _badRun = 0;
        if (_goodRun > 24) _synced = true;
      } else {
        _badRun++;
        if (_badRun > 40) {
          _synced = false;
          _goodRun = 0;
        }
      }
    } else {
      _badRun++;
      if (_badRun > 400) {
        _synced = false;
        _goodRun = 0;
      }
    }
    if (sign != 0) _lastSign = sign;

    _phase += 1.0;
    if (_phase >= _sps) {
      _phase -= _sps;
      final tone = demodOut > 0 ? 1 : 0;
      if (_lastTone < 0) {
        _lastTone = tone;
      } else {
        final bit = tone == _lastTone ? 1 : 0;
        _lastTone = tone;
        final before = _hdlc.inFrame;
        _hdlc.feedBit(bit);
        if (before && !_hdlc.inFrame) _badFrames++;
      }
    }
  }

  double _agc(double v, double peak, double valley) {
    if (peak <= valley + 1e-12) return 0.0;
    var x = v;
    if (x > peak) x = peak;
    if (x < valley) x = valley;
    return (x - 0.5 * (peak + valley)) / (peak - valley);
  }

  void _fill(Float64List a, double v) {
    for (var i = 0; i < a.length; i++) {
      a[i] = v;
    }
  }

  double _convolveInto(
      Float64List ring, int taps, int idx, double sample, Float64List coeffs) {
    ring[idx] = sample;
    var sum = 0.0;
    var j = idx;
    for (var k = 0; k < taps; k++) {
      sum += ring[j] * coeffs[k];
      if (--j < 0) j = taps - 1;
    }
    return sum;
  }

  static Float64List _bandpass(double f1, double f2, int taps) {
    final c = Float64List(taps);
    final center = 0.5 * (taps - 1);
    for (var j = 0; j < taps; j++) {
      final d = j - center;
      final double sinc;
      if (d == 0) {
        sinc = 2 * (f2 - f1);
      } else {
        sinc = math.sin(2 * math.pi * f2 * d) / (math.pi * d) -
            math.sin(2 * math.pi * f1 * d) / (math.pi * d);
      }
      c[j] = sinc;
    }
    final w = 2 * math.pi * (f1 + f2) / 2;
    var g = 0.0;
    for (var j = 0; j < taps; j++) {
      g += 2 * c[j] * math.cos((j - center) * w);
    }
    if (g.abs() > 1e-12) {
      for (var j = 0; j < taps; j++) {
        c[j] /= g;
      }
    }
    return c;
  }

  static Float64List _rrcLowpass(double widthSym, double rolloff, double sps) {
    var taps = (widthSym * sps).round();
    if (taps.isEven) taps++;
    if (taps < 9) taps = 9;
    final c = Float64List(taps);
    final center = (taps - 1) / 2.0;
    for (var k = 0; k < taps; k++) {
      final t = (k - center) / sps;
      final a = rolloff;
      final double sinc;
      if (t.abs() < 1e-3) {
        sinc = 1.0;
      } else {
        sinc = math.sin(math.pi * t) / (math.pi * t);
      }
      final double window;
      if ((a * t).abs() > 0.499 && (a * t).abs() < 0.501) {
        window = math.pi / 4;
      } else {
        window = math.cos(math.pi * a * t) /
            (1 - math.pow(2 * a * t, 2)).toDouble();
      }
      c[k] = sinc * window;
    }
    var sum = 0.0;
    for (var k = 0; k < taps; k++) {
      sum += c[k];
    }
    if (sum.abs() > 1e-12) {
      for (var k = 0; k < taps; k++) {
        c[k] /= sum;
      }
    }
    return c;
  }
}
