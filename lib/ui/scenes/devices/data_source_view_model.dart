import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/repositories/acn_repository.dart';
import '../../../domain/repositories/audio_device_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/health_repository.dart';
import '../../../domain/repositories/ic705_device_repository.dart';
import '../../../domain/repositories/k10_tx_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/rig_repository.dart';
import '../../../model/ssid_remote.dart';
import '../../../model/station.dart';
import '../../view_models/view_model.dart';

const List<String> _allSources = <String>[
  DeviceSources.aprsIs,
  DeviceSources.acn,
  DeviceSources.tnc,
  DeviceSources.audio,
  DeviceSources.k10,
  DeviceSources.pkwdwpl,
  DeviceSources.nmeaGps,
];

const List<String> _msgSources = <String>[
  DeviceSources.aprsIs,
  DeviceSources.acn,
  DeviceSources.tnc,
  DeviceSources.audio,
  DeviceSources.k10,
];

class DataSourceState {
  final Set<String> enabledSources;
  final Set<String> upSources;
  final Set<String> posTxSources;
  final String dataSourceMsg;
  final List<String> msgOptions;
  final bool advChannels;
  final bool acnOn;
  final bool acnConnected;
  final bool icomLanOn;
  final bool isIcomLanTx;
  final bool isIcomLanTxMsg;
  final String icomLanModelId;
  final String icomLanModelName;
  final String icomLanHost;
  final int icomLanControlPort;
  final bool audioDeviceOn;
  final bool isAudioDeviceTx;
  final bool isAudioDeviceTxMsg;
  final bool rigOn;
  final bool rigConnected;
  final int? rigFreqHz;
  final String rigAddr;
  final String rigMode;
  final bool k10On;
  final bool k10Connected;
  final int k10RxFrames;
  final bool k10GlobalTxReady;
  final bool boxEnabled;
  final bool boxConnected;
  final String? boxDeviceName;
  final bool nmeaGpsOn;
  final bool nmeaGpsSupplying;
  final bool nmeaGpsUp;
  final int nmeaGpsFixes;
  final bool nmeaGpsDeviceBound;
  final bool garminOn;
  final String garminUrl;
  final bool garminFresh;
  final bool bleHrConnected;
  final int? bleHrBpm;
  final String? bleHrDeviceName;
  final int? myHr;
  final bool locRunning;
  final bool pkwdwplOn;
  final List<Station> myOtherSsidStations;

  const DataSourceState({
    this.enabledSources = const <String>{},
    this.upSources = const <String>{},
    this.posTxSources = const <String>{},
    this.dataSourceMsg = DeviceSources.aprsIs,
    this.msgOptions = const <String>[],
    this.advChannels = false,
    this.acnOn = false,
    this.acnConnected = false,
    this.icomLanOn = false,
    this.isIcomLanTx = false,
    this.isIcomLanTxMsg = false,
    this.icomLanModelId = '',
    this.icomLanModelName = '',
    this.icomLanHost = '',
    this.icomLanControlPort = 0,
    this.audioDeviceOn = false,
    this.isAudioDeviceTx = false,
    this.isAudioDeviceTxMsg = false,
    this.rigOn = false,
    this.rigConnected = false,
    this.rigFreqHz,
    this.rigAddr = '',
    this.rigMode = '',
    this.k10On = false,
    this.k10Connected = false,
    this.k10RxFrames = 0,
    this.k10GlobalTxReady = false,
    this.boxEnabled = false,
    this.boxConnected = false,
    this.boxDeviceName,
    this.nmeaGpsOn = false,
    this.nmeaGpsSupplying = false,
    this.nmeaGpsUp = false,
    this.nmeaGpsFixes = 0,
    this.nmeaGpsDeviceBound = false,
    this.garminOn = false,
    this.garminUrl = '',
    this.garminFresh = false,
    this.bleHrConnected = false,
    this.bleHrBpm,
    this.bleHrDeviceName,
    this.myHr,
    this.locRunning = false,
    this.pkwdwplOn = false,
    this.myOtherSsidStations = const <Station>[],
  });

  bool get multiSource => enabledSources.length > 1;

  bool get hasMsgChoice => msgOptions.length > 1;

  String get msgValue => msgOptions.contains(dataSourceMsg)
      ? dataSourceMsg
      : (msgOptions.isNotEmpty ? msgOptions.first : dataSourceMsg);

  bool get icomLanUp => icomLanOn && upSources.contains(DeviceSources.audio);

  bool get audioDeviceUp =>
      audioDeviceOn && upSources.contains(DeviceSources.audio);

