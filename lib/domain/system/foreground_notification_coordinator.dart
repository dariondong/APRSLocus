import 'dart:async';

import 'package:flutter/foundation.dart';

import '../contracts/persistable_section.dart';
import '../../l10n/app_localizations.dart';
import '../../model/station.dart';
import '../beacon/beacon_phase.dart';
import '../repositories/widget_sync_repository.dart';
import '../services/clock.dart';
import '../services/notification_sink.dart';
import 'notification_snapshot.dart';
import 'notification_text_builder.dart';
import '../contracts/pref_reader.dart';
import '../contracts/pref_writer.dart';

class ForegroundNotificationCoordinator
    with ChangeNotifier
    implements WidgetSyncRepository, PersistableSection, TimerService {
  factory ForegroundNotificationCoordinator({
    required void Function(bool live) setLiveUpdates,
    required void Function(VoidCallback? handler) setToggleConnectHandler,
    required NotificationSink sink,
    DateTime Function()? now,
    required bool Function() isDisposed,
    required Future<void> Function() ensureLocationRunning,
    required Future<void> Function({bool force}) refreshStrongNotice,
    required Future<void> Function() toggleConnect,
    required Future<void> Function() refreshBattery,
    required AppLocalizations Function() l10n,
    required bool Function() myHasFix,
    required double? Function() myLat,
    required double? Function() myLng,
    required String Function() myGrid,
    required double? Function() mySpeed,
    required double? Function() myAlt,
    required double? Function() myCourse,
    required int? Function() myHr,
    required DateTime? Function() myHrAt,
    required int Function() battery,
    required double Function() tripMileageKm,
    required String Function() nextBeaconIn,
    required BeaconPhase Function() beaconPhase,
    required int Function() beaconSecondsLeft,
    required bool Function() beaconEnabled,
    required bool Function() rfBeaconEnabled,
    required List<Station> Function() stations,
    required int Function(double radiusKm) nearbyStationCount,
    required int Function() filterRadius,
    required Set<String> Function() enabledSources,
    required bool Function(String src) isUp,
    required bool Function() connected,
    required bool Function() connecting,
    required bool Function() readOnlyMode,
    required bool Function() usingTnc,
    required bool Function() usingAudio,
    required bool Function() isIcomLanTx,
    required bool Function() aprsIsOn,
    required bool Function() pkwdwplOn,
    required bool Function() icomLanOn,
    required ({String radioName, int rxFrames, int txFrames}) Function()
        audioSnapshot,
    required int Function() tncRxFrames,
    required int Function() tncTxFrames,
    required int Function() pkwdwplRxFrames,
    required String Function() myFullCall,
    required int Function() online,
    required int Function() packetsRx,
    required int Function() packetsTx,
    required int Function() unreadMessages,
    required int? Function() hrAlarm,
    required String? Function() crashAlarm,
    required VoidCallback onPersist,
    required VoidCallback onChanged,
    TimerFactory? timers,
  }) =>
      ForegroundNotificationCoordinator._(
        setLiveUpdates,
        setToggleConnectHandler,
        isDisposed,
        ensureLocationRunning,
        refreshStrongNotice,
        toggleConnect,
        refreshBattery,
        l10n,
        myHasFix,
        myLat,
        myLng,
        myGrid,
        mySpeed,
        myAlt,
        myCourse,
        myHr,
        myHrAt,
        battery,
        tripMileageKm,
        nextBeaconIn,
        beaconPhase,
        beaconSecondsLeft,
        beaconEnabled,
        rfBeaconEnabled,
        stations,
        nearbyStationCount,
        filterRadius,
        enabledSources,
        isUp,
        connected,
        connecting,
        readOnlyMode,
        usingTnc,
        usingAudio,
        isIcomLanTx,
        aprsIsOn,
        pkwdwplOn,
        icomLanOn,
        audioSnapshot,
        tncRxFrames,
        tncTxFrames,
        pkwdwplRxFrames,
        myFullCall,
        online,
        packetsRx,
        packetsTx,
        unreadMessages,
        hrAlarm,
        crashAlarm,
        onPersist,
        onChanged,
        sink,
        now,
        timers ?? const SystemTimerFactory(),
      );

  ForegroundNotificationCoordinator._(
    this._setLiveUpdates,
    this._setToggleConnectHandler,
    this._isDisposed,
    this._ensureLocationRunning,
    this._refreshStrongNotice,
    this._toggleConnect,
    this._refreshBattery,
    this._l10n,
    this._myHasFix,
    this._myLat,
    this._myLng,
    this._myGrid,
    this._mySpeed,
    this._myAlt,
    this._myCourse,
    this._myHr,
    this._myHrAt,
    this._battery,
    this._tripMileageKm,
    this._nextBeaconIn,
    this._beaconPhase,
    this._beaconSecondsLeft,
    this._beaconEnabled,
    this._rfBeaconEnabled,
    this._stations,
    this._nearbyStationCount,
    this._filterRadius,
    this._enabledSources,
    this._isUp,
    this._connected,
    this._connecting,
    this._readOnlyMode,
    this._usingTnc,
    this._usingAudio,
    this._isIcomLanTx,
    this._aprsIsOn,
    this._pkwdwplOn,
    this._icomLanOn,
    this._audioSnapshot,
    this._tncRxFrames,
    this._tncTxFrames,
    this._pkwdwplRxFrames,
    this._myFullCall,
    this._online,
    this._packetsRx,
    this._packetsTx,
    this._unreadMessages,
    this._hrAlarm,
    this._crashAlarm,
    this._onPersist,
    this._onChanged,
    this._sink,
    DateTime Function()? now,
    this._timers,
  ) : _now = now ?? DateTime.now;

  final void Function(bool live) _setLiveUpdates;
  final void Function(VoidCallback? handler) _setToggleConnectHandler;
  final bool Function() _isDisposed;
  final Future<void> Function() _ensureLocationRunning;
  final Future<void> Function({bool force}) _refreshStrongNotice;
  final Future<void> Function() _toggleConnect;
  final Future<void> Function() _refreshBattery;
  final AppLocalizations Function() _l10n;
  final bool Function() _myHasFix;
  final double? Function() _myLat;
  final double? Function() _myLng;
  final String Function() _myGrid;
  final double? Function() _mySpeed;
  final double? Function() _myAlt;
  final double? Function() _myCourse;
  final int? Function() _myHr;
  final DateTime? Function() _myHrAt;
  final int Function() _battery;
  final double Function() _tripMileageKm;
  final String Function() _nextBeaconIn;
  final BeaconPhase Function() _beaconPhase;
  final int Function() _beaconSecondsLeft;
  final bool Function() _beaconEnabled;
  final bool Function() _rfBeaconEnabled;
  final List<Station> Function() _stations;
  final int Function(double radiusKm) _nearbyStationCount;
  final int Function() _filterRadius;
  final Set<String> Function() _enabledSources;
  final bool Function(String src) _isUp;
  final bool Function() _connected;
  final bool Function() _connecting;
  final bool Function() _readOnlyMode;
  final bool Function() _usingTnc;
  final bool Function() _usingAudio;
  final bool Function() _isIcomLanTx;
  final bool Function() _aprsIsOn;
  final bool Function() _pkwdwplOn;
  final bool Function() _icomLanOn;
  final ({String radioName, int rxFrames, int txFrames}) Function()
      _audioSnapshot;
  final int Function() _tncRxFrames;
  final int Function() _tncTxFrames;
  final int Function() _pkwdwplRxFrames;
  final String Function() _myFullCall;
  final int Function() _online;
  final int Function() _packetsRx;
  final int Function() _packetsTx;
  final int Function() _unreadMessages;
  final int? Function() _hrAlarm;
  final String? Function() _crashAlarm;
  final VoidCallback _onPersist;
  final VoidCallback _onChanged;
  final NotificationSink _sink;
  final DateTime Function() _now;
  final TimerFactory _timers;
  TimerHandle? _renderTimer;
  TimerHandle? _countdownTimer;
  TimerHandle? _pollTimer;
  DateTime? _lastRenderAt;
  bool _timersActive = false;

  static const _notifLiveTexts = <String>[
    'default',
    'counts',
    'msgs',
    'near',
    'grid',
    'course',
    'speed',
    'alt',
    'hr',
    'batt',
    'trip',
    'beacon',
  ];

  String notifExtra = '';
  String notifStyle = 'plain';
  String notifLiveText = 'default';

  bool get notifLiveUpdates => notifStyle == 'live';

  bool get _beaconCounting {
    final phase = _beaconPhase();
    return phase == BeaconPhase.counting ||
        phase == BeaconPhase.coarseForced;
  }

  bool get _wantBeaconCountdown =>
      notifLiveUpdates &&
      notifLiveText == 'beacon' &&
      _beaconCounting &&
      _beaconSecondsLeft() > 0;

  bool get _wantLivePoll =>
      notifLiveUpdates &&
      notifLiveText != 'default' &&
      notifLiveText != 'beacon';

  void _cancelRenderTimer() {
    _renderTimer?.cancel();
    _renderTimer = null;
  }

  void _cancelSamplers() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  void _syncSamplers() {
    if (!_timersActive || _isDisposed()) {
      _cancelSamplers();
      return;
    }
    if (_wantBeaconCountdown) {
      _countdownTimer ??= _timers.periodic(const Duration(seconds: 1), () {
        if (!_timersActive || _isDisposed()) return;
        if (_wantBeaconCountdown) {
          render();
        } else {
          _syncSamplers();
        }
      });
    } else if (_countdownTimer != null) {
      _countdownTimer?.cancel();
      _countdownTimer = null;
    }
    if (_wantLivePoll) {
      _pollTimer ??= _timers.periodic(const Duration(seconds: 5), () {
        if (!_timersActive || _isDisposed()) return;
        if (!_wantLivePoll) {
          _syncSamplers();
          return;
        }
        if (notifLiveText == 'batt') {
          unawaited(_refreshBattery().then((_) {
            if (!_isDisposed() && _timersActive) render();
          }));
        } else {
          render();
        }
      });
    } else if (_pollTimer != null) {
      _pollTimer?.cancel();
      _pollTimer = null;
    }
  }

  void requestRender() {
    if (_isDisposed()) return;
    if (!_timersActive) {
      _lastRenderAt = _now();
      render();
      return;
    }
    final now = _now();
    final last = _lastRenderAt;
    if (last == null ||
        now.difference(last) >= const Duration(milliseconds: 100)) {
      _cancelRenderTimer();
      _lastRenderAt = now;
      render();
      return;
    }
    _renderTimer ??= _timers.once(const Duration(milliseconds: 100), () {
      _renderTimer = null;
      if (!_timersActive || _isDisposed()) return;
      _lastRenderAt = _now();
      render();
    });
  }

  @override
  void startTimers() {
    if (_isDisposed()) return;
    _timersActive = true;
    _syncSamplers();
    requestRender();
  }

  @override
  void pauseTimers() {
    _timersActive = false;
    _cancelRenderTimer();
    _cancelSamplers();
  }

  @override
  void resumeTimers() {
    if (_isDisposed()) return;
    _timersActive = true;
    _syncSamplers();
    requestRender();
  }

  @override
  void disposeTimers() {
    _timersActive = false;
    _cancelRenderTimer();
    _cancelSamplers();
  }

  @override
  void dispose() {
    disposeTimers();
    super.dispose();
  }

  void _notifyAll() {
    notifyListeners();
    _onChanged();
  }

  void bindLocToggleConnect() {
    _setToggleConnectHandler(() {
      if (_isDisposed()) return;
      _toggleConnect();
    });
  }

  void unbindLocToggleConnect() {
    _setToggleConnectHandler(null);
  }

  void setNotifExtra(String v) {
    if (notifExtra == v) return;
    notifExtra = v;
    requestRender();
  }

  void setNotifStyle(String v) {
    if (v != 'plain' && v != 'live') return;
    if (notifStyle == v) return;
    notifStyle = v;
    _onPersist();
    _setLiveUpdates(notifLiveUpdates);
    requestRender();
    _notifyAll();
  }

  void setNotifLiveText(String v) {
    if (!_notifLiveTexts.contains(v)) return;
    if (notifLiveText == v) return;
    notifLiveText = v;
    _onPersist();
    requestRender();
    _notifyAll();
  }

  void render() {
    final now = _now();
    final l = _l10n();
    final snap = _snapshot();
    final text = NotificationTextBuilder.summary(snap, l);
    final live = NotificationTextBuilder.live(snap, l, now);
    _sink.update(
      text,
      live: snap.liveUpdates,
      short: live.short,
      countdown: live.countdown,
    );
    if (snap.liveUpdates) {
      _sink.updateLiveActivity(
        call: snap.myFullCall,
        line: text,
        short: live.short,
        endsAt: snap.beaconCounting
            ? now.add(Duration(seconds: snap.beaconSecondsLeft))
            : null,
      );
    } else {
      _sink.endLiveActivity();
    }
    _syncSamplers();
  }

  NotificationSnapshot _snapshot() {
    final hasFix = _myHasFix();
    final usingTnc = _usingTnc();
    final usingAudio = _usingAudio();
    final isIcomLanTx = _isIcomLanTx();
    final audioSnap = _audioSnapshot();
    final radioName = audioSnap.radioName;
    final isConnected = _connected();
    final isConnecting = _connecting();
    final readOnly = _readOnlyMode();
    final linkKind = usingTnc
        ? NotificationLinkKind.tnc
        : (usingAudio
            ? (isIcomLanTx
                ? NotificationLinkKind.icomLan
                : NotificationLinkKind.audio)
            : NotificationLinkKind.aprsIs);
    final linkState = isConnected
        ? NotificationLinkState.connected
        : (isConnecting
            ? NotificationLinkState.connecting
            : (readOnly
                ? NotificationLinkState.readOnly
                : NotificationLinkState.disconnected));
    return NotificationSnapshot(
      hrAlarmBpm: _hrAlarm(),
      crashAlarm: _crashAlarm() != null,
      extra: notifExtra,
      linkKind: linkKind,
      linkState: linkState,
      radioName: radioName,
      readOnlyMode: readOnly,
      aprsIsOn: _aprsIsOn(),
      pkwdwplOn: _pkwdwplOn(),
      online: _online(),
      packetsRx: _packetsRx(),
      packetsTx: _packetsTx(),
      tncRxFrames: _tncRxFrames(),
      tncTxFrames: _tncTxFrames(),
      audioRxFrames: audioSnap.rxFrames,
      audioTxFrames: audioSnap.txFrames,
      pkwdwplRxFrames: _pkwdwplRxFrames(),
      unreadMessages: _unreadMessages(),
      beaconEnabled: _beaconEnabled(),
      rfBeaconEnabled: _rfBeaconEnabled(),
      beaconPhase: _beaconPhase(),
      beaconSecondsLeft: _beaconSecondsLeft(),
      liveUpdates: notifLiveUpdates,
      liveText: NotificationLiveText.fromWire(notifLiveText),
      hasFix: hasFix,
      grid: _myGrid(),
      nearbyCount: hasFix && _myLat() != null && _myLng() != null
          ? _nearbyStationCount(_filterRadius().toDouble())
          : null,
      speedKmh: _mySpeed(),
      altM: _myAlt(),
      courseDeg: _myCourse(),
      hr: _myHr(),
      hrAt: _myHrAt(),
      battery: _battery(),
      tripMileageKm: _tripMileageKm(),
      myFullCall: _myFullCall(),
    );
  }

  @override
  Future<void> ensureLocationRunning() => _ensureLocationRunning();

  @override
  Future<void> refreshStrongNotice({bool force = false}) =>
      _refreshStrongNotice(force: force);

  @override
  bool get myHasFix => _myHasFix();

  @override
  double? get myLat => _myLat();

  @override
  double? get myLng => _myLng();

  @override
  String get myGrid => _myGrid();

  @override
  String get nextBeaconIn => _nextBeaconIn();

  @override
  List<Station> get stations => _stations();

  @override
  Set<String> get enabledSources => _enabledSources();

  @override
  bool isUp(String src) => _isUp(src);

  @override
  bool get icomLanOn => _icomLanOn();

  @override
  String get icomLanModelId => _audioSnapshot().radioName;

  @override
  String get myFullCall => _myFullCall();

  @override
  int get packetsRx => _packetsRx();

  @override
  int get packetsTx => _packetsTx();

  @override
  Set<String> get prefKeys => const {'notifStyle', 'notifLiveText'};

  @override
  Future<void> load(PrefReader p) async {
    notifStyle = p.getString('notifStyle') == 'live' ? 'live' : 'plain';
    final liveText = p.getString('notifLiveText');
    notifLiveText =
        _notifLiveTexts.contains(liveText) ? liveText! : 'default';
    _setLiveUpdates(notifLiveUpdates);
    _syncSamplers();
  }

  @override
  Future<void> save(PrefWriter w) async {
    await w.setString('notifStyle', notifStyle);
    await w.setString('notifLiveText', notifLiveText);
  }

  @override
  Future<void> resetToDefaults() async {
    notifStyle = 'plain';
    notifLiveText = 'default';
    notifExtra = '';
    _syncSamplers();
  }
}
