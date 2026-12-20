import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/ui/scenes/settings/oobe_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_acn_repository.dart';
import 'support/fakes/fake_aprs_is_repository.dart';
import 'support/fakes/fake_backup_repository.dart';
import 'support/fakes/fake_feature_settings_repository.dart';
import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_map_settings_repository.dart';
import 'support/fakes/fake_oobe_repository.dart';
import 'support/fakes/fake_station_stats_repository.dart';
import 'support/fakes/fake_system_ui_repository.dart';

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    setup?.call(this);
    vm = OobeViewModel(
      oobe: oobe,
      identity: identity,
      systemUi: systemUi,
      aprs: aprs,
      acn: acn,
      feature: feature,
      mapSettings: mapSettings,
      stats: stats,
      linkSource: linkSource,
      backup: backup,
    );
    vm.addListener(() => notifications++);
  }

  final FakeOobeRepository oobe = FakeOobeRepository();
  final FakeIdentityRepository identity = FakeIdentityRepository();
  final FakeSystemUiRepository systemUi = FakeSystemUiRepository();
  final FakeAprsIsRepository aprs = FakeAprsIsRepository();
  final FakeAcnRepository acn = FakeAcnRepository();
  final FakeFeatureSettingsRepository feature = FakeFeatureSettingsRepository();
  final FakeMapSettingsRepository mapSettings = FakeMapSettingsRepository();
  final FakeStationStatsRepository stats = FakeStationStatsRepository();
  final FakeLinkSourceRepository linkSource = FakeLinkSourceRepository();
  final FakeBackupRepository backup = FakeBackupRepository();
  late final OobeViewModel vm;
  int notifications = 0;
  bool _vmDisposed = false;
  bool _disposed = false;

  void disposeVm() {
    if (_vmDisposed) return;
    _vmDisposed = true;
    vm.dispose();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    disposeVm();
    oobe.dispose();
    aprs.dispose();
    acn.dispose();
    feature.dispose();
    mapSettings.dispose();
    stats.dispose();
    linkSource.dispose();
  }
}

