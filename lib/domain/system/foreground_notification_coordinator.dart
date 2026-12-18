import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/contracts/persistable_section.dart';
import '../../data/devices/audio_link.dart';
import '../../data/platform/live_activity.dart';
import '../../data/platform/location_service.dart';
import '../../data/sources/pref_write_cache.dart';
import '../../data/sources/preferences_dao.dart';
import '../../l10n/app_localizations.dart';
import '../../model/station.dart';
import '../beacon/beacon_phase.dart';
import '../repositories/widget_sync_repository.dart';

/// 前台通知、Live Updates / LiveActivity 与桌面小组件同步协调器。
class ForegroundNotificationCoordinator
    with ChangeNotifier
    implements WidgetSyncRepository, PersistableSection {
  factory ForegroundNotificationCoordinator({
    required LocService Function() loc,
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
    required AudioLink Function() audio,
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
  }) =>
      ForegroundNotificationCoordinator._(
        loc,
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
        audio,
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
      );

  ForegroundNotificationCoordinator._(
    this._loc,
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
    this._audio,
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
  );

  final LocService Function() _loc;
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
  final AudioLink Function() _audio;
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
  int _notifPollTick = 0;

  bool get notifLiveUpdates => notifStyle == 'live';

  void _notifyAll() {
    notifyListeners();
    _onChanged();
  }

  void bindLocToggleConnect() {
    _loc().onToggleConnect = () {
      if (_isDisposed()) return;
      _toggleConnect();
    };
  }

  void unbindLocToggleConnect() {
    _loc().onToggleConnect = null;
  }

  void setNotifExtra(String v) {
    if (notifExtra == v) return;
    notifExtra = v;
    updateNotification();
  }

  void setNotifStyle(String v) {
    if (v != 'plain' && v != 'live') return;
    if (notifStyle == v) return;
    notifStyle = v;
    _onPersist();
    _loc().setLiveUpdates(notifLiveUpdates);
    updateNotification();
    _notifyAll();
  }

  void setNotifLiveText(String v) {
    if (!_notifLiveTexts.contains(v)) return;
    if (notifLiveText == v) return;
    notifLiveText = v;
    _onPersist();
    updateNotification();
    _notifyAll();
  }

  void tickNotification() {
    final phase = _beaconPhase();
    final secLeft = _beaconSecondsLeft();
    if (notifLiveUpdates &&
        notifLiveText == 'beacon' &&
        (phase == BeaconPhase.counting || phase == BeaconPhase.coarseForced) &&
        secLeft > 0 &&
        secLeft % 5 == 0) {
      updateNotification();
    }
    if (++_notifPollTick >= 5) {
      _notifPollTick = 0;
      if (notifLiveUpdates &&
          notifLiveText != 'default' &&
          notifLiveText != 'beacon') {
        if (notifLiveText == 'batt') {
          unawaited(_refreshBattery().then((_) {
            if (!_isDisposed()) updateNotification();
          }));
        } else {
          updateNotification();
        }
      }
    }
  }

  void updateNotification() {
    final l = _l10n();
    final parts = <String>[];
    final hr = _hrAlarm();
    if (hr != null) parts.add('⚠ ${l.hrAlarmNotif('$hr')}');
    if (_crashAlarm() != null) parts.add('⚠ ${l.crashNotif}');
    if (notifExtra.isNotEmpty) parts.add(notifExtra);
    final usingTnc = _usingTnc();
    final usingAudio = _usingAudio();
    final isIcomLanTx = _isIcomLanTx();
    final aud = _audio();
    final radioName = aud.config.icomLan.model.id;
    final ro = _readOnlyMode();
    if (_connected()) {
      parts.add(usingTnc
          ? l.notifTncConnected
          : (usingAudio
              ? (isIcomLanTx ? '$radioName 已连接' : l.notifAudioConnected)
              : l.notifConnected));
    } else if (_connecting()) {
      parts.add(l.notifConnecting);
    } else if (ro) {
      parts.add(l.pkwdwplReadOnly);
    } else {
      parts.add(usingTnc
          ? l.notifTncDisconnected
          : (usingAudio
              ? (isIcomLanTx ? '$radioName 未连接' : l.notifAudioDisconnected)
              : l.notifDisconnected));
    }
    if (myHasFix) {
      parts.add('GPS·$myGrid');
    }
    if (usingTnc) {
      parts.add('RF·${_tncRxFrames()}/${_tncTxFrames()}');
    } else if (usingAudio) {
      parts.add(
          '${isIcomLanTx ? radioName : "AFSK"}·${aud.rxFrames}/${aud.txFrames}');
    }
    final aprsOn = _aprsIsOn();
    if (aprsOn) {
      parts.add(l.notifOnline('${_online()}'));
      parts.add(l.notifRx('$packetsRx'));
    }
    if (_pkwdwplOn()) {
      parts.add('PKWDWPL·${_pkwdwplRxFrames()}');
    }
    if (_beaconEnabled() && !ro && _rfBeaconEnabled()) {
      parts.add(l.notifBeacon(nextBeaconIn));
    }
    var short = '';
    var countdown = 0;
    final phase = _beaconPhase();
    final secLeft = _beaconSecondsLeft();
    final counting =
        phase == BeaconPhase.counting || phase == BeaconPhase.coarseForced;
    switch (notifLiveText) {
      case 'counts':
        short = usingTnc
            ? '${_tncRxFrames()}/${_tncTxFrames()}'
            : (usingAudio
                ? '${aud.rxFrames}/${aud.txFrames}'
                : (aprsOn ? '$packetsRx/$packetsTx' : ''));
        break;
      case 'msgs':
        short = '✉${_unreadMessages()}';
        break;
      case 'near':
        short = (myHasFix && myLat != null && myLng != null)
            ? l.notifLiveNearShort(
                '${_nearbyStationCount(_filterRadius().toDouble())}')
            : l.notifLiveNearShort('--');
        break;
      case 'speed':
        final sp = _mySpeed();
        short = sp == null ? '--km/h' : '${sp.round()}km/h';
        break;
      case 'alt':
        final al = _myAlt();
        short = al == null ? '--m' : '${al.round()}m';
        break;
      case 'hr':
        final bp = _myHr();
        final hat = _myHrAt();
        final hrFresh = bp != null &&
            bp > 0 &&
            hat != null &&
            DateTime.now().difference(hat).inMinutes < 5;
        short = hrFresh ? '❤$bp' : '❤--';
        break;
      case 'batt':
        final b = _battery();
        short = b >= 0 ? '$b%' : '--';
        break;
      case 'trip':
        short = '${_tripMileageKm().toStringAsFixed(1)}km';
        break;
      case 'grid':
        short = myHasFix ? myGrid : '--';
        break;
      case 'course':
        final c = _myCourse();
        short = c == null ? '--°' : '${c.round()}°';
        break;
      case 'beacon':
        if (counting) {
          countdown = secLeft;
          short = '${secLeft}s';
        } else if (phase == BeaconPhase.imminent) {
          short = l.beaconSoon;
        }
        break;
      default:
        break;
    }
    _loc().updateNotification(parts.join(' · '),
        live: notifLiveUpdates, short: short, countdown: countdown);
    if (notifLiveUpdates) {
      unawaited(LiveActivity.update(
        call: myFullCall,
        line: parts.join(' · '),
        short: short,
        endsAt: counting
            ? DateTime.now().add(Duration(seconds: secLeft))
            : null,
      ));
    } else {
      unawaited(LiveActivity.end());
    }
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
  AudioLink get audio => _audio();

  @override
  String get myFullCall => _myFullCall();

  @override
  int get packetsRx => _packetsRx();

  @override
  int get packetsTx => _packetsTx();

  @override
  Future<void> load(PreferencesDao p) async {
    notifStyle = p.getString('notifStyle') == 'live' ? 'live' : 'plain';
    final liveText = p.getString('notifLiveText');
    notifLiveText =
        _notifLiveTexts.contains(liveText) ? liveText! : 'default';
    _loc().setLiveUpdates(notifLiveUpdates);
  }

  @override
  Future<void> save(PrefWriteCache w) async {
    await w.setString('notifStyle', notifStyle);
    await w.setString('notifLiveText', notifLiveText);
  }

  @override
  Future<void> resetToDefaults() async {
    notifStyle = 'plain';
    notifLiveText = 'default';
    notifExtra = '';
    _notifPollTick = 0;
  }
}
