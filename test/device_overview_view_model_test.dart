import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/rf_relay_controller.dart';
import 'package:aprslocus/domain/radio/tnc/tnc_base.dart';
import 'package:aprslocus/model/device/audio_config.dart';
import 'package:aprslocus/model/device/icom_lan_config.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:aprslocus/ui/scenes/devices/device_overview_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_acn_repository.dart';
import 'support/fakes/fake_aprs_is_repository.dart';
import 'support/fakes/fake_device_links_repository.dart';
import 'support/fakes/fake_igate_repository.dart';
import 'support/fakes/fake_k10_tx_repository.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_log_repository.dart';
import 'support/fakes/fake_rf_relay_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    setup?.call(this);
    vm = DeviceOverviewViewModel(
      rfRelay: rfRelay,
      igate: igate,
      linkSource: linkSource,
      links: links,
      aprsIs: aprsIs,
      acn: acn,
      k10Tx: k10Tx,
      log: log,
      stats: stats,
    );
    vm.addListener(() => notifications++);
  }

  final FakeRfRelayRepository rfRelay = FakeRfRelayRepository();
  final FakeIgateRepository igate = FakeIgateRepository();
  final FakeLinkSourceRepository linkSource = FakeLinkSourceRepository();
  final FakeDeviceLinksRepository links = FakeDeviceLinksRepository();
  final FakeAprsIsRepository aprsIs = FakeAprsIsRepository();
  final FakeAcnRepository acn = FakeAcnRepository();
  final FakeK10TxRepository k10Tx = FakeK10TxRepository();
  final FakeLogRepository log = FakeLogRepository();
  final FakeStationStatsRepository stats = FakeStationStatsRepository();
  late final DeviceOverviewViewModel vm;
  int notifications = 0;
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    vm.dispose();
    rfRelay.dispose();
    igate.dispose();
    linkSource.dispose();
    links.dispose();
    aprsIs.dispose();
    acn.dispose();
    k10Tx.dispose();
    log.dispose();
    stats.dispose();
  }
}

