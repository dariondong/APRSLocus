import 'package:flutter/foundation.dart';

import '../../../domain/beacon/beacon_phase.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';
import '../../view_models/view_model.dart';

class MyPanelState {
  final String myCall;
  final String myFullCall;
  final String myPosStr;
  final String myGrid;
  final double? myLat;
  final double? myLng;
  final bool myPositionReportable;
  final bool locRunning;
  final String locationStatus;
  final bool connected;
  final bool connecting;
  final bool isIcomLanTx;
  final bool usingAudio;
  final bool usingTnc;
  final String icomLanModelId;
  final int packetsPerMin;
  final BeaconPhase beaconPhase;
  final String nextBeaconIn;
  final bool beaconNeedsRfEnable;
  final int beaconsSent;
  final bool beaconEnabled;
  final bool smartBeaconEnabled;
  final int beaconIntervalNow;
  final bool txSourceUp;
  final bool pkwdwplOn;
  final int pkwdwplRxFrames;
  final bool readOnlyMode;
  final bool hasSources;

  const MyPanelState({
    this.myCall = '',
    this.myFullCall = '',
    this.myPosStr = '--',
    this.myGrid = '--',
    this.myLat,
    this.myLng,
    this.myPositionReportable = false,
    this.locRunning = false,
    this.locationStatus = '',
    this.connected = false,
    this.connecting = false,
    this.isIcomLanTx = false,
    this.usingAudio = false,
    this.usingTnc = false,
    this.icomLanModelId = '',
    this.packetsPerMin = 0,
    this.beaconPhase = BeaconPhase.off,
    this.nextBeaconIn = '',
    this.beaconNeedsRfEnable = false,
    this.beaconsSent = 0,
    this.beaconEnabled = false,
    this.smartBeaconEnabled = false,
    this.beaconIntervalNow = 0,
    this.txSourceUp = false,
    this.pkwdwplOn = false,
    this.pkwdwplRxFrames = 0,
    this.readOnlyMode = false,
    this.hasSources = true,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MyPanelState &&
          other.myCall == myCall &&
          other.myFullCall == myFullCall &&
          other.myPosStr == myPosStr &&
          other.myGrid == myGrid &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.myPositionReportable == myPositionReportable &&
          other.locRunning == locRunning &&
          other.locationStatus == locationStatus &&
          other.connected == connected &&
          other.connecting == connecting &&
          other.isIcomLanTx == isIcomLanTx &&
          other.usingAudio == usingAudio &&
          other.usingTnc == usingTnc &&
          other.icomLanModelId == icomLanModelId &&
          other.packetsPerMin == packetsPerMin &&
          other.beaconPhase == beaconPhase &&
          other.nextBeaconIn == nextBeaconIn &&
          other.beaconNeedsRfEnable == beaconNeedsRfEnable &&
          other.beaconsSent == beaconsSent &&
          other.beaconEnabled == beaconEnabled &&
          other.smartBeaconEnabled == smartBeaconEnabled &&
          other.beaconIntervalNow == beaconIntervalNow &&
          other.txSourceUp == txSourceUp &&
          other.pkwdwplOn == pkwdwplOn &&
          other.pkwdwplRxFrames == pkwdwplRxFrames &&
          other.readOnlyMode == readOnlyMode &&
          other.hasSources == hasSources;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        myCall,
        myFullCall,
        myPosStr,
        myGrid,
        myLat,
        myLng,
        myPositionReportable,
        locRunning,
        locationStatus,
        connected,
        connecting,
        isIcomLanTx,
        usingAudio,
        usingTnc,
        icomLanModelId,
        packetsPerMin,
        beaconPhase,
        nextBeaconIn,
        beaconNeedsRfEnable,
        beaconsSent,
        beaconEnabled,
        smartBeaconEnabled,
        beaconIntervalNow,
        txSourceUp,
        pkwdwplOn,
        pkwdwplRxFrames,
        readOnlyMode,
        hasSources,
      ]);
}

class MyPanelViewModel extends ViewModel<MyPanelState> {
  MyPanelViewModel({
    required LocationRepository location,
    required IdentityRepository identity,
    required BeaconRepository beacon,
    required DeviceLinksRepository links,
    required LinkSourceRepository linkSource,
    required StationStatsRepository stats,
    required TickerRepository ticker,
  })  : _location = location,
        _identity = identity,
        _beacon = beacon,
        _links = links,
        _linkSource = linkSource,
        _stats = stats,
        _ticker = ticker,
        super(const MyPanelState()) {
    _sources = <Listenable>{location, beacon, links, linkSource, stats};
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final LocationRepository _location;
  final IdentityRepository _identity;
  final BeaconRepository _beacon;
  final DeviceLinksRepository _links;
  final LinkSourceRepository _linkSource;
  final StationStatsRepository _stats;
  final TickerRepository _ticker;
  late final Set<Listenable> _sources;
  bool _disposed = false;

  ValueListenable<int> get tick => _ticker.tick;

  BeaconRepository get beacon => _beacon;

  void _sync() {
    if (_disposed) return;
    final next = MyPanelState(
      myCall: _identity.myCall,
      myFullCall: _identity.myFullCall,
      myPosStr: _location.myPosStr,
      myGrid: _location.myGrid,
      myLat: _location.myLat,
      myLng: _location.myLng,
      myPositionReportable: _location.myPositionReportable,
      locRunning: _location.locRunning,
      locationStatus: _location.locStatus,
      connected: _linkSource.connected,
      connecting: _linkSource.connecting,
      isIcomLanTx: _linkSource.isIcomLanTx,
      usingAudio: _linkSource.usingAudio,
      usingTnc: _linkSource.usingTnc,
      icomLanModelId: _links.audio.config.icomLan.model.id,
      packetsPerMin: _stats.packetsPerMin,
      beaconPhase: _beacon.beaconPhase,
      nextBeaconIn: _beacon.nextBeaconIn,
      beaconNeedsRfEnable: _beacon.beaconNeedsRfEnable,
      beaconsSent: _beacon.beaconsSent,
      beaconEnabled: _beacon.beaconEnabled,
      smartBeaconEnabled: _beacon.smartBeaconEnabled,
      beaconIntervalNow: _beacon.beaconIntervalNow,
      txSourceUp: _linkSource.txSourceUp,
      pkwdwplOn: _links.pkwdwplOn,
      pkwdwplRxFrames: _links.pkwdwpl.rxFrames,
      readOnlyMode: _linkSource.readOnlyMode,
      hasSources: _linkSource.enabledSources.isNotEmpty,
    );
    if (next == state) return;
    state = next;
  }

  Future<void> toggleConnect() => _linkSource.toggleConnect();

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
