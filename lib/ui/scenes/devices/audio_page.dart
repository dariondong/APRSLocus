import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:provider/provider.dart';

import '../../../data/radio/audio/audio_export.dart' show pickAudioBytes;
import '../../../domain/device/device_sources.dart';
import '../../../domain/repositories/audio_device_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/device/audio_config.dart';
import '../../../model/device/audio_device.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/link_test_card.dart';
import '../../widgets/settings_widgets.dart';
import 'audio_settings_view_model.dart';

class AudioSettingsPage extends StatelessWidget {
  const AudioSettingsPage({super.key, this.viewModel});

  final AudioSettingsViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<AudioSettingsViewModel>.value(
        value: vm,
        child: const _AudioSettingsView(),
      );
    }
    return ChangeNotifierProvider<AudioSettingsViewModel>(
      create: (ctx) => AudioSettingsViewModel(
        repo: ctx.read<AudioDeviceRepository>(),
      ),
      child: const _AudioSettingsView(),
    );
  }
}

class _AudioSettingsView extends StatefulWidget {
  const _AudioSettingsView();

  @override
  State<_AudioSettingsView> createState() => _AudioSettingsViewState();
}

class _AudioSettingsViewState extends State<_AudioSettingsView> {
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

  bool _paramsOpen = false;
  bool _wavOpen = false;
  String _wavOut = '';
  String _savedPath = '';

  late final AudioSettingsViewModel _vm;

  bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  String _wavName(AudioSettingsState st) {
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
    _vm = context.read<AudioSettingsViewModel>();
    final st = _vm.state;
    _sampleRate = TextEditingController(text: '${st.sampleRate}');
    _baud = TextEditingController(text: '${st.baud.round()}');
    _mark = TextEditingController(text: '${st.markHz.round()}');
    _space = TextEditingController(text: '${st.spaceHz.round()}');
    _txDelay = TextEditingController(text: '${st.txDelayMs}');
    _amplitude = TextEditingController(text: st.amplitude.toStringAsFixed(2));
    _path = TextEditingController(text: st.path);
    _toCall = TextEditingController(text: st.toCall);
    _maxFrame = TextEditingController(text: '${st.maxFrame}');
    _csma = TextEditingController(text: '${st.csmaWaitMs}');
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
    final st = _vm.state;
    void put(TextEditingController c, FocusNode f, String v) {
      if (!f.hasFocus && c.text != v) c.text = v;
    }

    put(_sampleRate, _sampleRateFocus, '${st.sampleRate}');
    put(_baud, _baudFocus, '${st.baud.round()}');
    put(_mark, _markFocus, '${st.markHz.round()}');
    put(_space, _spaceFocus, '${st.spaceHz.round()}');
    put(_txDelay, _txDelayFocus, '${st.txDelayMs}');
    put(_amplitude, _amplitudeFocus, st.amplitude.toStringAsFixed(2));
    put(_maxFrame, _maxFrameFocus, '${st.maxFrame}');
    put(_csma, _csmaFocus, '${st.csmaWaitMs}');
    put(_toCall, _toCallFocus, st.toCall);
    setState(() {});
  }

  @override
  void dispose() {
    for (final c in [
      _sampleRate,
      _baud,
      _mark,
      _space,
      _txDelay,
      _amplitude,
      _path,
      _toCall,
      _maxFrame,
      _csma,
      _wavPath,
      _wavTnc2,
    ]) {
      c.dispose();
    }
    for (final f in [
      ..._modFocuses,
      _amplitudeFocus,
      _maxFrameFocus,
      _csmaFocus,
      _toCallFocus,
    ]) {
      f.dispose();
    }
    super.dispose();
  }

