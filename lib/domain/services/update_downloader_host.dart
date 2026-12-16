abstract class UpdateDownloaderHost {
  String get connectingEllipsis;
  String downloadHttpError(int status);
  String downloadedBytes(String got, String total);
  String get updatePkgSigBad;
  String get updatePkgSigUnknown;
  String get downloadComplete;
  String get downloadFailed;
  String get downloadCanceled;
  String get notifExtra;
  void setNotifExtra(String v);
  String notifUpdateDownload(String tag, String pct);
  String get notifUpdateFailed;
  String get notifUpdateReady;
  void rememberUpdatePackage({
    required String tag,
    required String name,
    required String path,
    int size = 0,
    List<String> notes = const [],
  });
}
