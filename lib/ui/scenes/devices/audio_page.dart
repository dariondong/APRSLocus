import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import '../../../data/devices/audio_link.dart';
import '../../../model/device/audio_config.dart';
import '../../../l10n/app_localizations.dart';
import '../../widgets/link_test_card.dart';
import '../../widgets/app_surface.dart';
import '../../../data/radio/audio/audio_link.dart';
import '../../../data/radio/audio/audio_export.dart';
import '../../widgets/settings_widgets.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/rf_to_call.dart';
import '../../../domain/radio/tnc/conn_phase.dart';
import '../../../domain/repositories/audio_device_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

class AudioSettingsPage extends StatefulWidget {
  const AudioSettingsPage({super.key});

  @override
  State<AudioSettingsPage> createState() => _AudioSettingsPageState();
}

class _AudioSettingsPageState extends State<AudioSettingsPage> {
  late final TextEditingController _sampleRate;
  late final TextEditingController _baud;
  late final TextEditingController _mark;
  late final TextEditingController _space;
  late final TextEditingController _txDelay;
  late final TextEditingController _amplitude;
  late final TextEditingController _path;
  late final TextEditingController _toCall;
  late final TextEditingController _maxFrame;
  late final TextEditingController _csma;
  final TextEditingController _wavPath = TextEditingController();
  final TextEditingController _wavTnc2 = TextEditingController();

  late final FocusNode _sampleRateFocus;
  late final FocusNode _baudFocus;
  late final FocusNode _markFocus;
  late final FocusNode _spaceFocus;
  late final FocusNode _txDelayFocus;
  late final FocusNode _amplitudeFocus;
  late final FocusNode _maxFrameFocus;
  late final FocusNode _csmaFocus;
  late final FocusNode _toCallFocus;

  Future<void> _chain = Future<void>.value();

  bool _busy = false;
  bool _supported = true;
  bool _paramsOpen = false;
  bool _wavOpen = false;
  String _wavOut = '';

  String _savedPath = '';

  late final AudioDeviceRepository st;
  AudioLink get audio => st.audio;

  Future<void> _setRfBeacon(bool v) async {
    if (v && !st.ensureRfConsent(() => unawaited(_setRfBeacon(true)))) return;
    audio.config.rfBeacon = v;
    await audio.save();
    st.reloadUi();
    if (mounted) setState(() {});
  }

  bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  String _wavName() {
    final t = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp = '${t.year}${two(t.month)}${two(t.day)}'
        '-${two(t.hour)}${two(t.minute)}${two(t.second)}';
    return 'APRSlocus_${st.myCall}_$stamp.wav';
  }

  String _exportErr(AppLocalizations l, String code) {
    switch (code) {
      case 'bad-format':
        return l.tncErrBadFormat;
      case 'verify-failed':
        return l.audioWavVerifyFailed;
      case 'unsupported':
        return l.tncErrUnsupported;
      default:
        return code;
    }
  }

  @override
  void initState() {
    super.initState();
    st = context.read<AudioDeviceRepository>();
    final c = audio.config;
    _sampleRate = TextEditingController(text: '${c.afsk.sampleRate}');
    _baud = TextEditingController(text: '${c.afsk.baud.round()}');
    _mark = TextEditingController(text: '${c.afsk.markHz.round()}');
    _space = TextEditingController(text: '${c.afsk.spaceHz.round()}');
    _txDelay = TextEditingController(text: '${c.afsk.txDelayMs}');
    _amplitude =
        TextEditingController(text: c.afsk.amplitude.toStringAsFixed(2));
    _path = TextEditingController(text: c.path);
    _toCall = TextEditingController(text: c.toCall);
    _maxFrame = TextEditingController(text: '${c.maxFrame}');
    _csma = TextEditingController(text: '${c.csmaWaitMs}');
    _wavTnc2.text = diagSampleFrame;
    _sampleRateFocus = FocusNode()..addListener(_onModBlur);
    _baudFocus = FocusNode()..addListener(_onModBlur);
    _markFocus = FocusNode()..addListener(_onModBlur);
    _spaceFocus = FocusNode()..addListener(_onModBlur);
    _txDelayFocus = FocusNode()..addListener(_onModBlur);
    _amplitudeFocus = FocusNode()..addListener(_onBlurAmplitude);
    _maxFrameFocus = FocusNode();
    _csmaFocus = FocusNode();
    _toCallFocus = FocusNode();
    unawaited(_probe());
    unawaited(_loadDevices());
  }

