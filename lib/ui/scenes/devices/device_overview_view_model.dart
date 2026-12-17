import 'package:flutter/foundation.dart';

import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/rf_relay_controller.dart';
import '../../../domain/repositories/acn_repository.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/igate_repository.dart';
import '../../../domain/repositories/k10_tx_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/log_repository.dart';
import '../../../domain/repositories/rf_relay_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../model/device/audio_config.dart';
import '../../view_models/view_model.dart';

const List<String> _linkSources = <String>[
  DeviceSources.aprsIs,
  DeviceSources.acn,
  DeviceSources.tnc,
  DeviceSources.k10,
  DeviceSources.audio,
  DeviceSources.pkwdwpl,
  DeviceSources.nmeaGps,
];

class DeviceOverviewState {
  final bool igateEnabled;
  final bool igateTwoWay;
  final bool igateAllowOwn;
  final bool igateActive;
  final String igateIdleReason;
  final String igateLastRfReject;
  final String igateLastReject;
  final int igateRfSeen;
  final int igateGated;
  final int igateToRf;
  final int igateDupDropped;
  final int igateBlocked;
  final int igateOwnDropped;
  final String rfRelaySource;
  final bool rfDigipeater;
  final int rfWideLimit;
  final Set<String> rfForwardCalls;
  final bool rfAutoAck;
  final bool rfFeedbackEnabled;
  final RfStatus rfFeedback;
  final RfStatus rfMessageFeedback;
  final RfStatus rfRelayStatus;
  final String? rfFeedbackPeer;
  final String? rfAckPeer;
  final Map<String, int> rfRelayCounts;
  final String rfRelayLastDecision;
  final bool rfRelayReady;
  final bool k10GlobalTxReady;
  final bool k10ForwardArmed;
  final bool usingRf;
  final bool rfBeaconEnabled;
  final int pendingK10AckCount;
  final int pendingK10TxCount;
  final Set<String> enabledSources;
  final Set<String> upSources;
  final Set<String> txSources;
  final bool aprsIsOn;
  final String aprsServer;
  final int aprsPort;
  final int aprsPacketsRx;
  final String acnServer;
  final int acnPort;
  final int acnRx;
  final bool k10On;
  final bool k10Connected;
  final int k10RxFrames;
  final int k10RxNativeFrames;
  final int k10RxTextFrames;
  final int k10RxTruncatedFrames;
  final String? k10DeviceLabel;
  final bool tncOn;
  final String? tncDeviceLabel;
  final int tncRxFrames;
  final int tncTxFrames;
  final bool audioOn;
  final AudioSource audioConfigSource;
  final int audioRxFrames;
  final int audioTxFrames;
  final int audioSampleRate;
  final String audioBackendName;
  final bool audioConnected;
  final String? audioIcomLanPhaseLabel;
  final String icomLanModelId;
  final String icomLanModelName;
  final String icomLanHost;
  final int icomLanControlPort;
  final bool pkwdwplOn;
  final String? pkwdwplDeviceLabel;
  final int pkwdwplRxFrames;
  final String? nmeaGpsDeviceLabel;
  final int nmeaGpsFixes;
  final bool boxEnabled;
  final bool boxConnected;
  final String? boxDeviceName;
  final List<String> appLogs;
  final List<String> tncLogs;
  final List<String> audioLogs;
  final List<String> pkwdwplLogs;

