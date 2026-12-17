import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/tnc/tnc_base.dart';
import 'package:aprslocus/model/device/icom_lan_config.dart';
import 'package:aprslocus/model/ssid_remote.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/ui/scenes/devices/data_source_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_acn_repository.dart';
import 'support/fakes/fake_audio_device_repository.dart';
import 'support/fakes/fake_device_links_repository.dart';
import 'support/fakes/fake_health_repository.dart';
import 'support/fakes/fake_ic705_device_repository.dart';
import 'support/fakes/fake_k10_tx_repository.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_rig_repository.dart';

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    setup?.call(this);
    vm = DataSourceViewModel(
      linkSource: linkSource,
      acn: acn,
      links: links,
      audioDevice: audioDevice,
      ic705: ic705,
      k10Tx: k10Tx,
      health: health,
      location: location,
      rig: rig,
    );
    vm.addListener(() => notifications++);
  }

  final FakeLinkSourceRepository linkSource = FakeLinkSourceRepository();
  final FakeAcnRepository acn = FakeAcnRepository();
  final FakeDeviceLinksRepository links = FakeDeviceLinksRepository();
  final FakeAudioDeviceRepository audioDevice = FakeAudioDeviceRepository();
  final FakeIc705DeviceRepository ic705 = FakeIc705DeviceRepository();
  final FakeK10TxRepository k10Tx = FakeK10TxRepository();
  final FakeHealthRepository health = FakeHealthRepository();
  final FakeLocationRepository location = FakeLocationRepository();
  final FakeRigRepository rig = FakeRigRepository();
  late final DataSourceViewModel vm;
  int notifications = 0;
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    vm.dispose();
    linkSource.dispose();
    acn.dispose();
    links.dispose();
    audioDevice.dispose();
    ic705.dispose();
    k10Tx.dispose();
    health.dispose();
    location.dispose();
    rig.dispose();
    health.bleHr
      ..connected = false
      ..bpm = null
      ..deviceName = null;
    health.garmin.lastPointAt = null;
  }
}

