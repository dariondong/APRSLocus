abstract class StationGatePort {
  void gateRfToIs(String line, {required String source});

  void observeInternetForGate(String line);

  void gateIsToRf(String line);

  void handleServerLine(String line, {required bool rf, required String source});

  void observeRf(
    String line,
    String normalized, {
    required bool rf,
    required String source,
  });

  String? handleIncomingMessage(
    String src,
    String body, {
    required bool rf,
    required String source,
  });
}
