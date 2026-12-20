abstract interface class PathConfigPort {
  String get myFullCall;

  bool get satelliteMode;

  String get satPath;

  String rfPath(String src);

  String toCallOf(String src);
}
