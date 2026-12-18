// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../data/contracts/persistable_section.dart';
import '../../data/devices/audio_link.dart';
import '../../data/devices/box_link.dart';
import '../../data/devices/k10/k10_aprs_cps.dart';
import '../../data/devices/k10/k10_aprs_tx.dart';
import '../../data/devices/k10/k10_link.dart';
import '../../data/devices/nmea_gps_link.dart';
import '../../data/devices/pkwdwpl_link.dart';
import '../../data/devices/tnc_link.dart';
import '../../data/network/aprsnetcn_client.dart';
import '../../data/radio/aprs/aprs_link.dart';
import '../../data/sources/blacklist_store.dart';
import '../../data/sources/credential_store.dart';
import '../../data/sources/device_registry.dart';
import '../../data/sources/pref_write_cache.dart';
import '../../data/sources/preferences_dao.dart';
import '../../l10n/app_localizations.dart';
import '../../model/acn.dart';
import '../../model/app_info.dart';
import '../../model/blacklist.dart';
import '../../model/consent.dart';
import '../../model/device/audio_config.dart';
import '../../model/device/box_config.dart';
import '../../model/device/k10_aprs_config.dart';
import '../../model/device/k10_config.dart';
import '../../model/device/nmea_gps_config.dart';
import '../../model/device/pkwdwpl_config.dart';
import '../../model/device/tnc_config.dart';
import '../../model/install_mark.dart';
import '../../model/log_entry.dart';
import '../../model/nmea_fix.dart';
import '../../model/packet.dart';
import '../../model/parsed_position.dart';
import '../../model/ssid_remote.dart';
import '../../model/station.dart';
import '../../utils/geo.dart';
import '../device/device_sources.dart';
import '../device/k10_work_mode.dart';
import '../notifications/coalesced_notifier.dart';
import '../notifications/domain_signal.dart';
import '../repositories/acn_repository.dart';
import '../repositories/aprs_is_repository.dart';
import '../repositories/audio_device_repository.dart';
import '../repositories/device_control_repository.dart';
import '../repositories/device_links_repository.dart';
import '../repositories/device_status_repository.dart';
import '../repositories/ic705_device_repository.dart';
import '../repositories/link_source_repository.dart';
import '../repositories/location_repository.dart';
import '../repositories/packet_tx_repository.dart';
import '../repositories/tnc_device_repository.dart';
import '../services/clock.dart';
import '../services/l10n_service.dart';
import '../services/transport_service.dart';
import '../station/station_coordinator.dart';
import 'aprs_position_parser.dart';
import 'input_history.dart';
import 'link_error_text.dart';
import 'link_events.dart';
import 'rf_relay_controller.dart';
import 'rf_to_call.dart';
import 'tnc/conn_phase.dart';
import 'tnc/tnc_base.dart';
import 'tx_ptt_hook.dart';

