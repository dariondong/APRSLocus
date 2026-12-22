import '../../../contracts/persistable_section.dart';
import '../../../contracts/pref_reader.dart';
import '../../../contracts/pref_writer.dart';
import '../../../device/device_sources.dart';
import '../../../services/station_directory.dart';
import '../../../../model/log_entry.dart';
import '../../../../model/ssid_remote.dart';
import '../../../../model/station.dart';
import '../ports/audio_mode_port.dart';
import '../ports/heard_port.dart';
import '../ports/k10_route_port.dart';
import '../ports/link_environment.dart';
import '../ports/link_status_read.dart';
import '../ports/messaging_link_port.dart';
import '../ports/path_config_port.dart';
import '../ports/rf_relay_port.dart';
import '../ports/source_reconcile_port.dart';
import '../../rf_to_call.dart';

class LinkSourceRouter implements PersistableSection {
  LinkSourceRouter({
    required this.hub,
    required this.env,
    required this.messaging,
    required this.stations,
    required this.audioMode,
    required this.heard,
    required this.rfRelay,
    required this.k10Route,
    required this.pathConfig,
    required this.reconcile,
    this.onUpdateNotification,
  });

  final LinkStatusRead hub;
  final LinkEnvironment env;
  final MessagingLinkPort messaging;
  final StationDirectory stations;
  final AudioModePort audioMode;
  final HeardPort heard;
  final RfRelayPort rfRelay;
  final K10RoutePort k10Route;
  final PathConfigPort pathConfig;
  final SourceReconcilePort reconcile;
  final void Function()? onUpdateNotification;

  static const String srcAprsIs = DeviceSources.aprsIs;
  static const String srcTnc = DeviceSources.tnc;
  static const String srcAudio = DeviceSources.audio;
  static const String srcPkwdwpl = DeviceSources.pkwdwpl;
  static const String srcK10 = DeviceSources.k10;
  static const String srcNmeaGps = DeviceSources.nmeaGps;
  static const String srcBox = DeviceSources.box;
  static const String srcAcn = DeviceSources.acn;

  static const String apalocToCall = 'APALOC';
  static final RegExp _leadingCommaSpaceRe = RegExp(r'^[,\s]+');
  static final RegExp _baseSuffixRe = RegExp(r'-\d+$');

  static bool canTransmit(String src) => DeviceSources.canTransmit(src);

  String dataSource = srcAprsIs;
  String dataSourceMsg = srcAprsIs;
  List<String> posTxExtra = <String>[];
  bool advChannels = false;
  final Set<String> enabledSources = {srcAprsIs};

  @override
  Set<String> get prefKeys => const {
    'dataSource',
    'dataSourceMsg',
    'enabledSources',
    'posTxExtra',
    'advChannels',
  };

  bool get aprsIsOn => enabledSources.contains(srcAprsIs);
  bool get tncOn => enabledSources.contains(srcTnc);
  bool get audioOn => enabledSources.contains(srcAudio);
  bool get pkwdwplOn => enabledSources.contains(srcPkwdwpl);
  bool get nmeaGpsOn => enabledSources.contains(srcNmeaGps);

  bool get icomLanOn => audioOn && audioMode.icomLanSelected;
  bool get audioDeviceOn => audioOn && audioMode.deviceSelected;

  bool get usingTnc => dataSource == srcTnc;
  bool get usingAudio => dataSource == srcAudio;
  bool get usingK10 => dataSource == srcK10;
  bool get usingRf => usingTnc || usingAudio || usingK10;
  bool get usingRfMsg =>
      dataSourceMsg == srcTnc ||
      dataSourceMsg == srcAudio ||
      dataSourceMsg == srcK10;

  bool get isIcomLanTx => posTxHas(srcAudio) && audioMode.icomLanSelected;
  bool get isIcomLanTxMsg =>
      dataSourceMsg == srcAudio && audioMode.icomLanSelected;
  bool get isAudioDeviceTx => posTxHas(srcAudio) && audioMode.deviceSelected;
  bool get isAudioDeviceTxMsg =>
      dataSourceMsg == srcAudio && audioMode.deviceSelected;

