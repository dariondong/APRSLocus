library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'afsk.dart';
import 'device/audio.dart';
import 'kiss.dart';
import 'l10n/app_localizations.dart';
import 'net/audio_file.dart';
import 'utils/wav.dart';

class DiagItem {
  final String label;

  final String detail;

  final bool ok;

  final bool warn;

  const DiagItem(this.label, this.detail, {this.ok = true, this.warn = false});
}

class DiagResult {
  final List<DiagItem> items;
  const DiagResult(this.items);

  bool get ok => items.every((i) => i.ok || i.warn);

  int get failures => items.where((i) => !i.ok).length;

  int get passed => items.where((i) => i.ok && !i.warn).length;

  DiagResult plus(DiagItem i) => DiagResult([...items, i]);

  DiagResult plusAll(Iterable<DiagItem> more) =>
      DiagResult([...items, ...more]);
}

class LinkDiag {
  LinkDiag._();

  static const String sampleTnc2 =
      'BG7LZQ-9>APALOC,WIDE1-1,WIDE2-1:!2230.00N/11400.00E>链路自检';


  static DiagItem protocolLoopbackTnc(AppLocalizations l) {
    final payload = <int>[0xC0, 0xDB, 0x00, 0x7E, 0xAA];
    final decoded = KissDecoder().feed(Kiss.dataFrame(0, payload));
    if (decoded.length != 1 || !_same(decoded.first.payload, payload)) {
      return DiagItem(l.diagKissEscape, l.diagKissEscapeFail, ok: false);
    }
    final frame = Ax25.encodeTnc2(sampleTnc2);
    if (frame == null) {
      return DiagItem(l.diagAx25, l.diagAx25Fail, ok: false);
    }
    final back = Ax25.decodeToTnc2(frame);
    final wantBody = sampleTnc2.substring(sampleTnc2.indexOf(':') + 1);
    if (back == null ||
        !back.startsWith('BG7LZQ-9>APALOC,WIDE1-1,WIDE2-1:') ||
        !back.endsWith(wantBody)) {
      return DiagItem(l.diagAx25, l.diagAx25Mismatch(back ?? 'null'), ok: false);
    }
    final withFcs = Hdlc.appendFcs(frame);
    if (!Hdlc.checkFcs(withFcs)) {
      return DiagItem(l.diagFcs, l.diagFcsFail, ok: false);
    }
    final bad = List<int>.from(withFcs)..[3] ^= 0x01;
    if (Hdlc.checkFcs(bad)) {
      return DiagItem(l.diagFcs, l.diagFcsFail, ok: false);
    }
    return DiagItem(l.diagTncLoopback, l.diagTncLoopbackOk(frame.length));
  }


  static DiagItem protocolLoopbackAudio(AppLocalizations l,
      {int sampleRate = 22050}) {
    final frame = Ax25.encodeTnc2(sampleTnc2);
    if (frame == null) {
      return DiagItem(l.diagAfskLoopback, l.diagAx25Fail, ok: false);
    }
    final params = AfskParams(sampleRate: sampleRate, txDelayMs: 60);
    final audio = AfskModulator(params).modulate(frame);
    final out = AfskDemodulator(params).feed(audio);
    if (out.length != 1 || !_same(out.first, frame)) {
      return DiagItem(
          l.diagAfskLoopback, l.diagAfskLoopbackFail(out.length), ok: false);
    }
    var peak = 0;
    for (final s in audio) {
      final v = s.abs();
      if (v > peak) peak = v;
    }
    if (peak < 32767 * 0.3) {
      return DiagItem(l.diagAfskLoopback, l.diagAfskLevelFail, ok: false);
    }
    return DiagItem(
        l.diagAfskLoopback, l.diagAfskLoopbackOk(audio.length, sampleRate));
  }


  static Future<DiagItem> tncPlatform(AppLocalizations l, Future<bool> Function() probe,
      String backend) async {
    final ok = await probe();
    return ok
        ? DiagItem(l.diagPlatform, l.diagPlatformOk(backend))
        : DiagItem(l.diagPlatform, l.diagTncPlatformNo, ok: false);
  }

  static Future<DiagItem> audioPlatform(
      AppLocalizations l, AudioLink audio) async {
    if (!await audio.supported()) {
      return DiagItem(l.diagPlatform, l.diagAudioPlatformWarn, warn: true);
    }
    return DiagItem(
      l.diagPlatform,
      l.diagPlatformOk(audio.backendName) +
          (audio.realtime ? '' : ' · ${l.diagNoRealtime}'),
    );
  }


