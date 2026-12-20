import '../../l10n/app_localizations.dart';
import '../beacon/beacon_phase.dart';
import 'notification_snapshot.dart';

class NotificationTextBuilder {
  const NotificationTextBuilder._();

  static String summary(NotificationSnapshot snap, AppLocalizations l) {
    final parts = <String>[];
    final hr = snap.hrAlarmBpm;
    if (hr != null) parts.add('⚠ ${l.hrAlarmNotif('$hr')}');
    if (snap.crashAlarm) parts.add('⚠ ${l.crashNotif}');
    final extra = snap.extra;
    if (extra.isNotEmpty) parts.add(extra);
    parts.add(connection(snap, l));
    if (snap.hasFix) {
      parts.add('GPS·${snap.grid}');
    }
    if (snap.linkKind == NotificationLinkKind.tnc) {
      parts.add('RF·${snap.tncRxFrames}/${snap.tncTxFrames}');
    } else if (snap.linkKind == NotificationLinkKind.audio ||
        snap.linkKind == NotificationLinkKind.icomLan) {
      parts.add(
        '${snap.linkKind == NotificationLinkKind.icomLan ? snap.radioName : "AFSK"}·${snap.audioRxFrames}/${snap.audioTxFrames}',
      );
    }
    if (snap.aprsIsOn) {
      parts.add(l.notifOnline('${snap.online}'));
      parts.add(l.notifRx('${snap.packetsRx}'));
    }
    if (snap.pkwdwplOn) {
      parts.add('PKWDWPL·${snap.pkwdwplRxFrames}');
    }
    if (snap.beaconEnabled && !snap.readOnlyMode && snap.rfBeaconEnabled) {
      parts.add(l.notifBeacon(nextBeaconIn(snap, l)));
    }
    return parts.join(' · ');
  }

  static String connection(NotificationSnapshot snap, AppLocalizations l) {
    switch (snap.linkState) {
      case NotificationLinkState.connected:
        switch (snap.linkKind) {
          case NotificationLinkKind.tnc:
            return l.notifTncConnected;
          case NotificationLinkKind.audio:
            return l.notifAudioConnected;
          case NotificationLinkKind.icomLan:
            return l.notifIcomLanConnected(snap.radioName);
          case NotificationLinkKind.aprsIs:
            return l.notifConnected;
        }
      case NotificationLinkState.connecting:
        return l.notifConnecting;
      case NotificationLinkState.readOnly:
        return l.pkwdwplReadOnly;
      case NotificationLinkState.disconnected:
        switch (snap.linkKind) {
          case NotificationLinkKind.tnc:
            return l.notifTncDisconnected;
          case NotificationLinkKind.audio:
            return l.notifAudioDisconnected;
          case NotificationLinkKind.icomLan:
            return l.notifIcomLanDisconnected(snap.radioName);
          case NotificationLinkKind.aprsIs:
            return l.notifDisconnected;
        }
    }
  }

  static String nextBeaconIn(NotificationSnapshot snap, AppLocalizations l) {
    switch (snap.beaconPhase) {
      case BeaconPhase.off:
        return l.beaconDisabled;
      case BeaconPhase.disconnected:
        return l.beaconNotConnected;
      case BeaconPhase.rfDisabled:
        return l.beaconRfBeaconOff;
      case BeaconPhase.needConfirm:
        return l.beaconNeedConfirm;
      case BeaconPhase.coarseFix:
        return l.beaconCoarseFix;
      case BeaconPhase.coarseForced:
        return '${snap.beaconSecondsLeft}s';
      case BeaconPhase.garmin:
        return l.beaconGarminSource;
      case BeaconPhase.spp:
        return l.beaconSppSource;
      case BeaconPhase.waitingFix:
        return l.beaconWaitingFix;
      case BeaconPhase.imminent:
        return l.beaconSoon;
      case BeaconPhase.counting:
        return '${snap.beaconSecondsLeft}s';
    }
  }

  static ({String short, int countdown}) live(
    NotificationSnapshot snap,
    AppLocalizations l,
    DateTime now,
  ) {
    var short = '';
    var countdown = 0;
    switch (snap.liveText) {
      case NotificationLiveText.counts:
        if (snap.linkKind == NotificationLinkKind.tnc) {
          short = '${snap.tncRxFrames}/${snap.tncTxFrames}';
        } else if (snap.linkKind == NotificationLinkKind.audio ||
            snap.linkKind == NotificationLinkKind.icomLan) {
          short = '${snap.audioRxFrames}/${snap.audioTxFrames}';
        } else {
          short = snap.aprsIsOn ? '${snap.packetsRx}/${snap.packetsTx}' : '';
        }
      case NotificationLiveText.msgs:
        short = '✉${snap.unreadMessages}';
      case NotificationLiveText.near:
        final count = snap.nearbyCount;
        short = count == null
            ? l.notifLiveNearShort('--')
            : l.notifLiveNearShort('$count');
      case NotificationLiveText.speed:
        final speed = snap.speedKmh;
        short = speed == null ? '--km/h' : '${speed.round()}km/h';
      case NotificationLiveText.alt:
        final alt = snap.altM;
        short = alt == null ? '--m' : '${alt.round()}m';
      case NotificationLiveText.hr:
        final bp = snap.hr;
        final hrAt = snap.hrAt;
        final fresh = bp != null &&
            bp > 0 &&
            hrAt != null &&
            now.difference(hrAt).inMinutes < 5;
        short = fresh ? '❤$bp' : '❤--';
      case NotificationLiveText.batt:
        short = snap.battery >= 0 ? '${snap.battery}%' : '--';
      case NotificationLiveText.trip:
        short = '${snap.tripMileageKm.toStringAsFixed(1)}km';
      case NotificationLiveText.grid:
        short = snap.hasFix ? snap.grid : '--';
      case NotificationLiveText.course:
        final course = snap.courseDeg;
        short = course == null ? '--°' : '${course.round()}°';
      case NotificationLiveText.beacon:
        if (snap.beaconCounting) {
          countdown = snap.beaconSecondsLeft;
          short = '${snap.beaconSecondsLeft}s';
        } else if (snap.beaconPhase == BeaconPhase.imminent) {
          short = l.beaconSoon;
        }
      case NotificationLiveText.defaultMode:
        break;
    }
    return (short: short, countdown: countdown);
  }
}