  bool isUp(String src) => hub.isUp(src);
  bool get txSourceUp => isUp(dataSource);
  bool get msgLinkUp =>
      dataSourceMsg == srcK10 ? k10Route.k10GlobalTxReady : isUp(dataSourceMsg);

  bool _rxSourceUp(String source) => source == srcK10
      ? k10Route.k10On && k10Route.k10ReceivingAprs
      : isUp(source);

  bool get rxActive => _rxSourceUp(srcK10) || enabledSources.any(_rxSourceUp);

  String get rxSourceLabel {
    for (final s in [srcTnc, srcAudio, srcPkwdwpl, srcK10, srcAprsIs]) {
      if (s != dataSource && _rxSourceUp(s)) return sourceName(s);
    }
    for (final s in [srcAprsIs, srcTnc, srcAudio, srcPkwdwpl, srcK10]) {
      if (_rxSourceUp(s)) return sourceName(s);
    }
    return '—';
  }

  bool get readOnlyMode => !enabledSources.any(canTransmit);
  bool get anyLinkUp => enabledSources.any(isUp);
  bool get multiSource => enabledSources.length > 1;

  bool posTxHas(String src) => posTxTargets.contains(src);

  List<String> get posTxTargets {
    if (enabledSources.isEmpty) return const <String>[];
    if (dataSource == srcK10) return [srcK10];
    if (advChannels) {
      return <String>[
        dataSource,
        ...posTxExtra.where((s) => s != dataSource && s != srcK10),
      ];
    }
    final out = <String>[
      if (isUp(dataSource)) dataSource,
      for (final s in enabledSources)
        if (s != dataSource && s != srcK10 && canTransmit(s) && isUp(s)) s,
    ];
    return out.isEmpty ? <String>[dataSource] : out;
  }

  String rfPathOf(String src) => pathConfig.rfPath(src);

  String get txPath => pathFor(dataSource);
  String get txPathMsg => pathFor(dataSourceMsg);

  String pathFor(String src) {
    final s0 = normalizeSrc(src);
    if (s0 == srcK10) {
      return k10Route.k10Path(src).isEmpty
          ? apalocToCall
          : k10Route.k10Path(src);
    }
    if (s0 != srcTnc && s0 != srcAudio) return '$apalocToCall,TCPIP*';
    final p = (pathConfig.satelliteMode && pathConfig.satPath.trim().isNotEmpty)
        ? pathConfig.satPath.trim()
        : rfPathOf(s0).trim();
    final rawToCall = pathConfig.toCallOf(s0);
    final toCall = RfToCall.normalize(rawToCall) ?? apalocToCall;
    final cleaned = p.replaceAll(_leadingCommaSpaceRe, '');
    return cleaned.isEmpty ? toCall : '$toCall,$cleaned';
  }

  String lineForLink(String src, String raw) {
    final gt = raw.indexOf('>');
    if (gt <= 0) return raw;
    final colon = raw.indexOf(':', gt);
    if (colon < 0) return raw;
    final from = raw.substring(0, gt);
    if (from.trim() != pathConfig.myFullCall) return raw;
    final identity = src == srcK10 ? (k10Route.k10RadioCall ?? from) : from;
    final want = pathFor(src);
    if (identity == from && raw.substring(gt + 1, colon) == want) return raw;
    return '$identity>$want${raw.substring(colon)}';
  }

  void _notePosTxLink(String src) {
    if (advChannels || !canTransmit(src) || posTxExtra.contains(src)) return;
    posTxExtra = <String>[...posTxExtra, src];
  }

  void setAdvChannels(bool v) {
    if (advChannels == v) return;
    advChannels = v;
    env.persist();
    env.notify();
    onUpdateNotification?.call();
  }

