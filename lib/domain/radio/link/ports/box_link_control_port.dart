abstract interface class BoxLinkControlPort {
  bool get boxOn;

  Future<String?> guardDeviceConnect(String src);
}
