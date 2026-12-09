import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import 'audio.dart';
import 'l10n/app_localizations.dart';
import 'link_test_card.dart';
import 'material.dart';
import 'net/audio.dart';
import 'net/audio_export.dart';
import 'settings_widgets.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

/// ─── 音频页：声卡 TNC（AFSK 1200）的参数、电平与排查 ───
///
/// 与设备页（TNC）并列：两者都是「射频数据来源」的具体实现，只是链路不同 ——
/// 一个走 KISS over 蓝牙/串口，一个走 AFSK 音频。分页而不是塞进同一页，
/// 是因为参数集合几乎没有交集（KISS 参数 vs 采样率/音调），混在一起反而难找。
///
/// 「链路自检」卡片两侧共用（[LinkTestCard]），保证排查路径一致。
class AudioSettingsPage extends StatefulWidget {
  final AppState state;
  const AudioSettingsPage({super.key, required this.state});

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

  /// 参数输入框的焦点：任一失焦、且这一组都不再持有焦点时，落定一次
  /// （见 [_onModBlur]）。Flutter 的 `onEditingComplete` 只在按键盘
  /// 「完成/回车」时触发，**失焦不触发** —— 只挂它的话，「改完随手点别处」
  /// 这条最常见的路径什么都没保存（issue #22-1 的根因；音频页此前同样是
  /// 只在回车时保存）。所以给这几个框都挂上失焦提交。
  late final FocusNode _sampleRateFocus;
  late final FocusNode _baudFocus;
  late final FocusNode _markFocus;
  late final FocusNode _spaceFocus;
  late final FocusNode _txDelayFocus;
  late final FocusNode _amplitudeFocus;
  late final FocusNode _maxFrameFocus;
  late final FocusNode _csmaFocus;
  late final FocusNode _toCallFocus;

  /// 提交串行化的尾链：一次只跑一个 [_applyNow]，后来的排队等前面完成 ——
  /// 既不交叠写盘，也不丢请求（失焦提交 + `applyParams()` 重开链路要几百
  /// 毫秒，期间用户完全可能又改了下一个框）。
  Future<void> _chain = Future<void>.value();

  bool _busy = false;
  bool _supported = true;
  bool _paramsOpen = false;
  bool _wavOpen = false;
  String _wavOut = '';

  /// 最近一次导出的**真实路径**（用于「复制路径」；为空则不显示该按钮）
  String _savedPath = '';

  AppState get st => widget.state;
  AudioLink get audio => widget.state.audio;

  /// 开关「射频信标」：先过用户协议 V2.0 附件一第二项（射频信标发射）。
  Future<void> _setRfBeacon(bool v) async {
    if (v && !st.ensureRfConsent(() => unawaited(_setRfBeacon(true)))) return;
    audio.config.rfBeacon = v;
    await audio.save();
    st.reloadUi();
    if (mounted) setState(() {});
  }

  /// 移动端（Android）不能写任意目录：导出走系统下载目录，导入走系统选择器
  bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// 默认导出文件名：带呼号与时间戳。
  ///
  /// 为什么要时间戳：下载目录里会累积很多个导出文件，同名就只能在文件名后面
  /// 被系统自动加 (1)(2) —— 之后谁也分不清哪个是哪个。
  String _wavName() {
    final t = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final stamp = '${t.year}${two(t.month)}${two(t.day)}'
        '-${two(t.hour)}${two(t.minute)}${two(t.second)}';
    return 'APRSlocus_${st.myCall}_$stamp.wav';
  }

  /// 导出/编码错误码 → 可读文案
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
    // 失焦即落定：这几个输入框此前只在回车（onEditingComplete）时保存，
    // 「改完随手点别处」等于没改（issue #22-1 同款）。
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

  /// 影响收发的调制解调参数框（改变时需要重建调制解调器 / 重开采集）。
  List<FocusNode> get _modFocuses => [
        _sampleRateFocus,
        _baudFocus,
        _markFocus,
        _spaceFocus,
        _txDelayFocus,
      ];

  /// 调制参数组失焦落定：整组都不再持有焦点时提交一次并重启链路。
  ///
  /// 用「整组」而不是单框判据：焦点会在同一组内互相转移，单框失焦不代表
  /// 用户改完了；落到最后一个框上才落定，正好覆盖「改成一半走去点别处」。
  void _onModBlur() {
    if (_modFocuses.any((f) => f.hasFocus)) return;
    unawaited(_collect().then((_) => _normalizeTexts()));
  }

  /// 输出幅度失焦落定 —— 它是纯发射参数，**不重启链路**、不打断接收。
  void _onBlurAmplitude() {
    if (_amplitudeFocus.hasFocus) return;
    unawaited(_collect(txOnly: true).then((_) => _normalizeTexts()));
  }