  const DeviceOverviewState({
    this.igateEnabled = false,
    this.igateTwoWay = false,
    this.igateAllowOwn = false,
    this.igateActive = false,
    this.igateIdleReason = '',
    this.igateLastRfReject = '',
    this.igateLastReject = '',
    this.igateRfSeen = 0,
    this.igateGated = 0,
    this.igateToRf = 0,
    this.igateDupDropped = 0,
    this.igateBlocked = 0,
    this.igateOwnDropped = 0,
    this.rfRelaySource = '',
    this.rfDigipeater = false,
    this.rfWideLimit = 1,
    this.rfForwardCalls = const <String>{},
    this.rfAutoAck = false,
    this.rfFeedbackEnabled = false,
    this.rfFeedback = RfStatus.idle,
    this.rfMessageFeedback = RfStatus.idle,
    this.rfRelayStatus = RfStatus.idle,
    this.rfFeedbackPeer,
    this.rfAckPeer,
    this.rfRelayCounts = const <String, int>{},
    this.rfRelayLastDecision = '',
    this.rfRelayReady = false,
    this.k10GlobalTxReady = false,
    this.k10ForwardArmed = false,
    this.usingRf = false,
    this.rfBeaconEnabled = false,
    this.pendingK10AckCount = 0,
    this.pendingK10TxCount = 0,
    this.enabledSources = const <String>{},
    this.upSources = const <String>{},
    this.txSources = const <String>{},
    this.aprsIsOn = false,
    this.aprsServer = '',
    this.aprsPort = 0,
    this.aprsPacketsRx = 0,
    this.acnServer = '',
    this.acnPort = 0,
    this.acnRx = 0,
    this.k10On = false,
    this.k10Connected = false,
    this.k10RxFrames = 0,
    this.k10RxNativeFrames = 0,
    this.k10RxTextFrames = 0,
    this.k10RxTruncatedFrames = 0,
    this.k10DeviceLabel,
    this.tncOn = false,
    this.tncDeviceLabel,
    this.tncRxFrames = 0,
    this.tncTxFrames = 0,
    this.audioOn = false,
    this.audioConfigSource = AudioSource.device,
    this.audioRxFrames = 0,
    this.audioTxFrames = 0,
    this.audioSampleRate = 0,
    this.audioBackendName = '',
    this.audioConnected = false,
    this.audioIcomLanPhaseLabel,
    this.icomLanModelId = '',
    this.icomLanModelName = '',
    this.icomLanHost = '',
    this.icomLanControlPort = 0,
    this.pkwdwplOn = false,
    this.pkwdwplDeviceLabel,
    this.pkwdwplRxFrames = 0,
    this.nmeaGpsDeviceLabel,
    this.nmeaGpsFixes = 0,
    this.boxEnabled = false,
    this.boxConnected = false,
    this.boxDeviceName,
    this.appLogs = const <String>[],
    this.tncLogs = const <String>[],
    this.audioLogs = const <String>[],
    this.pkwdwplLogs = const <String>[],
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeviceOverviewState &&
          other.igateEnabled == igateEnabled &&
          other.igateTwoWay == igateTwoWay &&
          other.igateAllowOwn == igateAllowOwn &&
          other.igateActive == igateActive &&
          other.igateIdleReason == igateIdleReason &&
          other.igateLastRfReject == igateLastRfReject &&
          other.igateLastReject == igateLastReject &&
          other.igateRfSeen == igateRfSeen &&
          other.igateGated == igateGated &&
          other.igateToRf == igateToRf &&
          other.igateDupDropped == igateDupDropped &&
          other.igateBlocked == igateBlocked &&
          other.igateOwnDropped == igateOwnDropped &&
          other.rfRelaySource == rfRelaySource &&
          other.rfDigipeater == rfDigipeater &&
          other.rfWideLimit == rfWideLimit &&
          setEquals(other.rfForwardCalls, rfForwardCalls) &&
          other.rfAutoAck == rfAutoAck &&
          other.rfFeedbackEnabled == rfFeedbackEnabled &&
          other.rfFeedback == rfFeedback &&
          other.rfMessageFeedback == rfMessageFeedback &&
          other.rfRelayStatus == rfRelayStatus &&
          other.rfFeedbackPeer == rfFeedbackPeer &&
          other.rfAckPeer == rfAckPeer &&
          mapEquals(other.rfRelayCounts, rfRelayCounts) &&
          other.rfRelayLastDecision == rfRelayLastDecision &&
          other.rfRelayReady == rfRelayReady &&
          other.k10GlobalTxReady == k10GlobalTxReady &&
          other.k10ForwardArmed == k10ForwardArmed &&
          other.usingRf == usingRf &&
          other.rfBeaconEnabled == rfBeaconEnabled &&
          other.pendingK10AckCount == pendingK10AckCount &&
          other.pendingK10TxCount == pendingK10TxCount &&
          setEquals(other.enabledSources, enabledSources) &&
          setEquals(other.upSources, upSources) &&
          setEquals(other.txSources, txSources) &&
          other.aprsIsOn == aprsIsOn &&
          other.aprsServer == aprsServer &&
          other.aprsPort == aprsPort &&
          other.aprsPacketsRx == aprsPacketsRx &&
          other.acnServer == acnServer &&
          other.acnPort == acnPort &&
          other.acnRx == acnRx &&
          other.k10On == k10On &&
          other.k10Connected == k10Connected &&
          other.k10RxFrames == k10RxFrames &&
          other.k10RxNativeFrames == k10RxNativeFrames &&
          other.k10RxTextFrames == k10RxTextFrames &&
          other.k10RxTruncatedFrames == k10RxTruncatedFrames &&
          other.k10DeviceLabel == k10DeviceLabel &&
          other.tncOn == tncOn &&
          other.tncDeviceLabel == tncDeviceLabel &&
          other.tncRxFrames == tncRxFrames &&
          other.tncTxFrames == tncTxFrames &&
          other.audioOn == audioOn &&
          other.audioConfigSource == audioConfigSource &&
          other.audioRxFrames == audioRxFrames &&
          other.audioTxFrames == audioTxFrames &&
          other.audioSampleRate == audioSampleRate &&
          other.audioBackendName == audioBackendName &&
          other.audioConnected == audioConnected &&
          other.audioIcomLanPhaseLabel == audioIcomLanPhaseLabel &&
          other.icomLanModelId == icomLanModelId &&
          other.icomLanModelName == icomLanModelName &&
          other.icomLanHost == icomLanHost &&
          other.icomLanControlPort == icomLanControlPort &&
          other.pkwdwplOn == pkwdwplOn &&
          other.pkwdwplDeviceLabel == pkwdwplDeviceLabel &&
          other.pkwdwplRxFrames == pkwdwplRxFrames &&
          other.nmeaGpsDeviceLabel == nmeaGpsDeviceLabel &&
          other.nmeaGpsFixes == nmeaGpsFixes &&
          other.boxEnabled == boxEnabled &&
          other.boxConnected == boxConnected &&
          other.boxDeviceName == boxDeviceName &&
          listEquals(other.appLogs, appLogs) &&
          listEquals(other.tncLogs, tncLogs) &&
          listEquals(other.audioLogs, audioLogs) &&
          listEquals(other.pkwdwplLogs, pkwdwplLogs);

  @override
  int get hashCode => Object.hashAll(<Object?>[
        igateEnabled,
        igateTwoWay,
        igateAllowOwn,
        igateActive,
        igateIdleReason,
        igateLastRfReject,
        igateLastReject,
        igateRfSeen,
        igateGated,
        igateToRf,
        igateDupDropped,
        igateBlocked,
        igateOwnDropped,
        rfRelaySource,
        rfDigipeater,
        rfWideLimit,
        Object.hashAllUnordered(rfForwardCalls),
        rfAutoAck,
        rfFeedbackEnabled,
        rfFeedback,
        rfMessageFeedback,
        rfRelayStatus,
        rfFeedbackPeer,
        rfAckPeer,
        rfRelayCounts.length,
        rfRelayLastDecision,
        rfRelayReady,
        k10GlobalTxReady,
        k10ForwardArmed,
        usingRf,
        rfBeaconEnabled,
        pendingK10AckCount,
        pendingK10TxCount,
        Object.hashAllUnordered(enabledSources),
        Object.hashAllUnordered(upSources),
        Object.hashAllUnordered(txSources),
        aprsIsOn,
        aprsServer,
        aprsPort,
        aprsPacketsRx,
        acnServer,
        acnPort,
        acnRx,
        k10On,
        k10Connected,
        k10RxFrames,
        k10RxNativeFrames,
        k10RxTextFrames,
        k10RxTruncatedFrames,
        k10DeviceLabel,
        tncOn,
        tncDeviceLabel,
        tncRxFrames,
        tncTxFrames,
        audioOn,
        audioConfigSource,
        audioRxFrames,
        audioTxFrames,
        audioSampleRate,
        audioBackendName,
        audioConnected,
        audioIcomLanPhaseLabel,
        icomLanModelId,
        icomLanModelName,
        icomLanHost,
        icomLanControlPort,
        pkwdwplOn,
        pkwdwplDeviceLabel,
        pkwdwplRxFrames,
        nmeaGpsDeviceLabel,
        nmeaGpsFixes,
        boxEnabled,
        boxConnected,
        boxDeviceName,
        Object.hashAll(appLogs),
        Object.hashAll(tncLogs),
        Object.hashAll(audioLogs),
        Object.hashAll(pkwdwplLogs),
      ]);
}

class DeviceOverviewViewModel extends ViewModel<DeviceOverviewState> {
  DeviceOverviewViewModel({
    required RfRelayRepository rfRelay,
    required IgateRepository igate,
    required LinkSourceRepository linkSource,
    required DeviceLinksRepository links,
    required AprsIsRepository aprsIs,
    required AcnRepository acn,
    required K10TxRepository k10Tx,
    required LogRepository log,
    required StationStatsRepository stats,
  })  : _rfRelay = rfRelay,
        _igate = igate,
        _linkSource = linkSource,
        _links = links,
        _aprsIs = aprsIs,
        _acn = acn,
        _k10Tx = k10Tx,
        _log = log,
        _stats = stats,
        super(const DeviceOverviewState()) {
    _sources = <Listenable>{
      rfRelay,
      igate,
      linkSource,
      links,
      aprsIs,
      acn,
      k10Tx,
      log,
      stats,
    };
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final RfRelayRepository _rfRelay;
  final IgateRepository _igate;
  final LinkSourceRepository _linkSource;
  final DeviceLinksRepository _links;
  final AprsIsRepository _aprsIs;
  final AcnRepository _acn;
  final K10TxRepository _k10Tx;
  final LogRepository _log;
  final StationStatsRepository _stats;
  late final Set<Listenable> _sources;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final tnc = _links.tnc;
    final k10 = _links.k10;
    final audio = _links.audio;
    final pkwdwpl = _links.pkwdwpl;
    final nmeaGps = _links.nmeaGps;
    final box = _links.box;
    final enabled = Set<String>.unmodifiable(_linkSource.enabledSources);
    final next = DeviceOverviewState(
      igateEnabled: _igate.igateEnabled,
      igateTwoWay: _igate.igateTwoWay,
      igateAllowOwn: _igate.igateAllowOwn,
      igateActive: _igate.igateActive,
      igateIdleReason: _igate.igateIdleReason,
      igateLastRfReject: _igate.igateLastRfReject,
      igateLastReject: _igate.igateLastReject,
      igateRfSeen: _igate.igateRfSeen,
      igateGated: _igate.igateGated,
      igateToRf: _igate.igateToRf,
      igateDupDropped: _igate.igateDupDropped,
      igateBlocked: _igate.igateBlocked,
      igateOwnDropped: _igate.igateOwnDropped,
      rfRelaySource: _rfRelay.rfRelaySource,
      rfDigipeater: _rfRelay.rfDigipeater,
      rfWideLimit: _rfRelay.rfWideLimit,
      rfForwardCalls: Set<String>.unmodifiable(_rfRelay.rfForwardCalls),
      rfAutoAck: _rfRelay.rfAutoAck,
      rfFeedbackEnabled: _rfRelay.rfFeedbackEnabled,
      rfFeedback: _rfRelay.rfFeedback,
      rfMessageFeedback: _rfRelay.rfMessageFeedback,
      rfRelayStatus: _rfRelay.rfRelayStatus,
      rfFeedbackPeer: _rfRelay.rfFeedbackPeer,
      rfAckPeer: _rfRelay.rfAckPeer,
      rfRelayCounts: Map<String, int>.unmodifiable(_rfRelay.rfRelayCounts),
      rfRelayLastDecision: _rfRelay.rfRelayLastDecision,
      rfRelayReady: _rfRelay.rfRelayReady,
      k10GlobalTxReady: _k10Tx.k10GlobalTxReady,
      k10ForwardArmed: _k10Tx.k10ForwardArmed,
      usingRf: _k10Tx.usingRf,
      rfBeaconEnabled: _k10Tx.rfBeaconEnabled,
      pendingK10AckCount: _k10Tx.pendingK10AckCount,
      pendingK10TxCount: _k10Tx.pendingK10TxCount,
      enabledSources: enabled,
      upSources: Set<String>.unmodifiable(<String>{
        for (final src in _linkSources)
          if (_linkSource.isUp(src)) src,
      }),
      txSources: Set<String>.unmodifiable(<String>{
        for (final src in _linkSources)
          if (_linkSource.posTxHas(src) || _linkSource.dataSourceMsg == src) src,
      }),
      aprsIsOn: _aprsIs.aprsIsOn,
      aprsServer: _aprsIs.aprs.server,
      aprsPort: _aprsIs.aprs.port,
      aprsPacketsRx: _stats.packetsRx,
      acnServer: _acn.acnServer,
      acnPort: _acn.acnPort,
      acnRx: _acn.acnRx,
      k10On: _links.k10On,
      k10Connected: k10.connected,
      k10RxFrames: k10.rxFrames,
      k10RxNativeFrames: k10.rxNativeFrames,
      k10RxTextFrames: k10.rxTextFrames,
      k10RxTruncatedFrames: k10.rxTruncatedFrames,
      k10DeviceLabel: k10.device?.label,
      tncOn: _links.tncOn,
      tncDeviceLabel: tnc.device?.label,
      tncRxFrames: tnc.rxFrames,
      tncTxFrames: tnc.txFrames,
      audioOn: _links.audioOn,
      audioConfigSource: audio.config.source,
      audioRxFrames: audio.rxFrames,
      audioTxFrames: audio.txFrames,
      audioSampleRate: audio.config.afsk.sampleRate,
      audioBackendName: audio.backendName,
      audioConnected: audio.connected,
      audioIcomLanPhaseLabel: audio.icomLanLink?.phaseLabel,
      icomLanModelId: audio.config.icomLan.model.id,
      icomLanModelName: audio.config.icomLan.model.displayName,
      icomLanHost: audio.config.icomLan.host,
      icomLanControlPort: audio.config.icomLan.controlPort,
      pkwdwplOn: _links.pkwdwplOn,
      pkwdwplDeviceLabel: pkwdwpl.device?.label,
      pkwdwplRxFrames: pkwdwpl.rxFrames,
      nmeaGpsDeviceLabel: nmeaGps.device?.label,
      nmeaGpsFixes: nmeaGps.fixes,
      boxEnabled: box.config.enabled,
      boxConnected: box.connected,
      boxDeviceName: box.device?.name,
      appLogs: List<String>.unmodifiable(
        _log.logs.map((e) => '${e.source} ${e.message}'),
      ),
      tncLogs: List<String>.unmodifiable(tnc.logs),
      audioLogs: List<String>.unmodifiable(audio.logs),
      pkwdwplLogs: List<String>.unmodifiable(pkwdwpl.logs),
    );
    if (next == state) return;
    state = next;
  }

  void setIgateEnabled(bool v) => _igate.setIgateEnabled(v);

  void setIgateTwoWay(bool v) => _igate.setIgateTwoWay(v);

  void setIgateAllowOwn(bool v) => _igate.setIgateAllowOwn(v);

  void resetIgateStats() => _igate.resetIgateStats();

  void setRfRelaySource(String source) => _rfRelay.setRfRelaySource(source);

  void setRfOptions({
    bool? digi,
    bool? ack,
    bool? feedback,
    Set<String>? calls,
    int? wideLimit,
  }) =>
      _rfRelay.setRfOptions(
        digi: digi,
        ack: ack,
        feedback: feedback,
        calls: calls,
        wideLimit: wideLimit,
      );

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
