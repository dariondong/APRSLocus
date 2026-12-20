import 'package:aprslocus/domain/beacon/beacon_phase.dart';
import 'package:aprslocus/ui/scenes/home/light_shell_view_model.dart';
import 'package:aprslocus/ui/scenes/home/lite_shell_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_beacon_repository.dart';
import 'support/fakes/fake_device_links_repository.dart';
import 'support/fakes/fake_identity_repository.dart';
import 'support/fakes/fake_link_source_repository.dart';
import 'support/fakes/fake_message_repository.dart';

void main() {
  test('LightShellViewModel syncs state, exposes ports, and disposes cleanly',
      () {
    final identity = FakeIdentityRepository(myFullCall: 'BG7LZG-7');
    final linkSource = FakeLinkSourceRepository()..anyLinkUp = true;
    final beacon = FakeBeaconRepository()
      ..beaconEnabled = true
      ..beaconPhase = BeaconPhase.counting
      ..nextBeaconIn = '45s'
      ..myHr = 128
      ..beaconArmed = true
      ..myPositionReportable = true
      ..connected = true;
    final links = FakeDeviceLinksRepository()..audioOn = true;
    final messages = FakeMessageRepository()..unreadMessages = 4;

    final vm = LightShellViewModel(
      identity: identity,
      linkSource: linkSource,
      beacon: beacon,
      links: links,
      messages: messages,
    );

    var notifications = 0;
    vm.addListener(() => notifications++);

    expect(vm.state.myFullCall, 'BG7LZG-7');
    expect(vm.state.anyLinkUp, isTrue);
    expect(vm.state.beaconEnabled, isTrue);
    expect(vm.state.beaconPhase, BeaconPhase.counting);
    expect(vm.state.nextBeaconIn, '45s');
    expect(vm.state.myHr, 128);
    expect(vm.state.audioOn, isTrue);
    expect(vm.state.unreadMessages, 4);
    expect(identical(vm.beacon, beacon), isTrue);
    expect(identical(vm.links, links), isTrue);
    expect(identical(vm.audioLevel, links.audio.levelNotifier), isTrue);

    identity.applyCallsign('BA1ABC', '9');
    expect(vm.state.myFullCall, 'BA1ABC-9');
    expect(notifications, 1);

    linkSource.anyLinkUp = false;
    linkSource.publish();
    expect(vm.state.anyLinkUp, isFalse);
    expect(notifications, 2);

    linkSource.publish();
    expect(notifications, 2);

    vm.clearUnread();
    expect(messages.clearUnreadCalls, 1);
    expect(vm.state.unreadMessages, 0);
    expect(notifications, 3);

    vm.dispose();
    identity.applyCallsign('BG7LZG', '5');
    expect(notifications, 3);
  });

  test('LiteShellViewModel syncs state, exposes ports, and disposes cleanly',
      () {
    final identity = FakeIdentityRepository(myFullCall: 'BG7LZG-1');
    final linkSource = FakeLinkSourceRepository()..anyLinkUp = false;
    final beacon = FakeBeaconRepository()
      ..beaconEnabled = false
      ..beaconPhase = BeaconPhase.off
      ..nextBeaconIn = '--';
    final links = FakeDeviceLinksRepository();
    final messages = FakeMessageRepository()..unreadMessages = 9;

    final vm = LiteShellViewModel(
      identity: identity,
      linkSource: linkSource,
      beacon: beacon,
      links: links,
      messages: messages,
    );

    var notifications = 0;
    vm.addListener(() => notifications++);

    expect(vm.state.myFullCall, 'BG7LZG-1');
    expect(vm.state.anyLinkUp, isFalse);
    expect(vm.state.beaconEnabled, isFalse);
    expect(vm.state.unreadMessages, 9);
    expect(identical(vm.beacon, beacon), isTrue);
    expect(identical(vm.links, links), isTrue);
    expect(identical(vm.audioLevel, links.audio.levelNotifier), isTrue);

    beacon.beaconPhase = BeaconPhase.imminent;
    beacon.setBeaconEnabled(true);
    expect(vm.state.beaconEnabled, isTrue);
    expect(vm.state.beaconPhase, BeaconPhase.imminent);
    expect(notifications, 1);

    vm.clearUnread();
    expect(messages.clearUnreadCalls, 1);
    expect(vm.state.unreadMessages, 0);
    expect(notifications, 2);

    vm.dispose();
    linkSource.anyLinkUp = true;
    linkSource.publish();
    expect(notifications, 2);
  });
}
