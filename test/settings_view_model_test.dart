import 'package:aprslocus/data/repositories/subscription_repository_impl.dart';
import 'package:aprslocus/domain/services/subscription_host.dart';
import 'package:aprslocus/model/device/audio_config.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/subscriptions.dart';
import 'package:aprslocus/ui/scenes/settings/settings_view_model.dart';
import 'package:aprslocus/utils/features.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_app_lifecycle_repository.dart';
import 'support/fakes/fake_aprs_is_repository.dart';
import 'support/fakes/fake_device_links_repository.dart';
import 'support/fakes/fake_feature_settings_repository.dart';
import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_location_repository.dart';
import 'support/fakes/fake_ui_settings_repository.dart';

class _FakeSubscriptionHost implements SubscriptionHost {
  @override
  String myFullCall = 'BV2AAA';

  @override
  bool disposed = false;

  @override
  bool resetting = false;

  @override
  void persist() {}

  @override
  void notifyChanged() {}

  @override
  void notifyRx() {}

  @override
  Future<void> showSubscriptionNotification(
      String title, String text, String id) async {}

  @override
  String notifyMore(String count) => count;

  @override
  String notifyTitle(String value) => value;
}

class _NotifyingDeviceLinksRepository extends FakeDeviceLinksRepository {
  void publish() => notifyListeners();
}

class _Harness {
  _Harness({void Function(_Harness h)? setup}) {
    subscription = SubscriptionRepositoryImpl(host: subscriptionHost);
    setup?.call(this);
    vm = SettingsViewModel(
      uiSettings: uiSettings,
      identity: identity,
      feature: feature,
      subscription: subscription,
      location: location,
      deviceLinks: deviceLinks,
      aprsIs: aprsIs,
      linkSource: linkSource,
      lifecycle: lifecycle,
    );
    vm.addListener(() => notifications++);
  }

  final FakeUiSettingsRepository uiSettings = FakeUiSettingsRepository();
  final FakeIdentityRepository identity = FakeIdentityRepository();
  final FakeFeatureSettingsRepository feature = FakeFeatureSettingsRepository();
  final _FakeSubscriptionHost subscriptionHost = _FakeSubscriptionHost();
  late final SubscriptionRepositoryImpl subscription;
  final FakeLocationRepository location = FakeLocationRepository();
  final _NotifyingDeviceLinksRepository deviceLinks =
      _NotifyingDeviceLinksRepository();
  final FakeAprsIsRepository aprsIs = FakeAprsIsRepository();
  final FakeLinkSourceRepository linkSource = FakeLinkSourceRepository();
  final FakeAppLifecycleRepository lifecycle = FakeAppLifecycleRepository();
  late final SettingsViewModel vm;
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
    uiSettings.dispose();
    identity.dispose();
    feature.dispose();
    subscription.dispose();
    location.dispose();
    deviceLinks.dispose();
    aprsIs.dispose();
    linkSource.dispose();
    lifecycle.dispose();
  }
}

