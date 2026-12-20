import '../../../domain/radio/link/ports/audio_mode_port.dart';
import '../../../domain/radio/link/ports/heard_port.dart';
import '../../../domain/radio/link/ports/link_status_read.dart';
import '../../../domain/radio/link/ports/messaging_link_port.dart';
import '../../../domain/radio/link/ports/rf_relay_port.dart';
import '../../../domain/services/station_directory.dart';
import '../../../model/ssid_remote.dart';
import '../../../model/station.dart';

class CallbackLinkStatus implements LinkStatusRead {
  CallbackLinkStatus({
    required this.upFn,
    required this.anyUpFn,
    required this.rxFn,
  });

  final bool Function(String src) upFn;
  final bool Function() anyUpFn;
  final bool Function() rxFn;

  @override
  bool isUp(String src) => upFn(src);

  @override
  bool get anyLinkUp => anyUpFn();

  @override
  bool get rxActive => rxFn();
}

class CallbackStationDirectory implements StationDirectory {
  CallbackStationDirectory(this.getStations);

  final List<Station> Function() getStations;

  @override
  List<Station> get stations => getStations();

  @override
  void bumpStationsVersion() {}

  @override
  void saveStations() {}
}

class CallbackAudioMode implements AudioModePort {
  CallbackAudioMode({
    required this.icomFn,
    required this.deviceFn,
  });

  final bool Function() icomFn;
  final bool Function() deviceFn;

  @override
  bool get icomLanSelected => icomFn();

  @override
  bool get deviceSelected => deviceFn();
}

class CallbackHeard implements HeardPort {
  CallbackHeard(this.onClear);

  final void Function() onClear;

  @override
  void clearHeard() => onClear();
}

class CallbackMessagingLink implements MessagingLinkPort {
  CallbackMessagingLink({
    required this.parse,
    required this.sendSsid,
    required this.flush,
    required this.clear,
    required this.stopResend,
  });

  final (String, String?)? Function(String src, String body) parse;
  final bool Function(String call, SsidCmd cmd) sendSsid;
  final void Function() flush;
  final void Function() clear;
  final void Function() stopResend;

  @override
  (String, String?)? parseIncomingMessage(String src, String body) =>
      parse(src, body);

  @override
  bool sendSsidCommand(String call, SsidCmd cmd) => sendSsid(call, cmd);

  @override
  void flushPendingTx() => flush();

  @override
  void clearPendingTx() => clear();

  @override
  void stopAllMsgResend() => stopResend();
}

class CallbackRfRelay implements RfRelayPort {
  CallbackRfRelay({
    required this.clearRf,
    required this.sessionEnded,
    required this.noteRf,
    required this.noteK10,
    required this.record,
    required this.epoch,
    required this.clearK10,
    required this.clearIgate,
  });

  final void Function() clearRf;
  final void Function(String source) sessionEnded;
  final void Function(String raw) noteRf;
  final void Function(String preview, {required String kind, required String info}) noteK10;
  final void Function(String event) record;
  final int Function() epoch;
  final void Function() clearK10;
  final void Function() clearIgate;

  @override
  void clearRfSession() => clearRf();

  @override
  void rfSessionEnded(String source) => sessionEnded(source);

  @override
  void noteRfTx(String raw) => noteRf(raw);

  @override
  void noteK10Tx(String preview, {required String kind, required String info}) =>
      noteK10(preview, kind: kind, info: info);

  @override
  void recordRfRelay(String event) => record(event);

  @override
  int get rfEpoch => epoch();

  @override
  void clearK10Acks() => clearK10();

  @override
  void clearIgateDedupe() => clearIgate();
}
