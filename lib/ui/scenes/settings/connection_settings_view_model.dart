import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/repositories/acn_repository.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/audio_device_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../model/device/audio_config.dart';
import '../../view_models/view_model.dart';

class ConnectionSettingsState {
  final String aprsServer;
  final int aprsPort;
  final bool aprsIsOn;
  final bool aprsIsUp;
  final bool acnOn;
  final bool acnConnected;
  final String acnServer;
  final int acnPort;
  final bool tncOn;
  final bool audioOn;
  final bool audioDeviceOn;
  final bool pkwdwplOn;
  final bool nmeaGpsOn;
  final bool icomLanOn;
  final String? tncDeviceLabel;
  final bool tncConnected;
  final int tncRxFrames;
  final int tncTxFrames;
  final bool tncRfBeacon;
  final bool audioIsIcom;
  final String audioIcomModelId;
  final String audioIcomHost;
  final int audioIcomControlPort;
  final String audioIcomPhaseLabel;
  final bool hasAudioIcomPhaseLabel;
  final String audioBackendName;
  final int audioSampleRate;
  final bool audioConnected;
  final int audioRxFrames;
  final int audioTxFrames;
  final bool audioRfBeacon;
  final String? pkwdwplDeviceLabel;
  final bool pkwdwplConnected;
  final int pkwdwplRxFrames;
  final bool connected;
  final bool connecting;
  final String connInfo;
  final String dataSourceMsg;
  final bool posTxAprsIs;
  final bool posTxAcn;
  final bool posTxTnc;
  final bool posTxAudio;
  final bool posTxPkwdwpl;
  final bool posTxNmeaGps;
  final double filterLat;
  final double filterLng;
  final int filterRadius;
  final bool filterFollow;
  final String filterString;
  final double? myLat;
  final double? myLng;
  final List<String> receiveCountries;
  final bool receiveOthers;
  final bool acceptOtherSsidMsgs;
  final bool msgResend;
  final int msgResendGapSec;
  final int msgResendTimes;