  bool get hasSsidStations => myOtherSsidStations.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DataSourceState &&
          setEquals(other.enabledSources, enabledSources) &&
          setEquals(other.upSources, upSources) &&
          setEquals(other.posTxSources, posTxSources) &&
          other.dataSourceMsg == dataSourceMsg &&
          listEquals(other.msgOptions, msgOptions) &&
          other.advChannels == advChannels &&
          other.acnOn == acnOn &&
          other.acnConnected == acnConnected &&
          other.icomLanOn == icomLanOn &&
          other.isIcomLanTx == isIcomLanTx &&
          other.isIcomLanTxMsg == isIcomLanTxMsg &&
          other.icomLanModelId == icomLanModelId &&
          other.icomLanModelName == icomLanModelName &&
          other.icomLanHost == icomLanHost &&
          other.icomLanControlPort == icomLanControlPort &&
          other.audioDeviceOn == audioDeviceOn &&
          other.isAudioDeviceTx == isAudioDeviceTx &&
          other.isAudioDeviceTxMsg == isAudioDeviceTxMsg &&
          other.rigOn == rigOn &&
          other.rigConnected == rigConnected &&
          other.rigFreqHz == rigFreqHz &&
          other.rigAddr == rigAddr &&
          other.rigMode == rigMode &&
          other.k10On == k10On &&
          other.k10Connected == k10Connected &&
          other.k10RxFrames == k10RxFrames &&
          other.k10GlobalTxReady == k10GlobalTxReady &&
          other.boxEnabled == boxEnabled &&
          other.boxConnected == boxConnected &&
          other.boxDeviceName == boxDeviceName &&
          other.nmeaGpsOn == nmeaGpsOn &&
          other.nmeaGpsSupplying == nmeaGpsSupplying &&
          other.nmeaGpsUp == nmeaGpsUp &&
          other.nmeaGpsFixes == nmeaGpsFixes &&
          other.nmeaGpsDeviceBound == nmeaGpsDeviceBound &&
          other.garminOn == garminOn &&
          other.garminUrl == garminUrl &&
          other.garminFresh == garminFresh &&
          other.bleHrConnected == bleHrConnected &&
          other.bleHrBpm == bleHrBpm &&
          other.bleHrDeviceName == bleHrDeviceName &&
          other.myHr == myHr &&
          other.locRunning == locRunning &&
          other.pkwdwplOn == pkwdwplOn &&
          listEquals(other.myOtherSsidStations, myOtherSsidStations);

  @override
  int get hashCode => Object.hashAll(<Object?>[
        Object.hashAllUnordered(enabledSources),
        Object.hashAllUnordered(upSources),
        Object.hashAllUnordered(posTxSources),
        dataSourceMsg,
        Object.hashAll(msgOptions),
        advChannels,
        acnOn,
        acnConnected,
        icomLanOn,
        isIcomLanTx,
        isIcomLanTxMsg,
        icomLanModelId,
        icomLanModelName,
        icomLanHost,
        icomLanControlPort,
        audioDeviceOn,
        isAudioDeviceTx,
        isAudioDeviceTxMsg,
        rigOn,
        rigConnected,
        rigFreqHz,
        rigAddr,
        rigMode,
        k10On,
        k10Connected,
        k10RxFrames,
        k10GlobalTxReady,
        boxEnabled,
        boxConnected,
        boxDeviceName,
        nmeaGpsOn,
        nmeaGpsSupplying,
        nmeaGpsUp,
        nmeaGpsFixes,
        nmeaGpsDeviceBound,
        garminOn,
        garminUrl,
        garminFresh,
        bleHrConnected,
        bleHrBpm,
        bleHrDeviceName,
        myHr,
        locRunning,
        pkwdwplOn,
        Object.hashAll(myOtherSsidStations),
      ]);
}

