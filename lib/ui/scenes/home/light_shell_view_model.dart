import 'package:flutter/foundation.dart';

import '../../../domain/beacon/beacon_phase.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../view_models/view_model.dart';

class LightShellState {
  final String myFullCall;
  final bool anyLinkUp;
  final bool beaconEnabled;
  final BeaconPhase beaconPhase;
  final String nextBeaconIn;
  final int? myHr;
  final bool beaconArmed;
  final bool myPositionReportable;
  final bool connected;
  final bool audioOn;
  final bool audioConnected;
  final int unreadMessages;

  const LightShellState({
    this.myFullCall = '',
    this.anyLinkUp = false,
    this.beaconEnabled = false,
    this.beaconPhase = BeaconPhase.off,
    this.nextBeaconIn = '',
    this.myHr,
    this.beaconArmed = false,
    this.myPositionReportable = false,
    this.connected = false,
    this.audioOn = false,
    this.audioConnected = false,
    this.unreadMessages = 0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LightShellState &&
          other.myFullCall == myFullCall &&
          other.anyLinkUp == anyLinkUp &&
          other.beaconEnabled == beaconEnabled &&
          other.beaconPhase == beaconPhase &&
          other.nextBeaconIn == nextBeaconIn &&
          other.myHr == myHr &&
          other.beaconArmed == beaconArmed &&
          other.myPositionReportable == myPositionReportable &&
          other.connected == connected &&
          other.audioOn == audioOn &&
          other.audioConnected == audioConnected &&
          other.unreadMessages == unreadMessages;

  @override
  int get hashCode => Object.hash(
        myFullCall,
        anyLinkUp,
        beaconEnabled,
        beaconPhase,
        nextBeaconIn,
        myHr,
        beaconArmed,
        myPositionReportable,
        connected,
        audioOn,
        audioConnected,
        unreadMessages,
      );
}

class LightShellViewModel extends ViewModel<LightShellState> {
  LightShellViewModel({
    required IdentityRepository identity,
    required LinkSourceRepository linkSource,
    required BeaconRepository beacon,
    required DeviceLinksRepository links,
    required MessageRepository messages,
  })  : _identity = identity,
        _linkSource = linkSource,
        _beacon = beacon,
        _links = links,
        _messages = messages,
        super(const LightShellState()) {
    _sources = <Listenable>{identity, linkSource, beacon, links, messages};
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final IdentityRepository _identity;
  final LinkSourceRepository _linkSource;
  final BeaconRepository _beacon;
  final DeviceLinksRepository _links;
  final MessageRepository _messages;
  late final Set<Listenable> _sources;
  bool _disposed = false;

  BeaconRepository get beacon => _beacon;

  DeviceLinksRepository get links => _links;

  ValueListenable<double> get audioLevel => _links.audio.levelNotifier;

  void _sync() {
    if (_disposed) return;
    final next = LightShellState(
      myFullCall: _identity.myFullCall,
      anyLinkUp: _linkSource.anyLinkUp,
      beaconEnabled: _beacon.beaconEnabled,
      beaconPhase: _beacon.beaconPhase,
      nextBeaconIn: _beacon.nextBeaconIn,
      myHr: _beacon.myHr,
      beaconArmed: _beacon.beaconArmed,
      myPositionReportable: _beacon.myPositionReportable,
      connected: _beacon.connected,
      audioOn: _links.audioOn,
      audioConnected: _links.audio.connected,
      unreadMessages: _messages.unreadMessages,
    );
    if (next == state) return;
    state = next;
  }

  void clearUnread() => _messages.clearUnread();

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