  /// 失焦时把 state 里（clamp 过的）真值回写进输入框 —— 只在确认离开编辑后做，
  /// 避免打断输入（见 [_applyNow] 的说明）。
  ///
  /// 只回写**当前没有焦点**的框：这样即使回写与另一轮的写盘交叠，也绝不会
  /// 覆盖用户正在输入的那个框。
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

  // ─── 音频设备选择（issue #14）───
  //
  // 只在 Windows 出现：winmm 是唯一有「按设备序号打开」概念的后端，而
  // Android/iOS 的音频路由由系统决定 —— 给一个假选择器只会误导用户。
  //
  // 这里**不写 `AudioDevice` 这个名字**（那是 net/audio_base.dart 的类型）：
  // UI 层不该直接依赖平台传输层的类型，`audio.transport` 的返回值用类型推导
  // 取 id/name 就够了。

  /// 系统默认设备（与 `kAudioDeviceDefault` 同值）。
  static const int _devDefault = -1;

  /// 设备序号 → 名字（用于行尾显示当前选择）。
  ///
  /// 输入和输出必须分开存：winmm/WASAPI 的输入/输出序号各自从 0 开始，
  /// 合在一个 Map 里会让 id=0 的输入名覆盖输出名（页面看起来「设备选错了」）。
  final Map<int, String> _outDevNames = {};
  final Map<int, String> _inDevNames = {};
  List<int> _outDevIds = const [];
  List<int> _inDevIds = const [];

