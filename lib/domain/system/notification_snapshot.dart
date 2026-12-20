import '../beacon/beacon_phase.dart';

enum NotificationLinkKind { tnc, audio, icomLan, aprsIs }

enum NotificationLinkState { connected, connecting, readOnly, disconnected }

enum NotificationLiveText {
  defaultMode('default'),
  counts('counts'),
  msgs('msgs'),
  near('near'),
  grid('grid'),
  course('course'),
  speed('speed'),
  alt('alt'),
  hr('hr'),
  batt('batt'),
  trip('trip'),
  beacon('beacon');

  const NotificationLiveText(this.wireKey);

  final String wireKey;

  static NotificationLiveText fromWire(String? key) {
    for (final value in values) {
      if (value.wireKey == key) return value;
    }
    return NotificationLiveText.defaultMode;
  }
}

class NotificationSnapshot {
  const NotificationSnapshot({
    required this.hrAlarmBpm,
    required this.crashAlarm,
    required this.extra,
    required this.linkKind,
    required this.linkState,
    required this.radioName,
    required this.readOnlyMode,
    required this.aprsIsOn,
    required this.pkwdwplOn,
    required this.online,
    required this.packetsRx,
    required this.packetsTx,
    required this.tncRxFrames,
    required this.tncTxFrames,
    required this.audioRxFrames,
    required this.audioTxFrames,
    required this.pkwdwplRxFrames,
    required this.unreadMessages,
    required this.beaconEnabled,
    required this.rfBeaconEnabled,
    required this.beaconPhase,
    required this.beaconSecondsLeft,
    required this.liveUpdates,
    required this.liveText,
    required this.hasFix,
    required this.grid,
    required this.nearbyCount,
    required this.speedKmh,
    required this.altM,
    required this.courseDeg,
    required this.hr,
    required this.hrAt,
    required this.battery,
    required this.tripMileageKm,
    required this.myFullCall,
  });

  final int? hrAlarmBpm;
  final bool crashAlarm;
  final String extra;
  final NotificationLinkKind linkKind;
  final NotificationLinkState linkState;
  final String radioName;
  final bool readOnlyMode;
  final bool aprsIsOn;
  final bool pkwdwplOn;
  final int online;
  final int packetsRx;
  final int packetsTx;
  final int tncRxFrames;
  final int tncTxFrames;
  final int audioRxFrames;
  final int audioTxFrames;
  final int pkwdwplRxFrames;
  final int unreadMessages;
  final bool beaconEnabled;
  final bool rfBeaconEnabled;
  final BeaconPhase beaconPhase;
  final int beaconSecondsLeft;
  final bool liveUpdates;
  final NotificationLiveText liveText;
  final bool hasFix;
  final String grid;
  final int? nearbyCount;
  final double? speedKmh;
  final double? altM;
  final double? courseDeg;
  final int? hr;
  final DateTime? hrAt;
  final int battery;
  final double tripMileageKm;
  final String myFullCall;

  bool get beaconCounting =>
      beaconPhase == BeaconPhase.counting ||
      beaconPhase == BeaconPhase.coarseForced;
}
