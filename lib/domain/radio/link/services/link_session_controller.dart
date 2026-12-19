import '../../../../l10n/app_localizations.dart';
import '../../link_error_text.dart';
import '../../tnc/conn_phase.dart';

class LinkSessionController {
  LinkSessionController({
    required this.getL10n,
    required this.onNotify,
    this.onSetBeaconArmed,
  });

  final AppLocalizations Function() getL10n;
  final void Function() onNotify;
  final void Function(bool armed)? onSetBeaconArmed;

  ConnPhase _phase = ConnPhase.idle;
  String _arg = '';
  int _seconds = 0;

  bool userDisconnected = false;
  bool connecting = false;
  int reconnectAttempt = 0;

  ConnPhase get connPhase => _phase;

  String get connArg => _arg;

  int get connSeconds => _seconds;

  String get connInfo {
    final l = getL10n();
    switch (_phase) {
      case ConnPhase.idle:
        return l.connTapToConnect;
      case ConnPhase.connectingServer:
        return l.connConnectingTarget(_arg);
      case ConnPhase.connectingTnc:
        return l.connectingToTnc(_arg);
      case ConnPhase.connectingAudio:
        return l.connConnectingAudio(_arg);
      case ConnPhase.connectingPkwdwpl:
        return l.connConnectingPkwdwpl(_arg);
      case ConnPhase.online:
        return l.connOnline(_arg);
      case ConnPhase.tncConnected:
        return l.connTncConnected(_arg);
      case ConnPhase.audioConnected:
        return l.connAudioConnected(_arg);
      case ConnPhase.pkwdwplConnected:
        return l.connPkwdwplConnected(_arg);
      case ConnPhase.unverified:
        return l.connPasscodeInvalid;
      case ConnPhase.retryServer:
        return l.connRetry(_seconds);
      case ConnPhase.retryAudio:
        return _arg.isEmpty
            ? l.connRetryAudio(_seconds)
            : l.connRetryAudioDetail(linkErrorText(l, _arg), _seconds);
      case ConnPhase.retryTnc:
        return _arg.isEmpty
            ? l.connRetryTnc(_seconds)
            : l.connRetryTncDetail(linkErrorText(l, _arg), _seconds);
      case ConnPhase.linkLostServer:
        return l.connAutoReconnect(_seconds);
      case ConnPhase.linkLostTnc:
        return l.connTncLinkLost(_seconds);
      case ConnPhase.linkLostAudio:
        return l.connAudioLinkLost(_seconds);
      case ConnPhase.manual:
        return l.connManuallyDisconnected;
      case ConnPhase.positionSent:
        return l.connPositionSent(_arg);
      case ConnPhase.positionSentTnc:
        return l.connTncPositionSent(_arg);
      case ConnPhase.positionSentAudio:
        return l.connAudioPositionSent(_arg);
      case ConnPhase.statusSent:
        return l.connStatusSent(_arg);
      case ConnPhase.statusSentTnc:
        return l.connTncStatusSent(_arg);
      case ConnPhase.statusSentAudio:
        return l.connAudioStatusSent(_arg);
      case ConnPhase.demoBeacon:
        return l.connDemoBeacon;
    }
  }

  void setConnStatus(ConnPhase phase, {String arg = '', int seconds = 0}) {
    _phase = phase;
    _arg = arg;
    _seconds = seconds;
  }

  void plannedLinkChange({required bool disconnecting}) {
    userDisconnected = disconnecting;
    if (disconnecting) {
      onSetBeaconArmed?.call(false);
    }
    onNotify();
  }

  void reset() {
    userDisconnected = false;
    connecting = false;
    reconnectAttempt = 0;
    _phase = ConnPhase.idle;
    _arg = '';
    _seconds = 0;
  }
}