void main() {
  test('initial sync snapshots igate, relay, links and log state', () {
    final h = _Harness(setup: (h) {
      h.igate
        ..igateEnabled = true
        ..igateTwoWay = true
        ..igateAllowOwn = true
        ..igateActive = true
        ..igateIdleReason = 'rf-down'
        ..igateLastRfReject = 'r1'
        ..igateLastReject = 'r2'
        ..igateRfSeen = 5
        ..igateGated = 4
        ..igateToRf = 3
        ..igateDupDropped = 2
        ..igateBlocked = 1
        ..igateOwnDropped = 6;
      h.rfRelay
        ..rfRelaySource = 'tnc'
        ..rfDigipeater = true
        ..rfWideLimit = 3
        ..rfForwardCalls = {'BG7LZG', 'BA3RZL'}
        ..rfAutoAck = true
        ..rfFeedbackEnabled = true
        ..rfFeedback = RfStatus.waitingIngress
        ..rfMessageFeedback = RfStatus.ack
        ..rfRelayStatus = RfStatus.txAccepted
        ..rfFeedbackPeer = 'p1'
        ..rfAckPeer = 'p2'
        ..rfRelayCounts = {'ack': 2, 'dup': 1}
        ..rfRelayLastDecision = 'ack-queued'
        ..rfRelayReady = true;
      h.k10Tx
        ..k10GlobalTxReady = true
        ..k10ForwardArmed = true
        ..usingRf = true
        ..rfBeaconEnabled = true
        ..pendingK10AckCount = 4
        ..pendingK10TxCount = 5;
      h.linkSource
        ..enabledSources.addAll([
          DeviceSources.aprsIs,
          DeviceSources.tnc,
          DeviceSources.audio,
        ])
        ..upSources.addAll([
          DeviceSources.aprsIs,
          DeviceSources.tnc,
          DeviceSources.audio,
        ])
        ..posTxSources.add(DeviceSources.tnc)
        ..dataSourceMsg = DeviceSources.audio;
      h.aprsIs
        ..aprs.server = 'rotate.aprs2.net'
        ..aprs.port = 14580
        ..aprsIsOn = true;
      h.acn
        ..acnServer = 'cn.aprsnet.cn'
        ..acnPort = 14580
        ..acnRx = 9;
      h.stats.packetsRx = 42;
      h.links
        ..tncOn = true
        ..audioOn = true
        ..k10On = true
        ..pkwdwplOn = true;
      h.links.tnc
        ..device = const TncDevice(id: 't1', name: 'TH-D74')
        ..rxFrames = 10
        ..txFrames = 3;
      h.links.k10
        ..connected = true
        ..device = const TncDevice(id: 'k1', name: 'K10')
        ..rxFrames = 11
        ..rxNativeFrames = 7
        ..rxTextFrames = 4
        ..rxTruncatedFrames = 1;
      h.links.audio
        ..connected = true
        ..rxFrames = 13
        ..txFrames = 6;
      h.links.audio.config.source = AudioSource.icomLan;
      h.links.audio.config.icomLan = const IcomLanConfig(
        host: '10.0.0.5',
        username: '',
        password: '',
        model: WlanRadioModel.ic705,
        controlPort: 50123,
      );
      h.links.pkwdwpl
        ..device = const TncDevice(id: 'p1', name: 'PKW')
        ..rxFrames = 8;
      h.links.nmeaGps
        ..device = const TncDevice(id: 'g1', name: 'GPS')
        ..fixes = 12;
      h.links.box
        ..device = const TncDevice(id: 'b1', name: 'BOX')
        ..connected = true;
      h.links.box.config.enabled = true;
      h.log.add(LogLevel.info, '网关', 'first');
      h.log.add(LogLevel.warn, '连接', 'second');
    });
    addTearDown(h.dispose);

    final st = h.vm.state;
    expect(st.igateEnabled, isTrue);
    expect(st.igateTwoWay, isTrue);
    expect(st.igateAllowOwn, isTrue);
    expect(st.igateActive, isTrue);
    expect(st.igateIdleReason, 'rf-down');
    expect(st.igateLastRfReject, 'r1');
    expect(st.igateLastReject, 'r2');
    expect(st.igateRfSeen, 5);
    expect(st.igateGated, 4);
    expect(st.igateToRf, 3);
    expect(st.igateDupDropped, 2);
    expect(st.igateBlocked, 1);
    expect(st.igateOwnDropped, 6);
    expect(st.rfRelaySource, 'tnc');
    expect(st.rfDigipeater, isTrue);
    expect(st.rfWideLimit, 3);
    expect(st.rfForwardCalls, {'BG7LZG', 'BA3RZL'});
    expect(st.rfAutoAck, isTrue);
    expect(st.rfFeedbackEnabled, isTrue);
    expect(st.rfFeedback, RfStatus.waitingIngress);
    expect(st.rfMessageFeedback, RfStatus.ack);
    expect(st.rfRelayStatus, RfStatus.txAccepted);
    expect(st.rfFeedbackPeer, 'p1');
    expect(st.rfAckPeer, 'p2');
    expect(st.rfRelayCounts, {'ack': 2, 'dup': 1});
    expect(st.rfRelayLastDecision, 'ack-queued');
    expect(st.rfRelayReady, isTrue);
    expect(st.k10GlobalTxReady, isTrue);
    expect(st.k10ForwardArmed, isTrue);
    expect(st.usingRf, isTrue);
    expect(st.rfBeaconEnabled, isTrue);
    expect(st.pendingK10AckCount, 4);
    expect(st.pendingK10TxCount, 5);
    expect(st.enabledSources, {
      DeviceSources.aprsIs,
      DeviceSources.tnc,
      DeviceSources.audio,
    });
    expect(st.upSources, {
      DeviceSources.aprsIs,
      DeviceSources.tnc,
      DeviceSources.audio,
    });
    expect(st.txSources, {DeviceSources.tnc, DeviceSources.audio});
    expect(st.aprsIsOn, isTrue);
    expect(st.aprsServer, 'rotate.aprs2.net');
    expect(st.aprsPort, 14580);
    expect(st.aprsPacketsRx, 42);
    expect(st.acnServer, 'cn.aprsnet.cn');
    expect(st.acnPort, 14580);
    expect(st.acnRx, 9);
    expect(st.k10On, isTrue);
    expect(st.k10Connected, isTrue);
    expect(st.k10RxFrames, 11);
    expect(st.k10RxNativeFrames, 7);
    expect(st.k10RxTextFrames, 4);
    expect(st.k10RxTruncatedFrames, 1);
    expect(st.k10DeviceLabel, 'K10 · k1');
    expect(st.tncOn, isTrue);
    expect(st.tncDeviceLabel, 'TH-D74 · t1');
    expect(st.tncRxFrames, 10);
    expect(st.tncTxFrames, 3);
    expect(st.audioOn, isTrue);
    expect(st.audioConfigSource, AudioSource.icomLan);
    expect(st.audioRxFrames, 13);
    expect(st.audioTxFrames, 6);
    expect(st.audioSampleRate, h.links.audio.config.afsk.sampleRate);
    expect(st.audioBackendName, h.links.audio.backendName);
    expect(st.audioConnected, isTrue);
    expect(st.audioIcomLanPhaseLabel, isNull);
    expect(st.icomLanModelId, 'IC-705');
    expect(st.icomLanModelName, 'Icom IC-705');
    expect(st.icomLanHost, '10.0.0.5');
    expect(st.icomLanControlPort, 50123);
    expect(st.pkwdwplOn, isTrue);
    expect(st.pkwdwplDeviceLabel, 'PKW · p1');
    expect(st.pkwdwplRxFrames, 8);
    expect(st.nmeaGpsDeviceLabel, 'GPS · g1');
    expect(st.nmeaGpsFixes, 12);
    expect(st.boxEnabled, isTrue);
    expect(st.boxConnected, isTrue);
    expect(st.boxDeviceName, 'BOX');
    expect(st.appLogs, ['连接 second', '网关 first']);
    expect(st.tncLogs, isEmpty);
    expect(st.audioLogs, isEmpty);
    expect(st.pkwdwplLogs, isEmpty);
  });

  test('notifies once on repository change and skips unchanged snapshots', () {
    final h = _Harness();
    addTearDown(h.dispose);

    expect(h.vm.state.igateIdleReason, '');
    expect(h.vm.state.appLogs, isEmpty);
    expect(h.notifications, 0);

    h.igate
      ..igateEnabled = true
      ..publish();
    expect(h.notifications, 1);
    expect(h.vm.state.igateEnabled, isTrue);

    h.igate.publish();
    expect(h.notifications, 1);

    h.rfRelay
      ..rfForwardCalls = {'BG7LZG'}
      ..publish();
    expect(h.notifications, 2);
    expect(h.vm.state.rfForwardCalls, {'BG7LZG'});

    h.rfRelay.publish();
    expect(h.notifications, 2);

    h.rfRelay
      ..rfRelayCounts = {'dup': 1}
      ..publish();
    expect(h.notifications, 3);
    expect(h.vm.state.rfRelayCounts, {'dup': 1});

    h.log.add(LogLevel.info, 'SRC', 'line');
    expect(h.notifications, 4);
    expect(h.vm.state.appLogs, ['SRC line']);

    h.linkSource
      ..enabledSources.add(DeviceSources.tnc)
      ..dataSourceMsg = DeviceSources.tnc
      ..publish();
    expect(h.notifications, 5);
    expect(h.vm.state.txSources, {DeviceSources.tnc});
  });

  test('delegates igate and relay commands to repositories', () {
    final h = _Harness();
    addTearDown(h.dispose);

    h.vm.setIgateEnabled(true);
    expect(h.igate.igateEnabled, isTrue);
    expect(h.vm.state.igateEnabled, isTrue);

    h.vm.setIgateTwoWay(true);
    expect(h.vm.state.igateTwoWay, isTrue);

    h.vm.setIgateAllowOwn(true);
    expect(h.igate.igateAllowOwn, isTrue);
    expect(h.vm.state.igateAllowOwn, isTrue);

    h.igate
      ..igateGated = 9
      ..igateToRf = 4
      ..igateRfSeen = 5
      ..igateBlocked = 2
      ..igateOwnDropped = 1
      ..igateDupDropped = 1
      ..igateLastReject = 'x'
      ..igateLastRfReject = 'y'
      ..publish();
    expect(h.vm.state.igateGated, 9);
    h.vm.resetIgateStats();
    expect(h.igate.resetStatsCalls, 1);
    expect(h.vm.state.igateGated, 0);
    expect(h.vm.state.igateToRf, 0);
    expect(h.vm.state.igateRfSeen, 0);
    expect(h.vm.state.igateBlocked, 0);
    expect(h.vm.state.igateOwnDropped, 0);
    expect(h.vm.state.igateDupDropped, 0);
    expect(h.vm.state.igateLastReject, '');
    expect(h.vm.state.igateLastRfReject, '');

    h.vm.setRfRelaySource(DeviceSources.audio);
    expect(h.rfRelay.rfRelaySource, DeviceSources.audio);
    expect(h.vm.state.rfRelaySource, DeviceSources.audio);

    h.vm.setRfOptions(digi: true, wideLimit: 4);
    expect(h.rfRelay.setRfOptionsCalls.last, (
      digi: true,
      ack: null,
      feedback: null,
      calls: null,
      wideLimit: 4,
    ));
    expect(h.vm.state.rfDigipeater, isTrue);
    expect(h.vm.state.rfWideLimit, 4);

    h.vm.setRfOptions(ack: true, feedback: false, calls: {'BG7LZG'});
    final options = h.rfRelay.setRfOptionsCalls.last;
    expect(options.digi, isNull);
    expect(options.ack, isTrue);
    expect(options.feedback, isFalse);
    expect(options.calls, {'BG7LZG'});
    expect(options.wideLimit, isNull);
    expect(h.vm.state.rfAutoAck, isTrue);
    expect(h.vm.state.rfFeedbackEnabled, isFalse);
    expect(h.vm.state.rfForwardCalls, {'BG7LZG'});
  });

  test('dispose stops updates from every repository', () {
    final h = _Harness();
    final before = h.vm.state;
    h.vm.dispose();
    expect(h.vm.state, same(before));

    h.igate
      ..igateEnabled = true
      ..publish();
    h.rfRelay
      ..rfDigipeater = true
      ..publish();
    h.linkSource
      ..enabledSources.add(DeviceSources.k10)
      ..publish();
    h.aprsIs
      ..aprsIsOn = true
      ..publish();
    h.k10Tx
      ..k10GlobalTxReady = true
      ..publish();
    h.log.add(LogLevel.info, 'SRC', 'after dispose');
    h.acn
      ..acnRx = 5
      ..publish();
    expect(h.vm.state, same(before));

    h._disposed = true;
    h.rfRelay.dispose();
    h.igate.dispose();
    h.linkSource.dispose();
    h.links.dispose();
    h.aprsIs.dispose();
    h.acn.dispose();
    h.k10Tx.dispose();
    h.log.dispose();
    h.stats.dispose();
  });
}