  const ConnectionSettingsState({
    this.aprsServer = '',
    this.aprsPort = 0,
    this.aprsIsOn = false,
    this.aprsIsUp = false,
    this.acnOn = false,
    this.acnConnected = false,
    this.acnServer = '',
    this.acnPort = 0,
    this.tncOn = false,
    this.audioOn = false,
    this.audioDeviceOn = false,
    this.pkwdwplOn = false,
    this.nmeaGpsOn = false,
    this.icomLanOn = false,
    this.tncDeviceLabel,
    this.tncConnected = false,
    this.tncRxFrames = 0,
    this.tncTxFrames = 0,
    this.tncRfBeacon = false,
    this.audioIsIcom = false,
    this.audioIcomModelId = '',
    this.audioIcomHost = '',
    this.audioIcomControlPort = 0,
    this.audioIcomPhaseLabel = '',
    this.hasAudioIcomPhaseLabel = false,
    this.audioBackendName = '',
    this.audioSampleRate = 0,
    this.audioConnected = false,
    this.audioRxFrames = 0,
    this.audioTxFrames = 0,
    this.audioRfBeacon = false,
    this.pkwdwplDeviceLabel,
    this.pkwdwplConnected = false,
    this.pkwdwplRxFrames = 0,
    this.connected = false,
    this.connecting = false,
    this.connInfo = '',
    this.dataSourceMsg = 'aprsis',
    this.posTxAprsIs = false,
    this.posTxAcn = false,
    this.posTxTnc = false,
    this.posTxAudio = false,
    this.posTxPkwdwpl = false,
    this.posTxNmeaGps = false,
    this.filterLat = 39.9042,
    this.filterLng = 116.4074,
    this.filterRadius = 300,
    this.filterFollow = true,
    this.filterString = '',
    this.myLat,
    this.myLng,
    this.receiveCountries = const <String>[],
    this.receiveOthers = false,
    this.acceptOtherSsidMsgs = false,
    this.msgResend = false,
    this.msgResendGapSec = 30,
    this.msgResendTimes = 2,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectionSettingsState &&
          other.aprsServer == aprsServer &&
          other.aprsPort == aprsPort &&
          other.aprsIsOn == aprsIsOn &&
          other.aprsIsUp == aprsIsUp &&
          other.acnOn == acnOn &&
          other.acnConnected == acnConnected &&
          other.acnServer == acnServer &&
          other.acnPort == acnPort &&
          other.tncOn == tncOn &&
          other.audioOn == audioOn &&
          other.audioDeviceOn == audioDeviceOn &&
          other.pkwdwplOn == pkwdwplOn &&
          other.nmeaGpsOn == nmeaGpsOn &&
          other.icomLanOn == icomLanOn &&
          other.tncDeviceLabel == tncDeviceLabel &&
          other.tncConnected == tncConnected &&
          other.tncRxFrames == tncRxFrames &&
          other.tncTxFrames == tncTxFrames &&
          other.tncRfBeacon == tncRfBeacon &&
          other.audioIsIcom == audioIsIcom &&
          other.audioIcomModelId == audioIcomModelId &&
          other.audioIcomHost == audioIcomHost &&
          other.audioIcomControlPort == audioIcomControlPort &&
          other.audioIcomPhaseLabel == audioIcomPhaseLabel &&
          other.hasAudioIcomPhaseLabel == hasAudioIcomPhaseLabel &&
          other.audioBackendName == audioBackendName &&
          other.audioSampleRate == audioSampleRate &&
          other.audioConnected == audioConnected &&
          other.audioRxFrames == audioRxFrames &&
          other.audioTxFrames == audioTxFrames &&
          other.audioRfBeacon == audioRfBeacon &&
          other.pkwdwplDeviceLabel == pkwdwplDeviceLabel &&
          other.pkwdwplConnected == pkwdwplConnected &&
          other.pkwdwplRxFrames == pkwdwplRxFrames &&
          other.connected == connected &&
          other.connecting == connecting &&
          other.connInfo == connInfo &&
          other.dataSourceMsg == dataSourceMsg &&
          other.posTxAprsIs == posTxAprsIs &&
          other.posTxAcn == posTxAcn &&
          other.posTxTnc == posTxTnc &&
          other.posTxAudio == posTxAudio &&
          other.posTxPkwdwpl == posTxPkwdwpl &&
          other.posTxNmeaGps == posTxNmeaGps &&
          other.filterLat == filterLat &&
          other.filterLng == filterLng &&
          other.filterRadius == filterRadius &&
          other.filterFollow == filterFollow &&
          other.filterString == filterString &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          listEquals(other.receiveCountries, receiveCountries) &&
          other.receiveOthers == receiveOthers &&
          other.acceptOtherSsidMsgs == acceptOtherSsidMsgs &&
          other.msgResend == msgResend &&
          other.msgResendGapSec == msgResendGapSec &&
          other.msgResendTimes == msgResendTimes;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        aprsServer,
        aprsPort,
        aprsIsOn,
        aprsIsUp,
        acnOn,
        acnConnected,
        acnServer,
        acnPort,
        tncOn,
        audioOn,
        audioDeviceOn,
        pkwdwplOn,
        nmeaGpsOn,
        icomLanOn,
        tncDeviceLabel,
        tncConnected,
        tncRxFrames,
        tncTxFrames,
        tncRfBeacon,
        audioIsIcom,
        audioIcomModelId,
        audioIcomHost,
        audioIcomControlPort,
        audioIcomPhaseLabel,
        hasAudioIcomPhaseLabel,
        audioBackendName,
        audioSampleRate,
        audioConnected,
        audioRxFrames,
        audioTxFrames,
        audioRfBeacon,
        pkwdwplDeviceLabel,
        pkwdwplConnected,
        pkwdwplRxFrames,
        connected,
        connecting,
        connInfo,
        dataSourceMsg,
        posTxAprsIs,
        posTxAcn,
        posTxTnc,
        posTxAudio,
        posTxPkwdwpl,
        posTxNmeaGps,
        filterLat,
        filterLng,
        filterRadius,
        filterFollow,
        filterString,
        myLat,
        myLng,
        Object.hashAll(receiveCountries),
        receiveOthers,
        acceptOtherSsidMsgs,
        msgResend,
        msgResendGapSec,
        msgResendTimes,
      ]);
}

