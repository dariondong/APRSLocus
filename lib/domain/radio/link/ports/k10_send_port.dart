abstract interface class K10SendPort {
  String? send(String src, String raw, {void Function(bool)? onK10Result});

  int get messageByteLimit;

  int get maxFrame;
}