  List<Widget> _deviceRows(
    S s,
    AudioSettingsState st, {
    required bool output,
  }) {
    if (defaultTargetPlatform != TargetPlatform.windows) return const [];
    final cur = output ? st.outDeviceId : st.inDeviceId;
    final names = output ? st.outDevNames : st.inDevNames;
    final name = cur == kAudioDeviceDefault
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
    await _vm.loadDevices();
    if (!mounted) return;
    final st = _vm.state;
    final ids = output ? st.outDevIds : st.inDevIds;
    final cur = output ? st.outDeviceId : st.inDeviceId;
    final names = output ? st.outDevNames : st.inDevNames;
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
              Text(
                output ? s.audioOutDevice : s.audioInDevice,
                style: ts(13, w: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              for (final id in [kAudioDeviceDefault, ...ids])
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
                            id == kAudioDeviceDefault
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
    await _vm.selectDevice(output: output, id: picked);
    if (mounted) _toast(s.audioDeviceHint);
  }

  Future<void> _setBackend(AudioBackend backend) async {
    final changed = await _vm.setBackend(backend);
    if (changed && mounted) {
      _toast(S.of(context).audioBackendChanged, color: C.green);
    }
  }

  Future<void> _setLoopback(bool value) async {
    final changed = await _vm.setLoopback(value);
    if (changed && mounted) {
      _toast(S.of(context).audioBackendChanged, color: C.green);
    }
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

  String _txSourceName(S s, AudioSettingsState st) {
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
    final st = _vm.state;
    return _vm.applyConfig(
      sampleRate: _intOf(_sampleRate, st.sampleRate),
      baud: _doubleOf(_baud, st.baud),
      markHz: _doubleOf(_mark, st.markHz),
      spaceHz: _doubleOf(_space, st.spaceHz),
      txDelayMs: _intOf(_txDelay, st.txDelayMs),
      amplitude: _doubleOf(_amplitude, st.amplitude),
      path: _path.text,
      toCall: _toCall.text,
      maxFrame: _intOf(_maxFrame, st.maxFrame),
      csmaWaitMs: _intOf(_csma, st.csmaWaitMs),
      txOnly: txOnly,
    );
  }

  Future<void> _toggleLink() async {
    final l = AppLocalizations.of(context);
    final res = await _vm.toggleLink(beforeConnect: _collect);
    if (!mounted) return;
    switch (res.outcome) {
      case AudioToggleOutcome.permissionDenied:
        _toast(l.audioNeedPermission, color: C.red);
      case AudioToggleOutcome.failed:
        _toast('${l.connectFailedCheckConfig} ${res.detail}', color: C.red);
      case AudioToggleOutcome.connected:
      case AudioToggleOutcome.disconnected:
      case AudioToggleOutcome.ignored:
        break;
    }
  }

  Future<void> _decodeWav() async {
    final l = AppLocalizations.of(context);
    AudioWavDecodeResult res;
    if (_android) {
      final picked = await pickAudioBytes();
      if (picked == null) {
        if (mounted) setState(() => _wavOut = l.audioWavCanceled);
        return;
      }
      res = await _vm.decodeWavBytes(Uint8List.fromList(picked.$2));
    } else {
      final path = _wavPath.text.trim();
      if (path.isEmpty) {
        if (mounted) setState(() => _wavOut = l.audioWavPickHint);
        return;
      }
      res = await _vm.decodeWavFile(path);
    }
    if (!mounted) return;
    final err = res.error;
    final lines = res.lines;
    setState(() {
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
    final st = _vm.state;
    final r = await _vm.exportWav(
      tnc2: tnc2,
      typedPath: _wavPath.text.trim(),
      defaultFileName: _wavName(st),
      android: _android,
    );
    if (!mounted) return;
    setState(() {
      _savedPath = r.path ?? '';
      _wavOut = r.isOk
          ? l.audioWavSavedTo(r.path!)
          : l.audioWavFailed(_exportErr(l, r.error ?? ''));
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.watch<AudioSettingsViewModel>().state;
    return SettingsPageShell(
      guideId: 'audio',
      title: s.audioSettings,
      subtitle: s.audioSettingsSubtitle,
      icon: Icons.graphic_eq_rounded,
      color: C.cyan,
      body: Column(children: [
        SettingsHint(s.sourceMovedHint),
        const SizedBox(height: 16),
        _captureCard(s, st),
        const SizedBox(height: 16),
        _paramsCard(s),
        const SizedBox(height: 16),
        _txCard(s, st),
        const SizedBox(height: 16),
        _wavCard(s, st),
        const SizedBox(height: 16),
        LinkTestCard(source: LinkTestSource.audio),
        const SizedBox(height: 16),
        _logCard(s, st),
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _captureCard(S s, AudioSettingsState st) {
    return SettingsSectionCard(
      title: s.audioCaptureTitle,
      subtitle: s.audioCaptureDesc,
      icon: Icons.mic_rounded,
      color: C.cyan,
      children: [
        if (defaultTargetPlatform == TargetPlatform.windows &&
            st.source == AudioSource.device) ...[
          SettingsChoice<AudioBackend>(
            s.audioBackendMode,
            value: st.backend,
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
            st.supported ? st.backendName : s.audioUnsupported,
            valueColor: st.supported ? C.ink : C.orange,
          ),
          if (st.supportsLoopback)
            SettingsSwitch(
              s.audioLoopback,
              value: st.inputLoopback,
              color: C.cyan,
              onChanged: (v) => unawaited(_setLoopback(v)),
            ),
          if (st.supportsLoopback && st.inputLoopback)
            SettingsHint(s.audioLoopbackTip, color: C.cyan),
          if (st.inputLoopback)
            SettingsHint(s.audioLoopbackDeviceHint, color: C.grey),
        ] else
          SettingsRow2(
            s.audioBackend,
            st.supported ? st.backendName : s.audioUnsupported,
            valueColor: st.supported ? C.ink : C.orange,
          ),
        ..._deviceRows(s, st, output: false),
        SettingsRow2(
          s.connection,
          st.connected ? s.connected : s.disconnected,
          valueColor: st.connected ? C.green : C.slate,
        ),
        SettingsRow2(
          s.audioTxSourceRow,
          st.usingAudio ? s.audioTxSourceYes : _txSourceName(s, st),
          valueColor: st.usingAudio ? C.green : C.orange,
        ),
        if (st.connected && !st.usingAudio)
          SettingsHint(
            s.audioTxNotSourceWarn(_txSourceName(s, st)),
            color: C.orange,
            icon: Icons.warning_amber_rounded,
          ),
        SettingsRow2(
          s.audioSynced,
          st.synced ? s.audioSynced : s.audioUnlocked,
          valueColor: st.synced ? C.green : C.grey,
        ),
        ValueListenableBuilder<double>(
          valueListenable: _vm.levelListenable,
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
                    Text('${(level * 100).round()}%', style: ts(11, c: C.grey)),
                  ]),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: level,
                      minHeight: 7,
                      backgroundColor: C.greyBg,
                      valueColor: AlwaysStoppedAnimation(
                        st.channelBusy ? C.orange : C.cyan,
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
        if (st.badFrames > 0)
          SettingsHint(s.audioBadFrames(st.badFrames), color: C.orange),
        SettingsRow2(
          s.audioStatRx(st.rxFrames),
          s.audioStatTx(st.txFrames),
        ),
        if (st.droppedDuringTx > 0)
          SettingsHint(s.audioStatDrop(st.droppedDuringTx)),
        if (!st.supported) SettingsHint(s.audioUnsupported, color: C.orange),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: st.busy || !st.supported ? null : _toggleLink,
                icon: Icon(
                  st.connected
                      ? Icons.stop_circle_outlined
                      : Icons.play_circle_outline,
                  size: 16,
                ),
                label: Text(
                  st.connected ? s.audioCaptureStop : s.audioCaptureStart,
                  style: ts(12, c: Colors.white, w: FontWeight.w600),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: st.connected ? C.red : C.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: st.busy ? null : () => unawaited(_vm.restart()),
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
        SettingsInput(
          s.audioSampleRate,
          _sampleRate,
          tip: s.audioSampleRateTip,
          focusNode: _sampleRateFocus,
          onEditingComplete: () =>
              unawaited(_collect().then((_) => _normalizeTexts())),
        ),
        SettingsInput(
          s.audioBaud,
          _baud,
          tip: s.audioBaudTip,
          focusNode: _baudFocus,
          onEditingComplete: () =>
              unawaited(_collect().then((_) => _normalizeTexts())),
        ),
        SettingsInput(
          s.audioToneMark,
          _mark,
          tip: s.audioMarkTip,
          focusNode: _markFocus,
          onEditingComplete: () =>
              unawaited(_collect().then((_) => _normalizeTexts())),
        ),
        SettingsInput(
          s.audioToneSpace,
          _space,
          tip: s.audioSpaceTip,
          focusNode: _spaceFocus,
          onEditingComplete: () =>
              unawaited(_collect().then((_) => _normalizeTexts())),
        ),
        SettingsInput(
          s.audioTxDelayLabel,
          _txDelay,
          tip: s.audioTxDelayTip,
          focusNode: _txDelayFocus,
          onEditingComplete: () =>
              unawaited(_collect().then((_) => _normalizeTexts())),
        ),
      ],
    );
  }

  Widget _txCard(S s, AudioSettingsState st) {
    return SettingsSectionCard(
      title: s.audioTxTitle,
      subtitle: s.audioTxDesc,
      icon: Icons.warning_amber_rounded,
      color: C.orange,
      children: [
        SettingsSwitch(
          s.audioTxEnabled,
          value: st.txEnabled,
          color: C.orange,
          onChanged: (v) => unawaited(_vm.setTxEnabled(v)),
        ),
        ..._deviceRows(s, st, output: true),
        SettingsSwitch(
          s.kissRfBeacon,
          value: st.rfBeacon,
          color: C.orange,
          onChanged: (v) => unawaited(_vm.setRfBeacon(v)),
        ),
        SettingsHint(s.kissRfBeaconTip, color: C.orange),
        SettingsInput(
          s.audioCsmaWait,
          _csma,
          tip: s.audioCsmaWaitTip,
          focusNode: _csmaFocus,
          onChanged: (_) => unawaited(_collect()),
          onEditingComplete: () =>
              unawaited(_collect().then((_) => _normalizeTexts())),
        ),
        SettingsInput(
          s.rfToCall,
          _toCall,
          tip: s.rfToCallTip,
          hint: 'APALOC',
          focusNode: _toCallFocus,
          onChanged: (_) => unawaited(_collect()),
          onEditingComplete: () =>
              unawaited(_collect().then((_) => _normalizeTexts())),
        ),
        SettingsInput(
          s.kissRfPath,
          _path,
          tip: s.kissRfPathTip,
          onChanged: (_) => unawaited(_collect()),
        ),
        SettingsInput(
          s.kissMaxFrame,
          _maxFrame,
          tip: s.kissMaxFrameTip,
          focusNode: _maxFrameFocus,
          onChanged: (_) => unawaited(_collect()),
          onEditingComplete: () =>
              unawaited(_collect().then((_) => _normalizeTexts())),
        ),
        SettingsInput(
          s.audioTxAmplitude,
          _amplitude,
          tip: s.audioTxAmplitudeTip,
          focusNode: _amplitudeFocus,
          onEditingComplete: () => unawaited(
            _collect(txOnly: true).then((_) => _normalizeTexts()),
          ),
        ),
        if (st.lastTxSeconds > 0) ...[
          SettingsRow2(
            s.audioTxLevel,
            s.audioTxPeak(
              st.txPeakPercent,
              st.lastTxSeconds.toStringAsFixed(2),
              st.lastTxPreamble,
            ),
            valueColor: st.lastTxClipped
                ? C.red
                : (st.lastTxPeak < 0.15 ? C.orange : C.green),
          ),
          if (st.lastTxClipped)
            SettingsHint(
              s.audioTxLevelClip,
              color: C.red,
              icon: Icons.warning_amber_rounded,
            ),
          if (st.lastTxPeak < 0.15)
            SettingsHint(
              s.audioTxLevelLow,
              color: C.orange,
              icon: Icons.warning_amber_rounded,
            ),
        ],
        SettingsHint(
          s.audioTxPttHint,
          color: C.orange,
          icon: Icons.info_outline_rounded,
        ),
        SettingsSwitch(
          s.kissAutoAck,
          value: st.autoAck,
          color: C.cyan,
          onChanged: (v) => unawaited(_vm.setAutoAck(v)),
        ),
        SettingsSwitch(
          s.kissAutoReconnect,
          value: st.autoReconnect,
          color: C.green,
          onChanged: (v) => unawaited(_vm.setAutoReconnect(v)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
          child: SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              onPressed: st.transmitting ? () => unawaited(_vm.stopTx()) : null,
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

  Widget _wavCard(S s, AudioSettingsState st) {
    return SettingsFold(
      title: s.audioWavTitle,
      subtitle: s.audioWavDesc,
      icon: Icons.folder_open_rounded,
      color: C.indigo,
      open: _wavOpen,
      onToggle: () => setState(() => _wavOpen = !_wavOpen),
      children: [
        SettingsInput(s.audioWavTnC2, _wavTnc2, tip: s.audioTnc2Tip),
        if (!_android)
          SettingsInput(s.audioWavPath, _wavPath, tip: s.audioWavDesc),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: st.busy ? null : _decodeWav,
                icon: const Icon(Icons.download_rounded, size: 16),
                label: Text(
                  _android ? s.audioWavImportAction : s.audioWavDecodeAction,
                  style: ts(12),
                ),
                style: OutlinedButton.styleFrom(foregroundColor: C.indigo),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: st.busy ? null : _exportWav,
                icon: const Icon(Icons.upload_rounded, size: 16),
                label: Text(
                  _android
                      ? s.audioWavExportToDownloads
                      : s.audioWavExportAction,
                  style: ts(12),
                ),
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
                Text(
                  _wavOut,
                  style: ts(10, c: C.slate, h: 1.4)
                      .copyWith(fontFamily: 'monospace'),
                ),
                if (_savedPath.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: _savedPath),
                          );
                          _toast(s.audioWavPathCopied, color: C.green);
                        },
                        icon: const Icon(Icons.copy_rounded, size: 14),
                        label: Text(s.audioWavCopyPath, style: ts(11)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: C.slate,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          minimumSize: const Size(0, 30),
                        ),
                      ),
                    ]),
                  ),
              ],
            ),
          ),
        SettingsHint(
          _android ? s.audioWavMobileHint : s.audioWavPickHint,
          color: C.indigo,
        ),
        SettingsHint(
          s.audioWiringHint,
          color: C.orange,
          icon: Icons.cable_rounded,
        ),
      ],
    );
  }

  Widget _logCard(S s, AudioSettingsState st) {
    final logs = st.logs;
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
                      style: ts(10, c: C.slate, h: 1.35)
                          .copyWith(fontFamily: 'monospace'),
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