  void setTxSource(String src) {
    final s0 = normalizeSrc(src);
    if (!enabledSources.contains(s0) || dataSource == s0) return;
    if (!canTransmit(s0) || (s0 == srcK10 && !k10Route.k10GlobalTxReady))
      return;
    if (dataSource == srcK10 && s0 != srcK10) {
      rfRelay.clearK10Acks();
      reconcile.resetK10BeaconState();
      reconcile.resetK10WorkMode();
    }
    dataSource = s0;
    env.log(LogLevel.info, '连接', '发射来源切换为 ${sourceName(s0)}');
    env.persist();
    reconcile.refreshConnected();
    env.notify();
    onUpdateNotification?.call();
  }

  void togglePosTx(String src) {
    final s0 = normalizeSrc(src);
    if (usingK10 || s0 == srcK10) return;
    if (posTxHas(s0)) {
      if (s0 == dataSource) {
        if (posTxExtra.isEmpty) return;
        dataSource = posTxExtra.removeAt(0);
      } else {
        posTxExtra = [...posTxExtra]..remove(s0);
      }
    } else {
      if (!enabledSources.contains(s0) || !canTransmit(s0)) return;
      posTxExtra = [...posTxExtra, s0];
    }
    env.log(
      LogLevel.info,
      '连接',
      '位置/状态报文发射链路：${posTxTargets.map(sourceName).join(' + ')}',
    );
    env.persist();
    reconcile.refreshConnected();
    env.notify();
    onUpdateNotification?.call();
  }

  void setTxMsgSource(String src) {
    final s0 = normalizeSrc(src);
    if (!enabledSources.contains(s0) || dataSourceMsg == s0) return;
    if (!canTransmit(s0) || (s0 == srcK10 && !k10Route.k10GlobalTxReady))
      return;
    if (dataSourceMsg == srcK10 || s0 == srcK10) {
      rfRelay.clearK10Acks();
      messaging.clearPendingTx();
      messaging.stopAllMsgResend();
      reconcile.resetK10WorkMode();
    }
    dataSourceMsg = s0;
    env.log(LogLevel.info, '连接', '消息发射来源切换为 ${sourceName(s0)}');
    env.persist();
    env.notify();
    onUpdateNotification?.call();
  }

  void ensureSourceEnabled(String src) {
    final s0 = normalizeSrc(src);
    if (enabledSources.contains(s0)) return;
    enabledSources.add(s0);
    _notePosTxLink(s0);
    env.log(LogLevel.info, '连接', '${sourceName(s0)} 已加入数据来源（设备页手动连接）');
    env.persist();
    env.notify();
    onUpdateNotification?.call();
  }

  Future<void> toggleSource(String src, bool on) async {
    final s0 = normalizeSrc(src);
    if (s0 == srcK10) {
      if (!on) {
        reconcile.disarmK10();
        rfRelay.clearK10Acks();
      }
      reconcile.refreshConnected();
      env.notify();
      return;
    }
    if (on) {
      if (enabledSources.contains(s0)) return;
      enabledSources.add(s0);
      _notePosTxLink(s0);
    } else {
      if (!enabledSources.contains(s0)) return;
      enabledSources.remove(s0);
      if (dataSource == s0) {
        dataSource = enabledSources.isEmpty
            ? srcAprsIs
            : enabledSources.firstWhere(
                canTransmit,
                orElse: () => dataSource,
              );
      }
      if (dataSourceMsg == s0) {
        dataSourceMsg = enabledSources.isEmpty
            ? srcAprsIs
            : enabledSources.firstWhere(
                canTransmit,
                orElse: () => dataSourceMsg,
              );
      }
      if (posTxExtra.contains(s0)) {
        posTxExtra = [...posTxExtra]..remove(s0);
      }
    }
    if (s0 == srcTnc || s0 == srcAudio) {
      rfRelay.clearIgateDedupe();
      heard.clearHeard();
    }
    await reconcile.reconcileSources();
    env.persist();
    env.notify();
    onUpdateNotification?.call();
  }

  List<Station> get myOtherSsidStations {
    final me = pathConfig.myFullCall.toUpperCase();
    final base = _baseCall(me);
    final list =
        stations.stations
            .where(
              (s) =>
                  s.call.toUpperCase() != me &&
                  _baseCall(s.call.toUpperCase()) == base,
            )
            .toList()
          ..sort((a, b) => b.lastHeard.compareTo(a.lastHeard));
    return list.length > 12 ? list.sublist(0, 12) : list;
  }