  /// 枚举可用设备；非 Windows 直接返回（选择器也不会出现）。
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
      // 枚举失败不算错：选择器里至少还有「系统默认」可选项
    }
  }

  /// 设备选择行（非 Windows 返回空列表，卡片里就不会多出这一行）。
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

  /// 选设备。每次打开都**重新枚举**：USB 声卡常是「先插上、再进设置」，
  /// 用启动时那份缓存会让用户以为「我的设备没被识别」。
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
      // 回环前后设备 ID 含义不同（采集端点 vs 播放端点），重置为默认。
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

  /// 当前发射来源的本地化名称（音频页用来提示「不是我在发」）。
  String _txSourceName(S s) {
    switch (st.dataSource) {
      case AppState.srcTnc:
        return s.dataSourceTnc;
      case AppState.srcAudio:
        return s.dataSourceAudio;
      case AppState.srcPkwdwpl:
        return s.dataSourcePkwdwpl;
      default:
        return s.dataSourceAprsIs;
    }
  }

  double _doubleOf(TextEditingController c, double fallback) =>
      double.tryParse(c.text.trim()) ?? fallback;

  /// 收集输入 → config → 持久化。采样率/音调变化时必须重建调制解调器，
  /// 连接中还要重开采集（[AudioLink.applyParams] 负责）。
  ///
  /// [txOnly] = 只改了纯发射参数（输出幅度）：不重启链路，只重建调制器，
  /// 不打断正在进行的接收。
  ///
  /// 提交经 [_chain] 串行化：失焦提交与「边输边存」可能重入（键盘收起 /
  /// 输入法组合态），排队执行既不交叠写盘、也不丢请求。
  Future<void> _collect({bool txOnly = false}) {
    final run = _chain.then((_) => _applyNow(txOnly: txOnly));
    // 吞掉这一轮的异常再接回链上：既让链不会断（否则后面的提交全部作废），
    // 也保证返回给 `unawaited(...)` 的 future 不会抛成未处理异步错误。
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
    final tc = AppState.normalizeToCall(_toCall.text);
    if (tc != null) c.toCall = tc;
    c.maxFrame = _intOf(_maxFrame, c.maxFrame).clamp(16, 512);
    c.csmaWaitMs = _intOf(_csma, c.csmaWaitMs).clamp(0, 10000);
    // 不回写输入框文本：这里可能被 `onChanged` 每敲一下触发一次，一改写就会
    // 把用户正输入的「1」（150 的前半截）clamp 成 300 再覆盖成「300」，根本
    // 打不完。回写只在失焦时做，见 [_normalizeTexts]。
    await audio.save();
    // 只有真的改了才动链路：失焦会在「看都没改」时也触发一次，若无条件
    // applyParams() 就会把好好的接收链路断开重连。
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
      st.adoptDeviceLink(AppState.srcAudio, false);
      st.setConnStatus(ConnPhase.manual);
    } else {
      // 先取好文案：await 之后 context 可能已失效（use_build_context_synchronously）
      final l = AppLocalizations.of(context);
      await _collect();
      if (!await audio.requestPermissions()) {
        setState(() => _busy = false);
        _toast(l.audioNeedPermission, color: C.red);
        return;
      }
      final ok = await audio.connect();
      st.adoptDeviceLink(AppState.srcAudio, ok);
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

  /// 解码 WAV（离线收）。
  ///
  /// Android 不能随便读外部文件，所以走系统文件选择器；桌面沿用路径输入框。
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

  /// 导出报文为 WAV（离线发）。
  ///
  /// 移动端走系统「保存到下载目录」（应用写不了任意路径，也没权限）；
  /// 桌面端如果填了路径就写那里，否则写系统「下载」目录。
  /// 导出前会在内存里**自解一遍**，解不出就直接报错，不会留下一个坏文件。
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
        // state 必须给：SettingsPageShell 靠它读写「引导已读」，只给 guideId 的话
        // 卡片会**静默不出现**（外壳里那条 `state != null` 判断）——
        // tool/check_guides.py 现已把这条钉住。
        state: widget.state,
        title: s.audioSettings,
        subtitle: s.audioSettingsSubtitle,
        icon: Icons.graphic_eq_rounded,
        color: C.cyan,
        body: Column(children: [
          // 「数据来源」卡不在这里重复（只在设置→设备）——这一页专注音频参数。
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
          LinkTestCard(state: st, source: LinkTestSource.audio),
          const SizedBox(height: 16),
          _logCard(s),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  /// ① 采集：状态 + 电平表 + 开关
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
        // 采集设备选择（仅 Windows，见 _deviceRows）
        ..._deviceRows(s, output: false),
        SettingsRow2(
          s.connection,
          audio.connected ? s.connected : s.disconnected,
          valueColor: audio.connected ? C.green : C.slate,
        ),
        // 发射来源：链路连上 ≠ 从这条链路发。三条链路并列时发射来源只有一个，
        // 而页面此前没有任何地方体现「我这条是不是发射来源」——
        // 「能收、发出去没反应」最常见的根因就在这里。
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
        // 电平表：直接订阅 levelNotifier（采集回调里 ~15Hz 节流）。
        // 不能只在 AppState 重建时读 audio.level —— 桌面端 _notifyRx 有 800ms
        // 节流，电平条会一跳一跳，看起来「不跟音频走」。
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
        // 解码中止次数只在真的发生时显示：正常信道它是 0，写在常驻行里
        // 反而会让人以为「一直有错误」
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
                            AppState.srcAudio, audio.connected);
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

  /// ② 调制解调参数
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

  /// ③ 发射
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
        // 播放设备选择（仅 Windows）——发时用哪个声卡输出，决定接到电台的
        // 是哪一路信号（issue #14）
        ..._deviceRows(s, output: true),
        SettingsSwitch(s.kissRfBeacon, value: audio.config.rfBeacon,
            color: C.orange, onChanged: (v) => unawaited(_setRfBeacon(v))),
        SettingsHint(s.kissRfBeaconTip, color: C.orange),
        // 这三个是自由文本 / 整数：边输边存（onChanged 里的 _collect 不重启
        // 链路）就够，无需再挂失焦。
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
        // 输出幅度：发射波形的相对幅度（0.05~1.0）。这是「发射对方解不出」
        // 时最该动的一个旋钮 —— 高了削顶（产生谐波毁掉 FSK 频谱），低了
        // 对端信噪比不够。此前只读默认值、界面上根本改不了，而削顶/偏低
        // 两种告警都写着「请调输出幅度」，用户却无从下手。
        //
        // 失焦即落定（onEditingComplete 只在回车时触发，见 [_onBlurAmplitude]，
        // issue #22-1 同款），且只重建调制器、不重启链路（txOnly）。
        SettingsInput(s.audioTxAmplitude, _amplitude,
            tip: s.audioTxAmplitudeTip,
            focusNode: _amplitudeFocus,
            onEditingComplete: () => unawaited(
                _collect(txOnly: true).then((_) => _normalizeTexts()))),
        // 发射体检：只在真的发过一次之后显示（没发过时显示 0% 没意义）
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
        // 电台不发射时最该先查的一条：软件不会按 PTT。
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

  /// ④ WAV 文件模式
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
        // 桌面端保留路径输入（桌面用户本来就习惯填路径）；
        // Android 藏起来 —— 那边填了也没用（写不了），只会让人以为写错了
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
                // 路径很长，让用户可以一键复制去文件管理器/电脑里粘贴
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
        // 发射端最常见的失败不是协议，是音频通路：接线、电平、扬声器频响。
        // 这条提示同时也是「怎么把问题一分为二」的排查顺序。
        SettingsHint(s.audioWiringHint, color: C.orange,
            icon: Icons.cable_rounded),
      ],
    );
  }

  /// ⑤ 日志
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

/// WAV 导出输入框的默认示例报文（与自检用的一致，便于对照）
const String diagSampleFrame = 'BG7LZQ-9>APALOC:>APRSlocus AUDIO TEST';