void main() {
  test('initial sync snapshots all oobe repositories', () {
    final h = _Harness(setup: (h) {
      h.oobe.oobeDone = true;
      h.identity
        ..myCall = 'BG7LZG'
        ..mySsid = '9'
        ..mySymbol = '-';
      h.systemUi.locale = 'zh';
      h.aprs.aprs
        ..server = 'china.aprs2.net'
        ..port = 14580
        ..passcode = '1234';
      h.acn
        ..acnOn = true
        ..acnServer = 'acn.example'
        ..acnPort = 9000
        ..acnPasscode = 'pw';
      h.feature
        ..weatherEnabled = true
        ..featuresOff.addAll(<String>['tracks', 'rank']);
      h.stats
        ..receiveCountries = <String>['CN', 'JP']
        ..receiveOthers = true;
    });
    addTearDown(h.dispose);

    final st = h.vm.state;
    expect(st.oobeDone, isTrue);
    expect(st.myCall, 'BG7LZG');
    expect(st.mySsid, '9');
    expect(st.mySymbol, '-');
    expect(st.locale, 'zh');
    expect(st.acnOn, isTrue);
    expect(st.aprsServer, 'china.aprs2.net');
    expect(st.aprsPort, 14580);
    expect(st.aprsPasscode, '1234');
    expect(st.acnServer, 'acn.example');
    expect(st.acnPort, 9000);
    expect(st.acnPasscode, 'pw');
    expect(st.weatherEnabled, isTrue);
    expect(st.featuresOff, <String>['rank', 'tracks']);
    expect(st.receiveCountries, <String>['CN', 'JP']);
    expect(st.receiveOthers, isTrue);
  });

  test('repository notifications update state once and skip equal snapshots',
      () {
    final h = _Harness();
    addTearDown(h.dispose);

    h.feature.publish();
    expect(h.notifications, 0);

    h.feature.featuresOff.add('tracks');
    h.feature.publish();
    expect(h.vm.state.featuresOff, <String>['tracks']);
    expect(h.notifications, 1);

    h.feature.publish();
    expect(h.notifications, 1);

    h.oobe
      ..oobeDone = true
      ..publish();
    expect(h.vm.state.oobeDone, isTrue);
    expect(h.notifications, 2);

    h.stats
      ..receiveCountries = <String>['US']
      ..publish();
    expect(h.vm.state.receiveCountries, <String>['US']);
    expect(h.notifications, 3);

    h.identity.myCall = 'NEWCALL';
    h.aprs.aprs.server = 'srv';
    h.aprs.publish();
    expect(h.vm.state.myCall, 'NEWCALL');
    expect(h.vm.state.aprsServer, 'srv');
    expect(h.notifications, 4);
  });

  test('validates callsign and delegates identity writes', () {
    final h = _Harness();
    addTearDown(h.dispose);

    final empty = h.vm.submitCallsign('   ', '');
    expect(empty.ok, isFalse);
    expect(empty.error, OobeCallError.empty);

    final badCall = h.vm.submitCallsign('12', '');
    expect(badCall.ok, isFalse);
    expect(badCall.error, OobeCallError.invalidCall);

    final badSsid = h.vm.submitCallsign('BG7LZG-ABC', '');
    expect(badSsid.ok, isFalse);
    expect(badSsid.error, OobeCallError.invalidSsid);
    expect(h.identity.callsigns, isEmpty);

    final ok = h.vm.submitCallsign('bg7lzg-9', '');
    expect(ok.ok, isTrue);
    expect(ok.base, 'BG7LZG');
    expect(ok.ssid, '9');
    expect(h.identity.callsigns, <({String call, String ssid})>[
      (call: 'BG7LZG', ssid: '9'),
    ]);
    expect(h.vm.state.myCall, 'BG7LZG');
    expect(h.vm.state.mySsid, '9');

    final keepSsid = h.vm.submitCallsign('BG7LZG', '9');
    expect(keepSsid.ok, isTrue);
    expect(keepSsid.ssid, '9');
    expect(h.identity.callsigns.last, (call: 'BG7LZG', ssid: '9'));
  });

  test('delegates symbol, filter, locale, feature and server config writes',
      () {
    final h = _Harness();
    addTearDown(h.dispose);

    h.vm.setLocale('ja');
    expect(h.systemUi.lastLocale, 'ja');
    expect(h.systemUi.setLocaleCalls, 1);
    expect(h.vm.state.locale, 'ja');

    h.vm.applySymbol('-');
    expect(h.identity.symbols, <String>['-']);
    expect(h.vm.state.mySymbol, '-');

    h.vm.applyReceiveFilter(<String>['CN', 'JP'], true);
    expect(h.stats.setReceiveCountriesCalls, <List<String>>[
      <String>['CN', 'JP'],
    ]);
    expect(h.stats.setReceiveOthersCalls, <bool>[true]);
    expect(h.vm.state.receiveCountries, <String>['CN', 'JP']);
    expect(h.vm.state.receiveOthers, isTrue);

    h.feature.featuresOff.add('tracks');
    h.vm.applyTrackLogOn();
    expect(h.mapSettings.trackLogOn, isFalse);
    h.feature.featuresOff.remove('tracks');
    h.vm.applyTrackLogOn();
    expect(h.mapSettings.trackLogOn, isTrue);

    h.vm.setWeatherEnabled(true);
    expect(h.feature.calls, contains('setWeatherEnabled:true'));
    expect(h.vm.state.weatherEnabled, isTrue);

    h.vm.setFeature('rank', false);
    expect(h.feature.calls, contains('setFeature:rank:false'));
    expect(h.vm.state.featuresOff, <String>['rank']);

    h.vm.saveServerConfig(
      acn: false,
      serverInput: ' srv ',
      portInput: ' ',
      passInput: ' ',
    );
    expect(h.aprs.savedServerConfigs, <({String server, int port, String passcode})>[
      (server: 'srv', port: 14580, passcode: '-1'),
    ]);
    expect(h.vm.state.aprsServer, 'srv');

    h.vm.saveServerConfig(
      acn: true,
      serverInput: 'a.cn',
      portInput: '9000',
      passInput: '',
    );
    expect(h.acn.savedServerConfigs, <({String server, int port, String passcode})>[
      (server: 'a.cn', port: 9000, passcode: ''),
    ]);
    expect(h.vm.state.acnServer, 'a.cn');
    expect(h.vm.state.acnPasscode, '');

    h.vm.saveServerConfig(
      acn: false,
      serverInput: 'x',
      portInput: '14580',
      passInput: '9999',
    );
    expect(h.aprs.savedServerConfigs.last,
        (server: 'x', port: 14580, passcode: '9999'));
  });

  test('finish completes oobe then switches sources and connects', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    await h.vm.finish(acn: true, serverInput: '   ');
    expect(h.oobe.completeCalls, 1);
    expect(h.vm.state.oobeDone, isTrue);
    expect(h.linkSource.toggleSourceCalls, isEmpty);
    expect(h.linkSource.toggleCalls, 0);

    await h.vm.finish(acn: true, serverInput: 'srv');
    expect(h.oobe.completeCalls, 2);
    expect(h.linkSource.toggleSourceCalls, <({String src, bool on})>[
      (src: DeviceSources.acn, on: true),
      (src: DeviceSources.aprsIs, on: false),
    ]);
    expect(h.linkSource.toggleCalls, 1);

    final h2 = _Harness();
    addTearDown(h2.dispose);
    await h2.vm.finish(acn: false, serverInput: 'srv');
    expect(h2.oobe.completeCalls, 1);
    expect(h2.linkSource.toggleSourceCalls, isEmpty);
    expect(h2.linkSource.toggleCalls, 1);
  });

  test('reloadFromPrefs refreshes state and dispose stops updates', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    h.backup.onReload = () async {
      h.identity.myCall = 'RESTORED';
      h.oobe.oobeDone = true;
    };
    await h.vm.reloadFromPrefs();
    expect(h.backup.reloadCalls, 1);
    expect(h.vm.state.myCall, 'RESTORED');
    expect(h.vm.state.oobeDone, isTrue);

    final before = h.vm.state;
    final notifications = h.notifications;
    h.disposeVm();

    h.oobe
      ..oobeDone = false
      ..publish();
    h.feature
      ..weatherEnabled = true
      ..publish();
    expect(h.vm.state, same(before));
    expect(h.notifications, notifications);

    await h.vm.reloadFromPrefs();
    await h.vm.finish(acn: true, serverInput: 'srv');
    expect(h.backup.reloadCalls, 1);
    expect(h.oobe.completeCalls, 0);
    expect(h.linkSource.toggleCalls, 0);
  });
}