void main() {
  test('initial sync snapshots all settings repositories', () {
    final h = _Harness(setup: (h) {
      h.uiSettings.settingsLayout = 'classic';
      h.identity
        ..myCall = 'BG7LZG'
        ..mySymbol = '-'
        ..myFullCall = 'BG7LZG-9';
      h.feature.featuresOff.addAll(<String>['tracks', 'rank']);
      h.subscription.subUnread = 3;
      h.location.useSimLocation = true;
      h.deviceLinks
        ..tncOn = true
        ..audioOn = true
        ..pkwdwplOn = true;
      h.deviceLinks.audio.config.source = AudioSource.icomLan;
      h.aprsIs
        ..connected = true
        ..connInfo = 'tokyo.aprs2.net:14580';
      h.linkSource.connecting = true;
    });
    addTearDown(h.dispose);

    final st = h.vm.state;
    expect(st.settingsLayout, 'classic');
    expect(st.myCall, 'BG7LZG');
    expect(st.mySymbol, '-');
    expect(st.myFullCall, 'BG7LZG-9');
    expect(st.featureEnabled(AppFeature.tracks), isFalse);
    expect(st.featureEnabled(AppFeature.rank), isFalse);
    expect(st.featureEnabled(AppFeature.honor), isTrue);
    expect(st.subUnread, 3);
    expect(st.audioSource, AudioSource.icomLan);
    expect(st.useSimLocation, isTrue);
    expect(st.tncOn, isTrue);
    expect(st.audioOn, isTrue);
    expect(st.pkwdwplOn, isTrue);
    expect(st.connected, isTrue);
    expect(st.connecting, isTrue);
    expect(st.connInfo, 'tokyo.aprs2.net:14580');
  });

  test('repository notifications update state once and skip equal snapshots',
      () {
    final h = _Harness();
    addTearDown(h.dispose);

    h.feature.publish();
    h.location.publish();
    h.deviceLinks.publish();
    h.aprsIs.publish();
    h.linkSource.publish();
    expect(h.notifications, 0);

    h.identity.applyCallsign('BA1AA', '5');
    h.identity.applySymbol('>');
    expect(h.notifications, 1);
    expect(h.vm.state.myCall, 'BA1AA');
    expect(h.vm.state.myFullCall, 'BA1AA-5');

    h.feature.setFeature('honor', false);
    expect(h.notifications, 2);
    expect(h.vm.state.featureEnabled(AppFeature.honor), isFalse);

    h.subscription.addSubscription(SubKind.station, 'BG5CCC');
    expect(h.notifications, 2);
    h.subscription.notePacket(
      Packet(
        'BG5CCC-7>APRS:!0000.00N/00000.00E>',
        'BG5CCC-7',
        'APRS',
        'position',
        DateTime(2026, 1, 1, 12),
      ),
    );
    expect(h.notifications, 3);
    expect(h.vm.state.subUnread, 1);
    h.subscription.markSubscriptionsRead();
    expect(h.notifications, 4);
    expect(h.vm.state.subUnread, 0);

    h.location.useSimLocation = true;
    h.location.publish();
    expect(h.notifications, 5);
    expect(h.vm.state.useSimLocation, isTrue);

    h.deviceLinks
      ..tncOn = true
      ..audioOn = true
      ..pkwdwplOn = true;
    h.deviceLinks.audio.config.source = AudioSource.icomLan;
    h.deviceLinks.publish();
    expect(h.notifications, 6);
    expect(h.vm.state.tncOn, isTrue);
    expect(h.vm.state.audioOn, isTrue);
    expect(h.vm.state.pkwdwplOn, isTrue);
    expect(h.vm.state.audioSource, AudioSource.icomLan);

    h.aprsIs
      ..connected = true
      ..connInfo = 'china.aprs2.net:14580';
    h.aprsIs.publish();
    expect(h.notifications, 7);
    expect(h.vm.state.connected, isTrue);
    expect(h.vm.state.connInfo, 'china.aprs2.net:14580');

    h.linkSource.connecting = true;
    h.linkSource.publish();
    expect(h.notifications, 8);
    expect(h.vm.state.connecting, isTrue);
  });

  test('setSettingsLayout updates uiSettings repository and state', () {
    final h = _Harness();
    addTearDown(h.dispose);

    h.vm.setSettingsLayout('classic');
    expect(h.uiSettings.settingsLayout, 'classic');
    expect(h.uiSettings.calls, contains('setSettingsLayout:classic'));
    expect(h.vm.state.settingsLayout, 'classic');

    h.vm.setSettingsLayout('list');
    expect(h.uiSettings.settingsLayout, 'list');
    expect(h.vm.state.settingsLayout, 'list');
  });

  test('toggleConnect delegates to linkSource repository', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    await h.vm.toggleConnect();

    expect(h.linkSource.toggleCalls, 1);
    expect(h.linkSource.connected, isTrue);
  });

  test('shutdownForExit delegates to lifecycle repository', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    await h.vm.shutdownForExit();

    expect(h.lifecycle.shutdownCalls, 1);
  });

  test('dispose removes listeners and ignores subsequent actions', () async {
    final h = _Harness();
    addTearDown(h.dispose);

    h.disposeVm();

    h.uiSettings.setSettingsLayout('classic');
    h.identity.applyCallsign('BG1AAA', '7');
    h.feature.setFeature('tracks', false);
    h.subscription.addSubscription(SubKind.station, 'BG5CCC');
    h.location.useSimLocation = true;
    h.location.publish();
    h.deviceLinks.tncOn = true;
    h.deviceLinks.publish();
    h.aprsIs.connected = true;
    h.aprsIs.publish();
    h.linkSource.connecting = true;
    h.linkSource.publish();

    final uiCallsBefore = h.uiSettings.calls.length;
    h.vm.setSettingsLayout('list');
    await h.vm.toggleConnect();
    await h.vm.shutdownForExit();

    expect(h.notifications, 0);
    expect(h.uiSettings.calls.length, uiCallsBefore);
    expect(h.linkSource.toggleCalls, 0);
    expect(h.lifecycle.shutdownCalls, 0);
  });
}
