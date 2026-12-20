abstract interface class FrameSender {
  String? sendFrame(String raw, {bool Function()? allowed, void Function(bool ok)? onResult});

  int get txFrames;

  int get rxFrames;
}
