import '../domain/services/update_downloader_host.dart';
import 'app_container.dart';

class AppUpdateDownloaderHost implements UpdateDownloaderHost {
  const AppUpdateDownloaderHost(this._state);

  final AppContainer _state;

  @override
  String get connectingEllipsis => _state.l10n.connectingEllipsis;

  @override
  String downloadHttpError(int status) => _state.l10n.downloadHttpError(status);

  @override
  String downloadedBytes(String got, String total) =>
      _state.l10n.downloadedBytes(got, total);

  @override
  String get updatePkgSigBad => _state.l10n.updatePkgSigBad;

  @override
  String get updatePkgSigUnknown => _state.l10n.updatePkgSigUnknown;

  @override
  String get downloadComplete => _state.l10n.downloadComplete;

  @override
  String get downloadFailed => _state.l10n.downloadFailed;

  @override
  String get downloadCanceled => _state.l10n.downloadCanceled;

  @override
  String get notifExtra => _state.notificationCoordinator.notifExtra;

  @override
  void setNotifExtra(String v) => _state.notificationCoordinator.setNotifExtra(v);

  @override
  String notifUpdateDownload(String tag, String pct) =>
      _state.l10n.notifUpdateDownload(tag, pct);

  @override
  String get notifUpdateFailed => _state.l10n.notifUpdateFailed;

  @override
  String get notifUpdateReady => _state.l10n.notifUpdateReady;

  @override
  void rememberUpdatePackage({
    required String tag,
    required String name,
    required String path,
    int size = 0,
    List<String> notes = const [],
  }) =>
      _state.updateService.rememberUpdatePackage(
        tag: tag,
        name: name,
        path: path,
        size: size,
        notes: notes,
      );
}
