library;

import 'dart:io';



import 'package:aprslocus/utils/wav.dart';
import 'package:aprslocus/domain/radio/afsk_codec.dart';
import 'package:aprslocus/domain/radio/kiss_codec.dart';

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('用法: dump_afsk_wav.dart "TNC2 报文" 输出.wav [采样率=22050]');
    exit(2);
  }
  final tnc2 = args[0];
  final outPath = args[1];
  final sampleRate = args.length > 2 ? int.parse(args[2]) : 22050;

  final frame = Ax25.encodeTnc2(tnc2);
  if (frame == null) {
    stderr.writeln('TNC2 报文格式不合法（需要 SRC>DEST,PATH:info）: $tnc2');
    exit(1);
  }
  final audio = AfskModulator(AfskParams(sampleRate: sampleRate, txDelayMs: 120))
      .modulate(frame);
  File(outPath).writeAsBytesSync(Wav.encode(audio, sampleRate: sampleRate));
  stdout.writeln('$outPath: ${audio.length} 采样 @ ${sampleRate}Hz '
      '（${(audio.length / sampleRate).toStringAsFixed(2)}s）');
}
