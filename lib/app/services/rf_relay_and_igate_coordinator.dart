// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../domain/contracts/persistable_section.dart';
import '../../data/devices/audio_link.dart';
import '../../domain/radio/k10/k10_aprs_tx.dart';
import '../../domain/messaging/aprs_ack.dart';
import '../../domain/radio/k10/k10_aprs_types.dart';
import '../../data/devices/k10/k10_link.dart';
import '../../data/devices/tnc_link.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_zh.dart';
import '../../model/aprs_message.dart';
import '../../model/consent.dart';
import '../../model/device/k10_aprs_config.dart';
import '../../model/device/k10_config.dart';
import '../../model/device/pkwdwpl_config.dart';
import '../../model/log_entry.dart';
import '../../model/packet.dart';
import '../../domain/device/device_sources.dart';
import '../../domain/device/k10_rf_blocker.dart';
import '../../domain/device/k10_setup.dart';
import '../../domain/device/k10_work_mode.dart';
import '../../domain/repositories/igate_repository.dart';
import '../../domain/repositories/k10_aprs_settings_repository.dart';
import '../../domain/repositories/k10_device_repository.dart';
import '../../domain/repositories/k10_repository.dart';
import '../../domain/repositories/k10_setup_repository.dart';
import '../../domain/repositories/k10_tx_repository.dart';
import '../../domain/repositories/k10_usage_repository.dart';
import '../../domain/repositories/rf_relay_repository.dart';
import '../../domain/services/clock.dart';
import '../../domain/services/station_gate_port.dart';
import '../../domain/radio/igate_controller.dart';
import '../../domain/radio/kiss_codec.dart';
import '../../domain/radio/link_events.dart';
import '../../domain/radio/rf_relay_controller.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