class LinkOrchestrator
    with ChangeNotifier, CoalescedNotifier
    implements
        DeviceLinksRepository,
        DeviceControlRepository,
        DeviceStatusRepository,
        LinkSourceRepository,
        AprsIsRepository,
        AcnRepository,
        TncDeviceRepository,
        AudioDeviceRepository,
        Ic705DeviceRepository,
        PacketTxRepository,
        TransportService,
        TimerService,
        PersistableSection {
  LinkOrchestrator({
    required CredentialStore credentials,
    Clock? clock,
    TimerFactory? timers,
    AprsConnector? aprs,
    AprsConnector? acnLink,
    TncLink? tnc,
    K10Link? k10,
    AudioLink? audio,
    PkwdwplLink? pkwdwpl,
    NmeaGpsLink? nmeaGps,
    BoxLink? box,
    TxPttHook? pttHook,
    DomainSignal? linkSignal,
    LocationRepository? locationRepository,
    AppLocalizations Function()? getL10n,
    VoidCallback? onPersist,
    VoidCallback? onUpdateNotification,
    VoidCallback? onReloadUi,
    VoidCallback? onBeforeRxNotify,
    VoidCallback? onDeviceRegistryReady,
    void Function(LogLevel level, String source, String message)? onLog,
    void Function(String key)? onBumpAchievement,
    void Function(Packet packet)? onPushPacket,
    VoidCallback? onBumpPacketsTx,
    VoidCallback? onClearPackets,
    Future<AcnSyncResult> Function()? onSyncAcnStations,
    bool Function()? isAcnSyncing,
    AcnSyncResult? Function()? getAcnLast,
    void Function(String oldServer, [int? oldPort])? onDropSyncSessionIfMoved,
    bool Function()? getCloudSyncOn,
    int Function()? getBattery,
    String Function()? getMyCall,
    String Function()? getMyFullCall,
    String Function()? getAprsStatusText,
    void Function(String v)? onSetAprsStatusText,
    String Function()? getFilterString,
    bool Function()? getDataNoticeAccepted,
    VoidCallback? onRequestDataNotice,
    bool Function()? getInstallMarkSent,
    VoidCallback? onMarkInstallSent,
    bool Function(Set<ConsentScope> want, {VoidCallback? then})?
        onEnsureConsent,
    bool Function(ConsentScope scope)? onHasConsent,
    BlacklistHit? Function()? getBlacklistHit,
    bool Function()? getVersionBlocked,
    bool Function()? getSatelliteMode,
    String Function()? getSatPath,
    bool Function()? getBeaconEnabled,
    void Function(bool v)? onSetBeaconEnabled,
    void Function(bool v)? onSetBeaconArmed,
    VoidCallback? onBumpBeaconsSent,
    List<Station> Function()? getStations,
    void Function(String call, ParsedPos pos, {String? raw, String? toCall})?
        onUpsertStation,
    (String, String?)? Function(String src, String body)?
        onParseIncomingMessage,
    bool Function(String call, SsidCmd cmd)? onSendSsidCommand,
    VoidCallback? onFlushPendingTx,
    VoidCallback? onClearPendingTx,
    VoidCallback? onStopAllMsgResend,
    VoidCallback? onClearRfSession,
    void Function(String source)? onRfSessionEnded,
    void Function(String raw)? onNoteRfTx,
    void Function(String preview, {required String kind, required String info})?
        onNoteK10Tx,
    void Function(String event)? onRecordRfRelay,
    int Function()? getRfEpoch,
    VoidCallback? onClearK10Acks,
    VoidCallback? onClearIgateDedupe,
    VoidCallback? onClearHeard,
  })  : _clock = clock ?? const SystemClock(),
        _timers = timers ?? const SystemTimerFactory(),
        aprs = aprs ?? createAprs(),
        acnLink = acnLink ?? createAprs(),
        tnc = tnc ?? TncLink(),
        k10 = k10 ?? K10Link(),
        audio = audio ?? AudioLink(),
        pkwdwpl = pkwdwpl ?? PkwdwplLink(),
        nmeaGps = nmeaGps ??
            NmeaGpsLink(
              clock: (clock ?? const SystemClock()).now,
              timers: timers ?? const SystemTimerFactory(),
            ),
        box = box ?? BoxLink(),
        linkSignal = linkSignal ?? DomainSignal(),
        _locationRepository = locationRepository,
        _credentials = credentials,
        _getL10n = getL10n,
        _onPersist = onPersist,
        _onUpdateNotification = onUpdateNotification,
        _onReloadUi = onReloadUi,
        _onBeforeRxNotify = onBeforeRxNotify,
        _onDeviceRegistryReady = onDeviceRegistryReady,
        _onLog = onLog,
        _onBumpAchievement = onBumpAchievement,
        _onPushPacket = onPushPacket,
        _onBumpPacketsTx = onBumpPacketsTx,
        _onClearPackets = onClearPackets,
        _onSyncAcnStations = onSyncAcnStations,
        _isAcnSyncing = isAcnSyncing,
        _getAcnLast = getAcnLast,
        _onDropSyncSessionIfMoved = onDropSyncSessionIfMoved,
        _getCloudSyncOn = getCloudSyncOn,
        _getBattery = getBattery,
        _getMyCall = getMyCall,
        _getMyFullCall = getMyFullCall,
        _getAprsStatusText = getAprsStatusText,
        _onSetAprsStatusText = onSetAprsStatusText,
        _getFilterString = getFilterString,
        _getDataNoticeAccepted = getDataNoticeAccepted,
        _onRequestDataNotice = onRequestDataNotice,
        _getInstallMarkSent = getInstallMarkSent,
        _onMarkInstallSent = onMarkInstallSent,
        _onEnsureConsent = onEnsureConsent,
        _onHasConsent = onHasConsent,
        _getBlacklistHit = getBlacklistHit,
        _getVersionBlocked = getVersionBlocked,
        _getSatelliteMode = getSatelliteMode,
        _getSatPath = getSatPath,
        _getBeaconEnabled = getBeaconEnabled,
        _onSetBeaconEnabled = onSetBeaconEnabled,
        _onSetBeaconArmed = onSetBeaconArmed,
        _onBumpBeaconsSent = onBumpBeaconsSent,
        _getStations = getStations,
        _onUpsertStation = onUpsertStation,
        _onParseIncomingMessage = onParseIncomingMessage,
        _onSendSsidCommand = onSendSsidCommand,
        _onFlushPendingTx = onFlushPendingTx,
        _onClearPendingTx = onClearPendingTx,
        _onStopAllMsgResend = onStopAllMsgResend,
        _onClearRfSession = onClearRfSession,
        _onRfSessionEnded = onRfSessionEnded,
        _onNoteRfTx = onNoteRfTx,
        _onNoteK10Tx = onNoteK10Tx,
        _onRecordRfRelay = onRecordRfRelay,
        _getRfEpoch = getRfEpoch,
        _onClearK10Acks = onClearK10Acks,
        _onClearIgateDedupe = onClearIgateDedupe,
        _onClearHeard = onClearHeard {
    if (pttHook != null) {
      this.audio.pttHook = pttHook;
    }
    _bindStreamsAndListeners();
  }

  static const String srcAprsIs = DeviceSources.aprsIs;
  static const String srcTnc = DeviceSources.tnc;
  static const String srcAudio = DeviceSources.audio;
  static const String srcPkwdwpl = DeviceSources.pkwdwpl;
  static const String srcK10 = DeviceSources.k10;
  static const String srcNmeaGps = DeviceSources.nmeaGps;
  static const String srcBox = DeviceSources.box;
  static const String srcAcn = DeviceSources.acn;

  static const Set<String> txCapableSources = {
    srcAprsIs,
    srcAcn,
    srcTnc,
    srcAudio,
    srcK10,
  };

  static const int historyLimit = 8;
  static const int statusMaxLen = 60;
  static const int _tncMaxMsgLen = 67;
  static const String apalocToCall = 'APALOC';

  static final RegExp _leadingCommaSpaceRe = RegExp(r'^[,\s]+');
  static final RegExp _lineBreaksRe = RegExp(r'[\r\n]+');
  static final RegExp _baseSuffixRe = RegExp(r'-\d+$');
  static final RegExp _acnReject = RegExp(r'not authorized \(([^)]*)\)');
  static final RegExp _acnLogresp =
      RegExp(r'logresp\s+(\S+)\s+(unverified|verified)');

  static bool canTransmit(String src) => txCapableSources.contains(src);

  static String? normalizeToCall(String raw) => RfToCall.normalize(raw);

  static String get _platformTag {
    if (kIsWeb) return 'Web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'Android';
      case TargetPlatform.iOS:
        return 'iOS';
      case TargetPlatform.windows:
        return 'Windows';
      case TargetPlatform.macOS:
        return 'macOS';
      case TargetPlatform.linux:
        return 'Linux';
      case TargetPlatform.fuchsia:
        return 'Fuchsia';
    }
  }

  static String get _defaultStatusText =>
      'APRSlocus CONNECT v${AppInfo.version} $_platformTag';

  @override
  final AprsConnector aprs;
  final AprsConnector acnLink;
  @override
  final TncLink tnc;
  @override
  final K10Link k10;
  @override
  final AudioLink audio;
  @override
  final PkwdwplLink pkwdwpl;
  @override
  final NmeaGpsLink nmeaGps;
  @override
  final BoxLink box;

  final DomainSignal linkSignal;

  final LocationRepository? _locationRepository;
  final CredentialStore _credentials;
  final Clock _clock;
  final TimerFactory _timers;
  final AppLocalizations Function()? _getL10n;
  final VoidCallback? _onPersist;
  final VoidCallback? _onUpdateNotification;
  final VoidCallback? _onReloadUi;
  final VoidCallback? _onBeforeRxNotify;
  final VoidCallback? _onDeviceRegistryReady;
  final void Function(LogLevel level, String source, String message)? _onLog;
  final void Function(String key)? _onBumpAchievement;
  final void Function(Packet packet)? _onPushPacket;
  final VoidCallback? _onBumpPacketsTx;
  final VoidCallback? _onClearPackets;
  final Future<AcnSyncResult> Function()? _onSyncAcnStations;
  final bool Function()? _isAcnSyncing;
  final AcnSyncResult? Function()? _getAcnLast;
  final void Function(String oldServer, [int? oldPort])?
      _onDropSyncSessionIfMoved;
  final bool Function()? _getCloudSyncOn;
  final int Function()? _getBattery;
  final String Function()? _getMyCall;
  final String Function()? _getMyFullCall;
  final String Function()? _getAprsStatusText;
  final void Function(String v)? _onSetAprsStatusText;
  final String Function()? _getFilterString;
  final bool Function()? _getDataNoticeAccepted;
  final VoidCallback? _onRequestDataNotice;
  final bool Function()? _getInstallMarkSent;
  final VoidCallback? _onMarkInstallSent;
  final bool Function(Set<ConsentScope> want, {VoidCallback? then})?
      _onEnsureConsent;
  final bool Function(ConsentScope scope)? _onHasConsent;
  final BlacklistHit? Function()? _getBlacklistHit;
  final bool Function()? _getVersionBlocked;
  final bool Function()? _getSatelliteMode;
  final String Function()? _getSatPath;
  final bool Function()? _getBeaconEnabled;
  final void Function(bool v)? _onSetBeaconEnabled;
  final void Function(bool v)? _onSetBeaconArmed;
  final VoidCallback? _onBumpBeaconsSent;
  final List<Station> Function()? _getStations;
  final void Function(String call, ParsedPos pos, {String? raw, String? toCall})?
      _onUpsertStation;
  final (String, String?)? Function(String src, String body)?
      _onParseIncomingMessage;
  final bool Function(String call, SsidCmd cmd)? _onSendSsidCommand;
  final VoidCallback? _onFlushPendingTx;
  final VoidCallback? _onClearPendingTx;
  final VoidCallback? _onStopAllMsgResend;
  final VoidCallback? _onClearRfSession;
  final void Function(String source)? _onRfSessionEnded;
  final void Function(String raw)? _onNoteRfTx;
  final void Function(String preview, {required String kind, required String info})?
      _onNoteK10Tx;
  final void Function(String event)? _onRecordRfRelay;
  final int Function()? _getRfEpoch;
  final VoidCallback? _onClearK10Acks;
  final VoidCallback? _onClearIgateDedupe;
  final VoidCallback? _onClearHeard;

  final StreamController<InboundAprsLine> _inboundLinesController =
      StreamController<InboundAprsLine>.broadcast();
  final StreamController<InboundAx25Frame> _inboundRawFramesController =
      StreamController<InboundAx25Frame>.broadcast();
  final StreamController<PkwdwplFix> _inboundWaypointsController =
      StreamController<PkwdwplFix>.broadcast();
  final StreamController<String> _sessionEndedController =
      StreamController<String>.broadcast();

  Stream<InboundAprsLine> get inboundLines => _inboundLinesController.stream;
  Stream<InboundAx25Frame> get inboundRawFrames =>
      _inboundRawFramesController.stream;
  Stream<PkwdwplFix> get inboundWaypoints =>
      _inboundWaypointsController.stream;
  Stream<String> get sessionEndedSources => _sessionEndedController.stream;

  final List<StreamSubscription<dynamic>> _subs = [];
  bool _disposed = false;
  bool _resetting = false;

  @override
  final List<String> packetSearchHistory = [];
  @override
  final List<String> serverHistory = [];

  @override
  bool connected = false;
  @override
  bool connecting = false;
  @override
  bool passcodeInvalid = false;
  bool igateIsVerified = false;

  ConnPhase _connPhase = ConnPhase.idle;
  String _connArg = '';
  int _connSeconds = 0;

  @override
  String dataSource = srcAprsIs;
  @override
  String dataSourceMsg = srcAprsIs;
  List<String> posTxExtra = <String>[];
  @override
  bool advChannels = false;
  @override
  final Set<String> enabledSources = {srcAprsIs};
  final Map<String, bool> _linkUp = {};

  AcnClient? _acnHttp;
  AcnClient get acn {
    final base = acnHttpBaseHost(acnServer, acnHttpPort);
    final client = _acnHttp;
    if (client != null && client.base == base) return client;
    final fresh = AcnClient(base: base);
    _acnHttp = fresh;
    return fresh;
  }

  @override
  AcnInfo? acnInfo;
  @override
  String acnServer = '';
  @override
  int acnPort = kAcnServerPort;
  @override
  int acnHttpPort = kAcnHttpPort;
  @override
  int acnRx = 0;
  bool _acnConnecting = false;
  int _acnAttempt = 0;
  bool _acnConfWarned = false;
  DateTime? _acnRetryAt;
  @override
  String acnAccount = '';
  @override
  String acnPassword = '';
  @override
  String acnPasscode = '';
  @override
  String? acnLogin;

  bool userDisconnected = false;

  bool _connectingAll = false;
  int _reconnectAttempt = 0;
  TimerHandle? _reconnectTimer;
  TimerHandle? _k10ReconnectTimer;
  TimerHandle? _k10ReconnectWindow;
  TimerHandle? _keepaliveTimer;
  TimerHandle? _acnRetryTimer;
  bool _timersActive = false;

  DateTime lastTx = DateTime.now();

  String lastFilter = '';

  bool _customStatusLost = false;
  int connectNoServerSeq = 0;

  NmeaFix? _lastNmeaFix;

  bool k10GlobalTxArmed = false;
  String k10Mode = 'radio';
  K10WorkMode k10WorkMode = K10WorkMode.custom;
  String? k10PreviousPos;
  String? k10PreviousMsg;
  List<String>? k10PreviousExtras;

  void _bindStreamsAndListeners() {
    _subs.add(aprs.lines.listen((l) {
      if (_disposed || _inboundLinesController.isClosed) return;
      _inboundLinesController
          .add(InboundAprsLine(line: l, source: srcAprsIs, rf: false));
    }));
    _subs.add(aprs.disconnectedEvents.listen((_) {
      if (_disposed) return;
      _setLinkUp(srcAprsIs, false);
      final manual = userDisconnected;
      setConnStatus(manual ? ConnPhase.manual : ConnPhase.linkLostServer,
          seconds: 8);
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开连接' : '连接意外断开，8 秒后自动重连',
      );
      _notify();
      _updateNotification();
      if (!userDisconnected) _scheduleReconnect();
    }));

    _subs.add(acnLink.lines.listen((l) {
      if (_disposed || _inboundLinesController.isClosed) return;
      _inboundLinesController.add(
        InboundAprsLine(line: l, source: srcAcn, rf: false, fromAcn: true),
      );
    }));
    _subs.add(acnLink.disconnectedEvents.listen((_) {
      if (_disposed) return;
      _setLinkUp(srcAcn, false);
      acnLogin = null;
      _log(LogLevel.warn, 'APRSNETCN', '链路断开，稍后自动重连');
      _scheduleAcnRetry();
      _notify();
    }));

    _subs.add(tnc.rawAprsFrames.listen((frame) {
      if (_disposed || _inboundRawFramesController.isClosed) return;
      _inboundRawFramesController
          .add(InboundAx25Frame(frame: frame, source: srcTnc));
    }));
    _subs.add(tnc.sessionEndedEvents.listen((_) => _emitSessionEnded(srcTnc)));
    _subs.add(tnc.lines.listen((l) {
      if (_disposed || _inboundLinesController.isClosed) return;
      _inboundLinesController
          .add(InboundAprsLine(line: l, source: srcTnc, rf: true));
    }));
    _subs.add(tnc.closedEvents.listen((_) {
      if (_disposed) return;
      _emitSessionEnded(srcTnc);
      _setLinkUp(srcTnc, false);
      final manual = userDisconnected;
      final bannerRelevant = usingTnc || multiSource;
      if (bannerRelevant) {
        setConnStatus(manual ? ConnPhase.manual : ConnPhase.linkLostTnc,
            seconds: 8);
        _log(
          manual ? LogLevel.info : LogLevel.warn,
          '连接',
          manual ? '已手动断开 TNC' : 'TNC 链路断开，稍后自动重连',
        );
      } else if (!manual) {
        _log(LogLevel.warn, '连接', 'TNC 链路断开（当前不是发射来源），稍后自动重连');
      }
      final ack = tnc.lastTxAckAt;
      if (!manual && ack != null) {
        final gap = DateTime.now().difference(ack);
        if (gap.inSeconds <= 5) {
          _log(
            LogLevel.warn,
            '连接',
            '链路在发射后 ${gap.inMilliseconds}ms 断开'
                '（累计发 ${tnc.txFrames} 帧 / 确认写出 ${tnc.txAckedBytes} 字节'
                '${tnc.txErrors > 0 ? ' / 写失败 ${tnc.txErrors} 次' : ''}'
                '${tnc.lastTxError.isEmpty ? '' : ' / 最后错误：${tnc.lastTxError}'}）',
          );
        }
      }
      _notify();
      _updateNotification();
      if (!userDisconnected && tnc.config.autoReconnect) _scheduleReconnect();
    }));
    tnc.addListener(_onTncChanged);

    _subs.add(audio.rawAprsFrames.listen((frame) {
      if (_disposed || _inboundRawFramesController.isClosed) return;
      _inboundRawFramesController
          .add(InboundAx25Frame(frame: frame, source: srcAudio));
    }));
    _subs
        .add(audio.sessionEndedEvents.listen((_) => _emitSessionEnded(srcAudio)));
    _subs.add(audio.lines.listen((l) {
      if (_disposed || _inboundLinesController.isClosed) return;
      _inboundLinesController
          .add(InboundAprsLine(line: l, source: srcAudio, rf: true));
    }));
    _subs.add(audio.closedEvents.listen((_) {
      if (_disposed) return;
      _emitSessionEnded(srcAudio);
      _setLinkUp(srcAudio, false);
      if (!usingAudio && !multiSource) return;
      final manual = userDisconnected;
      setConnStatus(manual ? ConnPhase.manual : ConnPhase.linkLostAudio,
          seconds: 8);
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开音频链路' : '音频采集被中断，稍后自动重连',
      );
      _notify();
      _updateNotification();
      if (!userDisconnected && audio.config.autoReconnect) _scheduleReconnect();
    }));
    audio.addListener(_onAudioChanged);

    _subs.add(k10.rawAprsFrames.listen((frame) {
      if (_disposed || _inboundRawFramesController.isClosed) return;
      _inboundRawFramesController
          .add(InboundAx25Frame(frame: frame, source: srcK10));
    }));
    _subs.add(k10.sessionEndedEvents.listen((_) => _emitSessionEnded(srcK10)));
    _subs.add(k10.lines.listen((line) {
      if (_disposed || _inboundLinesController.isClosed) return;
      _inboundLinesController
          .add(InboundAprsLine(line: line, source: srcK10, rf: true));
    }));
    _subs.add(k10.textLines.listen((line) {
      if (_disposed || _inboundLinesController.isClosed) return;
      _inboundLinesController
          .add(InboundAprsLine(line: line, source: srcK10, rf: false));
    }));
    _subs.add(k10.closedEvents.listen((_) {
      if (_disposed) return;
      _emitSessionEnded(srcK10);
      _setLinkUp(srcK10, false);
      final retry = _canRetryK10;
      _log(
        userDisconnected ? LogLevel.info : LogLevel.warn,
        'K10',
        retry ? 'K10 Pro 链路断开，稍后自动重连' : 'K10 Pro 链路断开',
      );
      _notify();
      _updateNotification();
      if (retry) _startK10Reconnect();
    }));
    k10.addListener(_onK10Changed);

    _subs.add(pkwdwpl.fixesStream.listen((fix) {
      if (_disposed || _inboundWaypointsController.isClosed) return;
      _inboundWaypointsController.add(fix);
    }));
    _subs.add(pkwdwpl.closedEvents.listen((_) {
      if (_disposed) return;
      _setLinkUp(srcPkwdwpl, false);
      final manual = userDisconnected;
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开航点链路' : '航点链路断开，稍后自动重连',
      );
      _notify();
      _updateNotification();
      if (!userDisconnected && pkwdwpl.config.autoReconnect) {
        scheduleReconnectIfNeeded();
      }
    }));
    pkwdwpl.addListener(_onPkwdwplChanged);

    _subs.add(nmeaGps.fixesStream.listen(_onNmeaGpsFix));
    _subs.add(nmeaGps.closedEvents.listen((_) {
      if (_disposed) return;
      _setLinkUp(srcNmeaGps, false);
      final manual = userDisconnected;
      _log(
        manual ? LogLevel.info : LogLevel.warn,
        '连接',
        manual ? '已手动断开外接 GPS 链路' : '外接 GPS 链路断开，稍后自动重连',
      );
      _notify();
      _updateNotification();
      if (!userDisconnected && nmeaGps.config.autoReconnect) {
        scheduleReconnectIfNeeded();
      }
    }));
    nmeaGps.addListener(_onNmeaGpsChanged);

    AprsDevice.instance.addListener(_onAprsDeviceChanged);
  }

  void _onTncChanged() {
    if (_disposed) return;
    if (usingTnc) _notifyRx();
  }

  void _onAudioChanged() {
    if (_disposed) return;
    if (usingAudio) _notifyRx();
  }

  void _onK10Changed() {
    if (_disposed) return;
    if (usingK10) _refreshConnected();
    if (k10On) _notifyRx();
  }

  void _onPkwdwplChanged() {
    if (_disposed) return;
    if (pkwdwplOn) _notifyRx();
  }

  void _onNmeaGpsChanged() {
    if (_disposed) return;
    if (nmeaGpsOn) _notifyRx();
  }

  void _onAprsDeviceChanged() {
    if (_disposed) return;
    _onDeviceRegistryReady?.call();
    _notify();
  }

  void _emitSessionEnded(String src) {
    _onRfSessionEnded?.call(src);
    if (!_disposed && !_sessionEndedController.isClosed) {
      _sessionEndedController.add(src);
    }
  }

  void _onNmeaGpsFix(NmeaFix fix) {
    if (_disposed) return;
    final prev = _lastNmeaFix;
    _lastNmeaFix = fix;
    final first = _locationRepository?.ingestExternalFix(
          fix.lat,
          fix.lng,
          status: '外接 GPS（蓝牙）',
          altM: fix.altM,
          speedKmh: fix.speedKmh,
          courseDeg: fix.courseDeg,
          prevLat: prev?.lat,
          prevLng: prev?.lng,
          accuracyM: fix.accuracyM ?? 0,
          satellites: fix.satellites,
        ) ??
        false;
    if (first || nmeaGps.fixes == 1) {
      _log(
        LogLevel.info,
        '外接 GPS',
        '收到定位：${fix.lat.toStringAsFixed(5)}, '
            '${fix.lng.toStringAsFixed(5)}'
            '${fix.satellites == null ? '' : ' · ${fix.satellites} 颗星'}'
            '${fix.accuracyM == null ? '' : ' · ±${fix.accuracyM!.toStringAsFixed(0)}m'}',
      );
    }
  }


  void _keepaliveTick() {
    if (_disposed || !aprsIsOn) return;
    if (!connected || userDisconnected) return;
    final lost = _customStatusLost;
    final now = _clock.now();
    if (!lost && now.difference(lastTx).inSeconds < 25) return;
    if (lost) {
      final re = _customStatusFrame();
      if (re == null) {
        _customStatusLost = false;
      } else if (_sendAprs(re)) {
        _customStatusLost = false;
        lastTx = now;
        _updateNotification();
        return;
      } else {
        return;
      }
    }
    final frame = _customStatusFrame();
    if (frame != null) {
      _customStatusLost = !_sendAprs(frame);
    } else {
      _sendAprs(_defaultStatusFrame());
    }
    lastTx = now;
    _updateNotification();
  }

  void tickAcnRetry() {
    if (_disposed) return;
    if (acnOn && !acnConnected && !_acnConnecting && !userDisconnected) {
      final due = _acnRetryAt;
      if (due != null && _clock.now().isAfter(due)) {
        _acnRetryAt = null;
        _acnRetryTimer = null;
        unawaited(_connectAcn());
      }
    }
  }

  void _cancelAcnRetryTimer() {
    _acnRetryTimer?.cancel();
    _acnRetryTimer = null;
  }

  void _armAcnRetryTimer() {
    _cancelAcnRetryTimer();
    if (!_timersActive || _disposed || _resetting) return;
    final due = _acnRetryAt;
    if (due == null) return;
    final remaining = due.difference(_clock.now());
    _acnRetryTimer = _timers.once(
      remaining.isNegative ? Duration.zero : remaining,
      () {
        _acnRetryTimer = null;
        if (_disposed || !_timersActive) return;
        tickAcnRetry();
      },
    );
  }

  void _armTimers() {
    _keepaliveTimer?.cancel();
    _keepaliveTimer = _timers.periodic(
      const Duration(seconds: 15),
      _keepaliveTick,
    );
    _armAcnRetryTimer();
  }

  void _cancelTimers() {
    _keepaliveTimer?.cancel();
    _keepaliveTimer = null;
    _cancelAcnRetryTimer();
    stopK10Reconnect();
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
  }

  @override
  void startTimers() {
    if (_disposed || _resetting || _timersActive) return;
    _timersActive = true;
    _armTimers();
  }

  @override
  void pauseTimers() {
    _timersActive = false;
    _keepaliveTimer?.cancel();
    _keepaliveTimer = null;
    _cancelAcnRetryTimer();
  }

  @override
  void resumeTimers() {
    if (_disposed || _resetting || _timersActive) return;
    _timersActive = true;
    _armTimers();
  }

  @override
  void disposeTimers() {
    _timersActive = false;
    _keepaliveTimer?.cancel();
    _keepaliveTimer = null;
    _cancelAcnRetryTimer();
  }


  String get _myCall => _getMyCall?.call() ?? '';
  @override
  String get myCall => _myCall;

  @override
  String get myFullCall => _getMyFullCall?.call() ?? _myCall;

  @override
  String get aprsStatusText => _getAprsStatusText?.call() ?? '';

  @override
  void setAprsStatusText(String v) => _onSetAprsStatusText?.call(v);

  String get _filterString => _getFilterString?.call() ?? aprs.filter;
  bool get _dataNoticeAccepted => _getDataNoticeAccepted?.call() ?? true;
  bool get _installMarkSent => _getInstallMarkSent?.call() ?? true;
  bool _hasConsent(ConsentScope s) => _onHasConsent?.call(s) ?? true;
  BlacklistHit? get _blacklistHit => _getBlacklistHit?.call();
  bool get _versionBlocked => _getVersionBlocked?.call() ?? false;
  bool get _satelliteMode => _getSatelliteMode?.call() ?? false;
  String get _satPath => _getSatPath?.call() ?? '';
  bool get _beaconEnabled => _getBeaconEnabled?.call() ?? false;
  int get _rfEpoch => _getRfEpoch?.call() ?? 0;

  void _log(LogLevel level, String source, String message) =>
      _onLog?.call(level, source, message);

  void _notify() => notifyCoalesced();

  void _notifyRx() => notifyRxCoalesced(onBeforeNotify: _onBeforeRxNotify);

  void _updateNotification() => _onUpdateNotification?.call();

  @override
  void persist() => _onPersist?.call();

  @override
  void notifyChanged() => _notify();

  @override
  void reloadUi() => _onReloadUi?.call();

  @override
  int get battery => _getBattery?.call() ?? 0;

  @override
  bool ensureRfConsent([VoidCallback? then]) =>
      _onEnsureConsent?.call({ConsentScope.rf}, then: then) ?? true;


  @override
  Set<ConsentScope> get beaconConsentScopes {
    final s = <ConsentScope>{};
    if (dataSource == srcK10) return {ConsentScope.rf};
    if (aprsIsOn || acnOn) s.add(ConsentScope.internet);
    if (tncOn || audioOn || k10GlobalTxArmed) s.add(ConsentScope.rf);
    return s;
  }

  Future<String?> debugInstallMarkText() async {
    final text = await installMarkPreview();
    if (text == null) return null;
    return commitInstallMark(text) ? text : null;
  }

  bool get aprsIsOn => enabledSources.contains(srcAprsIs);
  @override
  bool get tncOn => enabledSources.contains(srcTnc);
  @override
  bool get audioOn => enabledSources.contains(srcAudio);
  @override
  bool get pkwdwplOn => enabledSources.contains(srcPkwdwpl);
  @override
  bool get nmeaGpsOn => enabledSources.contains(srcNmeaGps);
  bool get boxOn => box.config.enabled;
  @override
  bool get k10On => k10.config.enabled;
  @override
  bool get icomLanOn => audioOn && audio.config.source == AudioSource.icomLan;
  @override
  bool get audioDeviceOn => audioOn && audio.config.source == AudioSource.device;


  @override
  bool get usingTnc => dataSource == srcTnc;
  @override
  bool get usingAudio => dataSource == srcAudio;
  bool get usingK10 => dataSource == srcK10;
  @override
  bool get usingRf => usingTnc || usingAudio || usingK10;
  @override
  bool get usingRfMsg =>
      dataSourceMsg == srcTnc ||
      dataSourceMsg == srcAudio ||
      dataSourceMsg == srcK10;

  @override
  bool get isIcomLanTx =>
      posTxHas(srcAudio) && audio.config.source == AudioSource.icomLan;
  @override
  bool get isIcomLanTxMsg =>
      dataSourceMsg == srcAudio && audio.config.source == AudioSource.icomLan;
  @override
  bool get isAudioDeviceTx =>
      posTxHas(srcAudio) && audio.config.source == AudioSource.device;
  @override
  bool get isAudioDeviceTxMsg =>
      dataSourceMsg == srcAudio && audio.config.source == AudioSource.device;

  @override
  bool isUp(String src) => _linkUp[src] == true;

  @override
  bool get txSourceUp => isUp(dataSource);

  @override
  bool get msgLinkUp =>
      dataSourceMsg == srcK10 ? k10GlobalTxReady : isUp(dataSourceMsg);

  bool _rxSourceUp(String source) =>
      source == srcK10 ? k10On && k10.receivingAprs : isUp(source);

  @override
  bool get rxActive => _rxSourceUp(srcK10) || enabledSources.any(_rxSourceUp);

  @override
  String get rxSourceLabel {
    for (final s in [srcTnc, srcAudio, srcPkwdwpl, srcK10, srcAprsIs]) {
      if (s != dataSource && _rxSourceUp(s)) return _sourceName(s);
    }
    for (final s in [srcAprsIs, srcTnc, srcAudio, srcPkwdwpl, srcK10]) {
      if (_rxSourceUp(s)) return _sourceName(s);
    }
    return '—';
  }

  @override
  bool get readOnlyMode => !enabledSources.any(canTransmit);

  @override
  bool get anyLinkUp => enabledSources.any(isUp);

  @override
  bool get multiSource => enabledSources.length > 1;

  bool get canK10Transmit =>
      !_disposed &&
      k10.receivingAprs &&
      _blacklistHit == null &&
      !_versionBlocked &&
      _hasConsent(ConsentScope.rf);

  bool get _k10RfReady =>
      k10Mode == 'app' &&
      k10On &&
      canK10Transmit &&
      k10.aprsSettings.lastSnapshot != null &&
      k10.aprsSettings.lastSnapshot!.supportsTx &&
      k10.aprsSettings.isCurrent(k10.aprsSettings.lastSnapshot!) &&
      !k10.aprsSettings.txUncertain;

  bool get k10GlobalTxReady => k10GlobalTxArmed && _k10RfReady;

  bool get connectBlockedNoServer =>
      aprsIsOn &&
      aprs.server.trim().isEmpty &&
      (aprs.wsUrl == null || aprs.wsUrl!.trim().isEmpty);

  void markConnectNoServer() {
    connectNoServerSeq++;
    _notify();
  }

  @override
  void setAdvChannels(bool v) {
    if (advChannels == v) return;
    advChannels = v;
    persist();
    _notify();
    _updateNotification();
  }

  @override
  bool posTxHas(String src) => posTxTargets.contains(src);

  List<String> get posTxTargets {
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

  String rfPathOf(String src) => src == srcK10
      ? k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.path) ?? ''
      : (src == srcAudio ? audio.config.path : tnc.config.path);

  @override
  String get txPath => pathFor(dataSource);

  @override
  String get txPathMsg => pathFor(dataSourceMsg);

  String pathFor(String src) {
    final s0 = normalizeSrc(src);
    if (s0 == srcK10) {
      final cfg = k10.aprsSettings.lastSnapshot?.config;
      if (cfg == null) return apalocToCall;
      final call = cfg.value(K10AprsField.destination).trim().toUpperCase();
      final ssid = int.tryParse(cfg.value(K10AprsField.destinationSsid)) ?? 0;
      final dest = ssid == 0 ? call : '$call-$ssid';
      final path = cfg.value(K10AprsField.path).trim().toUpperCase();
      return path.isEmpty ? dest : '$dest,$path';
    }
    if (s0 != srcTnc && s0 != srcAudio) return '$apalocToCall,TCPIP*';
    final p = (_satelliteMode && _satPath.trim().isNotEmpty)
        ? _satPath.trim()
        : rfPathOf(s0).trim();
    final rawToCall = s0 == srcTnc ? tnc.config.toCall : audio.config.toCall;
    final toCall = normalizeToCall(rawToCall) ?? apalocToCall;
    final cleaned = p.replaceAll(_leadingCommaSpaceRe, '');
    return cleaned.isEmpty ? toCall : '$toCall,$cleaned';
  }

  String lineForLink(String src, String raw) {
    final gt = raw.indexOf('>');
    if (gt <= 0) return raw;
    final colon = raw.indexOf(':', gt);
    if (colon < 0) return raw;
    if (raw.substring(0, gt).trim() != myFullCall) return raw;
    final want = pathFor(src);
    if (raw.substring(gt + 1, colon) == want) return raw;
    return '${raw.substring(0, gt)}>$want${raw.substring(colon)}';
  }

  void _notePosTxLink(String src) {
    if (advChannels || !canTransmit(src) || posTxExtra.contains(src)) return;
    posTxExtra = <String>[...posTxExtra, src];
  }

  void disarmK10Global({bool restoreRoutes = false}) {
    final wasArmed = k10GlobalTxArmed;
    k10GlobalTxArmed = false;
    enabledSources.remove(srcK10);
    if (wasArmed) {
      if (dataSource == srcK10) {
        _onSetBeaconArmed?.call(false);
        _onSetBeaconEnabled?.call(false);
      }
      _onClearPendingTx?.call();
      _onStopAllMsgResend?.call();
      connected = dataSource != srcK10 && isUp(dataSource);
    }
    if (restoreRoutes) {
      if (dataSource == srcK10) dataSource = k10PreviousPos ?? srcAprsIs;
      if (dataSourceMsg == srcK10) dataSourceMsg = k10PreviousMsg ?? srcAprsIs;
      if (k10PreviousExtras != null) {
        posTxExtra = k10PreviousExtras!.where(enabledSources.contains).toList();
      }
      k10PreviousPos = k10PreviousMsg = null;
      k10PreviousExtras = null;
    }
  }

  @override
  Future<void> toggleSource(String src, bool on) async {
    final s0 = normalizeSrc(src);
    if (s0 == srcK10) {
      if (!on) {
        disarmK10Global();
        _onClearK10Acks?.call();
      }
      _refreshConnected();
      _notify();
      return;
    }
    if (on) {
      if (enabledSources.contains(s0)) return;
      enabledSources.add(s0);
      _notePosTxLink(s0);
    } else {
      if (!enabledSources.contains(s0)) return;
      if (enabledSources.length <= 1) {
        _log(LogLevel.warn, '连接', '至少要保留一个数据来源');
        return;
      }
      enabledSources.remove(s0);
      if (dataSource == s0) {
        dataSource =
            enabledSources.firstWhere(canTransmit, orElse: () => dataSource);
      }
      if (dataSourceMsg == s0) {
        dataSourceMsg =
            enabledSources.firstWhere(canTransmit, orElse: () => dataSourceMsg);
      }
      if (posTxExtra.contains(s0)) {
        posTxExtra = [...posTxExtra]..remove(s0);
      }
    }
    if (s0 == srcTnc || s0 == srcAudio) {
      _onClearIgateDedupe?.call();
      _onClearHeard?.call();
    }
    await _reconcileSources();
    persist();
    _notify();
    _updateNotification();
  }

  @override
  Future<void> toggleIcomLan(bool on) async {
    if (on) {
      final wasOther = audio.config.source != AudioSource.icomLan;
      audio.config.source = AudioSource.icomLan;
      await audio.save();
      if (!enabledSources.contains(srcAudio)) {
        await toggleSource(srcAudio, true);
      } else if (wasOther && (anyLinkUp || audio.connected)) {
        await audio.disconnect(manual: false);
        _setLinkUp(srcAudio, false);
        if (!userDisconnected) await _connectAudio();
      }
    } else {
      if (icomLanOn) {
        await toggleSource(srcAudio, false);
      }
    }
    persist();
    _notify();
    _updateNotification();
  }

  @override
  Future<void> toggleAudioDevice(bool on) async {
    if (on) {
      final wasOther = audio.config.source != AudioSource.device;
      audio.config.source = AudioSource.device;
      await audio.save();
      if (!enabledSources.contains(srcAudio)) {
        await toggleSource(srcAudio, true);
      } else if (wasOther && (anyLinkUp || audio.connected)) {
        await audio.disconnect(manual: false);
        _setLinkUp(srcAudio, false);
        if (!userDisconnected) await _connectAudio();
      }
    } else {
      if (audioDeviceOn) {
        await toggleSource(srcAudio, false);
      }
    }
    persist();
    _notify();
    _updateNotification();
  }

  @override
  Future<void> setTxIcomLan({bool forMsg = false}) async {
    final wasOther = audio.config.source != AudioSource.icomLan;
    audio.config.source = AudioSource.icomLan;
    await audio.save();
    if (!enabledSources.contains(srcAudio)) {
      await toggleSource(srcAudio, true);
    } else if (wasOther && (anyLinkUp || audio.connected)) {
      await audio.disconnect(manual: false);
      _setLinkUp(srcAudio, false);
      if (!userDisconnected) await _connectAudio();
    }
    if (forMsg) {
      setTxMsgSource(srcAudio);
    } else {
      setTxSource(srcAudio);
    }
    persist();
    _notify();
    _updateNotification();
  }

  @override
  Future<void> setTxAudioDevice({bool forMsg = false}) async {
    final wasOther = audio.config.source != AudioSource.device;
    audio.config.source = AudioSource.device;
    await audio.save();
    if (!enabledSources.contains(srcAudio)) {
      await toggleSource(srcAudio, true);
    } else if (wasOther && (anyLinkUp || audio.connected)) {
      await audio.disconnect(manual: false);
      _setLinkUp(srcAudio, false);
      if (!userDisconnected) await _connectAudio();
    }
    if (forMsg) {
      setTxMsgSource(srcAudio);
    } else {
      setTxSource(srcAudio);
    }
    persist();
    _notify();
    _updateNotification();
  }

  void ensureSourceEnabled(String src) {
    final s0 = normalizeSrc(src);
    if (enabledSources.contains(s0)) return;
    enabledSources.add(s0);
    _notePosTxLink(s0);
    _log(LogLevel.info, '连接', '${_sourceName(s0)} 已加入数据来源（设备页手动连接）');
    persist();
    _notify();
    _updateNotification();
  }

  @override
  void adoptDeviceLink(String src, bool up) {
    final s0 = normalizeSrc(src);
    if (!up) _onRfSessionEnded?.call(s0);
    if (up) ensureSourceEnabled(s0);
    _setLinkUp(s0, up);
    _notify();
    _updateNotification();
  }

  void adoptBoxLink(bool up) {
    _setLinkUp(srcBox, up);
    _notify();
  }

  void adoptK10Link(bool up) {
    if (up) stopK10Reconnect();
    if (!up) _onRfSessionEnded?.call(srcK10);
    _setLinkUp(srcK10, up);
    _notify();
    _updateNotification();
  }

  @override
  Future<String?> guardDeviceConnect(String src) async {
    final s0 = normalizeSrc(src);
    final wantId = _targetDeviceId(s0);
    if (s0 != srcBox &&
        wantId != null &&
        box.connected &&
        box.device?.id == wantId) {
      _log(
        LogLevel.info,
        '连接',
        '盒子正占用 ${box.device?.label}：已先断开盒子，把设备让给 '
            '${_sourceName(s0)}。',
      );
      await box.disconnect(manual: false);
      _setLinkUp(srcBox, false);
    }
    if (s0 != srcNmeaGps &&
        wantId != null &&
        nmeaGps.connected &&
        nmeaGps.device?.id == wantId) {
      _log(
        LogLevel.info,
        '连接',
        '外接 GPS 正占用 ${nmeaGps.device?.label}：已先断开它，把设备让给 '
            '${_sourceName(s0)}。',
      );
      await nmeaGps.disconnect(manual: false);
      _setLinkUp(srcNmeaGps, false);
    }
    if (s0 != srcK10 &&
        wantId != null &&
        k10.connected &&
        k10.device?.id == wantId) {
      _log(
        LogLevel.info,
        '连接',
        'K10 Pro 正占用 ${k10.device?.label}：已先断开它，把设备让给 '
            '${_sourceName(s0)}。',
      );
      await k10.disconnect(manual: false);
      _setLinkUp(srcK10, false);
    }
    if (s0 == srcK10) {
      final owner = deviceBoundBy(k10.device?.id);
      if (owner != null && owner != srcK10) {
        k10.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (s0 == srcBox) {
      final owner = deviceBoundBy(box.device?.id);
      if (owner != null && owner != srcBox) {
        box.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (s0 == srcNmeaGps) {
      final owner = deviceBoundBy(nmeaGps.device?.id);
      if (owner != null && owner != srcNmeaGps) {
        nmeaGps.lastError = 'device-in-use';
        return 'device-in-use';
      }
      return null;
    }
    if (!tncPkwdwplConflict) return null;
    if (s0 == srcTnc) {
      _log(
        LogLevel.warn,
        '连接',
        'TNC 与 PKWDWPL 绑定了同一台设备（${tnc.device?.label}）：'
            '已先断开 PKWDWPL，把设备让给 TNC（两条链路同时连会瓜分接收数据，'
            '表现为「能发不能收」）。',
      );
      await pkwdwpl.disconnect(manual: false);
      _setLinkUp(srcPkwdwpl, false);
      return null;
    }
    if (s0 == srcPkwdwpl) {
      pkwdwpl.lastError = 'device-in-use';
      return 'device-in-use';
    }
    return null;
  }

  @override
  String? deviceBoundBy(String? deviceId) {
    if (deviceId == null || deviceId.isEmpty) return null;
    if (tnc.device?.id == deviceId) return srcTnc;
    if (pkwdwpl.device?.id == deviceId) return srcPkwdwpl;
    if (nmeaGps.device?.id == deviceId) return srcNmeaGps;
    if (box.device?.id == deviceId) return srcBox;
    if (k10.device?.id == deviceId) return srcK10;
    return null;
  }

  @override
  bool get tncPkwdwplConflict {
    final a = tnc.device?.id;
    return a != null && a.isNotEmpty && a == pkwdwpl.device?.id;
  }

  @override
  bool takeOverDeviceBinding(String src, TncDevice? device) {
    if (device == null || device.id.isEmpty) return false;
    final s0 = normalizeSrc(src);
    final owner = deviceBoundBy(device.id);
    if (owner == null || owner == s0) return true;
    final radioPorts = (s0 == srcTnc && owner == srcPkwdwpl) ||
        (s0 == srcPkwdwpl && owner == srcTnc);
    final ownerBusy = owner == srcTnc ? tnc.connected : pkwdwpl.connected;
    if (!radioPorts || ownerBusy) return false;
    if (owner == srcTnc) {
      tnc.bind(null);
    } else {
      pkwdwpl.bind(null);
    }
    _log(
      LogLevel.info,
      '设备',
      '${_sourceName(owner)} 已断开：${device.label} 的绑定转给 '
          '${_sourceName(s0)}（无需手动解绑）',
    );
    _notify();
    return true;
  }

  void setTxSource(String src) {
    final s0 = normalizeSrc(src);
    if (!enabledSources.contains(s0) || dataSource == s0) return;
    if (!canTransmit(s0) || (s0 == srcK10 && !k10GlobalTxReady)) return;
    if (dataSource == srcK10 && s0 != srcK10) {
      _onClearK10Acks?.call();
      _onSetBeaconArmed?.call(false);
      _onSetBeaconEnabled?.call(false);
      k10WorkMode = K10WorkMode.custom;
    }
    dataSource = s0;
    _log(LogLevel.info, '连接', '发射来源切换为 ${_sourceName(s0)}');
    persist();
    _refreshConnected();
    _notify();
    _updateNotification();
  }

  @override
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
    _log(
      LogLevel.info,
      '连接',
      '位置/状态报文发射链路：${posTxTargets.map(_sourceName).join(' + ')}',
    );
    persist();
    _refreshConnected();
    _notify();
    _updateNotification();
  }

  @override
  void setTxMsgSource(String src) {
    final s0 = normalizeSrc(src);
    if (!enabledSources.contains(s0) || dataSourceMsg == s0) return;
    if (!canTransmit(s0) || (s0 == srcK10 && !k10GlobalTxReady)) return;
    if (dataSourceMsg == srcK10 || s0 == srcK10) {
      _onClearK10Acks?.call();
      _onClearPendingTx?.call();
      _onStopAllMsgResend?.call();
      k10WorkMode = K10WorkMode.custom;
    }
    dataSourceMsg = s0;
    _log(LogLevel.info, '连接', '消息发射来源切换为 ${_sourceName(s0)}');
    persist();
    _notify();
    _updateNotification();
  }

  @override
  List<Station> get myOtherSsidStations {
    final me = myFullCall.toUpperCase();
    final base = _baseCall(me);
    final stations = _getStations?.call() ?? const <Station>[];
    final list = stations
        .where((s) =>
            s.call.toUpperCase() != me &&
            _baseCall(s.call.toUpperCase()) == base)
        .toList()
      ..sort((a, b) => b.lastHeard.compareTo(a.lastHeard));
    return list.length > 12 ? list.sublist(0, 12) : list;
  }

  @override
  bool sendSsidCommand(String call, SsidCmd cmd) =>
      _onSendSsidCommand?.call(call, cmd) ?? false;


  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    _connPhase = phase;
    _connArg = arg;
    _connSeconds = seconds;
    _notify();
  }

  ConnPhase get connPhase => _connPhase;

  void refreshFilter() {
    final newFilter = _filterString;
    if (aprsIsOn && isUp(srcAprsIs) && aprs.connected && lastFilter != newFilter) {
      aprs.filter = newFilter;
      _log(LogLevel.info, '连接', '过滤规则变更，仅重连 APRS-IS: $newFilter');
      aprs.disconnect();
      _setLinkUp(srcAprsIs, false);
      unawaited(connectAprsIs());
    }
    if (acnConnected && acnLink.filter != newFilter) {
      _log(LogLevel.info, 'APRSNETCN', '过滤规则变更，重连: $newFilter');
      unawaited(reconnectAcn());
    }
  }

  void onChatGroupsChanged() {
    if (!connected) return;
    final newFilter = _filterString;
    if (lastFilter != newFilter) {
      aprs.filter = newFilter;
      _log(LogLevel.info, '连接', '群组变更，更新过滤器: $newFilter');
      unawaited(reconnect());
    }
  }

  @override
  String get connInfo {
    final l = _getL10n?.call() ?? L10nService.resolve('');
    switch (_connPhase) {
      case ConnPhase.idle:
        return l.connTapToConnect;
      case ConnPhase.connectingServer:
        return l.connConnectingTarget(_connArg);
      case ConnPhase.connectingTnc:
        return l.connectingToTnc(_connArg);
      case ConnPhase.connectingAudio:
        return l.connConnectingAudio(_connArg);
      case ConnPhase.connectingPkwdwpl:
        return l.connConnectingPkwdwpl(_connArg);
      case ConnPhase.online:
        return l.connOnline(_connArg);
      case ConnPhase.tncConnected:
        return l.connTncConnected(_connArg);
      case ConnPhase.audioConnected:
        return l.connAudioConnected(_connArg);
      case ConnPhase.pkwdwplConnected:
        return l.connPkwdwplConnected(_connArg);
      case ConnPhase.unverified:
        return l.connPasscodeInvalid;
      case ConnPhase.retryServer:
        return l.connRetry(_connSeconds);
      case ConnPhase.retryAudio:
        return _connArg.isEmpty
            ? l.connRetryAudio(_connSeconds)
            : l.connRetryAudioDetail(linkErrorText(l, _connArg), _connSeconds);
      case ConnPhase.retryTnc:
        return _connArg.isEmpty
            ? l.connRetryTnc(_connSeconds)
            : l.connRetryTncDetail(linkErrorText(l, _connArg), _connSeconds);
      case ConnPhase.linkLostServer:
        return l.connAutoReconnect(_connSeconds);
      case ConnPhase.linkLostTnc:
        return l.connTncLinkLost(_connSeconds);
      case ConnPhase.linkLostAudio:
        return l.connAudioLinkLost(_connSeconds);
      case ConnPhase.manual:
        return l.connManuallyDisconnected;
      case ConnPhase.positionSent:
        return l.connPositionSent(_connArg);
      case ConnPhase.positionSentTnc:
        return l.connTncPositionSent(_connArg);
      case ConnPhase.positionSentAudio:
        return l.connAudioPositionSent(_connArg);
      case ConnPhase.statusSent:
        return l.connStatusSent(_connArg);
      case ConnPhase.statusSentTnc:
        return l.connTncStatusSent(_connArg);
      case ConnPhase.statusSentAudio:
        return l.connAudioStatusSent(_connArg);
      case ConnPhase.demoBeacon:
        return l.connDemoBeacon;
    }
  }

  List<String> historyOf(InputHistory which) =>
      which == InputHistory.server ? serverHistory : packetSearchHistory;

  @override
  void rememberInput(InputHistory which, String value) {
    final v = value.trim();
    if (v.isEmpty) return;
    final list = historyOf(which);
    if (list.isNotEmpty && list.first == v) return;
    list.remove(v);
    list.insert(0, v);
    if (list.length > historyLimit) list.removeRange(historyLimit, list.length);
    persist();
    _notify();
  }

  @override
  void forgetInput(InputHistory which, String value) {
    if (!historyOf(which).remove(value)) return;
    persist();
    _notify();
  }

  @override
  void clearInputHistory(InputHistory which) {
    final list = historyOf(which);
    if (list.isEmpty) return;
    list.clear();
    persist();
    _notify();
  }

  @override
  void applyAprsServerConfig({
    required String server,
    required int port,
    required String passcode,
  }) {
    aprs.server = server;
    aprs.port = port;
    aprs.passcode = passcode;
    persist();
    notifyChanged();
  }


  @override
  bool get acnOn => enabledSources.contains(srcAcn);
  @override
  bool get acnConnected => isUp(srcAcn);
  @override
  bool get acnSyncing => _isAcnSyncing?.call() ?? false;
  @override
  AcnSyncResult? get acnLast => _getAcnLast?.call();
  @override
  bool get cloudSyncOn => _getCloudSyncOn?.call() ?? false;

  @override
  Future<void> fetchAcnInfo() async {
    if (acnServer.trim().isEmpty) return;
    try {
      final info = await acn.info();
      acnInfo = info;
      _notify();
    } catch (e) {
      _log(LogLevel.warn, 'APRSNETCN', '服务器信息没取到：$e');
    }
  }

  @override
  void setAcnOn(bool v) {
    if (acnOn == v) return;
    unawaited(toggleSource(srcAcn, v));
  }

  @override
  Future<void> reconnectAcn() async {
    if (!acnOn || _disposed) return;
    _setLinkUp(srcAcn, false);
    _acnAttempt = 0;
    _acnRetryAt = null;
    _cancelAcnRetryTimer();
    persist();
    acnLink.disconnect();
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_disposed || !acnOn) return;
    await _connectAcn();
  }

  @override
  void dropSyncSessionIfMoved(String oldServer, [int? oldPort]) =>
      _onDropSyncSessionIfMoved?.call(oldServer, oldPort);

  @override
  Future<AcnSyncResult> syncAcnStations() =>
      _onSyncAcnStations?.call() ??
      Future<AcnSyncResult>.value(
        const AcnSyncResult(added: 0, total: 0, error: 'not-configured'),
      );

  @override
  void applyAcnServerConfig({
    required String server,
    required int port,
    required String passcode,
  }) {
    acnServer = server;
    acnPort = port;
    acnPasscode = passcode;
    persist();
    notifyChanged();
  }

  void noteAcnServerLine(String line) {
    final rejected = _acnReject.firstMatch(line);
    if (rejected != null) {
      final why = rejected.group(1) ?? 'rejected';
      if (acnLogin == why) return;
      acnLogin = why;
      _log(LogLevel.warn, 'APRSNETCN', '被服务器拒绝：$why');
      _notify();
      return;
    }
    final m = _acnLogresp.firstMatch(line);
    if (m == null) return;
    final unverified = m.group(2)!.toLowerCase() == 'unverified';
    final value = unverified ? 'unverified' : '';
    if (acnLogin == value) return;
    acnLogin = value;
    _log(
      LogLevel.info,
      'APRSNETCN',
      unverified ? '登录未验证（只按 passcode 收报文）' : '登录已验证',
    );
    _notify();
  }


  @override
  int get tncMaxMsgLen => _tncMaxMsgLen;

  @override
  int get k10MessageByteLimit {
    final snapshot = k10.aprsSettings.lastSnapshot;
    if (snapshot == null) return _tncMaxMsgLen;
    try {
      final overhead =
          K10AprsTx.raw(snapshot.config, ':N0CALL   :{00000').bytes.length;
      return math.min(_tncMaxMsgLen, K10AprsTx.maxFrameLength - overhead);
    } on K10AprsInputError {
      return _tncMaxMsgLen;
    } on FormatException {
      return _tncMaxMsgLen;
    }
  }

  @override
  int get rfMaxFrame => usingK10
      ? K10AprsTx.maxFrameLength
      : (usingTnc ? tnc.config.maxFrame : audio.config.maxFrame);

  @override
  String? sendRawMsg(String raw, {void Function(bool)? onK10Result}) =>
      sendVia(dataSourceMsg, lineForLink(dataSourceMsg, raw),
          onK10Result: onK10Result);

  void sendRaw(String raw) {
    for (final src in posTxTargets) {
      if (sendVia(src, lineForLink(src, raw)) == null && src != srcK10) {
        bumpPacketsTx();
      }
    }
  }

  String? sendVia(String src, String raw, {void Function(bool)? onK10Result}) {
    if (!canTransmit(src)) {
      _log(LogLevel.warn, _sourceName(src), '该链路为只读，已拒绝发送：${_trunc(raw)}');
      return 'read-only';
    }
    if (src == srcK10) {
      if (!k10GlobalTxReady) return 'not-connected';
      final snapshot = k10.aprsSettings.lastSnapshot!;
      final colon = raw.indexOf(':');
      if (colon < 0 ||
          RfRelay.source(raw) != myFullCall.toUpperCase() ||
          raw.contains('\r') ||
          raw.contains('\n')) {
        return 'bad-format';
      }
      final info = raw.substring(colon + 1);
      if (info.isEmpty || info.startsWith('}')) return 'bad-format';
      if (info.startsWith(':')) {
        if (info.length < 11 ||
            info[10] != ':' ||
            utf8.encode(info.substring(11).split('{').first).length >
                tncMaxMsgLen) {
          return 'too-long';
        }
      }
      try {
        final packet = K10AprsTx.raw(snapshot.config, info);
        final position = RfRelay.position(packet.preview);
        final epoch = _rfEpoch;
        final future = k10.aprsSettings.scheduleTransmit(
          snapshot,
          packet.bytes,
          priority: position
              ? K10TxPriority.beacon
              : (info.startsWith(':')
                  ? K10TxPriority.message
                  : K10TxPriority.manual),
          lifetime: Duration(seconds: position ? 15 : 65),
          key: position ? 'beacon' : packet.preview,
          allowed: () =>
              k10GlobalTxReady &&
              _rfEpoch == epoch &&
              (position
                  ? dataSource == srcK10
                  : (dataSource == srcK10 || dataSourceMsg == srcK10)),
        );
        _onRecordRfRelay?.call('tx-queued');
        unawaited(future.then((_) {
          if (_disposed) return;
          onK10Result?.call(true);
          final l = _getL10n?.call() ?? L10nService.resolve('');
          _onNoteK10Tx?.call(
            packet.preview,
            kind: position
                ? 'position'
                : (info.startsWith(':') ? 'message' : 'status'),
            info: l.k10RfTxAccepted,
          );
          _onRecordRfRelay?.call('tx-accepted');
          if (position) _onBumpBeaconsSent?.call();
        }).catchError((Object error) {
          if (_disposed) return;
          onK10Result?.call(false);
          _onRecordRfRelay?.call('tx-error');
          final l = _getL10n?.call() ?? L10nService.resolve('');
          _log(LogLevel.warn, 'K10', '${l.k10RfTxUnconfirmed}: $error');
        }));
        return null;
      } on K10AprsFailure catch (error) {
        _log(LogLevel.warn, 'K10', 'TX: ${error.name}');
        return error == K10AprsFailure.busy ? 'busy' : 'send-failed';
      } on K10AprsInputError {
        return 'bad-format';
      } on FormatException {
        return 'too-long';
      }
    }
    if (src == srcTnc) {
      final err = tnc.sendTnc2(raw);
      if (err != null) {
        _log(LogLevel.warn, 'TNC', '发送失败（$err）：${_trunc(raw)}');
      } else {
        _onNoteRfTx?.call(raw);
      }
      return err;
    }
    if (src == srcAudio) {
      final err = audio.sendTnc2(raw);
      if (err != null) {
        _log(LogLevel.warn, '音频', '发送失败（$err）：${_trunc(raw)}');
      } else {
        _onNoteRfTx?.call(raw);
      }
      return err;
    }
    if (src == srcAcn) {
      if (!acnConnected || !acnLink.connected) {
        _log(LogLevel.warn, 'APRSNETCN', '链路没在线，这条没有发：${_trunc(raw)}');
        return 'not-connected';
      }
      final ok = acnLink.send(raw);
      if (!ok) {
        _log(LogLevel.warn, 'APRSNETCN', '发送失败：${_trunc(raw)}');
        return 'send-failed';
      }
      return null;
    }
    if (!_sendAprs(raw)) return 'send-failed';
    return null;
  }

  @override
  void markTx() {
    lastTx = DateTime.now();
  }

  @override
  void bumpPacketsTx() => _onBumpPacketsTx?.call();

  @override
  void pushPacket(Packet packet) => _onPushPacket?.call(packet);

  @override
  void bumpAchievement(String key) => _onBumpAchievement?.call(key);

  @override
  void clearPackets() => _onClearPackets?.call();

  String? get activeRfSource =>
      usingRf ? (tncOn ? srcTnc : (audioOn ? srcAudio : null)) : null;
  String get destHeader => _destHeader;
  bool get connConnected => _connPhase == ConnPhase.online;
  void setConnUnverified() => setConnStatus(ConnPhase.unverified);
  bool permanentlyDown(String src) => _permanentlyDown(src);
  bool get connectingAll => _connectingAll;
  bool sendAprs(String raw) => _sendAprs(raw);
  void setLinkUp(String src, bool up) => _setLinkUp(src, up);
  void refreshConnected() => _refreshConnected();
  String sourceName(String s) => _sourceName(s);

  String get _destHeader {
    final p = txPath;
    final comma = p.indexOf(',');
    return comma < 0 ? p : p.substring(0, comma);
  }

  @override
  String sendStatus() {
    var text = aprsStatusText.trim();
    if (text.isEmpty) {
      text = _defaultStatusText;
    }
    if (text.length > statusMaxLen) {
      text = text.substring(0, statusMaxLen);
    }
    text = text.replaceAll(_lineBreaksRe, ' ').trim();
    final raw = '$myFullCall>$_destHeader:>$text';
    if (usingK10) {
      sendVia(srcK10, raw);
      return raw;
    }
    pushPacket(Packet(
      raw,
      myFullCall,
      'APRS',
      'status',
      DateTime.now(),
      source: dataSource,
      info: text,
    ));
    sendRaw(raw);
    lastTx = DateTime.now();
    _log(LogLevel.info, '状态', '已发出状态报文：${_trunc(text)}');
    setConnStatus(
      usingTnc
          ? ConnPhase.statusSentTnc
          : (usingAudio ? ConnPhase.statusSentAudio : ConnPhase.statusSent),
      arg: myCall,
    );
    _notify();
    _updateNotification();
    return raw;
  }

  String? validateTnc2(String raw) {
    final line = raw.trim();
    if (line.isEmpty) return 'bad-format';
    final gt = line.indexOf('>');
    if (gt <= 0) return 'bad-format';
    final rest = line.substring(gt + 1);
    final colon = rest.indexOf(':');
    if (colon < 0) return 'bad-format';
    if (rest.substring(0, colon).trim().isEmpty) return 'bad-format';
    return null;
  }

  @override
  String? sendPacket(String raw) {
    final line = raw.trim();
    final bad = validateTnc2(line);
    if (bad != null) {
      _log(
        LogLevel.warn,
        '发送',
        '手动注入被拒绝（格式应为 SRC>DEST,PATH:info）：${_trunc(line)}',
      );
      return bad;
    }
    if (usingRf && line.toUpperCase().contains('TCPIP')) {
      _log(LogLevel.warn, '发送', '报文含 TCPIP*：射频上会被自动剔除（那是 APRS-IS 的路径）');
    }
    if (!connected) {
      _log(
        LogLevel.warn,
        '发送',
        '未连接（${_sourceName(dataSource)}），未发送：${_trunc(line)}',
      );
      return 'not-connected';
    }
    if (usingK10) return sendVia(srcK10, line);
    final src = line.substring(0, line.indexOf('>')).trim();
    pushPacket(
      Packet(
        line,
        src.isEmpty ? myCall : src,
        'APRS',
        'unknown',
        DateTime.now(),
        info: line,
      ),
    );
    final err = sendVia(dataSource, line);
    if (err == null) {
      bumpPacketsTx();
      lastTx = DateTime.now();
      _log(LogLevel.info, '发送', '手动注入已发出：${_trunc(line)}');
    } else {
      _log(LogLevel.warn, '发送', '手动注入发送失败（$err）：${_trunc(line)}');
    }
    _notify();
    return err;
  }

  @override
  String injectRawPacket(String raw) {
    if (raw.trim().isEmpty) return '输入为空';
    try {
      final hdr = StationCoordinator.unwrapThirdParty(
        StationCoordinator.splitTnc2Header(raw),
      );
      if (hdr.src.isEmpty) {
        pushPacket(
          Packet(
            raw.trim(),
            '?',
            'APRS',
            'unknown',
            DateTime.now(),
            source: 'local',
            info: raw.trim(),
          ),
        );
        _notify();
        return '格式异常：缺少 > 或 :';
      }
      final src = hdr.src;
      final body = hdr.body;
      final toCall = hdr.toCall;
      if (body.startsWith('!') ||
          body.startsWith('=') ||
          body.startsWith('/') ||
          body.startsWith('@') ||
          body.startsWith("'") ||
          body.startsWith('`')) {
        final p = parseAprsPosition(body, dest: toCall);
        if (p != null) {
          _onUpsertStation?.call(src, p, raw: raw, toCall: toCall);
          pushPacket(
            Packet(
              raw.trim(),
              src,
              'APRS',
              'position',
              DateTime.now(),
              info: '${p.lat.toStringAsFixed(4)}, ${p.lng.toStringAsFixed(4)}'
                  ' · ${maidenhead(p.lat, p.lng)}',
            ),
          );
          _notify();
          return '已解析台站 $src：'
              '${p.lat.toStringAsFixed(5)}, ${p.lng.toStringAsFixed(5)}'
              ' 网格 ${maidenhead(p.lat, p.lng)}';
        }
      }
      final type = StationCoordinator.packetType(body);
      var info = body;
      if (body.startsWith(':')) {
        final parsed = _onParseIncomingMessage?.call(src, body);
        if (parsed != null) info = parsed.$1;
      }
      if (hdr.relay.isNotEmpty) info = '$info  ·  [转递 ${hdr.relay}]';
      pushPacket(
        Packet(
          raw.trim(),
          src,
          'APRS',
          type,
          DateTime.now(),
          source: 'local',
          info: info,
        ),
      );
      _notify();
      return '已加入数据包（$src · $type）';
    } catch (e) {
      return '解析异常：$e';
    }
  }


  @override
  Future<void> reconnect() async {
    userDisconnected = false;
    _reconnectTimer?.cancel();
    lastFilter = '';
    if (audioOn) {
      await audio.restart();
      _setLinkUp(srcAudio, audio.connected);
      if (audio.connected) {
        setConnStatus(ConnPhase.audioConnected,
            arg: '${audio.config.afsk.sampleRate}Hz');
      }
    }
    if (tncOn) {
      await tnc.restart();
      _setLinkUp(srcTnc, tnc.connected);
      if (tnc.connected) {
        setConnStatus(ConnPhase.tncConnected, arg: tnc.device?.label ?? '');
      }
    }
    if (pkwdwplOn) {
      await pkwdwpl.restart();
      _setLinkUp(srcPkwdwpl, pkwdwpl.connected);
    }
    if (nmeaGpsOn) {
      await nmeaGps.restart();
      _setLinkUp(srcNmeaGps, nmeaGps.connected);
    }
    if (boxOn) {
      await box.restart();
      _setLinkUp(srcBox, box.connected);
    }
    if (k10On) {
      await k10.restart();
      _setLinkUp(srcK10, k10.connected);
    }
    if (!aprsIsOn) {
      _notify();
      _updateNotification();
      return;
    }
    aprs.disconnect();
    connected = false;
    _notify();
    _updateNotification();
    await connectAll();
  }

  @override
  Future<void> toggleConnect() async {
    if (anyLinkUp) {
      plannedLinkChange(disconnecting: true);
      _reconnectAttempt = 0;
      k10.stopAutoBeacon();
      _reconnectTimer?.cancel();
      if (aprsIsOn) aprs.disconnect();
      if (acnOn || isUp(srcAcn)) _dropAcn();
      if (tncOn || isUp(srcTnc)) await tnc.disconnect();
      if (audioOn || isUp(srcAudio)) await audio.disconnect();
      if (pkwdwplOn || isUp(srcPkwdwpl)) await pkwdwpl.disconnect();
      _linkUp.clear();
      _refreshConnected();
      setConnStatus(ConnPhase.manual);
      _notify();
      _updateNotification();
      return;
    }
    if (!_dataNoticeAccepted) {
      _onRequestDataNotice?.call();
      return;
    }
    if (connectBlockedNoServer) {
      markConnectNoServer();
      return;
    }
    plannedLinkChange(disconnecting: false);
    await connectAll();
  }

  Future<void> connectAll({bool autoRetry = false}) async {
    if (_connectingAll) return;
    _connectingAll = true;
    try {
      if (aprsIsOn && !isUp(srcAprsIs)) await connectAprsIs();
      if (acnOn && !acnConnected) await _connectAcn();
      if (tncOn && !isUp(srcTnc)) await _connectTnc();
      if (audioOn && !isUp(srcAudio)) await _connectAudio();
      if (pkwdwplOn && !isUp(srcPkwdwpl)) await _connectPkwdwpl();
      if (nmeaGpsOn && !isUp(srcNmeaGps)) await _connectNmeaGps();
      if (boxOn && !box.connected) await _connectBox();
      if (!autoRetry && k10On && !k10.connected) await _connectK10();
    } finally {
      _connectingAll = false;
    }
  }

  Future<void> connectAprsIs() async {
    if (isUp(srcAprsIs)) return;
    if (connecting) return;
    connecting = true;
    setConnStatus(ConnPhase.connectingServer, arg: '${aprs.server}:${aprs.port}');
    _log(LogLevel.info, '连接', '正在连接 ${aprs.server}:${aprs.port}…');
    _notify();
    _updateNotification();
    aprs.callsign = myFullCall;
    aprs.filter = _filterString;
    final markText = await installMarkPreview();
    igateIsVerified = false;
    final ok = await aprs.connect();
    connecting = false;
    _setLinkUp(srcAprsIs, ok);
    if (ok) {
      userDisconnected = false;
      _reconnectAttempt = 0;
      passcodeInvalid = false;
      lastTx = DateTime.now();
      lastFilter = aprs.filter;
      setConnStatus(ConnPhase.online, arg: myCall);
      _log(LogLevel.info, '连接', '已连接 · $myCall 在线 (过滤: $_filterString)');
      if (markText != null &&
          _sendAprs('$myFullCall>APALOC,TCPIP*:>$markText')) {
        commitInstallMark(markText);
      }
      _sendAprs(_defaultStatusFrame());
      _onFlushPendingTx?.call();
      final customFrame = _customStatusFrame();
      if (customFrame != null) _customStatusLost = !_sendAprs(customFrame);
    } else {
      final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
      setConnStatus(ConnPhase.retryServer, seconds: backoff);
      _log(LogLevel.error, '连接', '连接失败，$backoff 秒后自动重试');
    }
    _notify();
    _updateNotification();
    scheduleReconnectIfNeeded();
  }

  Future<void> _connectAcn() async {
    if (kIsWeb) return;
    if (!acnOn || acnConnected || _acnConnecting || _disposed) return;
    if (userDisconnected) return;
    final host = acnServer.trim();
    if (host.isEmpty || acnPort <= 0) {
      if (!_acnConfWarned) {
        _acnConfWarned = true;
        _log(LogLevel.error, 'APRSNETCN', '没有填服务器地址，先填好再连');
        _notify();
      }
      return;
    }
    _acnConfWarned = false;
    _acnConnecting = true;
    acnLogin = null;
    _log(LogLevel.info, 'APRSNETCN', '正在连接 $host:$acnPort…');
    _notify();
    acnLink.server = host;
    acnLink.port = acnPort;
    acnLink.callsign = myFullCall;
    acnLink.passcode =
        acnPasscode.trim().isEmpty ? aprs.passcode : acnPasscode.trim();
    acnLink.account = acnAccount.trim();
    acnLink.password = acnPassword;
    acnLink.filter = _filterString;
    final markText = await installMarkPreview();
    final ok = await acnLink.connect();
    _acnConnecting = false;
    _setLinkUp(srcAcn, ok);
    if (ok) {
      _acnAttempt = 0;
      _acnRetryAt = null;
      _cancelAcnRetryTimer();
      _log(LogLevel.info, 'APRSNETCN', '第二条链路已连接');
      if (markText != null &&
          acnLink.send('$myFullCall>APALOC,TCPIP*:>$markText')) {
        commitInstallMark(markText);
      }
    } else {
      _log(LogLevel.error, 'APRSNETCN', '连接失败，稍后重试');
      _scheduleAcnRetry();
    }
    _notify();
  }

  void _scheduleAcnRetry() {
    if (!acnOn || userDisconnected || _disposed) return;
    final backoff = [8, 16, 32, 60][_acnAttempt.clamp(0, 3)];
    _acnAttempt++;
    _acnRetryAt = _clock.now().add(Duration(seconds: backoff));
    _armAcnRetryTimer();
  }

  void _dropAcn() {
    _setLinkUp(srcAcn, false);
    acnLogin = null;
    _acnRetryAt = null;
    _acnAttempt = 0;
    _cancelAcnRetryTimer();
    acnLink.disconnect();
  }

  Future<void> _connectTnc() async {
    if (tncPkwdwplConflict) {
      _log(
        LogLevel.warn,
        '连接',
        'TNC 与 PKWDWPL 绑定了同一台设备（${tnc.device?.label}）：'
            '已先断开 PKWDWPL，把设备让给 TNC（两条链路同时连会瓜分接收数据，'
            '表现为「能发不能收」）。',
      );
      await pkwdwpl.disconnect(manual: false);
      _setLinkUp(srcPkwdwpl, false);
    }
    connecting = true;
    final name = tnc.device?.label ?? '未绑定设备';
    setConnStatus(ConnPhase.connectingTnc, arg: name);
    _log(LogLevel.info, '连接', '正在连接 TNC：$name');
    _notify();
    _updateNotification();
    final ok = await tnc.connect();
    connecting = false;
    _setLinkUp(srcTnc, ok);
    if (ok) {
      userDisconnected = false;
      _reconnectAttempt = 0;
      passcodeInvalid = false;
      lastTx = DateTime.now();
      setConnStatus(ConnPhase.tncConnected, arg: name);
      _log(LogLevel.info, '连接', 'TNC 已连接 · $name（KISS 参数已下发）');
      _onFlushPendingTx?.call();
      if (_beaconEnabled && !tnc.config.rfBeacon) {
        _log(
          LogLevel.warn,
          '信标',
          'TNC 模式下射频信标开关未打开，不会自动发射位置（可在设备页开启）',
        );
      }
    } else {
      final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
      setConnStatus(ConnPhase.retryTnc, arg: tnc.lastError, seconds: backoff);
      _log(
        LogLevel.error,
        '连接',
        'TNC 连接失败（${tnc.lastError}），$backoff 秒后自动重试',
      );
    }
    _notify();
    _updateNotification();
    scheduleReconnectIfNeeded();
  }

  Future<void> _connectAudio() async {
    final isIcom = audio.config.source == AudioSource.icomLan;
    final radioName = audio.config.icomLan.model.id;
    connecting = true;
    setConnStatus(ConnPhase.connectingAudio,
        arg: isIcom ? '$radioName 直连' : audio.backendName);
    _log(
      LogLevel.info,
      '连接',
      isIcom
          ? '正在连接 $radioName 电台（${audio.config.icomLan.host.isNotEmpty ? audio.config.icomLan.host : "未配IP"}）…'
          : '正在打开音频采集（${audio.backendName}）…',
    );
    _notify();
    _updateNotification();
    final ok = await audio.connect();
    connecting = false;
    _setLinkUp(srcAudio, ok);
    if (ok) {
      userDisconnected = false;
      _reconnectAttempt = 0;
      passcodeInvalid = false;
      lastTx = DateTime.now();
      final rate = audio.config.afsk.sampleRate;
      setConnStatus(ConnPhase.audioConnected,
          arg: isIcom ? '$radioName 直连' : '${rate}Hz');
      _log(
        LogLevel.info,
        '连接',
        isIcom
            ? '$radioName 直连链路已建立（${audio.config.icomLan.host}:${audio.config.icomLan.controlPort}）'
            : '音频链路已建立 · AFSK 1200 @${rate}Hz（${audio.backendName}）',
      );
      _onFlushPendingTx?.call();
      if (_beaconEnabled && !audio.config.rfBeacon) {
        _log(
          LogLevel.warn,
          '信标',
          '${isIcom ? radioName : "音频"}模式下射频信标开关未打开，不会自动发射位置（可在设备页开启）',
        );
      }
    } else {
      final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
      setConnStatus(ConnPhase.retryAudio,
          arg: audio.lastError, seconds: backoff);
      _log(
        LogLevel.error,
        '连接',
        isIcom
            ? '$radioName 连接失败（${audio.lastError}），$backoff 秒后自动重试'
            : '音频链路打开失败（${audio.lastError}），$backoff 秒后自动重试',
      );
    }
    _notify();
    _updateNotification();
    scheduleReconnectIfNeeded();
  }

  Future<void> _connectBox() async {
    if (box.connected) return;
    final conflict = await guardDeviceConnect(srcBox);
    if (conflict != null) {
      box.lastError = conflict;
      _log(LogLevel.warn, '盒子', '设备被别的链路占用，盒子暂不连接。');
      return;
    }
    final ok = await box.connect();
    _setLinkUp(srcBox, ok);
    if (ok) {
      _log(LogLevel.info, '盒子', '已连接 ${box.device?.label ?? ''}');
    }
  }

  Future<void> _connectK10({bool Function()? allowed}) async {
    if (k10.connected || k10.connecting) return;
    final conflict = await guardDeviceConnect(srcK10);
    if (_disposed || allowed?.call() == false) return;
    if (conflict != null) {
      k10.lastError = conflict;
      k10.lastDetail = conflict;
      _setLinkUp(srcK10, false);
      _log(LogLevel.warn, 'K10', '设备被其它链路占用，暂时不连接 K10 Pro');
      return;
    }
    final ok = await k10.connect();
    if (_disposed) return;
    _setLinkUp(srcK10, ok);
    if (ok) {
      _log(LogLevel.info, 'K10', '已连接 ${k10.device?.label ?? ''}，只读接收 APRS');
    } else {
      _log(LogLevel.warn, 'K10', '连接失败：${k10.lastError}');
    }
    _notify();
  }

  Future<void> _connectPkwdwpl() async {
    if (tncPkwdwplConflict) {
      pkwdwpl.lastError = 'device-in-use';
      pkwdwpl.lastDetail = 'device-in-use';
      _setLinkUp(srcPkwdwpl, false);
      _log(
        LogLevel.warn,
        '连接',
        '航点链路与 TNC 绑定了同一台设备（${tnc.device?.label}），已拒绝连接：'
            '两条链路同时连会互相抢走接收数据（发送正常、收不到报文）。'
            '请到设备页给航点链路换一台设备。',
      );
      _notify();
      _updateNotification();
      return;
    }
    connecting = true;
    final name = pkwdwpl.device?.label ?? '未绑定设备';
    setConnStatus(ConnPhase.connectingPkwdwpl, arg: name);
    _log(LogLevel.info, '连接', '正在连接航点链路：$name');
    _notify();
    _updateNotification();
    final ok = await pkwdwpl.connect();
    connecting = false;
    _setLinkUp(srcPkwdwpl, ok);
    if (ok) {
      userDisconnected = false;
      _reconnectAttempt = 0;
      setConnStatus(ConnPhase.pkwdwplConnected, arg: name);
      _log(LogLevel.info, '连接', '航点链路已建立 · $name（只收不发）');
    } else {
      _log(
        LogLevel.error,
        '连接',
        '航点连接失败（${pkwdwpl.lastError}），稍后自动重试',
      );
    }
    _notify();
    _updateNotification();
    scheduleReconnectIfNeeded();
  }

  Future<void> _connectNmeaGps() async {
    if (nmeaGps.connected) return;
    final owner = deviceBoundBy(nmeaGps.device?.id);
    if (owner != null && owner != srcNmeaGps) {
      nmeaGps.lastError = 'device-in-use';
      nmeaGps.lastDetail = 'device-in-use';
      _setLinkUp(srcNmeaGps, false);
      _log(
        LogLevel.warn,
        '连接',
        '${nmeaGps.device?.label} 正被 ${_sourceName(owner)} 占用，'
            '外接 GPS 暂不连接（两条链路同时连会互相抢走接收数据）。',
      );
      _notify();
      _updateNotification();
      return;
    }
    connecting = true;
    final name = nmeaGps.device?.label ?? '未绑定设备';
    _log(LogLevel.info, '连接', '正在连接外接 GPS：$name');
    _notify();
    _updateNotification();
    final ok = await nmeaGps.connect();
    connecting = false;
    _setLinkUp(srcNmeaGps, ok);
    if (ok) {
      _log(LogLevel.info, '连接', '外接 GPS 链路已建立 · $name（只收定位）');
    } else {
      _log(
        LogLevel.error,
        '连接',
        '外接 GPS 连接失败（${nmeaGps.lastError}），稍后自动重试',
      );
    }
    _notify();
    _updateNotification();
    scheduleReconnectIfNeeded();
  }

  Future<void> _reconcileSources() async {
    final wasActive = anyLinkUp || _connectingAll;
    if (!aprsIsOn && isUp(srcAprsIs)) {
      aprs.disconnect();
      _setLinkUp(srcAprsIs, false);
    }
    if (!tncOn && isUp(srcTnc)) await tnc.disconnect(manual: false);
    if (!audioOn && isUp(srcAudio)) await audio.disconnect(manual: false);
    if (!pkwdwplOn && isUp(srcPkwdwpl)) {
      await pkwdwpl.disconnect(manual: false);
    }
    if (!nmeaGpsOn && isUp(srcNmeaGps)) {
      await nmeaGps.disconnect(manual: false);
    }
    if (!k10On && isUp(srcK10)) {
      await k10.disconnect(manual: false);
    }
    if (!acnOn && isUp(srcAcn)) _dropAcn();
    _setLinkUp(srcTnc, tnc.connected);
    _setLinkUp(srcAudio, audio.connected);
    _setLinkUp(srcPkwdwpl, pkwdwpl.connected);
    _setLinkUp(srcNmeaGps, nmeaGps.connected);
    _setLinkUp(srcK10, k10.connected);
    if (wasActive && !userDisconnected) await connectAll();
  }

  void _refreshConnected() {
    final sourceStale = !enabledSources.contains(dataSource) ||
        (dataSource == srcAprsIs && !aprsIsOn);
    if (dataSource != srcK10 && !isUp(dataSource) && sourceStale) {
      final alt = _firstUpTxSource(exclude: dataSource);
      if (alt != null) dataSource = alt;
    }
    final msgStale = !enabledSources.contains(dataSourceMsg) ||
        (dataSourceMsg == srcAprsIs && !aprsIsOn);
    if (dataSourceMsg != srcK10 && !isUp(dataSourceMsg) && msgStale) {
      final alt = _firstUpTxSource(exclude: dataSourceMsg);
      if (alt != null) dataSourceMsg = alt;
    }
    connected = dataSource == srcK10 ? k10GlobalTxReady : isUp(dataSource);
    linkSignal.emit();
  }

  String? _firstUpTxSource({required String exclude}) {
    for (final s in enabledSources) {
      if (s == exclude || s == srcK10 || !canTransmit(s) || !isUp(s)) continue;
      return s;
    }
    return null;
  }

  void plannedLinkChange({required bool disconnecting}) {
    userDisconnected = disconnecting;
    _onSetBeaconArmed?.call(false);
    if (disconnecting) {
      stopK10Reconnect();
      _onClearRfSession?.call();
    }
  }

  void _setLinkUp(String src, bool up) {
    if (src == srcAprsIs && !up) igateIsVerified = false;
    if (!up) _onRfSessionEnded?.call(src);
    final wasConnected = connected;
    _linkUp[src] = up;
    _refreshConnected();
    if (connected != wasConnected) _notify();
  }

  void debugSetLinkUp(String src, bool up) => _setLinkUp(src, up);

  bool blockedByConflict(String src) =>
      normalizeSrc(src) == srcPkwdwpl && tncPkwdwplConflict;

  bool _permanentlyDown(String src) {
    switch (normalizeSrc(src)) {
      case srcTnc:
        return tnc.device == null ||
            tnc.lastError == TncStatus.noDevice ||
            tnc.lastError == TncStatus.unsupported;
      case srcAudio:
        return audio.lastError == 'unsupported';
      case srcPkwdwpl:
        return blockedByConflict(srcPkwdwpl) ||
            pkwdwpl.device == null ||
            pkwdwpl.lastError == 'no-device' ||
            pkwdwpl.lastError == 'unsupported' ||
            pkwdwpl.lastError == 'device-in-use';
      case srcBox:
        return box.device == null ||
            box.lastError == BoxStatus.noDevice ||
            box.lastError == BoxStatus.unsupported ||
            box.lastError == 'device-in-use';
      case srcNmeaGps:
        return nmeaGps.device == null ||
            nmeaGps.lastError == NmeaGpsStatus.noDevice ||
            nmeaGps.lastError == NmeaGpsStatus.unsupported ||
            nmeaGps.lastError == 'device-in-use';
      case srcK10:
        return k10.device == null ||
            k10.lastError == K10Status.noDevice ||
            k10.lastError == K10Status.unsupported ||
            k10.lastError == 'device-in-use';
      default:
        return false;
    }
  }

  bool get _allExpectedLinksUp {
    if (boxOn && !box.connected && !_permanentlyDown(srcBox)) return false;
    return enabledSources.where((s) => s != srcK10).every(
        (s) => isUp(s) || blockedByConflict(s) || _permanentlyDown(s));
  }

  void scheduleReconnectIfNeeded() {
    if (_disposed || userDisconnected) return;
    if (_allExpectedLinksUp) return;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed || _resetting) return;
    _reconnectTimer?.cancel();
    final backoff = [8, 16, 32, 60][_reconnectAttempt.clamp(0, 3)];
    _reconnectAttempt++;
    _reconnectTimer = _timers.once(Duration(seconds: backoff), () {
      if (_disposed || userDisconnected) return;
      if (_allExpectedLinksUp) return;
      connectAll(autoRetry: true);
    });
  }

  bool get _canRetryK10 =>
      !_disposed &&
      !_resetting &&
      !userDisconnected &&
      k10On &&
      k10.config.autoReconnect &&
      !k10.connected &&
      !_permanentlyDown(srcK10);

  void stopK10Reconnect() {
    _k10ReconnectTimer?.cancel();
    _k10ReconnectTimer = null;
    _k10ReconnectWindow?.cancel();
    _k10ReconnectWindow = null;
  }

  void _startK10Reconnect() {
    if (!_canRetryK10 || _k10ReconnectWindow != null) return;
    final device = k10.device;
    final window = _timers.once(const Duration(minutes: 2), stopK10Reconnect);
    _k10ReconnectWindow = window;

    bool eligible() =>
        identical(_k10ReconnectWindow, window) &&
        _canRetryK10 &&
        identical(k10.device, device);

    void schedule(int attempt) {
      if (!identical(_k10ReconnectWindow, window)) return;
      if (!eligible()) {
        stopK10Reconnect();
        return;
      }
      final seconds = [8, 16, 32][attempt.clamp(0, 2)];
      _k10ReconnectTimer = _timers.once(Duration(seconds: seconds), () async {
        if (eligible() && !_connectingAll && !k10.connecting) {
          try {
            await _connectK10(allowed: eligible);
          } catch (error) {
            if (eligible()) _log(LogLevel.warn, 'K10', '重连失败：$error');
          }
        }
        schedule(attempt + 1);
      });
    }

    schedule(0);
  }


  bool _sendAprs(String raw) {
    final ok = aprs.send(raw);
    if (!ok) {
      _log(LogLevel.warn, '连接', 'APRS-IS 没有发出：${_trunc(raw)}');
    }
    return ok;
  }

  String _defaultStatusFrame() =>
      '$myFullCall>$apalocToCall,TCPIP*:>$_defaultStatusText';

  String? _customStatusFrame() {
    final custom = aprsStatusText.trim();
    if (custom.isEmpty) return null;
    var txt = custom.replaceAll(_lineBreaksRe, ' ').trim();
    if (txt.length > statusMaxLen) txt = txt.substring(0, statusMaxLen);
    return '$myFullCall>$_destHeader:>$txt';
  }

  Future<String?> installMarkPreview() async {
    if (_installMarkSent) return null;
    final mark = InstallMark.of(await Blacklist.deviceId());
    if (mark == null) return null;
    return InstallMark.text('APRSlocus', mark, max: statusMaxLen);
  }

  bool commitInstallMark(String text) {
    if (_installMarkSent) return false;
    _onMarkInstallSent?.call();
    _log(LogLevel.info, '连接', '首次上线：单独发一帧注册帧 $text');
    return true;
  }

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

  String? _targetDeviceId(String src) {
    switch (src) {
      case srcTnc:
        return tnc.device?.id;
      case srcPkwdwpl:
        return pkwdwpl.device?.id;
      case srcNmeaGps:
        return nmeaGps.device?.id;
      case srcBox:
        return box.device?.id;
      case srcK10:
        return k10.device?.id;
      default:
        return null;
    }
  }

  String _sourceName(String s) => s == srcTnc
      ? 'TNC（电台）'
      : (s == srcAudio
          ? '音频（声卡）'
          : (s == srcAcn
              ? 'APRSNETCN'
              : (s == srcPkwdwpl
                  ? 'PKWDWPL（Kenwood）'
                  : (s == srcNmeaGps
                      ? '外接 GPS（蓝牙）'
                      : (s == srcK10 ? '泉盛 K10 Pro（BLE）' : 'APRS-IS')))));

  String? _trunc(String? c) {
    if (c == null) return null;
    return c.length > 60 ? '${c.substring(0, 57)}…' : c;
  }

  static String _baseCall(String call) =>
      call.toUpperCase().replaceAll(_baseSuffixRe, '');


  @override
  Set<String> get prefKeys => const {
        'packetSearchHistory',
        'serverHistory',
        'server',
        'port',
        'aprsAccount',
        'acnOn',
        'acnServer',
        'acnPort',
        'acnHttpPort',
        'acnAccount',
        'dataSource',
        'dataSourceMsg',
        'enabledSources',
        'posTxExtra',
        'advChannels',
      };

  @override
  Future<void> load(PreferencesDao p) async {
    try {
      final ps = p.getStringList('packetSearchHistory');
      if (ps != null) {
        packetSearchHistory
          ..clear()
          ..addAll(ps);
      }
    } catch (_) {}
    try {
      final sh = p.getStringList('serverHistory');
      if (sh != null) {
        serverHistory
          ..clear()
          ..addAll(sh);
      }
    } catch (_) {}
    aprs.server = p.getString('server') ?? aprs.server;
    aprs.port = p.getInt('port') ?? aprs.port;
    aprs.passcode =
        await _credentials.read(CredentialKeys.passcode) ?? aprs.passcode;
    aprs.account = p.getString('aprsAccount') ?? aprs.account;
    aprs.password =
        await _credentials.read(CredentialKeys.aprsPassword) ?? aprs.password;
    final legacyAcnOn = p.getBool('acnOn') ?? false;
    acnServer = p.getString('acnServer') ?? acnServer;
    acnPort = p.getInt('acnPort') ?? acnPort;
    final httpPort = p.getInt('acnHttpPort') ?? acnHttpPort;
    if (httpPort > 0 && httpPort <= 65535) acnHttpPort = httpPort;
    acnPasscode =
        await _credentials.read(CredentialKeys.acnPasscode) ?? acnPasscode;
    acnAccount = p.getString('acnAccount') ??
        (aprs.server.trim() == kAcnServerHost ? aprs.account : '');
    acnPassword = await _credentials.read(CredentialKeys.acnPassword) ??
        (aprs.server.trim() == kAcnServerHost ? aprs.password : '');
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
    if (savedSrcs != null && savedSrcs.isNotEmpty) {
      for (final v in savedSrcs) {
        final n = normalizeSrc(v);
        if (n != srcK10) enabledSources.add(n);
      }
    } else {
      enabledSources.add(dataSource);
    }
    if (legacyAcnOn) enabledSources.add(srcAcn);
    if (enabledSources.isEmpty) enabledSources.add(srcAprsIs);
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
        .where((s) =>
            s != dataSource && enabledSources.contains(s) && canTransmit(s))
        .toSet()
        .toList();
    advChannels = p.getBool('advChannels') ?? advChannels;
    await tnc.load();
    await audio.load();
    await pkwdwpl.load();
    await nmeaGps.load();
    await box.load();
    await k10.load();
  }

  @override
  Future<void> save(PrefWriteCache w) async {
    await w.setStringList('packetSearchHistory', packetSearchHistory);
    await w.setStringList('serverHistory', serverHistory);
    await w.setString('server', aprs.server);
    await w.setInt('port', aprs.port);
    await w.setString('aprsAccount', aprs.account);
    await _credentials.write(CredentialKeys.passcode, aprs.passcode);
    await _credentials.write(CredentialKeys.aprsPassword, aprs.password);
    await _credentials.write(CredentialKeys.acnPasscode, acnPasscode);
    await w.setString('acnServer', acnServer);
    await w.setInt('acnPort', acnPort);
    await w.setInt('acnHttpPort', acnHttpPort);
    await w.setString('acnAccount', acnAccount);
    await _credentials.write(CredentialKeys.acnPassword, acnPassword);
    await w.setString(
      'dataSource',
      dataSource == srcK10 ? k10PreviousPos ?? srcAprsIs : dataSource,
    );
    await w.setString(
      'dataSourceMsg',
      dataSourceMsg == srcK10 ? k10PreviousMsg ?? srcAprsIs : dataSourceMsg,
    );
    await w.setStringList(
      'posTxExtra',
      (dataSource == srcK10
              ? k10PreviousExtras ?? <String>[]
              : posTxExtra)
          .where((s) => s != srcK10)
          .toList(),
    );
    await w.setBool('advChannels', advChannels);
    await w.setStringList(
      'enabledSources',
      enabledSources.where((s) => s != srcK10).toList(),
    );
    await w.setBool('acnOn', acnOn);
  }

  @override
  Future<void> resetToDefaults() async {
    _resetting = true;
    try {
      _cancelTimers();
      packetSearchHistory.clear();
      serverHistory.clear();
      aprs.disconnect();
      acnLink.disconnect();
      acnServer = '';
      acnPort = kAcnServerPort;
      acnHttpPort = kAcnHttpPort;
      acnPasscode = '';
      acnAccount = '';
      acnPassword = '';
      acnLogin = null;
      acnInfo = null;
      acnRx = 0;
      _acnConnecting = false;
      _acnAttempt = 0;
      _acnConfWarned = false;
      _acnRetryAt = null;
      lastFilter = '';
      dataSource = srcAprsIs;
      dataSourceMsg = srcAprsIs;
      posTxExtra = <String>[];
      advChannels = false;
      enabledSources
        ..clear()
        ..add(srcAprsIs);
      _linkUp.clear();
      connected = false;
      connecting = false;
      passcodeInvalid = false;
      igateIsVerified = false;
      userDisconnected = false;
      _reconnectAttempt = 0;
      _customStatusLost = false;
      _connPhase = ConnPhase.idle;
      _connArg = '';
      _connSeconds = 0;
      k10GlobalTxArmed = false;
      k10Mode = 'radio';
      k10WorkMode = K10WorkMode.custom;
      k10PreviousPos = null;
      k10PreviousMsg = null;
      k10PreviousExtras = null;
      _lastNmeaFix = null;
    } finally {
      _resetting = false;
    }
    if (_timersActive) _armTimers();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    disposeTimers();
    _cancelTimers();
    for (final sub in _subs) {
      unawaited(sub.cancel());
    }
    _subs.clear();
    tnc.removeListener(_onTncChanged);
    audio.removeListener(_onAudioChanged);
    k10.removeListener(_onK10Changed);
    pkwdwpl.removeListener(_onPkwdwplChanged);
    nmeaGps.removeListener(_onNmeaGpsChanged);
    AprsDevice.instance.removeListener(_onAprsDeviceChanged);
    audio.pttHook = null;
    unawaited(_inboundLinesController.close());
    unawaited(_inboundRawFramesController.close());
    unawaited(_inboundWaypointsController.close());
    unawaited(_sessionEndedController.close());
    super.dispose();
  }
}
