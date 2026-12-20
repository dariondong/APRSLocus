import '../../../domain/radio/aprs/aprs_base.dart';

class AprsStub extends AprsConnector {
  @override
  Future<bool> connect() async => false;
  @override
  bool send(String raw) => false;
  @override
  void disconnect() {}
}

AprsConnector createAprs() => AprsStub();