class ConnectionSettingsViewModel
    extends ViewModel<ConnectionSettingsState> {
  ConnectionSettingsViewModel({
    required AprsIsRepository aprs,
    required AcnRepository acn,
    required DeviceLinksRepository links,
    required AudioDeviceRepository audioDevice,
    required LinkSourceRepository linkSource,
    required StationStatsRepository stats,
    required MessageRepository messages,
  })  : _aprs = aprs,
        _acn = acn,
        _links = links,
        _audioDevice = audioDevice,
        _linkSource = linkSource,
        _stats = stats,
        _messages = messages,
        super(const ConnectionSettingsState()) {
    _sources = <Listenable>[
      aprs,
      acn,
      links,
      audioDevice,
      linkSource,
      stats,
      messages,
    ];
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final AprsIsRepository _aprs;
  final AcnRepository _acn;
  final DeviceLinksRepository _links;
  final AudioDeviceRepository _audioDevice;
  final LinkSourceRepository _linkSource;
  final StationStatsRepository _stats;
  final MessageRepository _messages;
  late final List<Listenable> _sources;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final tnc = _links.tnc;
    final audio = _links.audio;
    final pkwdwpl = _links.pkwdwpl;
    final next = ConnectionSettingsState(
      aprsServer: _aprs.aprs.server,
      aprsPort: _aprs.aprs.port,
      aprsIsOn: _aprs.aprsIsOn,
      aprsIsUp: _linkSource.isUp(DeviceSources.aprsIs),
      acnOn: _acn.acnOn,
      acnConnected: _acn.acnConnected,
      acnServer: _acn.acnServer,
      acnPort: _acn.acnPort,
      tncOn: _links.tncOn,
      audioOn: _links.audioOn,
      audioDeviceOn: _audioDevice.audioDeviceOn,
      pkwdwplOn: _links.pkwdwplOn,
      nmeaGpsOn: _links.nmeaGpsOn,
      icomLanOn: _links.icomLanOn,
      tncDeviceLabel: tnc.device?.label,
      tncConnected: tnc.connected,
      tncRxFrames: tnc.rxFrames,
      tncTxFrames: tnc.txFrames,
      tncRfBeacon: tnc.config.rfBeacon,
      audioIsIcom: audio.config.source == AudioSource.icomLan,
      audioIcomModelId: audio.config.icomLan.model.id,
      audioIcomHost: audio.config.icomLan.host,
      audioIcomControlPort: audio.config.icomLan.controlPort,
      audioIcomPhaseLabel: audio.icomLanLink?.phaseLabel ?? '',
      hasAudioIcomPhaseLabel: audio.icomLanLink != null,
      audioBackendName: audio.backendName,
      audioSampleRate: audio.config.afsk.sampleRate,
      audioConnected: audio.connected,
      audioRxFrames: audio.rxFrames,
      audioTxFrames: audio.txFrames,
      audioRfBeacon: audio.config.rfBeacon,
      pkwdwplDeviceLabel: pkwdwpl.device?.label,
      pkwdwplConnected: pkwdwpl.connected,
      pkwdwplRxFrames: pkwdwpl.rxFrames,
      connected: _linkSource.connected,
      connecting: _linkSource.connecting,
      connInfo: _aprs.connInfo,
      dataSourceMsg: _linkSource.dataSourceMsg,
      posTxAprsIs: _linkSource.posTxHas(DeviceSources.aprsIs),
      posTxAcn: _linkSource.posTxHas(DeviceSources.acn),
      posTxTnc: _linkSource.posTxHas(DeviceSources.tnc),
      posTxAudio: _linkSource.posTxHas(DeviceSources.audio),
      posTxPkwdwpl: _linkSource.posTxHas(DeviceSources.pkwdwpl),
      posTxNmeaGps: _linkSource.posTxHas(DeviceSources.nmeaGps),
      filterLat: _stats.filterLat,
      filterLng: _stats.filterLng,
      filterRadius: _stats.filterRadius,
      filterFollow: _stats.filterFollow,
      filterString: _stats.filterString,
      myLat: _stats.myLat,
      myLng: _stats.myLng,
      receiveCountries: List<String>.unmodifiable(_stats.receiveCountries),
      receiveOthers: _stats.receiveOthers,
      acceptOtherSsidMsgs: _messages.acceptOtherSsidMsgs,
      msgResend: _messages.msgResend,
      msgResendGapSec: _messages.msgResendGapSec,
      msgResendTimes: _messages.msgResendTimes,
    );
    if (next == state) return;
    state = next;
  }

  void toggleSource(String src, bool on) {
    _aprs.toggleSource(src, on);
    _sync();
  }

  void setAcnOn(bool v) {
    _acn.setAcnOn(v);
    _sync();
  }

  void toggleConnect() {
    _linkSource.toggleConnect();
    _sync();
  }

  void setAcceptOtherSsidMsgs(bool v) {
    _messages.setAcceptOtherSsidMsgs(v);
    _sync();
  }

  void setMsgResend(bool v) {
    _messages.setMsgResend(v);
    _sync();
  }

  void setMsgResendGap(int sec) {
    _messages.setMsgResendGap(sec);
    _sync();
  }

  void setMsgResendTimes(int n) {
    _messages.setMsgResendTimes(n);
    _sync();
  }

  void setReceiveOthers(bool v) {
    _stats.setReceiveOthers(v);
    _sync();
  }

  void addReceiveCountry(String code) {
    _stats.addReceiveCountry(code);
    _sync();
  }

  void removeReceiveCountry(String code) {
    _stats.removeReceiveCountry(code);
    _sync();
  }

  void setFilter(double lat, double lng, int radiusKm) {
    _stats.setFilter(lat, lng, radiusKm);
    _sync();
  }

  void setFilterFollow(bool v) {
    _stats.setFilterFollow(v);
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