  List<FocusNode> get _modFocuses => [
        _sampleRateFocus,
        _baudFocus,
        _markFocus,
        _spaceFocus,
        _txDelayFocus,
      ];

  void _onModBlur() {
    if (_modFocuses.any((f) => f.hasFocus)) return;
    unawaited(_collect().then((_) => _normalizeTexts()));
  }

  void _onBlurAmplitude() {
    if (_amplitudeFocus.hasFocus) return;
    unawaited(_collect(txOnly: true).then((_) => _normalizeTexts()));
  }

  void _normalizeTexts() {
    if (!mounted) return;
    final a = audio.config.afsk;
    void put(TextEditingController c, FocusNode f, String v) {
      if (!f.hasFocus && c.text != v) c.text = v;
    }

    put(_sampleRate, _sampleRateFocus, '${a.sampleRate}');
    put(_baud, _baudFocus, '${a.baud.round()}');
    put(_mark, _markFocus, '${a.markHz.round()}');
    put(_space, _spaceFocus, '${a.spaceHz.round()}');
    put(_txDelay, _txDelayFocus, '${a.txDelayMs}');
    put(_amplitude, _amplitudeFocus, a.amplitude.toStringAsFixed(2));
    put(_maxFrame, _maxFrameFocus, '${audio.config.maxFrame}');
    put(_csma, _csmaFocus, '${audio.config.csmaWaitMs}');
    put(_toCall, _toCallFocus, audio.config.toCall);
    setState(() {});
  }

