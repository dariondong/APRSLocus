// ignore_for_file: avoid_print
//
// AFSK 解调器离线基准（纯 Dart，不需要 Flutter）。
//
// 用途：改解调算法前先在这里量出「噪声 / 电平 / 直流 / 时钟偏差」下的解出率，
// 改完再量一次 —— 否则只能凭感觉说「好像更好了」。
//
// 运行：
//   /tmp/dartsdk/dart-sdk/bin/dart run tool/afsk_bench.dart
//
// 被污染的音频由 AfskModulator 生成（与真实发射同一条路径），再叠加：
//   * AWGN（高斯白噪声，最坏情况 —— 真实电台前面通常还有中频滤波）
//   * 整体增益（模拟音量太小 / 太大）
//   * 直流偏置（声卡线路输入常见）
//   * 采样率偏差（收发端晶振不同，±0.5% 很常见）
import 'dart:math' as math;
import 'dart:typed_data';

import '../lib/afsk.dart';

const int kFrameBytes = 40;

List<int> makePayload(int seed) {
  final r = math.Random(seed);
  return List<int>.generate(kFrameBytes, (_) => r.nextInt(256));
}

/// 直接给调制器**不含 FCS** 的载荷：Hdlc.frameBits 会自己 appendFcs，
/// demod 输出的也正是这份去掉 FCS 的载荷，两边对齐。
List<int> makeFrameWithFcs(int seed) => makePayload(seed);

List<double> modulate(AfskParams p, List<int> seed) {
  final pcm = AfskModulator(p).modulate(seed);
  final out = List<double>.filled(pcm.length, 0);
  for (var i = 0; i < pcm.length; i++) {
    out[i] = pcm[i] / 32768.0;
  }
  return out;
}

/// 叠加高斯白噪声（按「信号 RMS / 噪声 RMS」给定 SNR，单位 dB）。
void addNoise(List<double> x, double snrDb, math.Random r,
    {double signalRms = 1.0}) {
  final snr = math.pow(10, snrDb / 10).toDouble();
  final sigma = signalRms / math.sqrt(snr);
  for (var i = 0; i < x.length; i++) {
    // Box-Muller
    final u1 = r.nextDouble().clamp(1e-12, 1.0);
    final u2 = r.nextDouble();
    final n = math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2);
    x[i] += n * sigma;
  }
}

/// 线性插值重采样（模拟收发端时钟偏差；ratio = 收端采样率 / 发端采样率）。
List<double> resample(List<double> x, double ratio) {
  final n = (x.length / ratio).floor();
  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    final pos = i * ratio;
    final i0 = pos.floor();
    final i1 = math.min(i0 + 1, x.length - 1);
    final f = pos - i0;
    out[i] = x[i0] * (1 - f) + x[i1] * f;
  }
  return out;
}

/// 解一帧：分块喂入（模拟真实流式），返回载荷（去 FCS）或 null。
Uint8List? decodeOnce(AfskParams p, List<double> x, List<int> expect) {
  final demod = AfskDemodulator(p);
  Uint8List? got;
  demod.onFrame = (f) {
    if (got == null && _eqBytes(f, expect)) got = f;
  };
  final chunk = 512;
  for (var i = 0; i < x.length; i += chunk) {
    final end = math.min(i + chunk, x.length);
    final s = Int16List(end - i);
    for (var j = 0; j < s.length; j++) {
      s[j] = (x[i + j] * 32767.0).round().clamp(-32768, 32767);
    }
    demod.feed(s);
  }
  return got;
}

bool _eqBytes(Uint8List a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

class Case {
  final String name;
  final double snrDb;
  final double gain;
  final double dc;
  final double clockRatio;
  const Case(this.name,
      {this.snrDb = 40, this.gain = 1.0, this.dc = 0, this.clockRatio = 1.0});
}

void main() {
  final params = const AfskParams();
  final frame = makeFrameWithFcs(7);
  final expect = makePayload(7);
  final clean = modulate(params, frame);
  // 前导段（有音）用于估计信号 RMS，避免用整段（含静默）
  final toneRms = () {
    double acc = 0;
    final n = math.min(clean.length, 4000);
    for (var i = 0; i < n; i++) {
      acc += clean[i] * clean[i];
    }
    return math.sqrt(acc / n);
  }();

  final cases = <Case>[
    const Case('clean'),
    const Case('SNR 10dB', snrDb: 10),
    const Case('SNR 6dB', snrDb: 6),
    const Case('SNR 3dB', snrDb: 3),
    const Case('SNR 0dB', snrDb: 0),
    const Case('SNR -3dB', snrDb: -3),
    const Case('low level (gain .05)', gain: 0.05),
    const Case('low level + SNR 6dB', gain: 0.05, snrDb: 6),
    const Case('high level (gain 2.5)', gain: 2.5),
    const Case('DC +0.3', dc: 0.3),
    const Case('DC +0.3 + SNR 6dB', dc: 0.3, snrDb: 6),
    const Case('clock +0.5%', clockRatio: 1.005),
    const Case('clock -0.5%', clockRatio: 0.995),
    const Case('clock +0.5% + SNR 6dB', clockRatio: 1.005, snrDb: 6),
  ];

  const trials = 200;
  print('AFSK demod benchmark: ${kFrameBytes}B payload, $trials trials/case');
  print('tone RMS = ${toneRms.toStringAsFixed(4)} (params.amplitude=${params.amplitude})');
  print('case                          decoded');
  for (final c in cases) {
    var ok = 0;
    final rnd = math.Random(1234);
    for (var t = 0; t < trials; t++) {
      var x = List<double>.from(clean);
      if (c.clockRatio != 1.0) x = resample(x, c.clockRatio);
      if (c.gain != 1.0) {
        for (var i = 0; i < x.length; i++) {
          x[i] *= c.gain;
        }
      }
      if (c.dc != 0) {
        for (var i = 0; i < x.length; i++) {
          x[i] += c.dc;
        }
      }
      if (c.snrDb < 40) {
        addNoise(x, c.snrDb, rnd, signalRms: toneRms * c.gain);
      }
      if (decodeOnce(params, x, expect) != null) ok++;
    }
    final pct = (ok * 100 / trials).toStringAsFixed(0).padLeft(3);
    print('${c.name.padRight(30)} $pct%  ($ok/$trials)');
  }
}