  bool sendSsidCommand(String call, SsidCmd cmd) =>
      messaging.sendSsidCommand(call, cmd);

  String normalizeSrc(String src) {
    if (src == srcAcn) return srcAcn;
    if (src == srcTnc) return srcTnc;
    if (src == srcAudio) return srcAudio;
    if (src == srcPkwdwpl) return srcPkwdwpl;
    if (src == srcNmeaGps) return srcNmeaGps;
    if (src == srcBox) return srcBox;
    if (src == srcK10) return srcK10;
    return srcAprsIs;
  }

  String sourceName(String s) => s == srcTnc
      ? 'TNC（电台）'
      : (s == srcAudio
            ? '音频（声卡）'
            : (s == srcAcn
                  ? 'APRSNETCN'
                  : (s == srcPkwdwpl
                        ? 'PKWDWPL（Kenwood）'
                        : (s == srcNmeaGps
                              ? '外接 GPS（蓝牙）'
                              : (s == srcK10
                                    ? '泉盛 K10 Pro（BLE）'
                                    : 'APRS-IS')))));

  static String _baseCall(String call) =>
      call.toUpperCase().replaceAll(_baseSuffixRe, '');

  @override
  Future<void> load(PrefReader p) async {
    dataSource = p.getString('dataSource') ?? dataSource;
    dataSourceMsg = p.getString('dataSourceMsg') ?? dataSource;
    if (dataSource == srcK10 || !canTransmit(dataSource)) {
      dataSource = srcAprsIs;
    }
    if (dataSourceMsg == srcK10 || !canTransmit(dataSourceMsg)) {
      dataSourceMsg = dataSource;
    }
    final savedSrcs = p.getStringList('enabledSources');
    enabledSources.clear();
    if (savedSrcs != null) {
      for (final v in savedSrcs) {
        final n = normalizeSrc(v);
        if (n != srcK10) enabledSources.add(n);
      }
    } else {
      enabledSources.add(dataSource);
    }
    final legacyAcnOn = p.getBool('acnOn') ?? false;
    if (legacyAcnOn) enabledSources.add(srcAcn);
    if (!enabledSources.contains(dataSource)) {
      dataSource = enabledSources.firstWhere(
        canTransmit,
        orElse: () => srcAprsIs,
      );
    }
    if (!enabledSources.contains(dataSourceMsg)) {
      dataSourceMsg = dataSource;
    }
    posTxExtra = (p.getStringList('posTxExtra') ?? <String>[])
        .map(normalizeSrc)
        .where(
          (s) =>
              s != dataSource && enabledSources.contains(s) && canTransmit(s),
        )
        .toSet()
        .toList();
    advChannels = p.getBool('advChannels') ?? advChannels;
  }

  @override
  Future<void> save(PrefWriter w) async {
    await w.setString(
      'dataSource',
      dataSource == srcK10 ? k10Route.k10PreviousPos ?? srcAprsIs : dataSource,
    );
    await w.setString(
      'dataSourceMsg',
      dataSourceMsg == srcK10
          ? k10Route.k10PreviousMsg ?? srcAprsIs
          : dataSourceMsg,
    );
    await w.setStringList(
      'posTxExtra',
      (dataSource == srcK10
              ? k10Route.k10PreviousExtras ?? <String>[]
              : posTxExtra)
          .where((s) => s != srcK10)
          .toList(),
    );
    await w.setBool('advChannels', advChannels);
    await w.setStringList(
      'enabledSources',
      enabledSources.where((s) => s != srcK10).toList(),
    );
  }

  @override
  Future<void> resetToDefaults() async {
    dataSource = srcAprsIs;
    dataSourceMsg = srcAprsIs;
    posTxExtra = <String>[];
    advChannels = false;
    enabledSources
      ..clear()
      ..add(srcAprsIs);
  }
}