  @override
  void dispose() {
    for (final c in [
      _sampleRate, _baud, _mark, _space, _txDelay, _amplitude,
      _path, _toCall, _maxFrame, _csma, _wavPath, _wavTnc2,
    ]) {
      c.dispose();
    }
    for (final f in [
      ..._modFocuses, _amplitudeFocus, _maxFrameFocus, _csmaFocus,
      _toCallFocus,
    ]) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _probe() async {
    final ok = await audio.supported();
    if (mounted) setState(() => _supported = ok);
  }


  static const int _devDefault = -1;

  final Map<int, String> _outDevNames = {};
  final Map<int, String> _inDevNames = {};
  List<int> _outDevIds = const [];
  List<int> _inDevIds = const [];

  Future<void> _loadDevices() async {
    if (defaultTargetPlatform != TargetPlatform.windows) return;
    try {
      audio.transport.setInputLoopback(audio.config.inputLoopback);
      final outs = await audio.transport.listOutputDevices();
      final ins = await audio.transport.listInputDevices();
      if (!mounted) return;
      setState(() {
        _outDevIds = outs.map((d) => d.id).toList();
        _inDevIds = ins.map((d) => d.id).toList();
        _outDevNames
          ..clear()
          ..addEntries(outs.map((d) => MapEntry(d.id, d.name)));
        _inDevNames
          ..clear()
          ..addEntries(ins.map((d) => MapEntry(d.id, d.name)));
      });
    } catch (_) {
    }
  }

  List<Widget> _deviceRows(S s, {required bool output}) {
    if (defaultTargetPlatform != TargetPlatform.windows) return const [];
    final cur = output ? audio.config.outDeviceId : audio.config.inDeviceId;
    final names = output ? _outDevNames : _inDevNames;
    final name = cur == _devDefault
        ? s.audioDeviceDefault
        : (names[cur] ?? '#${cur + 1}');
    return [
      SettingsNavRow(
        title: output ? s.audioOutDevice : s.audioInDevice,
        icon: output ? Icons.volume_up_rounded : Icons.mic_none_rounded,
        color: C.cyan,
        trailing: name,
        onTap: () => unawaited(_pickDevice(s, output: output)),
      ),
    ];
  }

  Future<void> _pickDevice(S s, {required bool output}) async {
    await _loadDevices();
    if (!mounted) return;
    final ids = output ? _outDevIds : _inDevIds;
    final cur = output ? audio.config.outDeviceId : audio.config.inDeviceId;
    final names = output ? _outDevNames : _inDevNames;
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(output ? s.audioOutDevice : s.audioInDevice,
                  style: ts(13, w: FontWeight.w700)),
              const SizedBox(height: 6),
              for (final id in [_devDefault, ...ids])
                InkWell(
                  onTap: () => Navigator.pop(ctx, id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      children: [
                        Icon(
                          id == cur
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 17,
                          color: id == cur ? C.cyan : C.greyLight,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            id == _devDefault
                                ? s.audioDeviceDefault
                                : (names[id] ?? '#${id + 1}'),
                            style: ts(12, c: C.ink),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (output) {
        audio.config.outDeviceId = picked;
        audio.transport.setOutputDevice(picked);
      } else {
        audio.config.inDeviceId = picked;
        audio.transport.setInputDevice(picked);
      }
    });
    await audio.save();
    if (mounted) _toast(s.audioDeviceHint);
  }

  Future<void> _setBackend(AudioBackend backend) async {
    if (audio.config.backend == backend) return;
    setState(() => audio.config.backend = backend);
    await audio.save();
    await audio.rebuildTransport();
    await _probe();
    await _loadDevices();
    if (mounted) _toast(S.of(context).audioBackendChanged, color: C.green);
  }

  Future<void> _setLoopback(bool value) async {
    if (audio.config.inputLoopback == value) return;
    setState(() {
      audio.config.inputLoopback = value;
      audio.config.inDeviceId = _devDefault;
    });
    audio.transport.setInputLoopback(value);
    await audio.save();
    if (audio.connected) await audio.rebuildTransport();
    await _loadDevices();
    if (mounted) _toast(S.of(context).audioBackendChanged, color: C.green);
  }

  void _toast(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: color ?? C.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  int _intOf(TextEditingController c, int fallback) =>
      int.tryParse(c.text.trim()) ?? fallback;

  String _txSourceName(S s) {
    switch (st.dataSource) {
      case DeviceSources.tnc:
        return s.dataSourceTnc;
      case DeviceSources.audio:
        return s.dataSourceAudio;
      case DeviceSources.pkwdwpl:
        return s.dataSourcePkwdwpl;
      default:
        return s.dataSourceAprsIs;
    }
  }

  double _doubleOf(TextEditingController c, double fallback) =>
      double.tryParse(c.text.trim()) ?? fallback;

  Future<void> _collect({bool txOnly = false}) {
    final run = _chain.then((_) => _applyNow(txOnly: txOnly));
    final guarded = run.catchError((_) {});
    _chain = guarded;
    return guarded;
  }

  Future<void> _applyNow({required bool txOnly}) async {
    final c = audio.config;
    final old = c.afsk;
    final next = old.copyWith(
      sampleRate: _intOf(_sampleRate, old.sampleRate).clamp(8000, 192000),
      baud: _doubleOf(_baud, old.baud).clamp(300, 9600),
      markHz: _doubleOf(_mark, old.markHz).clamp(300, 4000),
      spaceHz: _doubleOf(_space, old.spaceHz).clamp(300, 4000),
      txDelayMs: _intOf(_txDelay, old.txDelayMs).clamp(0, 2550),
      amplitude: _doubleOf(_amplitude, old.amplitude).clamp(0.05, 1.0),
    );
    c.afsk = next;
    c.path = _path.text.trim();
    final tc = RfToCall.normalize(_toCall.text);
    if (tc != null) c.toCall = tc;
    c.maxFrame = _intOf(_maxFrame, c.maxFrame).clamp(16, 512);
    c.csmaWaitMs = _intOf(_csma, c.csmaWaitMs).clamp(0, 10000);
    await audio.save();
    if (txOnly) {
      if (next.amplitude != old.amplitude) audio.applyTxParams();
    } else if (next.sampleRate != old.sampleRate ||
        next.baud != old.baud ||
        next.markHz != old.markHz ||
        next.spaceHz != old.spaceHz ||
        next.txDelayMs != old.txDelayMs) {
      await audio.applyParams();
      st.reloadUi();
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggleLink() async {
    setState(() => _busy = true);
    if (audio.connected) {
      await audio.disconnect();
      st.adoptDeviceLink(DeviceSources.audio, false);
      st.setConnStatus(ConnPhase.manual);
    } else {
      final l = AppLocalizations.of(context);
      await _collect();
      if (!await audio.requestPermissions()) {
        setState(() => _busy = false);
        _toast(l.audioNeedPermission, color: C.red);
        return;
      }
      final ok = await audio.connect();
      st.adoptDeviceLink(DeviceSources.audio, ok);
      st.setConnStatus(
        ok ? ConnPhase.audioConnected : ConnPhase.retryAudio,
        arg: ok ? '${audio.config.afsk.sampleRate}Hz' : audio.lastError,
        seconds: ok ? 0 : 8,
      );
      if (!ok) {
        _toast('${l.connectFailedCheckConfig} ${audio.lastDetail}',
            color: C.red);
      }
    }
    st.reloadUi();
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _decodeWav() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    List<String> lines = const [];
    String? err;
    if (_android) {
      final picked = await pickAudioBytes();
      if (picked == null) {
        if (mounted) {
          setState(() {
            _busy = false;
            _wavOut = l.audioWavCanceled;
          });
        }
        return;
      }
      final r = await audio.decodeWavBytes(Uint8List.fromList(picked.$2));
      lines = r.$1;
      err = r.$2;
    } else {
      final path = _wavPath.text.trim();
      if (path.isEmpty) {
        if (mounted) {
          setState(() {
            _busy = false;
            _wavOut = l.audioWavPickHint;
          });
        }
        return;
      }
      final r = await audio.decodeWavFile(path);
      lines = r.$1;
      err = r.$2;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _wavOut = err != null
          ? l.audioWavFailed(err)
          : (lines.isEmpty
              ? l.audioWavNone
              : '${l.audioWavFound(lines.length)}\n\n${lines.join('\n')}');
    });
  }

  Future<void> _exportWav() async {
    final l = AppLocalizations.of(context);
    final tnc2 = _wavTnc2.text.trim();
    if (tnc2.isEmpty) {
      _toast(l.audioWavTnC2, color: C.orange);
      return;
    }
    setState(() => _busy = true);
    final typed = _wavPath.text.trim();
    AudioExportResult r;
    if (!_android && typed.isNotEmpty) {
      final err = await audio.encodeWavFile(typed, tnc2);
      r = err == null
          ? AudioExportResult.ok(typed)
          : AudioExportResult.fail(err);
    } else {
      r = await audio.exportWav(tnc2, _wavName());
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _savedPath = r.path ?? '';
      _wavOut = r.isOk
          ? l.audioWavSavedTo(r.path!)
          : l.audioWavFailed(_exportErr(l, r.error ?? ''));
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) => SettingsPageShell(
        guideId: 'audio',
        title: s.audioSettings,
        subtitle: s.audioSettingsSubtitle,
        icon: Icons.graphic_eq_rounded,
        color: C.cyan,
        body: Column(children: [
          SettingsHint(s.sourceMovedHint),
          const SizedBox(height: 16),
          _captureCard(s),
          const SizedBox(height: 16),
          _paramsCard(s),
          const SizedBox(height: 16),
          _txCard(s),
          const SizedBox(height: 16),
          _wavCard(s),
          const SizedBox(height: 16),
          LinkTestCard(source: LinkTestSource.audio),
          const SizedBox(height: 16),
          _logCard(s),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _captureCard(S s) {
    return SettingsSectionCard(
      title: s.audioCaptureTitle,
      subtitle: s.audioCaptureDesc,
      icon: Icons.mic_rounded,
      color: C.cyan,
      children: [
        if (defaultTargetPlatform == TargetPlatform.windows &&
            audio.config.source == AudioSource.device) ...[
          SettingsChoice<AudioBackend>(
            s.audioBackendMode,
            value: audio.config.backend,
            options: AudioBackend.values,
            labelOf: (b) => switch (b) {
              AudioBackend.auto => s.audioBackendAuto,
              AudioBackend.wasapi => s.audioBackendWasapi,
              AudioBackend.winmm => s.audioBackendWinmm,
            },
            onChanged: (b) => unawaited(_setBackend(b)),
            tip: s.audioBackendTip,
          ),
          SettingsRow2(
            s.audioBackend,
            _supported ? audio.backendName : s.audioUnsupported,
            valueColor: _supported ? C.ink : C.orange,
          ),
          if (audio.transport.supportsLoopback)
            SettingsSwitch(
              s.audioLoopback,
              value: audio.config.inputLoopback,
              color: C.cyan,
              onChanged: (v) => unawaited(_setLoopback(v)),
            ),
          if (audio.transport.supportsLoopback && audio.config.inputLoopback)
            SettingsHint(s.audioLoopbackTip, color: C.cyan),
          if (audio.config.inputLoopback)
            SettingsHint(s.audioLoopbackDeviceHint, color: C.grey),
        ] else
          SettingsRow2(
            s.audioBackend,
            _supported ? audio.backendName : s.audioUnsupported,
            valueColor: _supported ? C.ink : C.orange,
          ),
        ..._deviceRows(s, output: false),
        SettingsRow2(
          s.connection,
          audio.connected ? s.connected : s.disconnected,
          valueColor: audio.connected ? C.green : C.slate,
        ),
        SettingsRow2(
          s.audioTxSourceRow,
          st.usingAudio ? s.audioTxSourceYes : _txSourceName(s),
          valueColor: st.usingAudio ? C.green : C.orange,
        ),
        if (audio.connected && !st.usingAudio)
          SettingsHint(s.audioTxNotSourceWarn(_txSourceName(s)),
              color: C.orange, icon: Icons.warning_amber_rounded),
        SettingsRow2(
          s.audioSynced,
          audio.synced ? s.audioSynced : s.audioUnlocked,
          valueColor: audio.synced ? C.green : C.grey,
        ),
        ValueListenableBuilder<double>(
          valueListenable: audio.levelNotifier,
          builder: (context, rawLevel, _) {
            final level = rawLevel.clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(s.audioLevel, style: ts(12, c: C.slate)),
                    const Spacer(),
                    Text('${(level * 100).round()}%',
                        style: ts(11, c: C.grey)),
                  ]),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: level,
                      minHeight: 7,
                      backgroundColor: C.greyBg,
                      valueColor: AlwaysStoppedAnimation(
                        audio.channelBusy ? C.orange : C.cyan,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(s.audioLevelTip, style: ts(10, c: C.grey, h: 1.35)),
                ],
              ),
            );
          },
        ),
        if (audio.badFrames > 0)
          SettingsHint(s.audioBadFrames(audio.badFrames), color: C.orange),
        SettingsRow2(
          s.audioStatRx(audio.rxFrames),
          s.audioStatTx(audio.txFrames),
        ),
        if (audio.droppedDuringTx > 0)
          SettingsHint(s.audioStatDrop(audio.droppedDuringTx)),
        if (!_supported) SettingsHint(s.audioUnsupported, color: C.orange),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy || !_supported ? null : _toggleLink,
                icon: Icon(
                  audio.connected
                      ? Icons.stop_circle_outlined
                      : Icons.play_circle_outline,
                  size: 16,
                ),
                label: Text(audio.connected ? s.audioCaptureStop : s.audioCaptureStart,
                    style: ts(12, c: Colors.white, w: FontWeight.w600)),
                style: FilledButton.styleFrom(
                  backgroundColor: audio.connected ? C.red : C.green,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        await audio.restart();
                        st.adoptDeviceLink(
                            DeviceSources.audio, audio.connected);
                        st.reloadUi();
                        if (mounted) setState(() => _busy = false);
                      },
                icon: const Icon(Icons.restart_alt_rounded, size: 16),
                label: Text(s.audioRestart, style: ts(12, w: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.orange,
                  side: BorderSide(color: C.orange.withValues(alpha: 0.5)),
                ),
              ),
            ),
          ]),
        ),
      ],
    );
  }

  Widget _paramsCard(S s) {
    return SettingsFold(
      title: s.audioSettings,
      subtitle: s.audioSettingsSubtitle,
      icon: Icons.tune_rounded,
      color: C.cyan,
      open: _paramsOpen,
      onToggle: () => setState(() => _paramsOpen = !_paramsOpen),
      children: [
        SettingsInput(s.audioSampleRate, _sampleRate,
            tip: s.audioSampleRateTip,
            focusNode: _sampleRateFocus,
            onEditingComplete: () =>
                unawaited(_collect().then((_) => _normalizeTexts()))),
        SettingsInput(s.audioBaud, _baud,
            tip: s.audioBaudTip,
            focusNode: _baudFocus,
            onEditingComplete: () =>
                unawaited(_collect().then((_) => _normalizeTexts()))),
        SettingsInput(s.audioToneMark, _mark,
            tip: s.audioMarkTip,
            focusNode: _markFocus,
            onEditingComplete: () =>
                unawaited(_collect().then((_) => _normalizeTexts()))),
        SettingsInput(s.audioToneSpace, _space,
            tip: s.audioSpaceTip,
            focusNode: _spaceFocus,
            onEditingComplete: () =>
                unawaited(_collect().then((_) => _normalizeTexts()))),
        SettingsInput(s.audioTxDelayLabel, _txDelay,
            tip: s.audioTxDelayTip,
            focusNode: _txDelayFocus,
            onEditingComplete: () =>
                unawaited(_collect().then((_) => _normalizeTexts()))),
      ],
    );
  }

  Widget _txCard(S s) {
    return SettingsSectionCard(
      title: s.audioTxTitle,
      subtitle: s.audioTxDesc,
      icon: Icons.warning_amber_rounded,
      color: C.orange,
      children: [
        SettingsSwitch(s.audioTxEnabled, value: audio.config.txEnabled,
            color: C.orange, onChanged: (v) async {
          audio.config.txEnabled = v;
          await audio.save();
          st.reloadUi();
          if (mounted) setState(() {});
        }),
        ..._deviceRows(s, output: true),
        SettingsSwitch(s.kissRfBeacon, value: audio.config.rfBeacon,
            color: C.orange, onChanged: (v) => unawaited(_setRfBeacon(v))),
        SettingsHint(s.kissRfBeaconTip, color: C.orange),
        SettingsInput(s.audioCsmaWait, _csma,
            tip: s.audioCsmaWaitTip,
            focusNode: _csmaFocus,
            onChanged: (_) => unawaited(_collect()),
            onEditingComplete: () =>
                unawaited(_collect().then((_) => _normalizeTexts()))),
        SettingsInput(s.rfToCall, _toCall,
            tip: s.rfToCallTip,
            hint: 'APALOC',
            focusNode: _toCallFocus,
            onChanged: (_) => unawaited(_collect()),
            onEditingComplete: () =>
                unawaited(_collect().then((_) => _normalizeTexts()))),
        SettingsInput(s.kissRfPath, _path,
            tip: s.kissRfPathTip,
            onChanged: (_) => unawaited(_collect())),
        SettingsInput(s.kissMaxFrame, _maxFrame,
            tip: s.kissMaxFrameTip,
            focusNode: _maxFrameFocus,
            onChanged: (_) => unawaited(_collect()),
            onEditingComplete: () =>
                unawaited(_collect().then((_) => _normalizeTexts()))),
        SettingsInput(s.audioTxAmplitude, _amplitude,
            tip: s.audioTxAmplitudeTip,
            focusNode: _amplitudeFocus,
            onEditingComplete: () => unawaited(
                _collect(txOnly: true).then((_) => _normalizeTexts()))),
        if (audio.lastTxSeconds > 0) ...[
          SettingsRow2(
            s.audioTxLevel,
            s.audioTxPeak(audio.txPeakPercent,
                audio.lastTxSeconds.toStringAsFixed(2), audio.lastTxPreamble),
            valueColor: audio.lastTxClipped
                ? C.red
                : (audio.lastTxPeak < 0.15 ? C.orange : C.green),
          ),
          if (audio.lastTxClipped)
            SettingsHint(s.audioTxLevelClip, color: C.red,
                icon: Icons.warning_amber_rounded),
          if (audio.lastTxPeak < 0.15)
            SettingsHint(s.audioTxLevelLow, color: C.orange,
                icon: Icons.warning_amber_rounded),
        ],
        SettingsHint(s.audioTxPttHint, color: C.orange,
            icon: Icons.info_outline_rounded),
        SettingsSwitch(s.kissAutoAck, value: audio.config.autoAck,
            color: C.cyan, onChanged: (v) async {
          audio.config.autoAck = v;
          await audio.save();
          if (mounted) setState(() {});
        }),
        SettingsSwitch(s.kissAutoReconnect, value: audio.config.autoReconnect,
            color: C.green, onChanged: (v) async {
          audio.config.autoReconnect = v;
          await audio.save();
          if (mounted) setState(() {});
        }),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
          child: SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: audio.transmitting
                  ? () async {
                      await audio.stopTx();
                      if (mounted) setState(() {});
                    }
                  : null,
              icon: const Icon(Icons.stop_rounded, size: 16),
              label: Text(s.audioStopTx, style: ts(12, w: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: C.red,
                side: BorderSide(color: C.red.withValues(alpha: 0.5)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _wavCard(S s) {
    return SettingsFold(
      title: s.audioWavTitle,
      subtitle: s.audioWavDesc,
      icon: Icons.folder_open_rounded,
      color: C.indigo,
      open: _wavOpen,
      onToggle: () => setState(() => _wavOpen = !_wavOpen),
      children: [
        SettingsInput(s.audioWavTnC2, _wavTnc2, tip: s.audioTnc2Tip),
        if (!_android) SettingsInput(s.audioWavPath, _wavPath, tip: s.audioWavDesc),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _decodeWav,
                icon: const Icon(Icons.download_rounded, size: 16),
                label: Text(
                    _android ? s.audioWavImportAction : s.audioWavDecodeAction,
                    style: ts(12)),
                style: OutlinedButton.styleFrom(foregroundColor: C.indigo),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _exportWav,
                icon: const Icon(Icons.upload_rounded, size: 16),
                label: Text(
                    _android
                        ? s.audioWavExportToDownloads
                        : s.audioWavExportAction,
                    style: ts(12)),
                style: OutlinedButton.styleFrom(foregroundColor: C.green),
              ),
            ),
          ]),
        ),
        if (_wavOut.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: C.bgSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_wavOut,
                    style: ts(10, c: C.slate, h: 1.4)
                        .copyWith(fontFamily: 'monospace')),
                if (_savedPath.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(
                              ClipboardData(text: _savedPath));
                          _toast(s.audioWavPathCopied, color: C.green);
                        },
                        icon: const Icon(Icons.copy_rounded, size: 14),
                        label: Text(s.audioWavCopyPath, style: ts(11)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: C.slate,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          minimumSize: const Size(0, 30),
                        ),
                      ),
                    ]),
                  ),
              ],
            ),
          ),
        SettingsHint(_android ? s.audioWavMobileHint : s.audioWavPickHint,
            color: C.indigo),
        SettingsHint(s.audioWiringHint, color: C.orange,
            icon: Icons.cable_rounded),
      ],
    );
  }

  Widget _logCard(S s) {
    final logs = audio.logs;
    return SettingsSectionCard(
      title: s.tncLog,
      icon: Icons.receipt_long_rounded,
      color: C.slate,
      children: [
        if (logs.isEmpty)
          SettingsHint(s.tncLogEmpty)
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final l in logs.take(30))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      l,
                      style: ts(10, c: C.slate, h: 1.35).copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

const String diagSampleFrame = 'BG7LZQ-9>APALOC:>APRSlocus AUDIO TEST';
