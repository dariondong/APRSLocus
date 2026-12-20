abstract interface class K10RoutePort {
  bool get k10GlobalTxReady;

  bool get k10On;

  bool get k10ReceivingAprs;

  String? get k10PreviousPos;

  String? get k10PreviousMsg;

  List<String>? get k10PreviousExtras;

  set k10PreviousPos(String? value);

  set k10PreviousMsg(String? value);

  set k10PreviousExtras(List<String>? value);

  String k10Path(String src);

  String? get k10RadioCall;
}
