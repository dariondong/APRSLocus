// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../contracts/persistable_section.dart';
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
import 'link/services/input_history_store.dart';
import 'link/services/link_source_router.dart';
import 'link/services/packet_tx_service.dart';
import 'link/services/acn_link_service.dart';
import 'link/services/aprs_is_link_service.dart';
import 'link/services/audio_link_service.dart';
import 'link/services/box_link_service.dart';
import 'link/services/k10_link_service.dart';
import 'link/services/pkwdwpl_link_service.dart';
import 'link/services/tnc_link_service.dart';
import 'link/services/nmea_gps_link_service.dart';
import 'link/ports/acn_link_control_port.dart';
import 'link/ports/acn_link_port.dart';
import 'link/ports/aprs_is_control_port.dart';
import 'link/ports/aprs_is_link_port.dart';
import 'link/ports/audio_device_port.dart';
import 'link/ports/audio_link_control_port.dart';
import 'link/ports/box_device_port.dart';
import 'link/ports/box_link_control_port.dart';
import 'link/ports/k10_device_port.dart';
import 'link/ports/k10_link_control_port.dart';
import 'link/ports/pkwdwpl_device_port.dart';
import 'link/ports/pkwdwpl_link_control_port.dart';
import 'link/ports/tnc_device_port.dart';
import 'link/ports/tnc_link_control_port.dart';
import 'link/ports/k10_route_port.dart';
import 'link/ports/k10_send_port.dart';
import 'link/ports/packet_tx_status_port.dart';
import 'link/ports/achievement_port.dart';
import 'link/ports/identity_port.dart';
import 'link/ports/link_capability_read.dart';
import 'link/ports/frame_sender.dart';
import 'link/ports/line_sender.dart';
import 'link/ports/external_fix_port.dart';
import 'link/ports/nmea_gps_device_port.dart';
import 'link/ports/link_controller_port.dart';
import 'link/ports/packet_journal_port.dart';
import 'link/ports/station_upsert_port.dart';
import 'link/ports/path_config_port.dart';
import 'link/ports/source_reconcile_port.dart';
import 'link/ports/link_environment.dart';
import 'link/ports/link_status_read.dart';
import 'link/ports/audio_mode_port.dart';
import 'link/ports/heard_port.dart';
import 'link/ports/messaging_link_port.dart';
import 'link/ports/rf_relay_port.dart';
import '../services/station_directory.dart';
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
import 'tnc/conn_phase.dart';
import 'tnc/tnc_base.dart';
import 'tx_ptt_hook.dart';
import '../contracts/pref_reader.dart';
import '../contracts/pref_writer.dart';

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
        PersistableSection,
        LinkStatusRead,
        K10RoutePort,
        PathConfigPort,
        SourceReconcilePort {
  LinkOrchestrator({
    LinkSourceRouter? sourceRouter,
    PacketTxService? packetTxService,
    NmeaGpsLinkService? nmeaGpsService,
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
    InputHistoryStore? inputHistoryStore,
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
    _sourceRouter = sourceRouter ??
        LinkSourceRouter(
          hub: _LinkUpHub(this),
          env: LinkEnvironment(
            l10n: () => _getL10n?.call() ?? L10nService.resolve(''),
            log: _log,
            persist: () => _onPersist?.call(),
            notify: _notify,
            notifyRx: _notifyRx,
            reloadUi: reloadUi,
          ),
          messaging: _MessagingPort(this),
          stations: _StationsPort(this),
          audioMode: _OrchAudioModePort(this),
          heard: _HeardPort(this),
          rfRelay: _RfRelayPort(this),
          k10Route: this,
          pathConfig: this,
          reconcile: this,
          onUpdateNotification: _updateNotification,
        );
    _inputHistoryStore = inputHistoryStore ??
        InputHistoryStore(
          env: LinkEnvironment(
            l10n: () => _getL10n?.call() ?? L10nService.resolve(''),
            log: _log,
            persist: () => _onPersist?.call(),
            notify: _notify,
            notifyRx: _notifyRx,
            reloadUi: reloadUi,
          ),
        );
    _packetTx = packetTxService ??
        PacketTxService(
          capabilities: _CapabilityTable(this),
          router: _sourceRouter,
          env: LinkEnvironment(
            l10n: () => _getL10n?.call() ?? L10nService.resolve(''),
            log: _log,
            persist: () => _onPersist?.call(),
            notify: _notify,
            notifyRx: _notifyRx,
            reloadUi: reloadUi,
          ),
          rfRelay: _RfRelayPort(this),
          identity: _IdentityPortImpl(this),
          journal: _JournalPort(this),
          achievement: _AchievementPortImpl(this),
          stations: _StationUpsertPortImpl(this),
          messaging: _MessagingPort(this),
          clock: _clock,
          k10: _K10SendPortImpl(this),
          status: _PacketTxStatusPortImpl(this),
        );
    _nmeaGpsService = nmeaGpsService ??
        NmeaGpsLinkService(
          device: _NmeaGpsDeviceAdapter(nmeaGps),
          controller: _NmeaGpsControllerPort(this),
          env: LinkEnvironment(
            l10n: () => _getL10n?.call() ?? L10nService.resolve(''),
            log: _log,
            persist: () => _onPersist?.call(),
            notify: _notify,
            notifyRx: _notifyRx,
            reloadUi: reloadUi,
          ),
          fixes: _ExternalFixPortAdapter(this),
        );
    _boxService = BoxLinkService(
      device: _BoxDeviceAdapter(box),
      control: _BoxLinkControlAdapter(this),
      controller: _NmeaGpsControllerPort(this),
      env: LinkEnvironment(
        l10n: () => _getL10n?.call() ?? L10nService.resolve(''),
        log: _log,
        persist: () => _onPersist?.call(),
        notify: _notify,
        notifyRx: _notifyRx,
        reloadUi: reloadUi,
      ),
    );
    _pkwdwplService = PkwdwplLinkService(
      device: _PkwdwplDeviceAdapter(pkwdwpl),
      controller: _PkwdwplControllerAdapter(this),
      env: LinkEnvironment(
        l10n: () => _getL10n?.call() ?? L10nService.resolve(''),
        log: _log,
        persist: () => _onPersist?.call(),
        notify: _notify,
        notifyRx: _notifyRx,
        reloadUi: reloadUi,
      ),
      waypoints: _WaypointSinkAdapter(this),
    );
    _tncService = TncLinkService(
      device: _TncDeviceAdapter(tnc),
      controller: _TncControllerAdapter(this),
      clock: _clock,
      env: LinkEnvironment(
        l10n: () => _getL10n?.call() ?? L10nService.resolve(''),
        log: _log,
        persist: () => _onPersist?.call(),
        notify: _notify,
        notifyRx: _notifyRx,
        reloadUi: reloadUi,
      ),
    );
    _audioService = AudioLinkService(
      device: _AudioDeviceAdapter(audio),
      controller: _AudioControllerAdapter(this),
      env: LinkEnvironment(
        l10n: () => _getL10n?.call() ?? L10nService.resolve(''),
        log: _log,
        persist: () => _onPersist?.call(),
        notify: _notify,
        notifyRx: _notifyRx,
        reloadUi: reloadUi,
      ),
    );
    _acnService = AcnLinkService(
      link: _AcnLinkAdapter(this.acnLink),
      controller: _AcnControllerAdapter(this),
      clock: _clock,
      env: LinkEnvironment(
        l10n: () => _getL10n?.call() ?? L10nService.resolve(''),
        log: _log,
        persist: () => _onPersist?.call(),
        notify: _notify,
        notifyRx: _notifyRx,
        reloadUi: reloadUi,
      ),
    );
    _aprsIsService = AprsIsLinkService(
      link: _AprsIsLinkAdapter(this.aprs),
      controller: _AprsIsControllerAdapter(this),
      env: LinkEnvironment(
        l10n: () => _getL10n?.call() ?? L10nService.resolve(''),
        log: _log,
        persist: () => _onPersist?.call(),
        notify: _notify,
        notifyRx: _notifyRx,
        reloadUi: reloadUi,
      ),
    );
    _k10Service = K10LinkService(
      device: _K10DeviceAdapter(this.k10),
      controller: _K10ControllerAdapter(this),
      env: LinkEnvironment(
        l10n: () => _getL10n?.call() ?? L10nService.resolve(''),
        log: _log,
        persist: () => _onPersist?.call(),
        notify: _notify,
        notifyRx: _notifyRx,
        reloadUi: reloadUi,
      ),
    );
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

  static const int _tncMaxMsgLen = 67;
  static const String apalocToCall = 'APALOC';

  static final RegExp _acnReject = RegExp(r'not authorized \(([^)]*)\)');
  static final RegExp _acnLogresp =
      RegExp(r'logresp\s+(\S+)\s+(unverified|verified)');

  static bool canTransmit(String src) => txCapableSources.contains(src);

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

  late final InputHistoryStore _inputHistoryStore;

  @override
  List<String> get packetSearchHistory => _inputHistoryStore.packetSearchHistory;
  @override
  List<String> get serverHistory => _inputHistoryStore.serverHistory;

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

  late final LinkSourceRouter _sourceRouter;

  LinkSourceRouter get sourceRouter => _sourceRouter;

  late final PacketTxService _packetTx;

  PacketTxService get packetTx => _packetTx;

  late final NmeaGpsLinkService _nmeaGpsService;

  late final BoxLinkService _boxService;

  late final PkwdwplLinkService _pkwdwplService;

  late final TncLinkService _tncService;

  late final AudioLinkService _audioService;

  late final AcnLinkService _acnService;

  late final AprsIsLinkService _aprsIsService;

  late final K10LinkService _k10Service;

  @override
  String get dataSource => _sourceRouter.dataSource;
  set dataSource(String value) => _sourceRouter.dataSource = value;
  @override
  String get dataSourceMsg => _sourceRouter.dataSourceMsg;
  set dataSourceMsg(String value) => _sourceRouter.dataSourceMsg = value;
  List<String> get posTxExtra => _sourceRouter.posTxExtra;
  set posTxExtra(List<String> value) => _sourceRouter.posTxExtra = value;
  @override
  bool get advChannels => _sourceRouter.advChannels;
  set advChannels(bool value) => _sourceRouter.advChannels = value;
  @override
  Set<String> get enabledSources => _sourceRouter.enabledSources;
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
  bool get _acnConnecting => _acnService.connecting;
  DateTime? get _acnRetryAt => _acnService.retryAt;
  set _acnRetryAt(DateTime? value) => _acnService.retryAt = value;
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

  DateTime get lastTx => _packetTx.lastTx;
  set lastTx(DateTime value) => _packetTx.lastTx = value;

  String lastFilter = '';

  bool _customStatusLost = false;
  int connectNoServerSeq = 0;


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
    _subs.add(tnc.closedEvents.listen((_) => _tncService.onClosed()));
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
    _subs.add(audio.closedEvents.listen((_) => _audioService.onClosed()));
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
    _subs.add(k10.closedEvents.listen((_) => _k10Service.onClosed()));
    k10.addListener(_onK10Changed);

    _subs.add(pkwdwpl.fixesStream.listen(_pkwdwplService.onFix));
    _subs.add(pkwdwpl.closedEvents.listen((_) => _pkwdwplService.onClosed()));
    pkwdwpl.addListener(_onPkwdwplChanged);

    _subs.add(nmeaGps.fixesStream.listen(_onNmeaGpsFix));
    _subs.add(nmeaGps.closedEvents.listen((_) => _nmeaGpsService.onClosed()));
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

  void _onPkwdwplChanged() => _pkwdwplService.onChanged();

  void _onNmeaGpsChanged() => _nmeaGpsService.onChanged();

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

  void _onNmeaGpsFix(NmeaFix fix) => _nmeaGpsService.onFix(fix);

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

  Future<String?> debugInstallMarkText() => _packetTx.debugInstallMarkText();

  bool get aprsIsOn => _sourceRouter.aprsIsOn;
  @override
  bool get tncOn => _sourceRouter.tncOn;
  @override
  bool get audioOn => _sourceRouter.audioOn;
  @override
  bool get pkwdwplOn => _sourceRouter.pkwdwplOn;
  @override
  bool get nmeaGpsOn => _sourceRouter.nmeaGpsOn;
  bool get boxOn => box.config.enabled;
  @override
  bool get k10On => k10.config.enabled;
  @override
  bool get icomLanOn => _sourceRouter.icomLanOn;
  @override
  bool get audioDeviceOn => _sourceRouter.audioDeviceOn;

  @override
  bool get usingTnc => _sourceRouter.usingTnc;
  @override
  bool get usingAudio => _sourceRouter.usingAudio;
  bool get usingK10 => _sourceRouter.usingK10;
  @override
  bool get usingRf => _sourceRouter.usingRf;
  @override
  bool get usingRfMsg => _sourceRouter.usingRfMsg;

  @override
  bool get isIcomLanTx => _sourceRouter.isIcomLanTx;
  @override
  bool get isIcomLanTxMsg => _sourceRouter.isIcomLanTxMsg;
  @override
  bool get isAudioDeviceTx => _sourceRouter.isAudioDeviceTx;
  @override
  bool get isAudioDeviceTxMsg => _sourceRouter.isAudioDeviceTxMsg;

  @override
  bool get k10ReceivingAprs => k10.receivingAprs;

  @override
  String k10Path(String src) {
    final cfg = k10.aprsSettings.lastSnapshot?.config;
    if (cfg == null) return '';
    final call = cfg.value(K10AprsField.destination).trim().toUpperCase();
    final ssid = int.tryParse(cfg.value(K10AprsField.destinationSsid)) ?? 0;
    final dest = ssid == 0 ? call : '$call-$ssid';
    final path = cfg.value(K10AprsField.path).trim().toUpperCase();
    return path.isEmpty ? dest : '$dest,$path';
  }

  @override
  bool get satelliteMode => _satelliteMode;
  @override
  String get satPath => _satPath;

  @override
  String rfPath(String src) => src == srcK10
      ? k10.aprsSettings.lastSnapshot?.config.value(K10AprsField.path) ?? ''
      : (src == srcAudio ? audio.config.path : tnc.config.path);

  @override
  String toCallOf(String src) =>
      src == srcTnc ? tnc.config.toCall : audio.config.toCall;

  @override
  Future<void> reconcileSources() => _reconcileSources();

  @override
  void setConnected(bool value) => connected = value;

  @override
  void disarmK10({bool restoreRoutes = false}) =>
      disarmK10Global(restoreRoutes: restoreRoutes);

  @override
  void resetK10BeaconState() {
    _onSetBeaconArmed?.call(false);
    _onSetBeaconEnabled?.call(false);
  }

  @override
  void resetK10WorkMode() => k10WorkMode = K10WorkMode.custom;

  @override
  void requestDataNotice() => _onRequestDataNotice?.call();

  @override
  bool get dataNoticeAccepted => _dataNoticeAccepted;

  @override
  bool isUp(String src) => _linkUp[src] == true;

  @override
  bool get txSourceUp => _sourceRouter.txSourceUp;

  @override
  bool get msgLinkUp => _sourceRouter.msgLinkUp;

  @override
  bool get rxActive => _sourceRouter.rxActive;

  @override
  String get rxSourceLabel => _sourceRouter.rxSourceLabel;

  @override
  bool get readOnlyMode => _sourceRouter.readOnlyMode;

  @override
  bool get anyLinkUp => _sourceRouter.anyLinkUp;

  @override
  bool get multiSource => _sourceRouter.multiSource;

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
  void setAdvChannels(bool v) => _sourceRouter.setAdvChannels(v);


  @override
  bool posTxHas(String src) => _sourceRouter.posTxHas(src);

  List<String> get posTxTargets => _sourceRouter.posTxTargets;

  String rfPathOf(String src) => _sourceRouter.rfPathOf(src);

  @override
  String get txPath => pathFor(dataSource);

  @override
  String get txPathMsg => pathFor(dataSourceMsg);

  String pathFor(String src) => _sourceRouter.pathFor(src);

  String lineForLink(String src, String raw) => _sourceRouter.lineForLink(src, raw);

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
  Future<void> toggleSource(String src, bool on) => _sourceRouter.toggleSource(src, on);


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

  void ensureSourceEnabled(String src) => _sourceRouter.ensureSourceEnabled(src);


  @override
  void adoptDeviceLink(String src, bool up) {
    final s0 = normalizeSrc(src);
    if (!up) _onRfSessionEnded?.call(s0);
    if (up) ensureSourceEnabled(s0);
    _setLinkUp(s0, up);
    _notify();
    _updateNotification();
  }

  void adoptBoxLink(bool up) => _boxService.adoptBoxLink(up);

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

  void setTxSource(String src) => _sourceRouter.setTxSource(src);


  @override
  void togglePosTx(String src) => _sourceRouter.togglePosTx(src);


  @override
  void setTxMsgSource(String src) => _sourceRouter.setTxMsgSource(src);


  @override
  List<Station> get myOtherSsidStations => _sourceRouter.myOtherSsidStations;


  @override
  bool sendSsidCommand(String call, SsidCmd cmd) =>
      _sourceRouter.sendSsidCommand(call, cmd);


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
      _inputHistoryStore.historyOf(which);

  @override
  void rememberInput(InputHistory which, String value) =>
      _inputHistoryStore.rememberInput(which, value);

  @override
  void forgetInput(InputHistory which, String value) =>
      _inputHistoryStore.forgetInput(which, value);

  @override
  void clearInputHistory(InputHistory which) =>
      _inputHistoryStore.clearInputHistory(which);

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
    _acnService.resetState();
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
  int get tncMaxMsgLen => PacketTxService.tncMaxMsgLen;

  @override
  int get k10MessageByteLimit => _packetTx.k10MessageByteLimit;

  @override
  int get rfMaxFrame => _packetTx.rfMaxFrame;

  String? sendRawMsg(String raw, {void Function(bool)? onK10Result}) =>
      _packetTx.sendRawMsg(raw, onK10Result: onK10Result);

  void sendRaw(String raw) => _packetTx.sendRaw(raw);

  String? sendVia(String src, String raw, {void Function(bool)? onK10Result}) =>
      _packetTx.sendVia(src, raw, onK10Result: onK10Result);

  String? _sendViaK10(String src, String raw, {void Function(bool)? onK10Result}) {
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

  @override
  void markTx() => _packetTx.markTx();

  @override
  void bumpPacketsTx() => _packetTx.bumpPacketsTx();

  @override
  void pushPacket(Packet packet) => _packetTx.pushPacket(packet);

  @override
  void bumpAchievement(String key) => _packetTx.bumpAchievement(key);

  @override
  void clearPackets() => _packetTx.clearPackets();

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
  String sendStatus() => _packetTx.sendStatus();

  String? validateTnc2(String raw) => _packetTx.validateTnc2(raw);

  @override
  String? sendPacket(String raw) => _packetTx.sendPacket(raw);

  @override
  String injectRawPacket(String raw) => _packetTx.injectRawPacket(raw);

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

  Future<void> connectAprsIs() => _aprsIsService.connect();

  Future<void> _connectAcn() => _acnService.connect();

  void _scheduleAcnRetry() => _acnService.scheduleRetry();

  void _dropAcn() => _acnService.drop();

  Future<void> _connectTnc() => _tncService.connect();

  Future<void> _connectAudio() => _audioService.connect();

  Future<void> _connectBox() => _boxService.connect();

  Future<void> _connectK10({bool Function()? allowed}) =>
      _k10Service.connect(allowed: allowed);

  Future<void> _connectPkwdwpl() => _pkwdwplService.connect();

  Future<void> _connectNmeaGps() => _nmeaGpsService.connect(deviceBoundBy(nmeaGps.device?.id));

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

  String _defaultStatusFrame() => _packetTx.defaultStatusFrame;

  String? _customStatusFrame() => _packetTx.customStatusFrame();

  Future<String?> installMarkPreview() => _packetTx.installMarkPreview();

  bool commitInstallMark(String text) => _packetTx.commitInstallMark(text);

  String normalizeSrc(String src) => _sourceRouter.normalizeSrc(src);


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

  @override
  Set<String> get prefKeys => const {
        'server',
        'port',
        'aprsAccount',
        'acnOn',
        'acnServer',
        'acnPort',
        'acnHttpPort',
        'acnAccount',
      };

  @override
  Future<void> load(PrefReader p) async {
    aprs.server = p.getString('server') ?? aprs.server;
    aprs.port = p.getInt('port') ?? aprs.port;
    aprs.passcode =
        await _credentials.read(CredentialKeys.passcode) ?? aprs.passcode;
    aprs.account = p.getString('aprsAccount') ?? aprs.account;
    aprs.password =
        await _credentials.read(CredentialKeys.aprsPassword) ?? aprs.password;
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
    await _tncService.load();
    await _audioService.load();
    await _pkwdwplService.load();
    await nmeaGps.load();
    await _boxService.load();
    await k10.load();
  }

  @override
  Future<void> save(PrefWriter w) async {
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
    await w.setBool('acnOn', acnOn);
  }

  @override
  Future<void> resetToDefaults() async {
    _resetting = true;
    try {
      _cancelTimers();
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
      _acnService.resetState();
      lastFilter = '';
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
      _nmeaGpsService.resetFix();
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

class _LinkUpHub implements LinkStatusRead {
  _LinkUpHub(this.owner);

  final LinkOrchestrator owner;

  @override
  bool isUp(String src) => owner.isUp(src);

  @override
  bool get anyLinkUp => owner.anyLinkUp;

  @override
  bool get rxActive => owner.rxActive;
}

class _MessagingPort implements MessagingLinkPort {
  _MessagingPort(this.owner);

  final LinkOrchestrator owner;

  @override
  (String, String?)? parseIncomingMessage(String src, String body) =>
      owner._onParseIncomingMessage?.call(src, body);

  @override
  bool sendSsidCommand(String call, SsidCmd cmd) =>
      owner._onSendSsidCommand?.call(call, cmd) ?? false;

  @override
  void flushPendingTx() => owner._onFlushPendingTx?.call();

  @override
  void clearPendingTx() => owner._onClearPendingTx?.call();

  @override
  void stopAllMsgResend() => owner._onStopAllMsgResend?.call();
}

class _StationsPort implements StationDirectory {
  _StationsPort(this.owner);

  final LinkOrchestrator owner;

  @override
  List<Station> get stations => owner._getStations?.call() ?? const <Station>[];

  @override
  void bumpStationsVersion() => owner._onDeviceRegistryReady?.call();

  @override
  void saveStations() {}
}

class _OrchAudioModePort implements AudioModePort {
  _OrchAudioModePort(this.owner);

  final LinkOrchestrator owner;

  @override
  bool get icomLanSelected => owner.audio.config.source == AudioSource.icomLan;

  @override
  bool get deviceSelected => owner.audio.config.source == AudioSource.device;
}

class _HeardPort implements HeardPort {
  _HeardPort(this.owner);

  final LinkOrchestrator owner;

  @override
  void clearHeard() => owner._onClearHeard?.call();
}

class _RfRelayPort implements RfRelayPort {
  _RfRelayPort(this.owner);

  final LinkOrchestrator owner;

  @override
  void clearRfSession() => owner._onClearRfSession?.call();

  @override
  void rfSessionEnded(String source) => owner._onRfSessionEnded?.call(source);

  @override
  void noteRfTx(String raw) => owner._onNoteRfTx?.call(raw);

  @override
  void noteK10Tx(String preview, {required String kind, required String info}) =>
      owner._onNoteK10Tx?.call(preview, kind: kind, info: info);

  @override
  void recordRfRelay(String event) => owner._onRecordRfRelay?.call(event);

  @override
  int get rfEpoch => owner._getRfEpoch?.call() ?? 0;

  @override
  void clearK10Acks() => owner._onClearK10Acks?.call();

  @override
  void clearIgateDedupe() => owner._onClearIgateDedupe?.call();
}

class _CapabilityTable implements LinkCapabilityRead {
  _CapabilityTable(this.owner);

  final LinkOrchestrator owner;

  @override
  LineSender? lineSender(String src) => src == DeviceSources.acn
      ? _AprsLineSender(owner.acnLink)
      : (src == DeviceSources.aprsIs ? _AprsLineSender(owner.aprs) : null);

  @override
  FrameSender? frameSender(String src) => src == DeviceSources.tnc
      ? _TncFrameSender(owner.tnc)
      : (src == DeviceSources.audio ? _AudioFrameSender(owner.audio) : null);

  @override
  bool isConnected(String src) => src == DeviceSources.acn
      ? owner.isUp(src) && owner.acnLink.connected
      : owner.isUp(src);

  @override
  int maxFrame(String src) => src == DeviceSources.tnc
      ? owner.tnc.config.maxFrame
      : owner.audio.config.maxFrame;
}

class _AprsLineSender implements LineSender {
  _AprsLineSender(this.link);

  final AprsConnector link;

  @override
  String? sendLine(String raw) => link.send(raw) ? null : 'send-failed';
}

class _TncFrameSender implements FrameSender {
  _TncFrameSender(this.link);

  final TncLink link;

  @override
  int get txFrames => link.txFrames;

  @override
  int get rxFrames => link.rxFrames;

  @override
  String? sendFrame(
    String raw, {
    bool Function()? allowed,
    void Function(bool ok)? onResult,
  }) =>
      link.sendTnc2(raw);
}

class _AudioFrameSender implements FrameSender {
  _AudioFrameSender(this.link);

  final AudioLink link;

  @override
  int get txFrames => link.txFrames;

  @override
  int get rxFrames => link.rxFrames;

  @override
  String? sendFrame(
    String raw, {
    bool Function()? allowed,
    void Function(bool ok)? onResult,
  }) =>
      link.sendTnc2(raw);
}

class _IdentityPortImpl implements IdentityPort {
  _IdentityPortImpl(this.owner);

  final LinkOrchestrator owner;

  @override
  String get myCall => owner.myCall;

  @override
  String get myFullCall => owner.myFullCall;

  @override
  String get aprsStatusText => owner.aprsStatusText;

  @override
  set aprsStatusText(String value) => owner.setAprsStatusText(value);

  @override
  bool get installMarkSent => owner._installMarkSent;

  @override
  void markInstallSent() => owner._onMarkInstallSent?.call();

  @override
  Future<String> deviceId() => Blacklist.deviceId();
}

class _JournalPort implements PacketJournalPort {
  _JournalPort(this.owner);

  final LinkOrchestrator owner;

  @override
  void pushPacket(Packet packet) => owner._onPushPacket?.call(packet);

  @override
  void bumpPacketsTx() => owner._onBumpPacketsTx?.call();

  @override
  void clearPackets() => owner._onClearPackets?.call();
}

class _AchievementPortImpl implements AchievementPort {
  _AchievementPortImpl(this.owner);

  final LinkOrchestrator owner;

  @override
  void bump(String key) => owner._onBumpAchievement?.call(key);
}

class _StationUpsertPortImpl implements StationUpsertPort {
  _StationUpsertPortImpl(this.owner);

  final LinkOrchestrator owner;

  @override
  void upsert(String call, ParsedPos pos, {String? raw, String? toCall}) =>
      owner._onUpsertStation?.call(call, pos, raw: raw, toCall: toCall);
}

class _K10SendPortImpl implements K10SendPort {
  _K10SendPortImpl(this.owner);

  final LinkOrchestrator owner;

  @override
  String? send(String src, String raw, {void Function(bool)? onK10Result}) =>
      owner._sendViaK10(src, raw, onK10Result: onK10Result);

  @override
  int get messageByteLimit {
    final snapshot = owner.k10.aprsSettings.lastSnapshot;
    if (snapshot == null) return PacketTxService.tncMaxMsgLen;
    try {
      final overhead =
          K10AprsTx.raw(snapshot.config, ':N0CALL   :{00000').bytes.length;
      return math.min(
        PacketTxService.tncMaxMsgLen,
        K10AprsTx.maxFrameLength - overhead,
      );
    } on K10AprsInputError {
      return PacketTxService.tncMaxMsgLen;
    } on FormatException {
      return PacketTxService.tncMaxMsgLen;
    }
  }

  @override
  int get maxFrame => K10AprsTx.maxFrameLength;
}

class _PacketTxStatusPortImpl implements PacketTxStatusPort {
  _PacketTxStatusPortImpl(this.owner);

  final LinkOrchestrator owner;

  @override
  bool get connected => owner.connected;

  @override
  void setConnPhase(ConnPhase phase, {String arg = '', int seconds = 0}) =>
      owner.setConnStatus(phase, arg: arg, seconds: seconds);

  @override
  void updateNotification() => owner._updateNotification();
}

class _NmeaGpsControllerPort implements LinkControllerPort {
  _NmeaGpsControllerPort(this.owner);

  final LinkOrchestrator owner;

  @override
  bool get userDisconnected => owner.userDisconnected;

  @override
  bool get disposed => owner._disposed;

  @override
  bool isSourceEnabled(String src) => owner.enabledSources.contains(src);

  @override
  void setLinkUp(String src, bool up) => owner._setLinkUp(src, up);

  @override
  void setConnecting(bool value) => owner.connecting = value;

  @override
  void scheduleReconnectIfNeeded() => owner.scheduleReconnectIfNeeded();

  @override
  void updateNotification() => owner._updateNotification();

  @override
  void notifyRx() => owner._notifyRx();

  @override
  String sourceName(String src) => owner._sourceName(src);
}

class _ExternalFixPortAdapter implements ExternalFixPort {
  _ExternalFixPortAdapter(this.owner);

  final LinkOrchestrator owner;

  @override
  bool ingest(
    double lat,
    double lng, {
    required String status,
    double? altM,
    double? speedKmh,
    double? courseDeg,
    double? prevLat,
    double? prevLng,
    int? hr,
    double accuracyM = 0,
    int? satellites,
  }) =>
      owner._locationRepository?.ingestExternalFix(
        lat,
        lng,
        status: status,
        altM: altM,
        speedKmh: speedKmh,
        courseDeg: courseDeg,
        prevLat: prevLat,
        prevLng: prevLng,
        hr: hr,
        accuracyM: accuracyM,
        satellites: satellites,
      ) ??
      false;
}

class _NmeaGpsDeviceAdapter implements NmeaGpsDevicePort {
  _NmeaGpsDeviceAdapter(this.link);

  final NmeaGpsLink? link;

  @override
  bool get connected => link?.connected ?? false;

  @override
  String? get deviceId => link?.device?.id;

  @override
  String? get deviceLabel => link?.device?.label;

  @override
  String get lastError => link?.lastError ?? '';

  @override
  int get fixes => link?.fixes ?? 0;

  @override
  bool get autoReconnect => link?.config.autoReconnect ?? false;

  @override
  Future<bool> connect() => link?.connect() ?? Future.value(false);

  @override
  Future<void> disconnect() => link?.disconnect(manual: false) ?? Future.value();

  @override
  void markDeviceInUse() {
    if (link == null) return;
    link!.lastError = 'device-in-use';
    link!.lastDetail = 'device-in-use';
  }
}

class _BoxDeviceAdapter implements BoxDevicePort {
  _BoxDeviceAdapter(this.link);

  final BoxLink? link;

  @override
  bool get connected => link?.connected ?? false;

  @override
  String? get deviceLabel => link?.device?.label;

  @override
  String get lastError => link?.lastError ?? '';

  @override
  set lastError(String value) {
    if (link != null) link!.lastError = value;
  }

  @override
  Future<bool> connect() => link?.connect() ?? Future.value(false);

  @override
  Future<void> load() => link?.load() ?? Future.value();
}

class _BoxLinkControlAdapter implements BoxLinkControlPort {
  _BoxLinkControlAdapter(this.owner);

  final LinkOrchestrator owner;

  @override
  bool get boxOn => owner.boxOn;

  @override
  Future<String?> guardDeviceConnect(String src) =>
      owner.guardDeviceConnect(src);
}

class _PkwdwplDeviceAdapter implements PkwdwplDevicePort {
  _PkwdwplDeviceAdapter(this.link);

  final PkwdwplLink? link;

  @override
  bool get connected => link?.connected ?? false;

  @override
  String? get deviceLabel => link?.device?.label;

  @override
  String get lastError => link?.lastError ?? '';

  @override
  bool get autoReconnect => link?.config.autoReconnect ?? false;

  @override
  Future<bool> connect() => link?.connect() ?? Future.value(false);

  @override
  Future<void> disconnect() => link?.disconnect(manual: false) ?? Future.value();

  @override
  void markDeviceInUse() {
    if (link == null) return;
    link!.lastError = 'device-in-use';
    link!.lastDetail = 'device-in-use';
  }

  @override
  Future<void> load() => link?.load() ?? Future.value();
}

class _PkwdwplControllerAdapter extends _NmeaGpsControllerPort
    implements PkwdwplLinkControlPort {
  _PkwdwplControllerAdapter(super.owner);

  @override
  bool get tncPkwdwplConflict => owner.tncPkwdwplConflict;

  @override
  String? get tncDeviceLabel => owner.tnc.device?.label;

  @override
  void setConnStatus(ConnPhase phase, {String arg = ''}) =>
      owner.setConnStatus(phase, arg: arg);

  @override
  void noteConnected() {
    owner.userDisconnected = false;
    owner._reconnectAttempt = 0;
  }
}

class _WaypointSinkAdapter implements WaypointSinkPort {
  _WaypointSinkAdapter(this.owner);

  final LinkOrchestrator owner;

  @override
  void add(PkwdwplFix fix) {
    if (owner._inboundWaypointsController.isClosed) return;
    owner._inboundWaypointsController.add(fix);
  }
}

class _TncDeviceAdapter implements TncDevicePort {
  _TncDeviceAdapter(this.link);

  final TncLink? link;

  @override
  bool get connected => link?.connected ?? false;

  @override
  String? get deviceLabel => link?.device?.label;

  @override
  String get lastError => link?.lastError ?? '';

  @override
  bool get autoReconnect => link?.config.autoReconnect ?? false;

  @override
  bool get rfBeacon => link?.config.rfBeacon ?? false;

  @override
  DateTime? get lastTxAckAt => link?.lastTxAckAt;

  @override
  int get txFrames => link?.txFrames ?? 0;

  @override
  int get txAckedBytes => link?.txAckedBytes ?? 0;

  @override
  int get txErrors => link?.txErrors ?? 0;

  @override
  String get lastTxError => link?.lastTxError ?? '';

  @override
  Future<bool> connect() => link?.connect() ?? Future.value(false);

  @override
  Future<void> disconnect({bool manual = true}) =>
      link?.disconnect(manual: manual) ?? Future.value();

  @override
  Future<void> load() => link?.load() ?? Future.value();
}

class _TncControllerAdapter extends _NmeaGpsControllerPort
    implements TncLinkControlPort {
  _TncControllerAdapter(super.owner);

  @override
  bool get usingTnc => owner.usingTnc;

  @override
  bool get multiSource => owner.multiSource;

  @override
  bool get tncPkwdwplConflict => owner.tncPkwdwplConflict;

  @override
  bool get beaconEnabled => owner._beaconEnabled;

  @override
  int get reconnectAttempt => owner._reconnectAttempt;

  @override
  Future<void> preemptPkwdwpl() async {
    await owner.pkwdwpl.disconnect(manual: false);
    owner._setLinkUp(LinkOrchestrator.srcPkwdwpl, false);
  }

  @override
  void emitSessionEnded(String src) => owner._emitSessionEnded(src);

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) =>
      owner.setConnStatus(phase, arg: arg, seconds: seconds);

  @override
  void noteConnected() {
    owner.userDisconnected = false;
    owner._reconnectAttempt = 0;
    owner.passcodeInvalid = false;
    owner.lastTx = owner._clock.now();
  }

  @override
  void flushPendingTx() => owner._onFlushPendingTx?.call();

  @override
  void scheduleReconnect() => owner._scheduleReconnect();
}

class _AudioDeviceAdapter implements AudioDevicePort {
  _AudioDeviceAdapter(this.link);

  final AudioLink? link;

  @override
  bool get connected => link?.connected ?? false;

  @override
  bool get isIcomLan => link?.config.source == AudioSource.icomLan;

  @override
  String get icomModelId => link?.config.icomLan.model.id ?? '';

  @override
  String get icomHost => link?.config.icomLan.host ?? '';

  @override
  int get icomControlPort => link?.config.icomLan.controlPort ?? 0;

  @override
  String get backendName => link?.backendName ?? '';

  @override
  int get sampleRate => link?.config.afsk.sampleRate ?? 0;

  @override
  String get lastError => link?.lastError ?? '';

  @override
  bool get autoReconnect => link?.config.autoReconnect ?? false;

  @override
  bool get rfBeacon => link?.config.rfBeacon ?? false;

  @override
  Future<bool> connect() => link?.connect() ?? Future.value(false);

  @override
  Future<void> disconnect({bool manual = true}) =>
      link?.disconnect(manual: manual) ?? Future.value();

  @override
  Future<void> load() => link?.load() ?? Future.value();
}

class _AudioControllerAdapter extends _NmeaGpsControllerPort
    implements AudioLinkControlPort {
  _AudioControllerAdapter(super.owner);

  @override
  bool get usingAudio => owner.usingAudio;

  @override
  bool get multiSource => owner.multiSource;

  @override
  bool get beaconEnabled => owner._beaconEnabled;

  @override
  int get reconnectAttempt => owner._reconnectAttempt;

  @override
  void emitSessionEnded(String src) => owner._emitSessionEnded(src);

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) =>
      owner.setConnStatus(phase, arg: arg, seconds: seconds);

  @override
  void noteConnected() {
    owner.userDisconnected = false;
    owner._reconnectAttempt = 0;
    owner.passcodeInvalid = false;
    owner.lastTx = owner._clock.now();
  }

  @override
  void flushPendingTx() => owner._onFlushPendingTx?.call();

  @override
  void scheduleReconnect() => owner._scheduleReconnect();
}

class _AcnLinkAdapter implements AcnLinkPort {
  _AcnLinkAdapter(this.link);

  final AprsConnector link;

  @override
  bool get connected => link.connected;

  @override
  set server(String value) => link.server = value;

  @override
  set port(int value) => link.port = value;

  @override
  set callsign(String value) => link.callsign = value;

  @override
  set passcode(String value) => link.passcode = value;

  @override
  set account(String value) => link.account = value;

  @override
  set password(String value) => link.password = value;

  @override
  set filter(String value) => link.filter = value;

  @override
  Future<bool> connect() => link.connect();

  @override
  bool send(String raw) => link.send(raw);

  @override
  void disconnect() => link.disconnect();
}

class _AcnControllerAdapter implements AcnLinkControlPort {
  _AcnControllerAdapter(this.owner);

  final LinkOrchestrator owner;

  @override
  bool get isWeb => kIsWeb;

  @override
  bool get acnOn => owner.acnOn;

  @override
  bool get disposed => owner._disposed;

  @override
  bool get userDisconnected => owner.userDisconnected;

  @override
  String get acnServer => owner.acnServer;

  @override
  int get acnPort => owner.acnPort;

  @override
  String get acnPasscode => owner.acnPasscode;

  @override
  String get aprsPasscode => owner.aprs.passcode;

  @override
  String get acnAccount => owner.acnAccount;

  @override
  String get acnPassword => owner.acnPassword;

  @override
  String get myFullCall => owner.myFullCall;

  @override
  String get filterString => owner._filterString;

  @override
  void setLinkUp(String src, bool up) => owner._setLinkUp(src, up);

  @override
  void clearAcnLogin() => owner.acnLogin = null;

  @override
  void cancelRetryTimer() => owner._cancelAcnRetryTimer();

  @override
  void armRetryTimer() => owner._armAcnRetryTimer();

  @override
  Future<String?> installMarkPreview() => owner.installMarkPreview();

  @override
  bool commitInstallMark(String text) => owner.commitInstallMark(text);
}

class _AprsIsLinkAdapter implements AprsIsLinkPort {
  _AprsIsLinkAdapter(this.link);

  final AprsConnector link;

  @override
  String get server => link.server;

  @override
  int get port => link.port;

  @override
  String get filter => link.filter;

  @override
  set callsign(String value) => link.callsign = value;

  @override
  set filter(String value) => link.filter = value;

  @override
  Future<bool> connect() => link.connect();

  @override
  bool send(String raw) => link.send(raw);
}

class _AprsIsControllerAdapter implements AprsIsControlPort {
  _AprsIsControllerAdapter(this.owner);

  final LinkOrchestrator owner;

  @override
  bool get isUp => owner.isUp(LinkOrchestrator.srcAprsIs);

  @override
  bool get connecting => owner.connecting;

  @override
  String get myCall => owner.myCall;

  @override
  String get myFullCall => owner.myFullCall;

  @override
  String get filterString => owner._filterString;

  @override
  int get reconnectAttempt => owner._reconnectAttempt;

  @override
  void setConnecting(bool value) => owner.connecting = value;

  @override
  void setLinkUp(String src, bool up) => owner._setLinkUp(src, up);

  @override
  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) =>
      owner.setConnStatus(phase, arg: arg, seconds: seconds);

  @override
  void resetVerified() => owner.igateIsVerified = false;

  @override
  void noteConnected(String filter) {
    owner.userDisconnected = false;
    owner._reconnectAttempt = 0;
    owner.passcodeInvalid = false;
    owner.lastTx = owner._clock.now();
    owner.lastFilter = filter;
  }

  @override
  Future<String?> installMarkPreview() => owner.installMarkPreview();

  @override
  bool commitInstallMark(String text) => owner.commitInstallMark(text);

  @override
  bool sendAprs(String raw) => owner._sendAprs(raw);

  @override
  String defaultStatusFrame() => owner._defaultStatusFrame();

  @override
  String? customStatusFrame() => owner._customStatusFrame();

  @override
  void setCustomStatusLost(bool value) => owner._customStatusLost = value;

  @override
  void flushPendingTx() => owner._onFlushPendingTx?.call();

  @override
  void updateNotification() => owner._updateNotification();

  @override
  void scheduleReconnectIfNeeded() => owner.scheduleReconnectIfNeeded();
}

class _K10DeviceAdapter implements K10DevicePort {
  _K10DeviceAdapter(this.link);

  final K10Link link;

  @override
  bool get connected => link.connected;

  @override
  bool get connecting => link.connecting;

  @override
  String? get deviceLabel => link.device?.label;

  @override
  String get lastError => link.lastError;

  @override
  Future<bool> connect() => link.connect();

  @override
  void markConflict(String conflict) {
    link.lastError = conflict;
    link.lastDetail = conflict;
  }
}

class _K10ControllerAdapter implements K10LinkControlPort {
  _K10ControllerAdapter(this.owner);

  final LinkOrchestrator owner;

  @override
  bool get disposed => owner._disposed;

  @override
  bool get userDisconnected => owner.userDisconnected;

  @override
  bool get canRetry => owner._canRetryK10;

  @override
  Future<String?> guardDeviceConnect(String src) =>
      owner.guardDeviceConnect(src);

  @override
  void setLinkUp(String src, bool up) => owner._setLinkUp(src, up);

  @override
  void emitSessionEnded(String src) => owner._emitSessionEnded(src);

  @override
  void stopReconnect() => owner.stopK10Reconnect();

  @override
  void startReconnect() => owner._startK10Reconnect();

  @override
  void updateNotification() => owner._updateNotification();
}
