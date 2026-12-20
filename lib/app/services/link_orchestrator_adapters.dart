part of 'link_orchestrator.dart';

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
  void disconnect() => link.disconnect();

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
  bool get sourceEnabled => owner.aprsIsOn;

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