void main() {
  test('initial sync snapshots all source repositories', () {
    final h = _Harness(setup: (h) {
      h.linkSource
        ..enabledSources.addAll([
          DeviceSources.aprsIs,
          DeviceSources.acn,
          DeviceSources.tnc,
          DeviceSources.audio,
          DeviceSources.k10,
        ])
        ..dataSourceMsg = DeviceSources.audio
        ..advChannels = true
        ..upSources.addAll([
          DeviceSources.aprsIs,
          DeviceSources.audio,
          DeviceSources.tnc,
        ])
        ..posTxSources.addAll([DeviceSources.tnc, DeviceSources.audio])
        ..isIcomLanTx = true
        ..myOtherSsidStations = [
          Station(
            call: 'BG7LZG-1',
            symbol: '>',
            lat: 0,
            lng: 0,
            lastHeard: DateTime(2026),
          ),
        ];
      h.acn
        ..acnOn = true
        ..acnConnected = true;
      h.links
        ..icomLanOn = true
        ..k10On = true
        ..pkwdwplOn = true
        ..nmeaGpsOn = true;
      h.links.audio.config.icomLan = const IcomLanConfig(
        host: '192.168.1.10',
        username: '',
        password: '',
        model: WlanRadioModel.ic9700,
        controlPort: 50002,
      );
      h.links.k10
        ..connected = true
        ..rxFrames = 7;
      h.links.box.config.enabled = true;
      h.links.box.connected = true;
      h.links.nmeaGps
        ..fixes = 3
        ..connected = true
        ..device = const TncDevice(id: 'gps1', name: 'NMEA');
      h.audioDevice
        ..audioDeviceOn = true
        ..isAudioDeviceTx = true
        ..isAudioDeviceTxMsg = true;
      h.ic705.isIcomLanTxMsg = true;
      h.k10Tx.k10GlobalTxReady = true;
      h.health
        ..garminOn = true
        ..garminUrl = 'https://share.garmin.com/demo'
        ..myHr = 88;
      h.health.bleHr
        ..connected = true
        ..bpm = 72
        ..deviceName = 'Polar H10';
      h.health.garmin.lastPointAt = DateTime.now();
      h.location.nmeaGpsSupplying = true;
      h.location.loc.debugMarkRunning();
      h.rig
        ..rigOn = true
        ..rigConnected = true
        ..rigFreqHz = 144640000
        ..rigAddr = '192.168.1.20:4532'
        ..rigMode = 'FM';
    });
    addTearDown(h.dispose);

    final st = h.vm.state;
    expect(st.enabledSources, containsAll([
      DeviceSources.aprsIs,
      DeviceSources.acn,
      DeviceSources.tnc,
      DeviceSources.audio,
      DeviceSources.k10,
    ]));
    expect(st.upSources, {
      DeviceSources.aprsIs,
      DeviceSources.audio,
      DeviceSources.tnc,
    });
    expect(st.posTxSources, {DeviceSources.tnc, DeviceSources.audio});
    expect(st.dataSourceMsg, DeviceSources.audio);
    expect(st.msgOptions, [
      DeviceSources.aprsIs,
      DeviceSources.acn,
      DeviceSources.tnc,
      DeviceSources.audio,
      DeviceSources.k10,
    ]);
    expect(st.msgValue, DeviceSources.audio);
    expect(st.multiSource, isTrue);
    expect(st.hasMsgChoice, isTrue);
    expect(st.advChannels, isTrue);
    expect(st.acnOn, isTrue);
    expect(st.acnConnected, isTrue);
    expect(st.icomLanOn, isTrue);
    expect(st.isIcomLanTx, isTrue);
    expect(st.isIcomLanTxMsg, isTrue);
    expect(st.icomLanUp, isTrue);
    expect(st.icomLanModelId, 'IC-9700');
    expect(st.icomLanModelName, 'Icom IC-9700');
    expect(st.icomLanHost, '192.168.1.10');
    expect(st.icomLanControlPort, 50002);
    expect(st.audioDeviceOn, isTrue);
    expect(st.isAudioDeviceTx, isTrue);
    expect(st.isAudioDeviceTxMsg, isTrue);
    expect(st.audioDeviceUp, isTrue);
    expect(st.rigOn, isTrue);
    expect(st.rigConnected, isTrue);
    expect(st.rigFreqHz, 144640000);
    expect(st.rigAddr, '192.168.1.20:4532');
    expect(st.rigMode, 'FM');
    expect(st.k10On, isTrue);
    expect(st.k10Connected, isTrue);
    expect(st.k10RxFrames, 7);
    expect(st.k10GlobalTxReady, isTrue);
    expect(st.boxEnabled, isTrue);
    expect(st.boxConnected, isTrue);
    expect(st.boxDeviceName, isNull);
    expect(st.nmeaGpsOn, isTrue);
    expect(st.nmeaGpsSupplying, isTrue);
    expect(st.nmeaGpsUp, isTrue);
    expect(st.nmeaGpsFixes, 3);
    expect(st.nmeaGpsDeviceBound, isTrue);
    expect(st.garminOn, isTrue);
    expect(st.garminUrl, 'https://share.garmin.com/demo');
    expect(st.garminFresh, isTrue);
    expect(st.bleHrConnected, isTrue);
    expect(st.bleHrBpm, 72);
    expect(st.bleHrDeviceName, 'Polar H10');
    expect(st.myHr, 88);
    expect(st.locRunning, isTrue);
    expect(st.pkwdwplOn, isTrue);
    expect(st.myOtherSsidStations.single.call, 'BG7LZG-1');
    expect(st.hasSsidStations, isTrue);
  });

  test('msg options drop K10 until it is tx ready and pick a valid value', () {
    final h = _Harness(setup: (h) {
      h.linkSource
        ..enabledSources.addAll([DeviceSources.aprsIs, DeviceSources.k10])
        ..dataSourceMsg = DeviceSources.k10;
      h.k10Tx.k10GlobalTxReady = false;
    });
    addTearDown(h.dispose);

    expect(h.vm.state.msgOptions, [DeviceSources.aprsIs]);
    expect(h.vm.state.msgValue, DeviceSources.aprsIs);
    expect(h.vm.state.hasMsgChoice, isFalse);
    expect(h.vm.state.multiSource, isTrue);

    h.k10Tx
      ..k10GlobalTxReady = true
      ..publish();
    expect(h.vm.state.msgOptions, [DeviceSources.aprsIs, DeviceSources.k10]);
    expect(h.vm.state.msgValue, DeviceSources.k10);
    expect(h.vm.state.hasMsgChoice, isTrue);
    expect(h.vm.state.k10GlobalTxReady, isTrue);
  });

  test('notifies once on repository change and skips unchanged snapshots', () {
    final h = _Harness();
    addTearDown(h.dispose);

    expect(h.vm.state.multiSource, isFalse);
    expect(h.vm.state.msgOptions, isEmpty);
    expect(h.notifications, 0);

    h.acn
      ..acnOn = true
      ..publish();
    expect(h.notifications, 1);
    expect(h.vm.state.acnOn, isTrue);

    h.acn.publish();
    expect(h.notifications, 1);

    h.health.bleHr
      ..connected = true
      ..bpm = 66;
    h.health.publish();
    expect(h.notifications, 2);
    expect(h.vm.state.bleHrConnected, isTrue);
    expect(h.vm.state.bleHrBpm, 66);

    h.health.bleHr.bpm = null;
    h.health.publish();
    expect(h.notifications, 3);
    expect(h.vm.state.bleHrBpm, isNull);
  });

  test('delegates source and radio commands to their repositories', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    h.vm.setAcnOn(true);
    expect(h.acn.calls, ['setAcnOn:true']);
    expect(h.vm.state.acnOn, isTrue);

    h.vm.setAdvChannels(true);
    expect(h.vm.state.advChannels, isTrue);

    h.vm.setTxMsgSource(DeviceSources.tnc);
    expect(h.linkSource.setTxMsgSourceCalls, [DeviceSources.tnc]);
    expect(h.vm.state.dataSourceMsg, DeviceSources.tnc);

    await h.vm.toggleSource(DeviceSources.tnc, true);
    expect(h.linkSource.toggleSourceCalls.single, (
      src: DeviceSources.tnc,
      on: true,
    ));
    expect(h.vm.state.enabledSources, contains(DeviceSources.tnc));

    h.vm.togglePosTx(DeviceSources.audio);
    expect(h.linkSource.toggledPosTx, [DeviceSources.audio]);
    expect(h.vm.state.posTxSources, contains(DeviceSources.audio));

    await h.vm.toggleIcomLan(true);
    expect(h.ic705.calls, ['toggleIcomLan:true']);

    await h.vm.setTxIcomLan(forMsg: true);
    expect(h.ic705.calls.last, 'setTxIcomLan:true');
    expect(h.vm.state.isIcomLanTxMsg, isTrue);

    await h.vm.toggleAudioDevice(true);
    expect(h.audioDevice.calls, ['toggleAudioDevice:true']);
    expect(h.vm.state.audioDeviceOn, isTrue);

    await h.vm.setTxAudioDevice(forMsg: true);
    expect(h.audioDevice.calls.last, 'setTxAudioDevice:true');
    expect(h.vm.state.isAudioDeviceTxMsg, isTrue);

    await h.vm.setRigOn(true);
    expect(h.rig.calls, ['setRigOn']);
    expect(h.vm.state.rigOn, isTrue);

    h.ic705.calls.clear();
    await h.vm.setTxIcomLan();
    expect(h.ic705.calls, ['setTxIcomLan:false']);
    h.audioDevice.calls.clear();
    await h.vm.setTxAudioDevice();
    expect(h.audioDevice.calls, ['setTxAudioDevice:false']);

    expect(await h.vm.setGarminOn(true), isTrue);
    expect(h.health.calls, ['setGarminOn:true']);
    expect(h.vm.state.garminOn, isTrue);

    expect(h.vm.sendSsidCommand('BG7LZG-1', SsidCmd.beacon), isTrue);
    expect(h.linkSource.ssidCommands.single.call, 'BG7LZG-1');
    expect(h.linkSource.ssidCommands.single.cmd, SsidCmd.beacon);
    h.linkSource.ssidCommandResult = false;
    expect(h.vm.sendSsidCommand('BG7LZG-1', SsidCmd.stop), isFalse);
  });

  test('dispose stops updates from every repository', () {
    final h = _Harness();
    final before = h.vm.state;
    h.vm.dispose();
    expect(h.vm.state, same(before));

    h.linkSource
      ..dataSourceMsg = DeviceSources.acn
      ..advChannels = true
      ..publish();
    h.acn
      ..acnOn = true
      ..publish();
    h.k10Tx
      ..k10GlobalTxReady = true
      ..publish();
    h.location
      ..nmeaGpsSupplying = true
      ..publish();
    expect(h.vm.state, same(before));
    h.linkSource.dispose();
    h.acn.dispose();
    h.links.dispose();
    h.audioDevice.dispose();
    h.ic705.dispose();
    h.k10Tx.dispose();
    h.health.dispose();
    h.location.dispose();
    h.rig.dispose();
  });
}