  static Future<DiagItem> audioPermission(
      AppLocalizations l, AudioLink audio) async {
    if (!await audio.supported()) {
      return DiagItem(l.diagPermission, l.diagSkipped, warn: true);
    }
    final ok = await audio.requestPermissions();
    return ok
        ? DiagItem(l.diagPermission, l.diagPermissionOk)
        : DiagItem(l.diagPermission, l.audioNeedPermission, ok: false);
  }


  static Future<DiagItem> audioCapture(
    AppLocalizations l,
    AudioLink audio, {
    Duration window = const Duration(milliseconds: 900),
  }) async {
    if (!await audio.supported()) {
      return DiagItem(l.diagCapture, l.diagSkipped, warn: true);
    }
    if (!await audio.requestPermissions()) {
      return DiagItem(l.diagCapture, l.audioNeedPermission, ok: false);
    }
    var bytes = 0;
    final prev = audio.transport.onPcm;
    audio.transport.onPcm = (d) {
      bytes += d.length;
      prev?.call(d);
    };
    final wasConnected = audio.connected;
    try {
      if (!wasConnected) {
        final ok = await audio.connect();
        if (!ok) {
          return DiagItem(
              l.diagCapture, l.diagCaptureFailed(audio.lastError), ok: false);
        }
      }
      await Future.delayed(window);
    } finally {
      audio.transport.onPcm = prev;
    }
    if (bytes <= 0) {
      return DiagItem(l.diagCapture, l.diagCaptureNoData, ok: false);
    }
    return DiagItem(l.diagCapture,
        l.diagCaptureOk(bytes, audio.config.afsk.sampleRate));
  }

  static Future<DiagItem> audioSpeaker(
      AppLocalizations l, AudioLink audio) async {
    if (!await audio.supported()) {
      return DiagItem(l.diagSpeaker, l.diagSkipped, warn: true);
    }
    final rate = audio.config.afsk.sampleRate;
    final n = (rate * 0.4).round();
    final tone = Int16List(n);
    for (var i = 0; i < n; i++) {
      tone[i] = (32767 * 0.5 * math.sin(2 * math.pi * 1200 * i / rate))
          .round()
          .clamp(-32768, 32767)
          .toInt();
    }
    final pcm =
        Uint8List.view(tone.buffer, tone.offsetInBytes, tone.lengthInBytes);
    final err = await audio.transport.play(pcm, sampleRate: rate);
    if (err != null) {
      return DiagItem(l.diagSpeaker, l.diagSpeakerFail(err), ok: false);
    }
    await Future.delayed(const Duration(milliseconds: 500));
    await audio.transport.stopPlayback();
    return DiagItem(l.diagSpeaker, l.diagSpeakerOk);
  }


  static Future<DiagItem> audioFileIo(AppLocalizations l, String dir) async {
    final path = '$dir/link_diag_probe.wav';
    final frame = Ax25.encodeTnc2(sampleTnc2);
    if (frame == null) {
      return DiagItem(l.diagFileIo, l.diagAx25Fail, ok: false);
    }
    final wav = Wav.encode(
      AfskModulator(const AfskParams(txDelayMs: 60)).modulate(frame),
      sampleRate: 22050,
    );
    final werr = await writeAudioFile(path, wav);
    if (werr != null) {
      return DiagItem(l.diagFileIo, l.diagFileWriteFail(werr), ok: false);
    }
    final read = await readAudioFile(path);
    if (read == null) {
      return DiagItem(l.diagFileIo, l.diagFileReadFail, ok: false);
    }
    final parsed = Wav.decode(Uint8List.fromList(read));
    if (parsed == null) {
      return DiagItem(l.diagFileIo, l.diagFileReadFail, ok: false);
    }
    final back = AfskDemodulator(AfskParams(sampleRate: parsed.sampleRate))
        .feed(parsed.samples);
    if (back.length != 1 || !_same(back.first, frame)) {
      return DiagItem(l.diagFileIo, l.diagFileDecodeFail, ok: false);
    }
    return DiagItem(l.diagFileIo, l.diagFileIoOk(parsed.sampleRate));
  }


  static String testFrame(String fullCall, String txPath, String version) =>
      '$fullCall>$txPath:>APRSlocus TEST v$version';


  static bool _same(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