class DataSourceViewModel extends ViewModel<DataSourceState> {
  DataSourceViewModel({
    required LinkSourceRepository linkSource,
    required AcnRepository acn,
    required DeviceLinksRepository links,
    required AudioDeviceRepository audioDevice,
    required Ic705DeviceRepository ic705,
    required K10TxRepository k10Tx,
    required HealthRepository health,
    required LocationRepository location,
    required RigRepository rig,
  })  : _linkSource = linkSource,
        _acn = acn,
        _links = links,
        _audioDevice = audioDevice,
        _ic705 = ic705,
        _k10Tx = k10Tx,
        _health = health,
        _location = location,
        _rig = rig,
        super(const DataSourceState()) {
    _sources = <Listenable>{
      linkSource,
      acn,
      links,
      audioDevice,
      ic705,
      k10Tx,
      health,
      location,
      rig,
    };
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final LinkSourceRepository _linkSource;
  final AcnRepository _acn;
  final DeviceLinksRepository _links;
  final AudioDeviceRepository _audioDevice;
  final Ic705DeviceRepository _ic705;
  final K10TxRepository _k10Tx;
  final HealthRepository _health;
  final LocationRepository _location;
  final RigRepository _rig;
  late final Set<Listenable> _sources;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final audio = _links.audio;
    final icomLan = audio.config.icomLan;
    final ble = _health.bleHr;
    final nmeaGps = _links.nmeaGps;
    final enabled = Set<String>.unmodifiable(_linkSource.enabledSources);
    final msgOptions = List<String>.unmodifiable(<String>[
      for (final src in _msgSources)
        if (enabled.contains(src) &&
            DeviceSources.canTransmit(src) &&
            (src != DeviceSources.k10 || _k10Tx.k10GlobalTxReady))
          src,
    ]);
    final next = DataSourceState(
      enabledSources: enabled,
      upSources: Set<String>.unmodifiable(<String>{
        for (final src in _allSources)
          if (_linkSource.isUp(src)) src,
      }),
      posTxSources: Set<String>.unmodifiable(<String>{
        for (final src in _allSources)
          if (_linkSource.posTxHas(src)) src,
      }),
      dataSourceMsg: _linkSource.dataSourceMsg,
      msgOptions: msgOptions,
      advChannels: _linkSource.advChannels,
      acnOn: _acn.acnOn,
      acnConnected: _acn.acnConnected,
      icomLanOn: _links.icomLanOn,
      isIcomLanTx: _linkSource.isIcomLanTx,
      isIcomLanTxMsg: _ic705.isIcomLanTxMsg,
      icomLanModelId: icomLan.model.id,
      icomLanModelName: icomLan.model.displayName,
      icomLanHost: icomLan.host,
      icomLanControlPort: icomLan.controlPort,
      audioDeviceOn: _audioDevice.audioDeviceOn,
      isAudioDeviceTx: _audioDevice.isAudioDeviceTx,
      isAudioDeviceTxMsg: _audioDevice.isAudioDeviceTxMsg,
      rigOn: _rig.rigOn,
      rigConnected: _rig.rigConnected,
      rigFreqHz: _rig.rigFreqHz,
      rigAddr: _rig.rigAddr,
      rigMode: _rig.rigMode,
      k10On: _links.k10On,
      k10Connected: _links.k10.connected,
      k10RxFrames: _links.k10.rxFrames,
      k10GlobalTxReady: _k10Tx.k10GlobalTxReady,
      boxEnabled: _links.box.config.enabled,
      boxConnected: _links.box.connected,
      boxDeviceName: _links.box.device?.name,
      nmeaGpsOn: _links.nmeaGpsOn,
      nmeaGpsSupplying: _location.nmeaGpsSupplying,
      nmeaGpsUp: nmeaGps.up,
      nmeaGpsFixes: nmeaGps.fixes,
      nmeaGpsDeviceBound: nmeaGps.device != null,
      garminOn: _health.garminOn,
      garminUrl: _health.garminUrl,
      garminFresh: _health.garmin.fresh,
      bleHrConnected: ble.connected,
      bleHrBpm: ble.bpm,
      bleHrDeviceName: ble.deviceName,
      myHr: _health.myHr,
      locRunning: _location.loc.running,
      pkwdwplOn: _links.pkwdwplOn,
      myOtherSsidStations:
          List<Station>.unmodifiable(_linkSource.myOtherSsidStations),
    );
    if (next == state) return;
    state = next;
  }

  void setAcnOn(bool v) => _acn.setAcnOn(v);

  void setAdvChannels(bool v) => _linkSource.setAdvChannels(v);

  void setTxMsgSource(String src) => _linkSource.setTxMsgSource(src);

  Future<void> toggleSource(String src, bool on) =>
      _linkSource.toggleSource(src, on);

  void togglePosTx(String src) => _linkSource.togglePosTx(src);

  Future<void> toggleIcomLan(bool on) => _ic705.toggleIcomLan(on);

  Future<void> setTxIcomLan({bool forMsg = false}) =>
      _ic705.setTxIcomLan(forMsg: forMsg);

  Future<void> toggleAudioDevice(bool on) =>
      _audioDevice.toggleAudioDevice(on);

  Future<void> setTxAudioDevice({bool forMsg = false}) =>
      _audioDevice.setTxAudioDevice(forMsg: forMsg);

  Future<void> setRigOn(bool v) => _rig.setRigOn(v);

  Future<bool> setGarminOn(bool v) => _health.setGarminOn(v);

  bool sendSsidCommand(String call, SsidCmd cmd) =>
      _linkSource.sendSsidCommand(call, cmd);

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