class RfRelayAndIgateCoordinator
    with ChangeNotifier
    implements
        RfRelayRepository,
        IgateRepository,
        K10Repository,
        K10TxRepository,
        K10UsageRepository,
        K10SetupRepository,
        K10DeviceRepository,
        K10AprsSettingsRepository,
        StationGatePort,
        TimerService,
        PersistableSection {
  static const int tncMaxMsgLen = 67;
  static const Duration _igatePositionTtl = Duration(minutes: 30);

  static final RegExp _digiAckRe = RegExp(r'\{[A-Za-z0-9]{1,5}$');
  static final RegExp _rfAckMsgRe = RegExp(
    r'^:([^:]{9}):.*\{([A-Za-z0-9]{1,5})$',
  );
  static final RegExp _isLogRespRe = RegExp(
    r'#\s*logresp[:\s]*(\S+)\s+(unverified|verified)',
    caseSensitive: false,
  );
  static final RegExp _ackIdRe = RegExp(r'^[A-Za-z0-9]{1,5}$');

  RfRelayAndIgateCoordinator({
    Clock? clock,
    TimerFactory? timers,
    K10Link? k10,
    TncLink? tnc,
    AudioLink? audio,
    String Function()? myFullCall,
    bool Function()? isBlacklistBlocked,
    bool Function(ConsentScope scope)? hasConsent,
    bool Function([VoidCallback? then])? onEnsureRfConsent,
    bool Function([VoidCallback? then])? onEnsureIgateConsent,
    Future<void> Function()? onConnectK10SetupNetwork,
    Future<bool> Function()? onLocateForK10Setup,
    bool Function(String src)? isUp,
    bool Function()? isPkwdwplOn,
    bool Function()? isAprsIsOn,
    String? Function()? activeRfSource,
    bool Function()? isUsingRf,
    bool Function()? isUsingK10,
    String Function(String src)? pathFor,
    String Function()? destHeader,
    bool Function()? isPasscodeInvalid,
    void Function(bool invalid)? onSetPasscodeInvalid,
    bool Function()? isConnConnected,
    void Function()? onSetConnUnverified,
    bool Function()? isResetting,
    bool Function()? isUserDisconnected,
    bool Function(String src)? isPermanentlyDown,
    bool Function()? isConnectingAll,
    String Function()? dataSource,
    void Function(String src)? onSetDataSource,
    String Function()? dataSourceMsg,
    void Function(String src)? onSetDataSourceMsg,
    List<String> Function()? posTxExtra,
    void Function(List<String> extras)? onSetPosTxExtra,
    Set<String> Function()? enabledSources,
    void Function(String src)? onAddEnabledSource,
    void Function(String src)? onRemoveEnabledSource,
    bool Function()? isBeaconEnabled,
    void Function(bool armed, bool enabled)? onSetBeaconEnabled,
    int Function()? beaconAmbiguity,
    bool Function()? isRfBeaconEnabled,
    bool Function()? isAutoAckEnabled,
    void Function()? onClearPendingMsgTx,
    void Function(bool armed)? onSetK10GlobalTxArmed,
    void Function(String mode)? onK10ModeChanged,
    void Function(bool connected)? onSetConnected,
    List<AprsMsg> Function()? messages,
    String? Function(String addressee)? findChatGroupName,
    (String, String?)? Function(
      String src,
      String body, {
      String? radioCall,
      required bool acceptK10Ack,
    })?
    onParseIncomingMessage,
    bool Function()? myPositionReportable,
    double? Function()? myLat,
    double? Function()? myLng,
    double? Function()? myAlt,
    double? Function()? beaconAltOverrideM,
    int? Function()? beaconHeartRate,
    bool Function()? isMyFixCoarse,
    bool Function()? isBeaconForceCoarse,
    String Function()? locationMode,
    bool Function(String line)? onSendAprs,
    String? Function(String raw)? onSendRawMsg,
    void Function(Packet packet)? onPushPacket,
    void Function()? onIncrementPacketsTx,
    void Function()? onIncrementBeaconsSent,
    void Function(DateTime at)? onSetLastTx,
    Future<String?> Function(String src)? onGuardDeviceConnect,
    String? Function(String? deviceId)? onDeviceBoundBy,
    void Function(String src, bool up)? onSetLinkUp,
    void Function(bool up)? onAdoptK10Link,
    VoidCallback? onBeginK10Connect,
    void Function(String line, {required bool rf, required String source})?
    onK10AprsLine,
    VoidCallback? onRefreshConnected,
    VoidCallback? onRefreshFilter,
    VoidCallback? onPersist,
    Future<void> Function()? onPersistK10Setup,
    VoidCallback? onUpdateNotification,
    VoidCallback? onNotifyRx,
    VoidCallback? onReloadUi,
    void Function(LogLevel level, String source, String message)? onLog,
    AppLocalizations Function()? l10n,
    bool Function()? isAppInBackground,
    void Function(String title, String body)? onShowMessageNotification,
    Stream<InboundAx25Frame>? inboundRawFrames,
    Stream<PkwdwplFix>? inboundWaypoints,
    Stream<String>? sessionEndedSources,
    bool wireK10OnInit = true,
  }) : _clock = clock ?? const SystemClock(),
       _timers = timers ?? const SystemTimerFactory(),
       k10 = k10 ?? K10Link(),
       _tnc = tnc ?? TncLink(),
       _audio = audio ?? AudioLink(),
       _myFullCall = myFullCall,
       _isBlacklistBlocked = isBlacklistBlocked,
       _hasConsent = hasConsent,
       _onEnsureRfConsent = onEnsureRfConsent,
       _onEnsureIgateConsent = onEnsureIgateConsent,
       _onConnectK10SetupNetwork = onConnectK10SetupNetwork,
       _onLocateForK10Setup = onLocateForK10Setup,
       _isUp = isUp,
       _isPkwdwplOn = isPkwdwplOn,
       _isAprsIsOn = isAprsIsOn,
       _activeRfSource = activeRfSource,
       _isUsingRf = isUsingRf,
       _isUsingK10 = isUsingK10,
       _pathFor = pathFor,
       _destHeader = destHeader,
       _isPasscodeInvalid = isPasscodeInvalid,
       _onSetPasscodeInvalid = onSetPasscodeInvalid,
       _isConnConnected = isConnConnected,
       _onSetConnUnverified = onSetConnUnverified,
       _isResetting = isResetting,
       _isUserDisconnected = isUserDisconnected,
       _isPermanentlyDown = isPermanentlyDown,
       _isConnectingAll = isConnectingAll,
       _dataSource = dataSource,
       _onSetDataSource = onSetDataSource,
       _dataSourceMsg = dataSourceMsg,
       _onSetDataSourceMsg = onSetDataSourceMsg,
       _posTxExtra = posTxExtra,
       _onSetPosTxExtra = onSetPosTxExtra,
       _enabledSources = enabledSources,
       _onAddEnabledSource = onAddEnabledSource,
       _onRemoveEnabledSource = onRemoveEnabledSource,
       _isBeaconEnabled = isBeaconEnabled,
       _onSetBeaconEnabled = onSetBeaconEnabled,
       _beaconAmbiguity = beaconAmbiguity,
       _isRfBeaconEnabled = isRfBeaconEnabled,
       _isAutoAckEnabled = isAutoAckEnabled,
       _onClearPendingMsgTx = onClearPendingMsgTx,
       _onSetK10GlobalTxArmed = onSetK10GlobalTxArmed,
       _onK10ModeChanged = onK10ModeChanged,
       _onSetConnected = onSetConnected,
       _messages = messages,
       _findChatGroupName = findChatGroupName,
       _onParseIncomingMessage = onParseIncomingMessage,
       _myPositionReportable = myPositionReportable,
       _myLat = myLat,
       _myLng = myLng,
       _myAlt = myAlt,
       _beaconAltOverrideM = beaconAltOverrideM,
       _beaconHeartRate = beaconHeartRate,
       _isMyFixCoarse = isMyFixCoarse,
       _isBeaconForceCoarse = isBeaconForceCoarse,
       _locationMode = locationMode,
       _onSendAprs = onSendAprs,
       _onSendRawMsg = onSendRawMsg,
       _onPushPacket = onPushPacket,
       _onIncrementPacketsTx = onIncrementPacketsTx,
       _onIncrementBeaconsSent = onIncrementBeaconsSent,
       _onSetLastTx = onSetLastTx,
       _onGuardDeviceConnect = onGuardDeviceConnect,
       _onDeviceBoundBy = onDeviceBoundBy,
       _onSetLinkUp = onSetLinkUp,
       _onAdoptK10Link = onAdoptK10Link,
       _onBeginK10Connect = onBeginK10Connect,
       _onK10AprsLine = onK10AprsLine,
       _onRefreshConnected = onRefreshConnected,
       _onRefreshFilter = onRefreshFilter,
       _onPersist = onPersist,
       _onPersistK10Setup = onPersistK10Setup,
       _onUpdateNotification = onUpdateNotification,
       _onNotifyRx = onNotifyRx,
       _onReloadUi = onReloadUi,
       _onLog = onLog,
       _l10n = l10n,
       _isAppInBackground = isAppInBackground,
       _onShowMessageNotification = onShowMessageNotification {
    this.k10.addListener(_onK10Changed);
    this.k10.onManualAutoBeaconStopped = _rememberK10AutoBeaconOff;
    if (wireK10OnInit) {
      wireK10();
    }
    if (inboundRawFrames != null) {
      _rawFramesSub = inboundRawFrames.listen(
        (event) => digiFrame(event.frame, event.source),
      );
    }
    if (inboundWaypoints != null) {
      _waypointsSub = inboundWaypoints.listen(handlePkwdwplFix);
    }
    if (sessionEndedSources != null) {
      _sessionEndedSub = sessionEndedSources.listen(rfSessionEnded);
    }
  }

  final Clock _clock;
  final TimerFactory _timers;
  @override
  final K10Link k10;
  final TncLink _tnc;
  final AudioLink _audio;

  final String Function()? _myFullCall;
  final bool Function()? _isBlacklistBlocked;
  final bool Function(ConsentScope scope)? _hasConsent;
  final bool Function([VoidCallback? then])? _onEnsureRfConsent;
  final bool Function([VoidCallback? then])? _onEnsureIgateConsent;
  final Future<void> Function()? _onConnectK10SetupNetwork;
  final Future<bool> Function()? _onLocateForK10Setup;
  final bool Function(String src)? _isUp;
  final bool Function()? _isPkwdwplOn;
  final bool Function()? _isAprsIsOn;
  final String? Function()? _activeRfSource;
  final bool Function()? _isUsingRf;
  final bool Function()? _isUsingK10;
  final String Function(String src)? _pathFor;
  final String Function()? _destHeader;
  final bool Function()? _isPasscodeInvalid;
  final void Function(bool invalid)? _onSetPasscodeInvalid;
  final bool Function()? _isConnConnected;
  final void Function()? _onSetConnUnverified;
  final bool Function()? _isResetting;
  final bool Function()? _isUserDisconnected;
  final bool Function(String src)? _isPermanentlyDown;
  final bool Function()? _isConnectingAll;
  final String Function()? _dataSource;
  final void Function(String src)? _onSetDataSource;
  final String Function()? _dataSourceMsg;
  final void Function(String src)? _onSetDataSourceMsg;
  final List<String> Function()? _posTxExtra;
  final void Function(List<String> extras)? _onSetPosTxExtra;
  final Set<String> Function()? _enabledSources;
  final void Function(String src)? _onAddEnabledSource;
  final void Function(String src)? _onRemoveEnabledSource;
  final bool Function()? _isBeaconEnabled;
  final void Function(bool armed, bool enabled)? _onSetBeaconEnabled;
  final int Function()? _beaconAmbiguity;
  final bool Function()? _isRfBeaconEnabled;
  final bool Function()? _isAutoAckEnabled;
  final void Function()? _onClearPendingMsgTx;
  final void Function(bool armed)? _onSetK10GlobalTxArmed;
  final void Function(String mode)? _onK10ModeChanged;
  final void Function(bool connected)? _onSetConnected;
  final List<AprsMsg> Function()? _messages;
  final String? Function(String addressee)? _findChatGroupName;
  final (String, String?)? Function(
    String src,
    String body, {
    String? radioCall,
    required bool acceptK10Ack,
  })?
  _onParseIncomingMessage;
  final bool Function()? _myPositionReportable;
  final double? Function()? _myLat;
  final double? Function()? _myLng;
  final double? Function()? _myAlt;
  final double? Function()? _beaconAltOverrideM;
  final int? Function()? _beaconHeartRate;
  final bool Function()? _isMyFixCoarse;
  final bool Function()? _isBeaconForceCoarse;
  final String Function()? _locationMode;
  final bool Function(String line)? _onSendAprs;
  final String? Function(String raw)? _onSendRawMsg;
  final void Function(Packet packet)? _onPushPacket;
  final void Function()? _onIncrementPacketsTx;
  final void Function()? _onIncrementBeaconsSent;
  final void Function(DateTime at)? _onSetLastTx;
  final Future<String?> Function(String src)? _onGuardDeviceConnect;
  final String? Function(String? deviceId)? _onDeviceBoundBy;
  final void Function(String src, bool up)? _onSetLinkUp;
  final void Function(bool up)? _onAdoptK10Link;
  final VoidCallback? _onBeginK10Connect;
  final void Function(String line, {required bool rf, required String source})?
  _onK10AprsLine;
  final VoidCallback? _onRefreshConnected;
  final VoidCallback? _onRefreshFilter;
  final VoidCallback? _onPersist;
  final Future<void> Function()? _onPersistK10Setup;
  final VoidCallback? _onUpdateNotification;
  final VoidCallback? _onNotifyRx;
  final VoidCallback? _onReloadUi;
  final void Function(LogLevel level, String source, String message)? _onLog;
  final AppLocalizations Function()? _l10n;
  final bool Function()? _isAppInBackground;
  final void Function(String title, String body)? _onShowMessageNotification;

  StreamSubscription<InboundAx25Frame>? _rawFramesSub;
  StreamSubscription<PkwdwplFix>? _waypointsSub;
  StreamSubscription<String>? _sessionEndedSub;

  bool _disposed = false;

  @override
  bool rfDigipeater = false;
  String? _rfRelaySource;
  bool _k10OwnsRelay = false;
  int _rfWideLimit = 1;
  int _k10WideLimit = 1;
  Set<String> _rfForwardCalls = {};
  Set<String> _k10ForwardCalls = {};
  @override
  int get rfWideLimit => _k10OwnsRelay ? _k10WideLimit : _rfWideLimit;
  set rfWideLimit(int value) {
    if (_k10OwnsRelay) {
      _k10WideLimit = value;
    } else {
      _rfWideLimit = value;
    }
  }

  bool _k10AutoRfAck = false;
  @override
  bool rfFeedbackEnabled = false;
  @override
  Set<String> get rfForwardCalls =>
      _k10OwnsRelay ? _k10ForwardCalls : _rfForwardCalls;
  set rfForwardCalls(Set<String> value) {
    if (_k10OwnsRelay) {
      _k10ForwardCalls = value;
    } else {
      _rfForwardCalls = value;
    }
  }

  @override
  RfStatus rfFeedback = RfStatus.idle;
  @override
  RfStatus rfMessageFeedback = RfStatus.idle;
  @override
  RfStatus rfRelayStatus = RfStatus.idle;
  String? _rfFeedbackGate;
  int _rfEpoch = 0;
  int _igateDownlinkEpoch = 0;
  bool _k10ForwardArmed = false;

  final GateDedupe _rfRelayDedupe = GateDedupe();
  final Map<String, HeardList> _rfHeard = {};
  final HeardList _heard = HeardList();
  final HeardList _internetHeard = HeardList(ttl: const Duration(minutes: 30));
  final Map<String, ({String line, DateTime at})> _igatePositions = {};
  final Map<String, DateTime> _lastRfRelay = {};
  final Set<String> _gatedWaypoints = {};

  @override
  final Map<String, int> rfRelayCounts = {};
  @override
  String rfRelayLastDecision = '';

  String? _rfBeaconKey;
  DateTime? _rfBeaconAt;
  String? _rfAckPeer;
  String? _rfAckId;
  String? _rfAckLocal;
  DateTime? _rfAckAt;

  bool _globalIgateEnabled = false;
  bool _globalIgateTwoWay = false;
  bool? _k10SessionIgateTwoWay;

  @override
  bool get igateEnabled => _globalIgateEnabled || _k10SessionIgateTwoWay != null;
  set igateEnabled(bool value) {
    _globalIgateEnabled = value;
    if (!value) _k10SessionIgateTwoWay = null;
  }

  @override
  bool get igateTwoWay => _globalIgateTwoWay || _k10SessionIgateTwoWay == true;
  set igateTwoWay(bool value) => _globalIgateTwoWay = value;
  @override
  bool igateAllowOwn = false;
  @override
  int igateOwnDropped = 0;
  @override
  String igateLastRfReject = '';
  @override
  int igateRfSeen = 0;
  @override
  int igateGated = 0;
  @override
  int igateToRf = 0;
  @override
  int igateDupDropped = 0;
  @override
  int igateBlocked = 0;
  @override
  String igateLastReject = '';

  bool igateIsVerified = false;
  int _packetsGatedLog = 0;
  int _igateRejectLog = 0;
  final GateDedupe _igateDedupe = GateDedupe();

  @override
  bool k10AutoFollow = false;
  @override
  int k10AutoIntervalSec = 300;
  @override
  String _k10Mode = 'radio';
  String get k10Mode => _k10Mode;
  set k10Mode(String v) {
    _k10Mode = v;
    _onK10ModeChanged?.call(v);
  }

  K10WorkMode _k10WorkMode = K10WorkMode.custom;
  bool _k10SetupBusy = false;
  K10SavedSetup? _lastK10Setup;
  bool _k10SetupStarted = false;
  bool _k10ResumeAutoBeacon = false;
  int? _k10SetupSession;
  int? _k10SetupRetrySession;
  TimerHandle? _k10RestoreTimer;
  final _k10RestartPending = <(String, String)>{};
  bool _k10GlobalTxArmed = false;
  String? _k10PreviousPos;
  String? _k10PreviousMsg;
  List<String>? _k10PreviousExtras;
  @override
  bool k10AutoFeed = true;
  DateTime? _lastK10FeedAt;
  TimerHandle? _k10ReconnectTimer;
  TimerHandle? _k10ReconnectWindow;
  TimerHandle? _tickTimer;
  bool _timersActive = false;

  AppLocalizations get _loc => _l10n?.call() ?? AppLocalizationsZh();
  String get _call => _myFullCall?.call() ?? '';
  bool get _blacklistBlocked => _isBlacklistBlocked?.call() ?? false;
  bool get _passcodeInvalid => _isPasscodeInvalid?.call() ?? false;
  bool _consent(ConsentScope scope) => _hasConsent?.call(scope) ?? true;
  bool _ensureRfConsent([VoidCallback? then]) =>
      _onEnsureRfConsent?.call(then) ?? true;
  bool _ensureIgateConsent([VoidCallback? then]) =>
      _onEnsureIgateConsent?.call(then) ?? true;
  bool _linkUp(String src) => _isUp?.call(src) ?? false;
  bool get _tncOn => _curEnabledSources.contains(DeviceSources.tnc);
  bool get _audioOn => _curEnabledSources.contains(DeviceSources.audio);
  bool get _pkwdwplOn => _isPkwdwplOn?.call() ?? false;
  bool get _aprsIsOn => _isAprsIsOn?.call() ?? false;
  String get _curDataSource => _dataSource?.call() ?? DeviceSources.aprsIs;
  String get _curDataSourceMsg =>
      _dataSourceMsg?.call() ?? DeviceSources.aprsIs;
  List<String> get _curPosTxExtra => _posTxExtra?.call() ?? const [];
  Set<String> get _curEnabledSources => _enabledSources?.call() ?? const {};

  bool get k10On => k10.config.enabled;
  String? get k10PreviousPos => _k10PreviousPos;
  String? get k10PreviousMsg => _k10PreviousMsg;
  List<String>? get k10PreviousExtras => _k10PreviousExtras;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _log(LogLevel level, String source, String message) =>
      _onLog?.call(level, source, message);

  static String _trunc(String c) =>
      c.length > 60 ? '${c.substring(0, 57)}…' : c;

  static String _sourceName(String s) => switch (s) {
    DeviceSources.tnc => 'TNC（电台）',
    DeviceSources.audio => '音频（声卡）',
    DeviceSources.acn => 'ACN（集群网络）',
    DeviceSources.pkwdwpl => '航点（WPL）',
    DeviceSources.k10 => 'K10 Pro（蓝牙）',
    DeviceSources.box => 'Box',
    _ => 'APRS-IS（网络）',
  };

  @override
  Set<String> get prefKeys => const {
    'igateEnabled',
    'igateTwoWay',
    'igateAllowOwn',
    'k10IgateNeedsRadioIdentity',
    'k10AutoFollow',
    'k10Mode',
    'k10AutoFeed',
    'k10AutoIntervalSec',
    'k10SetupJson',
  };

  @override
  Future<void> load(PrefReader prefs) async {
    final legacyK10Gate = prefs.getBool('k10IgateNeedsRadioIdentity') == true;
    _globalIgateEnabled = !legacyK10Gate &&
        (prefs.getBool('igateEnabled') ?? _globalIgateEnabled);
    _globalIgateTwoWay = _globalIgateEnabled &&
        (prefs.getBool('igateTwoWay') ?? _globalIgateTwoWay);
    igateAllowOwn = prefs.getBool('igateAllowOwn') ?? igateAllowOwn;
    _lastK10Setup = K10SavedSetup.decode(prefs.getString('k10SetupJson'));
    endK10SetupSession();
    k10AutoFollow = prefs.getBool('k10AutoFollow') ?? k10AutoFollow;
    final mode = prefs.getString('k10Mode');
    k10Mode = mode == 'app' ? 'app' : 'radio';
    k10AutoFeed = prefs.getBool('k10AutoFeed') ?? k10AutoFeed;
    k10AutoIntervalSec =
        (prefs.getInt('k10AutoIntervalSec') ?? k10AutoIntervalSec).clamp(
          30,
          3600,
        );
    _notify();
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setBool('k10AutoFollow', k10AutoFollow);
    await writer.setString('k10Mode', k10Mode);
    await writer.setBool('k10AutoFeed', k10AutoFeed);
    await writer.setInt('k10AutoIntervalSec', k10AutoIntervalSec);
    await writer.setBool('igateEnabled', _globalIgateEnabled);
    await writer.setBool('igateTwoWay', _globalIgateTwoWay);
    await writer.setBool('igateAllowOwn', igateAllowOwn);
    await writer.remove('k10IgateNeedsRadioIdentity');
    final setup = _lastK10Setup;
    if (setup == null) {
      await writer.remove('k10SetupJson');
    } else {
      await writer.setString('k10SetupJson', setup.encode());
    }
  }

  @override
  Future<void> resetToDefaults() async {
    endK10SetupSession();
    k10AutoFollow = false;
    k10AutoIntervalSec = 300;
    k10Mode = 'radio';
    k10AutoFeed = true;
    igateEnabled = false;
    igateTwoWay = false;
    _lastK10Setup = null;
    igateAllowOwn = false;
    _k10WorkMode = K10WorkMode.custom;
    _notify();
  }

  @override
  String get rfRelaySource => _k10OwnsRelay
      ? DeviceSources.k10
      : _rfRelaySource ??
          _activeRfSource?.call() ??
          (_k10RfReady ? DeviceSources.k10 : DeviceSources.tnc);

  String rfFeedbackText(AppLocalizations s) =>
      _rfStatusText(s, rfFeedback, _rfFeedbackGate);

  String rfMessageFeedbackText(AppLocalizations s) =>
      _rfStatusText(s, rfMessageFeedback, _rfAckPeer);

  String rfRelayStatusText(AppLocalizations s) =>
      _rfStatusText(s, rfRelayStatus);

  @override
  String? get rfFeedbackPeer => _rfFeedbackGate;

  @override
  String? get rfAckPeer => _rfAckPeer;

  static String _rfStatusText(
    AppLocalizations s,
    RfStatus status, [
    String? peer,
  ]) {
    final label = switch (status) {
      RfStatus.idle => '',
      RfStatus.waitingIngress => s.k10RfWaitIngress,
      RfStatus.ingress => s.k10RfIngress,
      RfStatus.noIngress => s.k10RfNoIngress,
      RfStatus.waitingAck => s.k10RfWaitAck,
      RfStatus.ack => s.k10RfAck,
      RfStatus.rej => s.k10RfRej,
      RfStatus.noAck => s.k10RfNoAck,
      RfStatus.txAccepted => s.k10RfTxAccepted,
      RfStatus.txUnconfirmed => s.k10RfTxUnconfirmed,
    };
    return peer != null && label.isNotEmpty ? '$label · $peer' : label;
  }

  @override
  bool get rfAutoAck => switch (rfRelaySource) {
    DeviceSources.tnc => _tnc.config.autoAck,
    DeviceSources.audio => _audio.config.autoAck,
    _ => _k10AutoRfAck,
  };

  @override
  void setRfRelaySource(String source) {
    if (!const [
          DeviceSources.tnc,
          DeviceSources.audio,
          DeviceSources.k10,
        ].contains(source) ||
        (!_k10OwnsRelay && _rfRelaySource == source)) {
      return;
    }
    discardK10SavedSetup();
    clearRfSession();
    endK10SetupSession();
    _k10WorkMode = K10WorkMode.custom;
    _rfRelaySource = source;
    _notify();
  }

  @override
  void setRfOptions({
    bool? digi,
    bool? ack,
    bool? feedback,
    Set<String>? calls,
    int? wideLimit,
  }) {
    if (!_k10OwnsRelay) _rfRelaySource ??= rfRelaySource;
    final epoch = _rfEpoch;
    final source = rfRelaySource;
    void resume() {
      if (_disposed || _rfEpoch != epoch || rfRelaySource != source) return;
      setRfOptions(
        digi: digi,
        ack: ack,
        feedback: feedback,
        calls: calls,
        wideLimit: wideLimit,
      );
    }

    if ((digi == true || (calls?.isNotEmpty ?? false)) &&
        !_ensureIgateConsent(resume)) {
      return;
    }
    if (ack == true && !_ensureRfConsent(resume)) return;
    if (ack == true &&
        source == DeviceSources.k10 &&
        k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.autoReply) !=
            '0') {
      _recordRfRelay('native-auto-reply-on');
      return;
    }
    if (source == DeviceSources.k10 &&
        (digi != null || ack != null || calls != null || wideLimit != null)) {
      discardK10SavedSetup();
    }
    _rfEpoch++;
    _clearK10Acks();
    rfDigipeater = digi ?? rfDigipeater;
    if (wideLimit != null && wideLimit >= 1 && wideLimit <= 7) {
      rfWideLimit = wideLimit;
    }
    if (ack != null) {
      switch (rfRelaySource) {
        case DeviceSources.tnc:
          _tnc.config.autoAck = ack;
          unawaited(_tnc.persistConfig());
        case DeviceSources.audio:
          _audio.config.autoAck = ack;
          unawaited(_audio.save());
        default:
          _k10AutoRfAck = ack;
      }
    }
    rfFeedbackEnabled = feedback ?? rfFeedbackEnabled;
    if (calls != null) rfForwardCalls = calls.where(RfRelay.validCall).toSet();
    if (!rfFeedbackEnabled) {
      _rfBeaconKey = null;
      _rfAckId = null;
      _rfAckAt = null;
      _rfAckPeer = null;
      _rfAckLocal = null;
      rfFeedback = RfStatus.idle;
      rfMessageFeedback = RfStatus.idle;
      _rfFeedbackGate = null;
    }
    _notify();
  }

  @override
  bool get rfRelayReady => _rfForwardReady(rfRelaySource);

  bool get igateReady => _tncOn || _audioOn || k10On || _pkwdwplOn;

  bool get igateRfUp =>
      (_tncOn && _linkUp(DeviceSources.tnc)) ||
      (_audioOn && _linkUp(DeviceSources.audio)) ||
      _rxSourceUp(DeviceSources.k10) ||
      (_pkwdwplOn && _linkUp(DeviceSources.pkwdwpl));

  bool get _k10SessionIgateReady =>
      _k10SessionIgateTwoWay != null &&
      _k10WorkMode != K10WorkMode.custom &&
      _rxSourceUp(DeviceSources.k10) &&
      k10RadioCall != null;

  String? get _igateDownlinkSource {
    if (_k10SessionIgateTwoWay == true &&
        _k10SessionIgateReady &&
        _rfForwardReady(DeviceSources.k10)) {
      return DeviceSources.k10;
    }
    if (!_globalIgateEnabled || !_globalIgateTwoWay) return null;
    return _k10OwnsRelay
        ? _rfRelaySource ?? _activeRfSource?.call() ?? DeviceSources.tnc
        : rfRelaySource;
  }

  bool _rxSourceUp(String source) => source == DeviceSources.k10
      ? k10On && k10.receivingAprs
      : _linkUp(source);

  @override
  bool get igateActive =>
      ((_globalIgateEnabled && igateRfUp) || _k10SessionIgateReady) &&
      _linkUp(DeviceSources.aprsIs) &&
      igateIsVerified &&
      !_passcodeInvalid &&
      _consent(ConsentScope.igate) &&
      _consent(ConsentScope.rf);

  @override
  String get igateIdleReason {
    if (!igateEnabled) return '';
    if (igateActive) {
      return (igateRfSeen > 0 && igateGated == 0 && igateBlocked > 0)
          ? 'all-rejected'
          : '';
    }
    if (!igateReady) return 'no-rf-source';
    if (!igateRfUp) return 'rf-down';
    if (!_linkUp(DeviceSources.aprsIs)) return 'is-down';
    if (!igateIsVerified || _passcodeInvalid) return 'is-unverified';
    return 'consent-required';
  }

  @override
  void setIgateEnabled(bool v) {
    if (v && !_ensureIgateConsent(() => setIgateEnabled(true))) return;
    igateEnabled = v;
    if (!v) _igateDownlinkEpoch++;
    if (!v) igateTwoWay = false;
    if (v) {
      if (!igateReady) {
        _log(LogLevel.warn, '网关', '未启用射频来源（TNC / 音频），网关没有可转递的射频链路');
      } else if (!igateRfUp) {
        _log(LogLevel.warn, '网关', '射频来源已勾选但链路未连上（TNC / 音频），网关暂时转递不了任何报文');
      }
      if (!_aprsIsOn) {
        _log(LogLevel.warn, '网关', '未启用 APRS-IS，网关没有可转递的目标网络');
      } else if (!_linkUp(DeviceSources.aprsIs)) {
        _log(LogLevel.warn, '网关', 'APRS-IS 未连上，网关暂时没有可转递的目标网络');
      }
      if (igateActive) {
        _log(LogLevel.info, '网关', '网关条件已齐：射频接收 → APRS-IS 开始转递');
      }
      _igateDedupe.clear();
      _heard.clear();
    }
    _log(LogLevel.info, '网关', v ? '已启用网关' : '已停用网关');
    _onPersist?.call();
    _notify();
    _onUpdateNotification?.call();
    _onRefreshFilter?.call();
  }

  @override
  void setIgateTwoWay(bool v) {
    if (v && !_ensureIgateConsent(() => setIgateTwoWay(true))) return;
    if (!v) {
      igateTwoWay = false;
      if (_k10SessionIgateTwoWay != null) _k10SessionIgateTwoWay = false;
      _igateDownlinkEpoch++;
    } else if (_k10SessionIgateTwoWay != null ||
        (_k10OwnsRelay && _k10ForwardArmed) ||
        _startedK10Setup?.request.mode.forwardsRf == true) {
      _k10SessionIgateTwoWay = true;
    } else {
      igateEnabled = true;
      igateTwoWay = true;
    }
    _log(LogLevel.info, '网关', v ? '已启用双向网关（会向射频转递消息）' : '已关闭双向网关（仅 RF→IS）');
    _onPersist?.call();
    _notify();
    _onUpdateNotification?.call();
    _onRefreshFilter?.call();
  }

  @override
  void setIgateAllowOwn(bool v) {
    if (igateAllowOwn == v) return;
    igateAllowOwn = v;
    _log(
      LogLevel.info,
      '网关',
      v
          ? '已允许源呼号为本机呼号（$_call）的射频报文上传 APRS-IS'
          : '已恢复：源呼号等于本机呼号的射频报文不再上传（own-packet）',
    );
    _onPersist?.call();
    _notify();
    _onUpdateNotification?.call();
  }

  @override
  void resetIgateStats() {
    igateGated = 0;
    igateToRf = 0;
    igateDupDropped = 0;
    igateRfSeen = 0;
    igateBlocked = 0;
    igateOwnDropped = 0;
    igateLastReject = '';
    igateLastRfReject = '';
    _igateDedupe.clear();
    _notify();
  }

  void clearIgateDedupe() => _igateDedupe.clear();

  void clearHeard() => _heard.clear();

  void onConsentRevoked(ConsentScope scope) {
    if (scope == ConsentScope.rf || scope == ConsentScope.igate) {
      _rfEpoch++;
      igateEnabled = false;
      igateTwoWay = false;
      _notify();
    }
  }

  void recordHeard(String line, String call, String? source) {
    _heard.heard(call);
    final internetGate =
        Igate.internetThirdParty(line) || Igate.directInternet(line);
    if (internetGate) _internetHeard.heard(call);
    if (!internetGate &&
        Igate.rfHops(line) <= 1 &&
        source != null &&
        RfRelay.validCall(call.toUpperCase())) {
      (_rfHeard[source] ??= HeardList(
        ttl: const Duration(minutes: 30),
      )).heard(call);
    }
  }

  Set<String> activeHeard() => _heard.active();

  @override
  void gateRfToIs(String line, {required String source}) {
    gateRfToIsLine(line, source: source);
  }

  bool gateRfToIsLine(String line, {String? source}) {
    if (_disposed || !igateRfUp) return false;
    igateRfSeen++;
    if (!(_globalIgateEnabled ||
            (source == DeviceSources.k10 && _k10SessionIgateReady)) ||
        !_linkUp(DeviceSources.aprsIs) ||
        !_consent(ConsentScope.igate) ||
        !_consent(ConsentScope.rf)) {
      return false;
    }
    if (!igateIsVerified || _passcodeInvalid) {
      igateLastRfReject = 'is-unverified';
      return false;
    }
    final radioCall = source == DeviceSources.k10 ? k10RadioCall : null;
    final d = Igate.toIs(
      tnc2: line,
      myFullCall: _call,
      radioCall: radioCall,
      allowOwn: igateAllowOwn,
    );
    if (!d.ok) {
      igateLastRfReject = d.reason;
      if (d.reason == 'from-is' || d.reason == 'has-q-construct') {
        if (igateBlocked++ % 20 == 1) {
          _log(LogLevel.debug, '网关', '拒绝转递（${d.reason}）：${_trunc(line)}');
        }
      } else if (d.reason == 'own-packet') {
        igateOwnDropped++;
        if (igateOwnDropped == 1 || igateOwnDropped % 10 == 0) {
          _log(
            LogLevel.warn,
            '网关',
            '未转递（own-packet）· 源呼号匹配本机或电台，'
                '射频已收 $igateRfSeen 条：${_trunc(line)}',
          );
        }
      } else if (_igateRejectLog++ % 50 == 1) {
        _log(
          LogLevel.debug,
          '网关',
          '未转递（${d.reason}）· 射频已收 $igateRfSeen 条：${_trunc(line)}',
        );
      }
      return false;
    }
    final out = Igate.toIsLine(
      tnc2: line,
      myFullCall: _call,
      twoWay: source != null &&
          source == _igateDownlinkSource && _rfForwardReady(source),
    );
    if (out == null) return false;
    final key = Igate.dedupeKey(out);
    if (!_igateDedupe.accept(key, window: Igate.dedupeWindow)) {
      igateDupDropped++;
      return false;
    }
    if (!(_onSendAprs?.call(out) ?? false)) {
      _igateDedupe.forget(key);
      igateLastRfReject = 'send-failed';
      return false;
    }
    igateLastRfReject = '';
    igateGated++;
    _onSetLastTx?.call(_clock.now());
    if (_packetsGatedLog++ % 10 == 1) {
      _log(LogLevel.info, '网关', '已转递 $igateGated 条 → APRS-IS');
    }
    return true;
  }

  @override
  void observeInternetForGate(String line) {
    if (!igateIsVerified || _passcodeInvalid) return;
    final src = RfRelay.source(line);
    if (src == null) return;
    if (Igate.directInternet(line)) _internetHeard.heard(src);
    if (!RfRelay.position(line) || Igate.noRfGateMarker(line)) return;
    final now = _clock.now();
    _igatePositions.remove(src);
    _igatePositions[src] = (line: line, at: now);
    _igatePositions.removeWhere(
      (_, p) => now.difference(p.at) >= _igatePositionTtl,
    );
    while (_igatePositions.length > 256) {
      _igatePositions.remove(_igatePositions.keys.first);
    }
  }

  @override
  void gateIsToRf(String line) {
    if (!igateEnabled ||
        !igateTwoWay ||
        !igateIsVerified ||
        _passcodeInvalid ||
        !_consent(ConsentScope.igate)) {
      return;
    }
    final source = _igateDownlinkSource;
    if (source == null || !_rfForwardReady(source)) {
      igateLastReject = 'no-rf-link';
      return;
    }
    _gatePacket(line, source);
  }

  bool _rfForwardReady(String source) =>
      _rfSourceReady(source) &&
      (source != DeviceSources.k10 || _k10ForwardArmed) &&
      _consent(ConsentScope.igate);

  @override
  void handleServerLine(
    String line, {
    required bool rf,
    required String source,
  }) {
    if (rf || source != DeviceSources.aprsIs) return;
    final lm = _isLogRespRe.firstMatch(line);
    if (lm != null) {
      final status = lm.group(2)!.toLowerCase();
      final matchedLogin = status == 'verified' &&
          lm.group(1)!.toUpperCase() == _call.toUpperCase();
      final changed = igateIsVerified != matchedLogin;
      igateIsVerified = matchedLogin;
      if (status == 'unverified') {
        _onSetPasscodeInvalid?.call(true);
        _log(LogLevel.warn, '连接', '登录未验证：passcode 或账号口令可能不对（unverified）');
        if (_isConnConnected?.call() ?? false) {
          _onSetConnUnverified?.call();
          _notify();
          _onUpdateNotification?.call();
        }
      } else {
        _onSetPasscodeInvalid?.call(false);
        _log(LogLevel.info, '连接', '登录已通过服务器验证');
      }
      if (changed) _notify();
    }
  }

  @override
  void observeRf(
    String line,
    String normalized, {
    required bool rf,
    required String source,
  }) {
    final local = _call.toUpperCase();
    final src = RfRelay.source(normalized);
    if (src == null) return;
    if (rf && src != local) recordHeard(line, src, source);
    final now = _clock.now();
    if (rfFeedbackEnabled &&
        _rfBeaconAt != null &&
        now.difference(_rfBeaconAt!).inSeconds <= 120 &&
        RfRelay.key(line) == _rfBeaconKey) {
      final gate = !rf && source == DeviceSources.aprsIs
          ? RfRelay.receivingGate(line, local)
          : null;
      if (gate != null) {
        rfFeedback = RfStatus.ingress;
        _rfFeedbackGate = gate;
        _notify();
      }
    }
    final colon = normalized.indexOf(':');
    if (colon < 0 ||
        _rfAckId == null ||
        _rfAckAt == null ||
        now.difference(_rfAckAt!).inMinutes >= 5 ||
        src != _rfAckPeer ||
        (!rf && source != DeviceSources.aprsIs && source != DeviceSources.k10)) {
      return;
    }
    final ack = parseAprsAck(normalized.substring(colon + 1));
    if (ack != null &&
        ack.id == _rfAckId &&
        ack.recipient == (_rfAckLocal ?? local)) {
      rfMessageFeedback = ack.accepted ? RfStatus.ack : RfStatus.rej;
      _rfAckId = null;
      _notify();
    }
  }

  @override
  String? handleIncomingMessage(
    String src,
    String body, {
    required bool rf,
    required String source,
  }) {
    final canAcknowledgeK10 =
        rf || source == DeviceSources.aprsIs || source == DeviceSources.k10;
    if (!rf && source == DeviceSources.k10) {
      final ack = parseAprsAck(body);
      if (ack != null &&
          (!ack.accepted ||
              _findK10Message(src, ack.recipient, ack.id) == null)) {
        return null;
      }
    }
    final parsed = _onParseIncomingMessage?.call(
      src,
      body,
      radioCall: rf && source == DeviceSources.k10 ? k10RadioCall : null,
      acceptK10Ack: canAcknowledgeK10,
    );
    if (parsed == null) {
      if (rfFeedbackEnabled && canAcknowledgeK10 && _rfAckId == null) {
        final ack = parseAprsAck(body);
        if (ack != null &&
            ack.accepted &&
            _hasK10Receipt(src, ack.recipient, ack.id)) {
          _rfAckPeer = src.toUpperCase();
          _rfAckLocal = ack.recipient;
          rfMessageFeedback = RfStatus.ack;
          _notify();
        }
      }
      return null;
    }
    final info = parsed.$1;
    _log(LogLevel.info, '消息', '收到 $src：${_trunc(info)}');
    if (_isAppInBackground?.call() ?? false) {
      String? groupName;
      final colon = body.indexOf(':');
      if (colon > 1) {
        final addressee = body.substring(1, colon).trim();
        groupName = _findChatGroupName?.call(addressee);
      }
      if (groupName != null) {
        _onShowMessageNotification?.call('群·$groupName', info);
      } else {
        _onShowMessageNotification?.call(src, info);
      }
    }
    final ackId = parsed.$2;
    if (ackId != null &&
        rf &&
        const [
          DeviceSources.tnc,
          DeviceSources.audio,
          DeviceSources.k10,
        ].contains(source)) {
      bool enabled() => switch (source) {
        DeviceSources.tnc => _tnc.config.autoAck,
        DeviceSources.audio => _audio.config.autoAck,
        _ =>
          _k10AutoRfAck &&
              (_k10ForwardArmed || k10GlobalTxReady) &&
              k10.aprsSettings.lastSnapshot?.config.value(
                    K10AprsField.autoReply,
                  ) ==
                  '0',
      };
      final local = _rfCallFor(source);
      if (enabled() &&
          local != null &&
          body.startsWith(':${local.padRight(9)}:') &&
          RfRelay.validCall(src) &&
          _ackIdRe.hasMatch(ackId)) {
        final ack = '$local>APALOC::${src.padRight(9)}:ack$ackId';
        final frame = Ax25.encodeTnc2(ack);
        if (frame != null) {
          _relayRf(
            frame,
            ack,
            source,
            enabled,
            ack: true,
            dedupeWindow: const Duration(seconds: 15),
          );
        }
      }
    } else if (ackId != null &&
        source != DeviceSources.k10 &&
        msgLinkUp &&
        (_isAutoAckEnabled?.call() ?? false)) {
      final header = _destHeader?.call() ?? 'APALOC';
      final ack = '$_call>$header::${src.padRight(9)}:ack$ackId';
      _onSendRawMsg?.call(ack);
      _onPushPacket?.call(
        Packet(
          ack,
          _call,
          'APRS',
          'message',
          _clock.now(),
          source: _curDataSourceMsg,
          info: '自动 ack → $src ($ackId)',
        ),
      );
    }
    return info;
  }

  void digiFrame(List<int> frame, String source) {
    if (!rfDigipeater || source != rfRelaySource) return;
    if (!_rfSourceReady(source) ||
        (source == DeviceSources.k10 && !_k10ForwardArmed) ||
        !_consent(ConsentScope.igate)) {
      _recordRfRelay('not-ready');
      return;
    }
    final local = _rfCallFor(source);
    if (local == null) return;
    if (source == DeviceSources.k10 &&
        _k10AutoRfAck &&
        (_k10ForwardArmed || k10GlobalTxReady)) {
      final line = Ax25.decodeToTnc2(frame);
      final colon = line?.indexOf(':') ?? -1;
      if (line != null && colon >= 0) {
        final info = line.substring(colon + 1);
        if (info.startsWith(':${local.padRight(9)}:') &&
            _digiAckRe.hasMatch(info)) {
          _recordRfRelay('local-message-ack');
          return;
        }
      }
    }
    final limit = rfWideLimit;
    final out = RfRelay.digipeat(
      frame,
      local,
      maxWide: limit,
      maxLength: source == DeviceSources.k10 ? K10AprsTx.maxFrameLength : 330,
    );
    if (out == null) {
      _recordRfRelay('path-or-frame-rejected');
      return;
    }
    final key = RfRelay.rfKey(frame);
    if (key != null) {
      _relayRf(
        out,
        key,
        source,
        () =>
            rfDigipeater &&
            rfRelaySource == source &&
            rfWideLimit == limit &&
            (source != DeviceSources.k10 || _k10ForwardArmed) &&
            _consent(ConsentScope.igate),
        dedupeWindow: null,
      );
    }
  }

  int get rfEpoch => _rfEpoch;

  void recordRfRelay(String reason) => _recordRfRelay(reason);

  void clearK10Acks() => _clearK10Acks();

  void _recordRfRelay(String reason) {
    if (_disposed) return;
    rfRelayCounts.update(reason, (n) => n + 1, ifAbsent: () => 1);
    rfRelayLastDecision = reason;
    _notify();
  }

  void _clearK10Acks() => k10.aprsSettings.cancelScheduled();

  int _rfGapSeconds(String source, K10AprsSnapshot? snapshot) {
    final gap = source == DeviceSources.k10
        ? int.tryParse(snapshot?.config.value(K10AprsField.gap) ?? '') ?? 60
        : 15;
    return gap > 15 ? gap : 15;
  }

  void clearRfSession({
    bool preserveRfPolicy = false,
    bool preserveK10 = false,
  }) {
    if (!preserveK10) {
      _k10WorkMode = K10WorkMode.custom;
      disarmK10Global();
      _clearK10Acks();
      _k10ForwardArmed = _k10AutoRfAck = false;
    }
    rfRelayCounts.clear();
    rfRelayLastDecision = '';
    rfDigipeater = false;
    if (!preserveK10) rfFeedbackEnabled = false;
    if (!preserveRfPolicy) {
      rfForwardCalls = {};
      rfWideLimit = 1;
    }
    if (!preserveK10) _k10OwnsRelay = false;
    _rfHeard.clear();
    _rfRelayDedupe.clear();
    _lastRfRelay.clear();
    _rfBeaconKey = _rfAckId = null;
    _rfBeaconAt = _rfAckAt = null;
    _rfEpoch++;
    _rfFeedbackGate = _rfAckPeer = _rfAckLocal = null;
    rfFeedback = rfMessageFeedback = rfRelayStatus = RfStatus.idle;
  }

  void rfSessionEnded(String source) {
    if (source == DeviceSources.aprsIs && igateIsVerified) {
      igateIsVerified = false;
      _igateDownlinkEpoch++;
      _notify();
      return;
    }
    if (!const [
      DeviceSources.tnc,
      DeviceSources.audio,
      DeviceSources.k10,
    ].contains(source)) {
      return;
    }
    _rfHeard.remove(source);
    if (rfRelaySource == source) {
      clearRfSession(
        preserveRfPolicy: _k10SetupBusy && source == DeviceSources.k10,
        preserveK10:
            source != DeviceSources.k10 &&
            _lastK10Setup != null &&
            _k10WorkMode != K10WorkMode.custom,
      );
    } else {
      _rfEpoch++;
    }
    if (source == DeviceSources.k10) {
      disarmK10Global();
      _k10WorkMode = K10WorkMode.custom;
      _clearK10Acks();
      _k10ForwardArmed = _k10AutoRfAck = false;
    }
  }

  void _relayRf(
    List<int> frame,
    String key,
    String source,
    bool Function() enabled, {
    required Duration? dedupeWindow,
    bool gate = false,
    bool ack = false,
    K10TxPriority? priority,
    VoidCallback? onAccepted,
  }) {
    final now = _clock.now();
    if (!_rfSourceReady(source) || !enabled()) {
      _recordRfRelay('not-ready');
      return;
    }
    if (frame.length < 16 ||
        frame.length >
            (source == DeviceSources.k10 ? K10AprsTx.maxFrameLength : 330)) {
      _recordRfRelay('frame-size');
      return;
    }
    final cps = k10.aprsSettings;
    final snapshot = cps.lastSnapshot;
    if (source != DeviceSources.k10) {
      final last = _lastRfRelay[source];
      if (last != null &&
          now.difference(last).inSeconds < _rfGapSeconds(source, snapshot)) {
        _recordRfRelay('rate-limit');
        return;
      }
    }
    final dedupeKey = '$source:$key';
    if (dedupeWindow != null &&
        !_rfRelayDedupe.accept(dedupeKey, window: dedupeWindow)) {
      _recordRfRelay('duplicate');
      return;
    }
    final epoch = _rfEpoch;
    final downlinkEpoch = _igateDownlinkEpoch;
    bool currentSession() =>
        _rfEpoch == epoch && (!gate || _igateDownlinkEpoch == downlinkEpoch);
    bool allowed() => currentSession() && _rfSourceReady(source) && enabled();
    unawaited(() async {
      try {
        if (!allowed()) throw K10AprsFailure.txCancelled;
        final String? error;
        if (source == DeviceSources.k10) {
          final selected =
              priority ??
              (ack
                  ? K10TxPriority.ack
                  : (gate
                        ? K10TxPriority.gateMessage
                        : K10TxPriority.digipeat));
          final request = cps.scheduleTransmit(
            snapshot!,
            frame,
            allowed: allowed,
            priority: selected,
            key: dedupeKey,
            lifetime: Duration(
              seconds: ack
                  ? 65
                  : (selected == K10TxPriority.digipeat ? 20 : 65),
            ),
          );
          _recordRfRelay(ack ? 'ack-queued' : 'tx-queued');
          await request;
          error = null;
        } else {
          _lastRfRelay[source] = now;
          error = source == DeviceSources.tnc
              ? _tnc.sendAx25(frame)
              : _audio.sendAx25(frame, allowed: allowed);
        }
        if (error != null) throw StateError(error);
        if (_disposed || !currentSession()) return;
        if (gate) {
          igateToRf++;
          igateLastReject = '';
        }
        _onIncrementPacketsTx?.call();
        final txAt = _clock.now();
        _onSetLastTx?.call(txAt);
        _lastRfRelay[source] = txAt;
        rfRelayStatus = RfStatus.txAccepted;
        _recordRfRelay(ack ? 'ack-accepted' : 'tx-accepted');
        final line = Ax25.decodeToTnc2(frame) ?? key;
        _onPushPacket?.call(
          Packet(
            line,
            RfRelay.source(line) ?? _call,
            'APRS',
            'relay',
            txAt,
            source: source,
            info: _loc.k10RfTxAccepted,
          ),
        );
        onAccepted?.call();
      } catch (e) {
        if (_disposed || !currentSession()) return;
        if (e == K10AprsFailure.txCancelled ||
            e == K10AprsFailure.busy ||
            e == K10AprsFailure.conflict) {
          if (dedupeWindow != null) _rfRelayDedupe.forget(dedupeKey);
          _recordRfRelay(
            e == K10AprsFailure.busy ? 'queue-full' : 'tx-cancelled',
          );
        } else {
          rfRelayStatus = RfStatus.txUnconfirmed;
          _recordRfRelay('tx-error');
          _log(
            LogLevel.warn,
            _sourceName(source),
            '${_loc.k10RfTxUnconfirmed}: $e',
          );
        }
      }
      if (!_disposed) _notify();
    }());
  }

  void _gatePacket(String line, String source, {String? associatedRecipient}) {
    Set<String> forwardCalls() =>
        source == DeviceSources.k10 && _k10OwnsRelay
            ? _k10ForwardCalls
            : _rfForwardCalls;
    final heard = _rfHeard[source]?.active() ?? <String>{};
    final src = RfRelay.source(line);
    final local = _rfCallFor(source);
    void reject(String reason) {
      igateLastReject = reason;
      _recordRfRelay('gate-$reason');
    }

    if (src == null || local == null || Igate.noRfGateMarker(line)) {
      reject('invalid-or-no-rf-gate');
      return;
    }
    if (source == DeviceSources.k10 &&
        (src == local || src == _call.toUpperCase())) {
      reject('own-packet');
      return;
    }
    if (heard.contains(src)) {
      reject('sender-heard-rf');
      return;
    }
    final position = RfRelay.position(line);
    String? recipient = associatedRecipient;
    if (position) {
      if (recipient == null &&
          (!forwardCalls().contains(src) || heard.isEmpty)) {
        reject('position-not-allowed');
        return;
      }
    } else {
      final decision = Igate.toRf(
        tnc2: line,
        heardOnRf: heard,
        myFullCall: local,
        allowMessages: true,
      );
      if (!decision.ok) {
        reject(decision.reason);
        return;
      }
      recipient = Igate.messageAddressee(line.substring(line.indexOf(':') + 1));
    }
    if (recipient != null &&
        ((source == DeviceSources.k10 && recipient == local) ||
            !heard.contains(recipient) ||
            _internetHeard.contains(recipient))) {
      reject('recipient-not-local-rf-only');
      return;
    }
    final out = RfRelay.thirdParty(
      line,
      local,
      rfHeader: source == DeviceSources.k10
          ? 'APALOC'
          : (_pathFor?.call(source) ?? ''),
    );
    final key = RfRelay.key(line);
    if (out == null || key == null) {
      reject('invalid-third-party');
      return;
    }
    final frame = Ax25.encodeTnc2(out);
    if (frame == null) {
      reject('invalid-frame');
      return;
    }
    final target = recipient;
    bool stillEligible() {
      final current = _rfHeard[source];
      if (current?.contains(src) == true) return false;
      if (target != null &&
          (current?.contains(target) != true ||
              _internetHeard.contains(target))) {
        return false;
      }
      if (position &&
          target == null &&
          (!forwardCalls().contains(src) ||
              (current?.active().isEmpty ?? true))) {
        return false;
      }
      return true;
    }

    _relayRf(
      frame,
      key,
      source,
      () =>
          _igateDownlinkSource == source &&
          igateIsVerified &&
          !_passcodeInvalid &&
          _consent(ConsentScope.igate) &&
          (source != DeviceSources.k10 || _k10ForwardArmed) &&
          stillEligible(),
      gate: true,
      priority: position
          ? K10TxPriority.gatePosition
          : K10TxPriority.gateMessage,
      dedupeWindow: position
          ? const Duration(minutes: 5)
          : const Duration(seconds: 60),
      onAccepted: !position && target != null && source == DeviceSources.k10
          ? () {
              final cached = _igatePositions[src];
              if (cached != null &&
                  _clock.now().difference(cached.at) < _igatePositionTtl &&
                  stillEligible()) {
                _gatePacket(cached.line, source, associatedRecipient: target);
              }
            }
          : null,
    );
  }

  void handlePkwdwplFix(PkwdwplFix fix) {
    if (_disposed) return;
    _onPushPacket?.call(
      Packet(
        fix.raw,
        fix.callsign,
        'WPL',
        'position',
        _clock.now(),
        source: DeviceSources.pkwdwpl,
        info:
            '${fix.latitude.toStringAsFixed(4)}, '
            '${fix.longitude.toStringAsFixed(4)}'
            '${fix.courseDegrees == null ? '' : ' · ${fix.courseDegrees!.toStringAsFixed(0)}°'}'
            '${fix.checksumValid ? '' : ' · 校验不符'}',
      ),
    );
    if (fix.statusValid && igateEnabled) {
      final key =
          '${fix.callsign}|${fix.latitude.toStringAsFixed(5)}|'
          '${fix.longitude.toStringAsFixed(5)}';
      if (!_gatedWaypoints.contains(key)) {
        final line = Igate.waypointTnc2(
          callsign: fix.callsign,
          lat: fix.latitude,
          lng: fix.longitude,
          symbolTable: fix.symbolTable,
          symbolCode: fix.symbolCode,
        );
        if (line != null && gateRfToIsLine(line)) {
          if (_gatedWaypoints.length > 2000) _gatedWaypoints.clear();
          _gatedWaypoints.add(key);
        }
      }
    }
    if (!fix.statusValid) {
      _log(LogLevel.debug, '航点', '${fix.callsign} 状态为 V（GPS 未定位）');
    }
    _notify();
  }

  @override
  K10WorkMode get k10WorkMode => _k10WorkMode;

  @override
  bool get k10ForwardArmed => _k10ForwardArmed;

  bool get canArmK10Forwarding => _k10RfReady;

  @override
  bool get k10GlobalTxReady => _k10GlobalTxArmed && _k10RfReady;

  @override
  bool get k10ScheduledByApp =>
      _k10GlobalTxArmed && _curDataSource == DeviceSources.k10;

  @override
  bool get canK10Transmit =>
      !_disposed &&
      k10.receivingAprs &&
      !_blacklistBlocked &&
      _consent(ConsentScope.rf);

  @override
  bool get usingRf => _isUsingRf?.call() ?? false;

  @override
  bool get rfBeaconEnabled => _curDataSource == DeviceSources.k10
      ? k10GlobalTxReady
      : (_isRfBeaconEnabled?.call() ?? true);

  @override
  bool get beaconEnabled => _isBeaconEnabled?.call() ?? false;

  @override
  int get beaconAmbiguity => _beaconAmbiguity?.call() ?? 0;

  @override
  bool get myPositionReportable => _myPositionReportable?.call() ?? false;

  @override
  double? get myLat => _myLat?.call();

  @override
  double? get myLng => _myLng?.call();

  @override
  double? get myAlt => _myAlt?.call();

  @override
  int get pendingK10AckCount => k10.aprsSettings.pendingAckCount;

  @override
  int get pendingK10TxCount => k10.aprsSettings.pendingTxCount;

  @override
  String get myFullCall => _call;

  @override
  String get dataSourceMsg => _curDataSourceMsg;

  @override
  bool get msgLinkUp => _curDataSourceMsg == DeviceSources.k10
      ? k10GlobalTxReady
      : _linkUp(_curDataSourceMsg);

  @override
  List<AprsMsg> get messages => _messages?.call() ?? const [];

  @override
  bool ensureRfConsent([VoidCallback? then]) => _ensureRfConsent(then);

  @override
  void reloadUi() => _onReloadUi?.call();

  @override
  Future<String?> guardDeviceConnect(String src) =>
      _onGuardDeviceConnect?.call(src) ?? Future.value(null);

  @override
  String? deviceBoundBy(String? deviceId) => _onDeviceBoundBy?.call(deviceId);

  @override
  void beginK10Connect() {
    stopK10Reconnect();
    _onBeginK10Connect?.call();
  }

  @override
  void adoptK10Link(bool up) {
    if (_onAdoptK10Link case final adopt?) {
      adopt(up);
      _scheduleK10SetupRestore();
      _notify();
      return;
    }
    if (up || !k10On) stopK10Reconnect();
    if (!up) rfSessionEnded(DeviceSources.k10);
    if (!up && canRetryK10) startK10Reconnect();
    _onSetLinkUp?.call(DeviceSources.k10, up);
    _notify();
    _onUpdateNotification?.call();
  }

  @override
  void armK10Forwarding(bool enabled) {
    if (!enabled) {
      discardK10SavedSetup();
      rfSessionEnded(DeviceSources.k10);
      endK10SetupSession();
      _k10ForwardArmed = false;
      _notify();
      return;
    }
    final epoch = _rfEpoch;
    if (!k10On || !k10.connected || k10Mode != 'app') return;
    if (!_ensureIgateConsent(() {
          if (!_disposed && _rfEpoch == epoch) armK10Forwarding(true);
        }) ||
        !_k10RfReady) {
      return;
    }
    _k10ForwardArmed = true;
    _notify();
  }

  @override
  List<K10RfBlocker> get k10RfBlockers {
    final out = <K10RfBlocker>[];
    if (k10Mode != 'app') out.add(K10RfBlocker.mode);
    if (!k10.connected || !k10On) out.add(K10RfBlocker.link);
    if (!_consent(ConsentScope.rf)) out.add(K10RfBlocker.rfConsent);
    final snapshot = k10.aprsSettings.lastSnapshot;
    if (snapshot == null) {
      out.add(K10RfBlocker.noSnapshot);
      return out;
    }
    if (!snapshot.supportsTx) out.add(K10RfBlocker.firmware);
    if (!k10.aprsSettings.isCurrent(snapshot)) {
      out.add(K10RfBlocker.stale);
    }
    if (snapshot.config.value(K10AprsField.interval) != '0') {
      out.add(K10RfBlocker.interval);
    }
    if (k10RadioCall == null) out.add(K10RfBlocker.call);
    if (k10.aprsSettings.txUncertain) out.add(K10RfBlocker.uncertain);
    return out;
  }

  @override
  String? get k10RadioCall {
    final snapshot = k10.aprsSettings.lastSnapshot;
    if (snapshot == null || !k10.aprsSettings.isCurrent(snapshot)) return null;
    return _k10CallFrom(snapshot.config);
  }

  String? _k10CallFrom(K10AprsConfig config) {
    final call = config.value(K10AprsField.localCall).trim().toUpperCase();
    final ssid = int.tryParse(config.value(K10AprsField.localSsid));
    if (ssid == null || ssid < 0 || ssid > 15) return null;
    final full = ssid == 0 ? call : '$call-$ssid';
    return RfRelay.validCall(full) ? full : null;
  }

  String? _rfCallFor(String source) =>
      source == DeviceSources.k10 ? k10RadioCall : _call.toUpperCase();

  @override
  double? get effectiveAltM => _beaconAltOverrideM?.call() ?? myAlt;

  bool get _k10RfReady =>
      k10Mode == 'app' &&
      k10On &&
      canK10Transmit &&
      k10RadioCall != null &&
      k10.aprsSettings.lastSnapshot?.supportsTx == true &&
      k10.aprsSettings.isCurrent(k10.aprsSettings.lastSnapshot!) &&
      k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.interval) ==
          '0' &&
      K10AprsTx.validPreamble(k10.aprsSettings.lastSnapshot!.config) &&
      !k10.aprsSettings.txUncertain;

  bool _rfSourceReady(String source) =>
      !_disposed &&
      !_blacklistBlocked &&
      _consent(ConsentScope.rf) &&
      switch (source) {
        DeviceSources.tnc =>
          _tncOn &&
              _linkUp(DeviceSources.tnc) &&
              _tnc.connected &&
              _tnc.supportsTx,
        DeviceSources.audio =>
          _audioOn &&
              _linkUp(DeviceSources.audio) &&
              _audio.connected &&
              _audio.config.txEnabled,
        DeviceSources.k10 => _k10RfReady,
        _ => false,
      };

  void disarmK10Global({bool restoreRoutes = false}) {
    final wasArmed = _k10GlobalTxArmed;
    _k10GlobalTxArmed = false;
    _onSetK10GlobalTxArmed?.call(false);
    _onRemoveEnabledSource?.call(DeviceSources.k10);
    if (wasArmed) {
      if (_curDataSource == DeviceSources.k10) {
        _onSetBeaconEnabled?.call(false, false);
      }
      _onClearPendingMsgTx?.call();
      _onSetConnected?.call(
        _curDataSource != DeviceSources.k10 && _linkUp(_curDataSource),
      );
    }
    if (restoreRoutes) {
      if (_curDataSource == DeviceSources.k10) {
        _onSetDataSource?.call(_k10PreviousPos ?? DeviceSources.aprsIs);
      }
      if (_curDataSourceMsg == DeviceSources.k10) {
        _onSetDataSourceMsg?.call(_k10PreviousMsg ?? DeviceSources.aprsIs);
      }
      if (_k10PreviousExtras != null) {
        _onSetPosTxExtra?.call(
          _k10PreviousExtras!.where(_curEnabledSources.contains).toList(),
        );
      }
      _k10PreviousPos = _k10PreviousMsg = null;
      _k10PreviousExtras = null;
    }
  }

  @override
  bool useK10ForMessages() {
    if (_disposed ||
        k10PresetBlockers(K10WorkMode.bluetoothTnc).isNotEmpty ||
        !_ensureRfConsent(useK10ForMessages)) {
      return false;
    }
    k10Mode = 'app';
    if (_k10WorkMode == K10WorkMode.radio) _k10WorkMode = K10WorkMode.custom;
    rfFeedbackEnabled = true;
    _routeK10Messages();
    setK10SetupMessageRoute(true);
    _onSetLinkUp?.call(DeviceSources.k10, k10.connected);
    _onRefreshConnected?.call();
    _onRefreshFilter?.call();
    _onPersist?.call();
    _notify();
    _onUpdateNotification?.call();
    return true;
  }

  void _routeK10Messages() {
    if (_curDataSourceMsg != DeviceSources.k10) {
      _k10PreviousMsg = _curDataSourceMsg;
    }
    _onClearPendingMsgTx?.call();
    _k10GlobalTxArmed = true;
    _onSetK10GlobalTxArmed?.call(true);
    _onAddEnabledSource?.call(DeviceSources.k10);
    _onSetDataSourceMsg?.call(DeviceSources.k10);
  }

  @override
  bool get k10SetupBusy => _k10SetupBusy;

  void setK10SetupMessageRoute(bool useK10) {
    final setup = _lastK10Setup;
    if (setup == null ||
        setup.device != _k10SetupPeer ||
        !setup.request.mode.sendsMessages ||
        setup.routeMessages == useK10) {
      return;
    }
    _updateK10SavedOptions(setup.withOptions(routeMessages: useK10));
  }

  void _updateK10SavedOptions(K10SavedSetup setup) {
    _lastK10Setup = setup;
    if (_k10WorkMode == K10WorkMode.custom) {
      _k10SetupSession = null;
      _scheduleK10SetupRestore();
    }
    _onPersist?.call();
  }

  @override
  K10WorkMode get k10TopologyMode {
    if (_k10WorkMode != K10WorkMode.custom) return _k10WorkMode;
    final last = _lastK10Setup;
    return last != null && last.device == _k10SetupPeer
        ? last.request.mode
        : K10WorkMode.custom;
  }

  @override
  K10BeaconSource? get k10TopologyBeaconSource {
    final last = _lastK10Setup;
    return K10BeaconSource.fromConfig(k10.aprsSettings.lastSnapshot?.config) ??
        (last?.device == _k10SetupPeer ? last?.request.source : null);
  }

  @override
  bool get k10TopologyModeActive => k10.receivingAprs && switch (_k10WorkMode) {
    K10WorkMode.receive => true,
    K10WorkMode.messages => _curDataSourceMsg == DeviceSources.k10 && k10GlobalTxReady,
    K10WorkMode.appBeacon => _k10RfReady,
    K10WorkMode.offlineDigi => rfRelayReady && rfDigipeater,
    K10WorkMode.offlineAck => rfRelayReady && _k10AutoRfAck,
    K10WorkMode.allFeatures =>
        (_lastK10Setup?.routeMessages == false ||
            (k10GlobalTxReady && _curDataSourceMsg == DeviceSources.k10)) &&
        rfRelaySource == DeviceSources.k10 &&
        rfRelayReady && rfDigipeater && _k10AutoRfAck,
    K10WorkMode.receiveGate => igateActive && _k10SessionIgateReady,
    K10WorkMode.twoWayGate => igateActive &&
        _k10SessionIgateReady && _k10SessionIgateTwoWay == true && rfRelayReady,
    K10WorkMode.radio => (int.tryParse(k10.aprsSettings.lastSnapshot?.config
          .value(K10AprsField.interval) ?? '') ?? 0) > 0,
    _ => k10TopologyMode == K10WorkMode.receive,
  };

  @override
  bool get k10SetupNetworkConnected => _linkUp(DeviceSources.aprsIs);

  @override
  bool get k10SetupNetworkReady =>
      k10SetupNetworkConnected && igateIsVerified && !_passcodeInvalid;

  @override
  bool get k10SetupPositionReady => _k10PositionReadyNow();

  @override
  bool get k10SetupBeaconReady =>
      _k10WorkMode.sendsAppBeacon && !_k10SetupBusy && _k10RfReady;

  (String, String)? get _k10SetupPeer {
    final device = k10.device;
    return device == null ? null : (device.id, device.kind);
  }

  Object get _k10SetupAppSettings => (
    _curDataSource, _curDataSourceMsg, _curPosTxExtra.join(','),
    rfRelaySource, rfDigipeater, rfAutoAck, igateEnabled, igateTwoWay,
    k10Mode, k10AutoFeed, k10.autoBeaconEnabled, k10WorkMode,
    beaconEnabled, k10AutoIntervalSec, _call,
  );

  @override
  Future<void> connectK10SetupNetwork() async {
    await _onConnectK10SetupNetwork?.call();
  }

  @override
  Future<bool> locateForK10Setup() async =>
      await _onLocateForK10Setup?.call() ?? false;

  void _checkK10SetupLink() {
    if (_disposed || !k10On || !k10.connected || _k10SetupPeer == null) {
      throw const K10SetupError(K10SetupProblem.link);
    }
    if (!k10.receivingAprs) {
      throw const K10SetupError(K10SetupProblem.wrongTransport);
    }
  }

  @override
  Future<void> readK10SetupRadio() async {
    _checkK10SetupLink();
    if (_k10SetupBusy || k10.historyBusy || k10.aprsSettings.busy) {
      throw const K10SetupError(K10SetupProblem.busy);
    }
    _k10SetupBusy = true;
    _notify();
    try {
      await k10.aprsSettings.read(reuseUnchanged: true);
    } finally {
      _k10SetupBusy = false;
      _notify();
    }
  }

  void _checkK10SetupRequirements(K10SetupRequest request) {
    final mode = request.mode;
    if (_blacklistBlocked && mode != K10WorkMode.receive) {
      throw const K10SetupError(K10SetupProblem.blocked);
    }
    if (request.usesIgate && !k10SetupNetworkReady) {
      throw const K10SetupError(K10SetupProblem.network);
    }
    if (request.needsPosition && !k10SetupPositionReady) {
      throw const K10SetupError(K10SetupProblem.position);
    }
    if (mode.sendsAppBeacon && request.automatic) {
      final interval = int.tryParse(request.interval.trim());
      if (interval == null || interval < 30 || interval > 3600) {
        throw const K10SetupError(K10SetupProblem.invalidValue,
            field: K10AprsField.interval);
      }
      if (_otherRfBeaconEnabled) {
        throw const K10SetupError(K10SetupProblem.duplicateBeacon);
      }
    }
  }

  bool get _otherRfBeaconEnabled =>
      beaconEnabled &&
      rfBeaconEnabled &&
      ((usingRf && _curDataSource != DeviceSources.k10) ||
          _curPosTxExtra.any(
            (source) =>
                source == DeviceSources.tnc || source == DeviceSources.audio,
          ));

  void _checkK10SetupTxConfig(K10SetupRequest request, K10AprsConfig config) {
    if (!request.mode.appTransmits) return;
    try {
      if (request.mode.sendsAppBeacon && k10SetupPositionReady) {
        K10AprsTx.beacon(config, myLat!, myLng!, ambiguity: beaconAmbiguity);
      } else {
        K10AprsTx.raw(config, '>TEST');
      }
    } on K10AprsInputError catch (error) {
      throw K10SetupError(K10SetupProblem.header, field: error.field);
    } on FormatException {
      throw const K10SetupError(K10SetupProblem.header);
    }
  }

  @override
  K10SetupPlan planK10Setup(K10SetupRequest request) {
    _checkK10SetupLink();
    if (!K10WorkMode.guided.contains(request.mode)) {
      throw const K10SetupError(K10SetupProblem.stale);
    }
    if (_k10SetupBusy || (request.readsRadio &&
        (k10.historyBusy || k10.aprsSettings.busy))) {
      throw const K10SetupError(K10SetupProblem.busy);
    }
    _checkK10SetupRequirements(request);
    final cps = k10.aprsSettings;
    final snapshot = request.readsRadio ? cps.lastSnapshot : null;
    var changes = const <K10AprsField, String>{};
    if (request.readsRadio) {
      if (snapshot == null || !cps.isCurrent(snapshot)) {
        throw const K10SetupError(K10SetupProblem.stale);
      }
      if (request.mode.appTransmits && cps.txUncertain) {
        throw K10AprsFailure.txUncertain;
      }
      final radio = request.radioChanges(snapshot.config);
      if (!snapshot.supportsTx &&
          (request.mode != K10WorkMode.receiveGate || radio.values.isNotEmpty)) {
        throw const K10SetupError(K10SetupProblem.firmware);
      }
      if (_k10CallFrom(radio.config) == null) {
        throw const K10SetupError(K10SetupProblem.radioCall);
      }
      _checkK10SetupTxConfig(request, radio.config);
      changes = radio.values;
    }
    final mode = request.mode;
    return K10SetupPlan(
      request: request,
      device: _k10SetupPeer!,
      connection: k10.connectionSession,
      appSettings: _k10SetupAppSettings,
      otherRfSource: (request.usesIgate || mode.forwardsRf) &&
          rfRelaySource != DeviceSources.k10 ? rfRelaySource : null,
      replacesK10Roles: mode != _k10WorkMode &&
          (_k10GlobalTxArmed || k10.autoBeaconEnabled || _k10ForwardArmed ||
              _curDataSource == DeviceSources.k10 ||
              _curDataSourceMsg == DeviceSources.k10 ||
              _k10SessionIgateTwoWay != null),
      snapshot: snapshot,
      changes: changes,
      requiresRestart: changes.isNotEmpty ||
          (request.readsRadio && _k10RestartPending.contains(_k10SetupPeer)),
    );
  }

  void _checkK10SetupPlan(K10SetupPlan plan, {bool applying = false}) {
    _checkK10SetupLink();
    if (_k10SetupPeer != plan.device ||
        k10.connectionSession != plan.connection ||
        plan.appSettings != _k10SetupAppSettings ||
        (plan.snapshot != null &&
            (!identical(k10.aprsSettings.lastSnapshot, plan.snapshot) ||
                !k10.aprsSettings.isCurrent(plan.snapshot!)))) {
      throw const K10SetupError(K10SetupProblem.stale);
    }
    if ((!applying && _k10SetupBusy) || (plan.snapshot != null &&
        (k10.historyBusy || k10.aprsSettings.busy))) {
      throw const K10SetupError(K10SetupProblem.busy);
    }
    _checkK10SetupRequirements(plan.request);
  }

  @override
  bool approveK10Setup(K10SetupPlan plan, VoidCallback resume) {
    _checkK10SetupPlan(plan);
    final mode = plan.request.mode;
    if (plan.request.usesIgate || mode.forwardsRf) {
      return _ensureIgateConsent(resume);
    }
    return mode == K10WorkMode.receive || _ensureRfConsent(resume);
  }

  @override
  Future<void> applyK10Setup(
    K10SetupPlan plan, {
    required bool Function() active,
    required void Function(K10SetupStep) progress,
  }) async {
    final initiallyDisconnected = _isUserDisconnected?.call() ?? false;
    bool sameDevice() =>
        !_disposed && active() && k10On && _k10SetupPeer == plan.device &&
        !(_isResetting?.call() ?? false) &&
        (initiallyDisconnected || !(_isUserDisconnected?.call() ?? false));
    void checkActive() {
      if (!sameDevice()) throw const K10SetupError(K10SetupProblem.cancelled);
    }

    final mode = plan.request.mode;
    void checkConsent() {
      if ((mode != K10WorkMode.receive && !_consent(ConsentScope.rf)) ||
          ((plan.request.usesIgate || mode.forwardsRf) &&
              !_consent(ConsentScope.igate))) {
        throw const K10SetupError(K10SetupProblem.consent);
      }
    }

    checkActive();
    _checkK10SetupPlan(plan);
    checkConsent();
    final peer = _k10SetupPeer!;
    _k10SetupBusy = true;
    _notify();
    try {
      var snapshot = plan.snapshot;
      final cps = k10.aprsSettings;
      if (snapshot != null) {
        progress(K10SetupStep.verifying);
        await cps.read(reuseUnchanged: true);
        checkActive();
        _checkK10SetupPlan(plan, applying: true);
        checkConsent();
      }
      if (plan.changes.isNotEmpty) {
        progress(K10SetupStep.saving);
        checkActive();
        try {
          snapshot = await cps.save(snapshot!, plan.changes);
          _k10RestartPending.add(peer);
        } on K10AprsFailure catch (error) {
          if (error == K10AprsFailure.uncertain) _k10RestartPending.add(peer);
          rethrow;
        }
      }
      if (plan.requiresRestart) {
        progress(K10SetupStep.restarting);
        checkActive();
        try {
          await k10.rebootAfterAprsSave(snapshot!);
        } on K10AprsFailure {
          throw const K10SetupError(K10SetupProblem.restart);
        }
        progress(K10SetupStep.reconnecting);
        await _waitForK10SetupReconnect(
          plan.connection, sameDevice, initiallyDisconnected,
        );
        progress(K10SetupStep.verifying);
        checkActive();
        try {
          final saved = snapshot;
          snapshot = await cps.read();
          final confirmed = snapshot.config.copyBytes();
          final expected = saved!.config.copyBytes();
          if (!snapshot.supportsTx || snapshot.version != saved.version ||
              plan.changes.keys.expand((field) => field.offsets)
                  .any((i) => confirmed[i] != expected[i]) ||
              plan.request.radioChanges(snapshot.config).values.isNotEmpty ||
              _k10CallFrom(snapshot.config) == null) {
            throw const K10SetupError(K10SetupProblem.verify);
          }
        } on K10AprsFailure {
          throw const K10SetupError(K10SetupProblem.verify);
        } on K10AprsInputError {
          throw const K10SetupError(K10SetupProblem.verify);
        }
        _k10RestartPending.remove(peer);
      }
      final phoneBeacon = mode == K10WorkMode.radio &&
          plan.request.source == K10BeaconSource.phone;
      checkActive();
      _checkK10SetupLink();
      checkConsent();
      _checkK10SetupRequirements(plan.request);
      if (phoneBeacon) {
        progress(K10SetupStep.syncingPosition);
        await cps.syncPosition(snapshot!, K10AprsPhoneFix(myLat!, myLng!, myAlt));
        checkActive();
        _checkK10SetupLink();
        checkConsent();
        _checkK10SetupRequirements(plan.request);
      }
      if (snapshot != null && (!cps.isCurrent(snapshot) ||
          !identical(cps.lastSnapshot, snapshot) ||
          (mode.appTransmits && cps.txUncertain))) {
        throw const K10SetupError(K10SetupProblem.stale);
      }
      if (snapshot != null) _checkK10SetupTxConfig(plan.request, snapshot.config);
      progress(K10SetupStep.applying);
      _activateK10Setup(plan.request, snapshot);
      _lastK10Setup = K10SavedSetup(
        plan.request,
        peer,
        snapshot,
        forwardCalls: rfForwardCalls,
        wideLimit: rfWideLimit,
      );
      _k10SetupStarted = true;
      _k10SetupSession = k10.connectionSession;
      if (_onPersistK10Setup case final persist?) {
        try {
          await persist();
        } catch (error) {
          _onPersist?.call();
          _log(LogLevel.warn, 'K10', 'APRS setup save: $error');
          throw const K10SetupError(K10SetupProblem.communication);
        }
      } else {
        _onPersist?.call();
      }
    } finally {
      _k10SetupBusy = false;
      _notify();
    }
  }

  Future<void> _waitForK10SetupReconnect(
    int originalConnection, bool Function() sameDevice, bool initiallyDisconnected,
  ) async {
    final result = Completer<void>();
    Timer? retry;
    Timer? historyStart;
    bool eligible() => !result.isCompleted && sameDevice() &&
        !(_isPermanentlyDown?.call(DeviceSources.k10) ?? false);
    bool connected() => k10.receivingAprs &&
        k10.connectionSession != originalConnection;
    void check() {
      if (result.isCompleted) return;
      if (!eligible()) {
        result.completeError(const K10SetupError(K10SetupProblem.cancelled));
      } else if (connected() && !k10.historyBusy && !k10.aprsSettings.busy &&
          historyStart?.isActive != true) {
        historyStart = Timer(const Duration(milliseconds: 300), () {
          if (eligible() && connected() && !k10.historyBusy &&
              !k10.aprsSettings.busy) {
            result.complete();
          }
        });
      }
    }
    void schedule(int attempt) {
      if (result.isCompleted) return;
      retry = Timer(Duration(seconds: [8, 16, 32][attempt.clamp(0, 2)]), () async {
        check();
        final needsWizardRetry = !k10.config.autoReconnect ||
            (initiallyDisconnected && (_isUserDisconnected?.call() ?? false));
        if (eligible() && needsWizardRetry && !k10.connected &&
            !k10.connecting && !(_isConnectingAll?.call() ?? false)) {
          try {
            await connectK10(allowed: eligible);
          } catch (error) {
            _log(LogLevel.warn, 'K10', 'Reconnect: $error');
          }
          check();
        }
        schedule(attempt + 1);
      });
    }
    final deadline = Timer(const Duration(minutes: 2), () {
      if (!result.isCompleted) {
        result.completeError(const K10SetupError(K10SetupProblem.reconnect));
      }
    });
    k10.addListener(check);
    schedule(0);
    check();
    try {
      await result.future;
    } finally {
      k10.removeListener(check);
      deadline.cancel();
      historyStart?.cancel();
      retry?.cancel();
    }
  }

  void _activateK10Setup(
    K10SetupRequest request,
    K10AprsSnapshot? snapshot, {
    bool restoring = false,
    bool routeMessages = true,
  }) {
    final mode = request.mode;
    final armAutoBeacon = restoring ? _k10ResumeAutoBeacon : request.automatic;
    if (!restoring) {
      _k10SessionIgateTwoWay = request.usesIgate ? request.twoWayIgate : null;
    }
    final sharedRf = _k10SessionIgateTwoWay != null || mode.forwardsRf;
    final saved = restoring ? _lastK10Setup : null;
    final calls = saved?.forwardCalls ?? rfForwardCalls;
    final wideLimit = saved?.wideLimit ?? rfWideLimit;
    final ownedRf = _k10OwnsRelay || _rfRelaySource == DeviceSources.k10;
    if (sharedRf || ownedRf) {
      clearRfSession(preserveRfPolicy: true);
      _igateDedupe.clear();
      _heard.clear();
      _k10OwnsRelay = sharedRf;
      if (sharedRf) {
        rfForwardCalls = Set.of(calls);
        rfWideLimit = wideLimit;
      }
    } else {
      _clearK10Acks();
    }
    disarmK10Global(restoreRoutes: true);
    k10.stopAutoBeacon();
    k10Mode = mode.appTransmits ? 'app' : 'radio';
    k10AutoFeed = mode == K10WorkMode.radio &&
        request.source == K10BeaconSource.phone;
    _lastK10FeedAt = k10AutoFeed ? _clock.now() : null;
    _k10ForwardArmed = mode.forwardsRf;
    if (mode.digipeats) rfDigipeater = true;
    _k10AutoRfAck = mode.repliesToMessages;
    if (mode.sendsMessages && routeMessages) {
      rfFeedbackEnabled = true;
      _routeK10Messages();
    }
    if (mode.sendsAppBeacon) {
      if (!restoring && request.automatic) {
        k10AutoFollow = false;
        k10AutoIntervalSec = int.parse(request.interval.trim());
      }
      if (armAutoBeacon && !k10.armAutoBeacon(snapshot!, _clock.now())) {
        throw const K10SetupError(K10SetupProblem.stale);
      }
      rfFeedbackEnabled = true;
    }
    _k10WorkMode = mode;
    _k10ResumeAutoBeacon = mode.sendsAppBeacon && k10.autoBeaconEnabled;
    _onSetLinkUp?.call(DeviceSources.k10, k10.connected);
    _onRefreshConnected?.call();
    _onRefreshFilter?.call();
    _notify();
    _onUpdateNotification?.call();
  }

  void _onK10Changed() {
    if (!k10On ||
        (_k10SetupStarted && _lastK10Setup?.device != _k10SetupPeer) ||
        (k10.status == K10Status.idle && !k10.rebootingAfterSave)) {
      endK10SetupSession();
    } else if (k10.receivingAprs && _k10WorkMode.sendsAppBeacon) {
      _k10ResumeAutoBeacon = k10.autoBeaconEnabled;
    }
    _scheduleK10SetupRestore();
    _notify();
  }

  void _scheduleK10SetupRestore({
    Duration delay = const Duration(milliseconds: 300),
  }) {
    final setup = _lastK10Setup;
    if (setup == null ||
        _k10RestoreTimer != null ||
        !_canRestoreK10Setup(setup) ||
        _k10SetupSession == k10.connectionSession) {
      return;
    }
    _k10RestoreTimer = _timers.once(delay, () {
      _k10RestoreTimer = null;
      unawaited(_restoreK10Setup(setup));
    });
  }

  K10SavedSetup? get _startedK10Setup {
    final setup = _lastK10Setup;
    if (!_k10SetupStarted || !k10On || setup?.device != _k10SetupPeer) {
      return null;
    }
    return setup;
  }

  bool _canRestoreK10Setup(K10SavedSetup setup) {
    final request = setup.request;
    return !_disposed &&
        identical(setup, _startedK10Setup) &&
        k10.receivingAprs &&
        !(_isUserDisconnected?.call() ?? false) &&
        !(_isResetting?.call() ?? false) &&
        !_k10SetupBusy &&
        !k10.historyBusy &&
        !k10.aprsSettings.busy &&
        (request.mode == K10WorkMode.receive ||
            (!_blacklistBlocked && _consent(ConsentScope.rf))) &&
        (!(_k10SessionIgateTwoWay != null || request.mode.forwardsRf) ||
            _consent(ConsentScope.igate));
  }

  Future<void> _restoreK10Setup(K10SavedSetup setup) async {
    final session = k10.connectionSession;
    if (!_canRestoreK10Setup(setup) || _k10SetupSession == session) return;
    _k10SetupSession = session;
    final request = setup.request;
    final cps = k10.aprsSettings;
    try {
      K10AprsSnapshot? snapshot;
      if (request.readsRadio) {
        snapshot = await cps.read(reuseUnchanged: true);
        if (!identical(setup, _lastK10Setup)) {
          _scheduleK10SetupRestore();
          return;
        }
        if (!_canRestoreK10Setup(setup) ||
            k10.connectionSession != session ||
            !cps.isCurrent(snapshot) ||
            !identical(snapshot, cps.lastSnapshot))
          return;
        if (!setup.matchesRadio(snapshot) ||
            (request.mode.appTransmits &&
                (!snapshot.supportsTx || cps.txUncertain))) {
          throw const K10SetupError(K10SetupProblem.verify);
        }
        _checkK10SetupTxConfig(request, snapshot.config);
      }
      _activateK10Setup(
        request,
        snapshot,
        restoring: true,
        routeMessages: setup.routeMessages,
      );
      if (request.mode == K10WorkMode.radio &&
          request.source == K10BeaconSource.phone) {
        _lastK10FeedAt = null;
        maybeFeedK10Position();
      }
    } on K10AprsFailure catch (error) {
      _log(LogLevel.warn, 'K10', 'APRS setup restore: ${error.name}');
      if (_k10SetupRetrySession != session &&
          (error == K10AprsFailure.timeout ||
              error == K10AprsFailure.transport) &&
          k10.connectionSession == session &&
          _canRestoreK10Setup(setup)) {
        _k10SetupRetrySession = session;
        _k10SetupSession = null;
        _scheduleK10SetupRestore(delay: const Duration(seconds: 2));
      }
    } on K10SetupError catch (error) {
      _log(LogLevel.warn, 'K10', 'APRS setup restore: ${error.problem.name}');
    }
  }

  void _rememberK10AutoBeaconOff() {
    _k10ResumeAutoBeacon = false;
    final setup = _lastK10Setup;
    if (setup == null ||
        setup.device != _k10SetupPeer ||
        !setup.request.mode.sendsAppBeacon ||
        !setup.request.automatic)
      return;
    _updateK10SavedOptions(setup.withOptions(automatic: false));
  }

  void discardK10SavedSetup() {
    if (_lastK10Setup == null) return;
    _lastK10Setup = null;
    _k10SetupStarted = false;
    _onPersist?.call();
  }

  void endK10SetupSession() {
    _k10SetupStarted = false;
    _k10ResumeAutoBeacon = false;
    _k10SessionIgateTwoWay = null;
    _k10OwnsRelay = false;
    _k10SetupSession = null;
    _k10SetupRetrySession = null;
    _k10RestoreTimer?.cancel();
    _k10RestoreTimer = null;
  }

  @override
  Future<void> sendK10SetupBeacon() async {
    if (!k10SetupBeaconReady) {
      throw const K10SetupError(K10SetupProblem.link);
    }
    if (!k10SetupPositionReady) {
      throw const K10SetupError(K10SetupProblem.position);
    }
    final cps = k10.aprsSettings;
    final snapshot = cps.lastSnapshot!;
    final packet = _buildK10PositionBeacon(snapshot.config);
    await cps.scheduleTransmit(
      snapshot,
      packet.bytes,
      priority: K10TxPriority.manual,
      allowed: () => k10SetupBeaconReady && k10SetupPositionReady,
    );
    if (!_disposed) noteK10Tx(packet.preview);
  }

  @override
  List<String> k10PresetBlockers(K10WorkMode mode) {
    if (mode == K10WorkMode.custom) return const [];
    final out = <String>[];
    if (!k10On || !k10.receivingAprs) out.add('link');
    if (mode.appTransmits) {
      final snapshot = k10.aprsSettings.lastSnapshot;
      if (snapshot == null) {
        out.add('read-config');
      } else {
        if (!snapshot.supportsTx) out.add('firmware');
        if (!k10.aprsSettings.isCurrent(snapshot)) out.add('stale');
        if (snapshot.config.value(K10AprsField.interval) != '0') {
          out.add('native-interval-0');
        }
        if (k10RadioCall == null) out.add('callsign-ssid');
        if (!K10AprsTx.validPreamble(snapshot.config)) out.add('preamble');
        if (mode.repliesToMessages &&
            snapshot.config.value(K10AprsField.autoReply) != '0') {
          out.add('native-auto-reply-off');
        }
        try {
          K10AprsTx.raw(snapshot.config, '>TEST');
        } catch (_) {
          out.add('aprs-header');
        }
      }
      if (k10.aprsSettings.txUncertain) out.add('tx-uncertain');
      if (_blacklistBlocked) out.add('blocked');
      if (k10.aprsSettings.busy) out.add('cps-busy');
    }
    return out;
  }

  @override
  bool applyK10WorkMode(K10WorkMode mode) {
    if (_disposed) return false;
    if (mode == K10WorkMode.custom) {
      _k10WorkMode = mode;
      discardK10SavedSetup();
      endK10SetupSession();
      _notify();
      return true;
    }
    if (k10PresetBlockers(mode).isNotEmpty) return false;
    if (mode.requiresWizard) return false;
    final tx = mode.appTransmits;
    final gate =
        mode == K10WorkMode.receiveGate || mode == K10WorkMode.twoWayGate;
    final forward =
        mode == K10WorkMode.offlineDigi ||
        mode == K10WorkMode.offlineAck ||
        mode == K10WorkMode.twoWayGate;
    if ((gate || forward) && !_ensureIgateConsent()) return false;
    if (tx && !_ensureRfConsent()) return false;
    clearRfSession(preserveRfPolicy: true);
    endK10SetupSession();
    disarmK10Global(restoreRoutes: true);
    k10.stopAutoBeacon();
    _onSetBeaconEnabled?.call(false, false);
    k10Mode = tx ? 'app' : 'radio';
    _k10OwnsRelay = true;
    rfForwardCalls = {};
    rfWideLimit = 1;
    _k10ForwardArmed = forward && _k10RfReady;
    rfDigipeater = mode == K10WorkMode.offlineDigi && _k10ForwardArmed;
    _k10AutoRfAck = mode == K10WorkMode.offlineAck && _k10ForwardArmed;
    rfFeedbackEnabled = tx;
    _k10SessionIgateTwoWay = gate
        ? mode == K10WorkMode.twoWayGate && _k10ForwardArmed
        : null;
    _igateDedupe.clear();
    _heard.clear();
    if (mode == K10WorkMode.bluetoothTnc) {
      _k10PreviousPos = _curDataSource;
      _k10PreviousExtras = List<String>.of(_curPosTxExtra);
      _routeK10Messages();
      _onSetDataSource?.call(DeviceSources.k10);
      _onSetPosTxExtra?.call(const []);
    }
    _k10WorkMode = mode;
    _lastK10Setup = null;
    _onSetLinkUp?.call(DeviceSources.k10, k10.connected);
    _onRefreshConnected?.call();
    _onRefreshFilter?.call();
    _onPersist?.call();
    _notify();
    _onUpdateNotification?.call();
    return true;
  }

  @override
  void setK10Mode(String v) {
    final m = v == 'app' ? 'app' : 'radio';
    if (k10Mode == m) return;
    if (rfRelaySource == DeviceSources.k10) clearRfSession();
    endK10SetupSession();
    disarmK10Global(restoreRoutes: true);
    _clearK10Acks();
    _k10WorkMode = K10WorkMode.custom;
    _lastK10Setup = null;
    _k10ForwardArmed = _k10AutoRfAck = false;
    k10Mode = m;
    k10.stopAutoBeacon();
    _onPersist?.call();
    _notify();
  }

  @override
  void setK10AutoFeed(bool v) {
    if (k10AutoFeed == v) return;
    if (_lastK10Setup?.request.mode == K10WorkMode.radio)
      discardK10SavedSetup();
    k10AutoFeed = v;
    _onPersist?.call();
    _notify();
  }

  void maybeFeedK10Position() {
    if (k10Mode != 'radio' || !k10AutoFeed || !k10On || !k10.connected) return;
    if (_lastK10Setup != null && _k10WorkMode == K10WorkMode.custom) return;
    if (!canK10Transmit) return;
    final snapshot = k10.aprsSettings.lastSnapshot;
    if (snapshot == null) return;
    final now = _clock.now();
    final last = _lastK10FeedAt;
    if (last != null && now.difference(last).inSeconds < 30) return;
    final lat = myLat;
    final lng = myLng;
    if (lat == null || lng == null || !myPositionReportable) return;
    _lastK10FeedAt = now;
    unawaited(
      k10.aprsSettings
          .syncPosition(snapshot, K10AprsPhoneFix(lat, lng, myAlt))
          .catchError((_) {}),
    );
  }

  bool _k10PositionReadyNow() =>
      myPositionReportable &&
      (myLat?.abs() ?? double.infinity) <= 90 &&
      (myLng?.abs() ?? double.infinity) <= 180 &&
      (!(_isMyFixCoarse?.call() ?? false) ||
          (_isBeaconForceCoarse?.call() ?? false) ||
          (_locationMode?.call() ?? '') == 'network');

  @override
  void setK10AutoFollow(bool v) {
    if (k10AutoFollow == v) return;
    k10AutoFollow = v;
    k10.stopAutoBeacon(manual: true);
    _onPersist?.call();
    _notify();
  }

  @override
  void setK10AutoIntervalSec(int v) {
    final n = v.clamp(30, 3600);
    if (k10AutoIntervalSec == n) return;
    k10AutoIntervalSec = n;
    _onPersist?.call();
    _notify();
  }

  @override
  void noteK10Tx(String tnc2, {String kind = 'position', String? info}) {
    if (_disposed) return;
    final now = _clock.now();
    _lastRfRelay[DeviceSources.k10] = now;
    noteRfTx(tnc2);
    _onSetLastTx?.call(now);
    _onIncrementPacketsTx?.call();
    _onPushPacket?.call(
      Packet(
        tnc2,
        RfRelay.source(tnc2) ?? _call,
        'APRS',
        kind,
        now,
        source: DeviceSources.k10,
        info: info ?? '蓝牙 APRS 发射',
      ),
    );
    _log(LogLevel.info, 'K10', '${_loc.k10RfTxAccepted}：${_trunc(tnc2)}');
    _notify();
  }

  void noteRfTx(String line) {
    if (!rfFeedbackEnabled) return;
    final now = _clock.now();
    if (RfRelay.position(line)) {
      _rfBeaconKey = RfRelay.key(line);
      _rfBeaconAt = now;
      rfFeedback = RfStatus.waitingIngress;
      _rfFeedbackGate = null;
    }
    final colon = line.indexOf(':');
    if (colon >= 0) {
      final message = _rfAckMsgRe.firstMatch(line.substring(colon + 1));
      if (message != null) {
        _rfAckPeer = message.group(1)!.trim();
        _rfAckLocal = RfRelay.source(line);
        _rfAckId = message.group(2);
        _rfAckAt = now;
        if (_hasK10Receipt(_rfAckPeer!, _rfAckLocal ?? _call, _rfAckId!)) {
          rfMessageFeedback = RfStatus.ack;
          _rfAckId = null;
        } else {
          rfMessageFeedback = RfStatus.waitingAck;
        }
      }
    }
  }

  AprsMsg? _findK10Message(String peer, String from, String id) => _messages
      ?.call()
      .where((m) => m.matchesK10Ack(peer, from, id))
      .firstOrNull;

  bool _hasK10Receipt(String peer, String from, String id) =>
      _findK10Message(peer, from, id)?.acked ?? false;

  bool hasK10PacketReceipt(String line) {
    final colon = line.indexOf(':');
    final from = RfRelay.source(line);
    if (colon < 0 || from == null) return false;
    final message = _rfAckMsgRe.firstMatch(line.substring(colon + 1));
    return message != null &&
        _hasK10Receipt(message[1]!.trim(), from, message[2]!);
  }

  bool get _k10BackgroundTxClear {
    final cps = k10.aprsSettings;
    final last = _lastRfRelay[DeviceSources.k10];
    return !cps.scheduledTxBusy &&
        !cps.busy &&
        (last == null ||
            _clock.now().difference(last).inSeconds >=
                _rfGapSeconds(DeviceSources.k10, cps.lastSnapshot));
  }

  void tickK10Beacon() {
    final now = _clock.now();
    if (_rfBeaconKey != null &&
        _rfBeaconAt != null &&
        now.difference(_rfBeaconAt!).inSeconds > 120) {
      _rfBeaconKey = null;
      if (rfFeedback == RfStatus.waitingIngress) {
        rfFeedback = RfStatus.noIngress;
        _notify();
      }
    }
    if (_rfAckId != null &&
        _rfAckAt != null &&
        now.difference(_rfAckAt!).inMinutes >= 5) {
      _rfAckId = null;
      rfMessageFeedback = RfStatus.noAck;
      _notify();
    }
    if (k10ScheduledByApp ||
        !k10.autoBeaconEnabled ||
        k10AutoFollow ||
        !_k10BackgroundTxClear) {
      return;
    }
    unawaited(
      k10.tickAutoBeacon(
        _clock.now(),
        intervalSeconds: k10AutoIntervalSec,
        allowed: () =>
            k10On &&
            canK10Transmit &&
            !k10ScheduledByApp &&
            (!_k10WorkMode.sendsAppBeacon || !_otherRfBeaconEnabled),
        positionReady: _k10PositionReadyNow,
        packet: _buildK10PositionBeacon,
        onSent: (packet) => noteK10Tx(packet.preview),
      ),
    );
  }

  void k10FollowBeacon() {
    if (k10ScheduledByApp ||
        !k10AutoFollow ||
        !k10.autoBeaconEnabled ||
        usingRf ||
        !_k10BackgroundTxClear) {
      return;
    }
    if (!k10On || !canK10Transmit || !_k10PositionReadyNow()) return;
    final snapshot = k10.autoBeaconSnapshot;
    if (snapshot == null) return;
    final K10AprsPacket packet;
    try {
      packet = _buildK10PositionBeacon(snapshot.config);
    } on FormatException {
      k10.stopAutoBeacon(failure: K10AprsFailure.txInvalid);
      return;
    }
    unawaited(() async {
      try {
        final sent = await k10.followBeacon(
          snapshot,
          packet,
          allowed: () =>
              k10On &&
              canK10Transmit &&
              _k10PositionReadyNow() &&
              !k10ScheduledByApp,
        );
        if (sent) noteK10Tx(packet.preview);
      } catch (_) {}
    }());
  }

  K10AprsPacket _buildK10PositionBeacon(K10AprsConfig config) => K10AprsTx.beacon(
    config,
    myLat!,
    myLng!,
    ambiguity: beaconAmbiguity,
    heartRate: _beaconHeartRate?.call(),
  );

  void wireK10() {
    k10.onRawAprsFrame = (frame) => digiFrame(frame, DeviceSources.k10);
    k10.onSessionEnded = () => rfSessionEnded(DeviceSources.k10);
    k10.onLine = (line) {
      if (_disposed) return;
      _onK10AprsLine?.call(line, rf: true, source: DeviceSources.k10);
    };
    k10.onTextLine = (line) {
      if (_disposed) return;
      _onK10AprsLine?.call(line, rf: false, source: DeviceSources.k10);
    };
    k10.onClosed = () {
      if (_disposed) return;
      rfSessionEnded(DeviceSources.k10);
      _onSetLinkUp?.call(DeviceSources.k10, false);
      final retry = canRetryK10;
      _log(
        (_isUserDisconnected?.call() ?? false) ? LogLevel.info : LogLevel.warn,
        'K10',
        retry ? 'K10 Pro 链路断开，稍后自动重连' : 'K10 Pro 链路断开',
      );
      _notify();
      _onUpdateNotification?.call();
      if (retry) startK10Reconnect();
    };
    k10.onStateChanged = () {
      if (_disposed) return;
      if (_isUsingK10?.call() ?? (_curDataSource == DeviceSources.k10)) {
        _onRefreshConnected?.call();
      }
      if (k10On) _onNotifyRx?.call();
    };
  }

  bool get canRetryK10 =>
      !_disposed &&
      !(_isResetting?.call() ?? false) &&
      !(_isUserDisconnected?.call() ?? false) &&
      k10On &&
      k10.config.autoReconnect &&
      !k10.connected &&
      !(_isPermanentlyDown?.call(DeviceSources.k10) ?? false);

  void stopK10Reconnect() {
    _k10ReconnectTimer?.cancel();
    _k10ReconnectTimer = null;
    _k10ReconnectWindow?.cancel();
    _k10ReconnectWindow = null;
  }

  void startK10Reconnect() {
    if (!canRetryK10 || _k10ReconnectWindow != null) return;
    final device = k10.device;
    final window = _timers.once(const Duration(minutes: 2), stopK10Reconnect);
    _k10ReconnectWindow = window;

    bool eligible() =>
        identical(_k10ReconnectWindow, window) &&
        canRetryK10 &&
        identical(k10.device, device);

    void schedule(int attempt) {
      if (!identical(_k10ReconnectWindow, window)) return;
      if (!eligible()) {
        stopK10Reconnect();
        return;
      }
      final seconds = [8, 16, 32][attempt.clamp(0, 2)];
      _k10ReconnectTimer = _timers.once(Duration(seconds: seconds), () async {
        if (eligible() &&
            !(_isConnectingAll?.call() ?? false) &&
            !k10.connecting) {
          try {
            await connectK10(allowed: eligible);
          } catch (error) {
            if (eligible()) _log(LogLevel.warn, 'K10', '重连失败：$error');
          }
        }
        schedule(attempt + 1);
      });
    }

    schedule(0);
  }

  Future<void> connectK10({bool Function()? allowed}) async {
    if (k10.connected || k10.connecting) return;
    final conflict = await guardDeviceConnect(DeviceSources.k10);
    if (_disposed || allowed?.call() == false) return;
    if (conflict != null) {
      k10.lastError = conflict;
      k10.lastDetail = conflict;
      _onSetLinkUp?.call(DeviceSources.k10, false);
      _log(LogLevel.warn, 'K10', '设备被其它链路占用，暂时不连接 K10 Pro');
      return;
    }
    final ok = await k10.connect();
    if (_disposed) return;
    _onSetLinkUp?.call(DeviceSources.k10, ok);
    if (ok) {
      _log(LogLevel.info, 'K10', '已连接 ${k10.device?.label ?? ''}，只读接收 APRS');
    } else {
      _log(LogLevel.warn, 'K10', '连接失败：${k10.lastError}');
    }
    _notify();
  }

  String? sendViaK10(String raw, {void Function(bool)? onK10Result}) {
    if (!k10GlobalTxReady) return 'not-connected';
    final snapshot = k10.aprsSettings.lastSnapshot!;
    final colon = raw.indexOf(':');
    if (colon < 0 ||
        RfRelay.source(raw) != k10RadioCall ||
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
                ? _curDataSource == DeviceSources.k10
                : (_curDataSource == DeviceSources.k10 ||
                      _curDataSourceMsg == DeviceSources.k10)),
      );
      _recordRfRelay('tx-queued');
      unawaited(
        future
            .then((_) {
              if (_disposed) return;
              onK10Result?.call(true);
              noteK10Tx(
                packet.preview,
                kind: position
                    ? 'position'
                    : (info.startsWith(':') ? 'message' : 'status'),
                info: _loc.k10RfTxAccepted,
              );
              _recordRfRelay('tx-accepted');
              if (position) _onIncrementBeaconsSent?.call();
            })
            .catchError((Object error) {
              if (_disposed) return;
              onK10Result?.call(false);
              _recordRfRelay('tx-error');
              _log(LogLevel.warn, 'K10', '${_loc.k10RfTxUnconfirmed}: $error');
            }),
      );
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

  int get k10MessageByteLimit {
    final snapshot = k10.aprsSettings.lastSnapshot;
    if (snapshot == null) return tncMaxMsgLen;
    try {
      final overhead = K10AprsTx.raw(
        snapshot.config,
        ':N0CALL   :{00000',
      ).bytes.length;
      return math.min(tncMaxMsgLen, K10AprsTx.maxFrameLength - overhead);
    } on K10AprsInputError {
      return tncMaxMsgLen;
    }
  }

  int get rfMaxFrame =>
      _curDataSource == DeviceSources.k10 ? K10AprsTx.maxFrameLength : 330;

  String rfPathOf(String src) => src == DeviceSources.k10
      ? k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.path) ?? ''
      : (src == DeviceSources.audio ? _audio.config.path : _tnc.config.path);

  void _tickTimerFire() {
    if (_disposed) return;
    _scheduleK10SetupRestore();
    tickK10Beacon();
  }

  void _armTickTimer() {
    _tickTimer?.cancel();
    _tickTimer = _timers.periodic(const Duration(seconds: 1), _tickTimerFire);
  }

  @override
  void startTimers() {
    if (_disposed || _timersActive) return;
    _timersActive = true;
    _armTickTimer();
  }

  @override
  void pauseTimers() {
    _timersActive = false;
    _tickTimer?.cancel();
    _tickTimer = null;
  }

  @override
  void resumeTimers() {
    if (_disposed || _timersActive) return;
    _timersActive = true;
    _armTickTimer();
  }

  @override
  void disposeTimers() {
    _timersActive = false;
    _tickTimer?.cancel();
    _tickTimer = null;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    disposeTimers();
    stopK10Reconnect();
    _k10RestoreTimer?.cancel();
    k10.removeListener(_onK10Changed);
    k10.onManualAutoBeaconStopped = null;
    unawaited(_rawFramesSub?.cancel());
    unawaited(_waypointsSub?.cancel());
    unawaited(_sessionEndedSub?.cancel());
    _rawFramesSub = null;
    _waypointsSub = null;
    _sessionEndedSub = null;
    super.dispose();
  }
}
