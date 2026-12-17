import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/log_repository.dart';
import '../../../domain/result.dart';
import '../../../domain/services/update_downloader_host.dart';
import '../../../domain/system/update_service.dart';
import '../../../model/app_info.dart';
import '../../../model/log_entry.dart';
import '../../../model/update_channel.dart';
import '../../../utils/update_notes.dart';
import '../../../utils/version_compare.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

class UpdatePkgItem {
  final String name;
  final int size;
  final String? path;

  const UpdatePkgItem(this.name, this.size, [this.path]);

  String get tag {
    final m = RegExp(r'[Vv]?(\d+(?:\.\d+)*[a-z]?)').firstMatch(name);
    return m?.group(1) ?? '';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdatePkgItem &&
          other.name == name &&
          other.size == size &&
          other.path == path;

  @override
  int get hashCode => Object.hash(name, size, path);
}

class UpdateReleaseItem {
  final String tagName;
  final String name;
  final String body;
  final bool prerelease;
  final List<Map<String, dynamic>> assets;

  const UpdateReleaseItem({
    required this.tagName,
    required this.name,
    required this.body,
    required this.prerelease,
    required this.assets,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UpdateReleaseItem &&
          other.tagName == tagName &&
          other.name == name &&
          other.body == body &&
          other.prerelease == prerelease &&
          listEquals(other.assets, assets);

  @override
  int get hashCode => Object.hash(
        tagName,
        name,
        body,
        prerelease,
        Object.hashAll(assets),
      );
}

class UpdateDownloadSnapshot {
  final bool running;
  final String? tag;
  final double progress;
  final String statusText;
  final Object? error;
  final int doneSeq;
  final String? doneTag;

  const UpdateDownloadSnapshot({
    this.running = false,
    this.tag,
    this.progress = 0,
    this.statusText = '',
    this.error,
    this.doneSeq = 0,
    this.doneTag,
  });
}

enum CheckUpdateErrorKind {
  none,
  httpStatus,
  invalidResponse,
  noVersions,
  exception,
}

class CheckUpdateState {
  final bool checking;
  final CheckUpdateErrorKind errorKind;
  final int? errorStatusCode;
  final String errorDetail;
  final UpdateReleaseItem? latest;
  final List<UpdateReleaseItem> allReleases;
  final bool isNewer;
  final bool moreOpen;
  final String? downloadingTag;
  final double progress;
  final String dlStatus;
  final bool dlError;
  final UpdatePkgItem? pkg;
  final List<UpdatePkgItem> localPackages;
  final String? signatureStatus;
  final String updateChannelId;
  final String updateChannelName;
  final String updateChannelIcon;
  final List<UpdateChannel> channels;
  final String updatePkgAction;

  const CheckUpdateState({
    this.checking = false,
    this.errorKind = CheckUpdateErrorKind.none,
    this.errorStatusCode,
    this.errorDetail = '',
    this.latest,
    this.allReleases = const <UpdateReleaseItem>[],
    this.isNewer = false,
    this.moreOpen = false,
    this.downloadingTag,
    this.progress = 0,
    this.dlStatus = '',
    this.dlError = false,
    this.pkg,
    this.localPackages = const <UpdatePkgItem>[],
    this.signatureStatus,
    this.updateChannelId = kFallbackChannelId,
    this.updateChannelName = '',
    this.updateChannelIcon = '',
    this.channels = const <UpdateChannel>[],
    this.updatePkgAction = 'ask',
  });

  bool get hasError => errorKind != CheckUpdateErrorKind.none;

  String? get downloadedTag => pkg?.tag;

  bool get alreadyDownloadedLatest =>
      pkg != null &&
      downloadingTag == null &&
      _sameVersion(downloadedTag, latest?.tagName);

  static bool _sameVersion(String? a, String? b) {
    if (a == null || b == null) return false;
    String norm(String s) => s.trim().replaceAll(RegExp('^[vV]'), '');
    final na = norm(a);
    return na.isNotEmpty && na == norm(b);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CheckUpdateState &&
          other.checking == checking &&
          other.errorKind == errorKind &&
          other.errorStatusCode == errorStatusCode &&
          other.errorDetail == errorDetail &&
          other.latest == latest &&
          listEquals(other.allReleases, allReleases) &&
          other.isNewer == isNewer &&
          other.moreOpen == moreOpen &&
          other.downloadingTag == downloadingTag &&
          other.progress == progress &&
          other.dlStatus == dlStatus &&
          other.dlError == dlError &&
          other.pkg == pkg &&
          listEquals(other.localPackages, localPackages) &&
          other.signatureStatus == signatureStatus &&
          other.updateChannelId == updateChannelId &&
          other.updateChannelName == updateChannelName &&
          other.updateChannelIcon == updateChannelIcon &&
          listEquals(other.channels, channels) &&
          other.updatePkgAction == updatePkgAction;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        checking,
        errorKind,
        errorStatusCode,
        errorDetail,
        latest,
        Object.hashAll(allReleases),
        isNewer,
        moreOpen,
        downloadingTag,
        progress,
        dlStatus,
        dlError,
        pkg,
        Object.hashAll(localPackages),
        signatureStatus,
        updateChannelId,
        updateChannelName,
        updateChannelIcon,
        Object.hashAll(channels),
        updatePkgAction,
      ]);
}

typedef ReleasesFetcher = Future<({int statusCode, String body})> Function(
  String url,
);
typedef UpdatePackagesScanner = Future<List<UpdatePkgItem>> Function(
  String savedPkgPath,
);
typedef UpdateSignatureVerifier = Future<String> Function(UpdatePkgItem pkg);
typedef UpdateDownloadStarter = Future<void> Function({
  required String url,
  required String fileName,
  required String versionTag,
  required List<String> notes,
});
typedef UpdatePackageRemover = Future<void> Function(UpdatePkgItem pkg);

class CheckUpdateViewModel extends ViewModel<CheckUpdateState> {
  CheckUpdateViewModel({
    required UpdateService service,
    required LogRepository logs,
    required UpdateDownloaderHost downloadHost,
    ReleasesFetcher? fetchReleases,
    UpdatePackagesScanner? scanPackages,
    UpdateSignatureVerifier? verifySignature,
    Listenable? downloadListenable,
    UpdateDownloadSnapshot Function()? readDownload,
    void Function(UpdateDownloaderHost host)? bindDownloadHost,
    UpdateDownloadStarter? startDownload,
    VoidCallback? cancelDownload,
    VoidCallback? clearDoneNotice,
    UpdatePackageRemover? removePackage,
    VoidCallback? onDownloadCompleted,
  }) : this._(
          service,
          logs,
          downloadHost,
          fetchReleases,
          scanPackages,
          verifySignature,
          downloadListenable,
          readDownload,
          bindDownloadHost,
          startDownload,
          cancelDownload,
          clearDoneNotice,
          removePackage,
          onDownloadCompleted,
        );

  CheckUpdateViewModel._(
    this._service,
    this._logs,
    this._downloadHost,
    this._fetchReleases,
    this._scanPackages,
    this._verifySignature,
    this._downloadListenable,
    this._readDownload,
    void Function(UpdateDownloaderHost host)? bindDownloadHost,
    this._startDownload,
    this._cancelDownload,
    this._clearDoneNotice,
    this._removePackage,
    this.onDownloadCompleted,
  ) : super(const CheckUpdateState()) {
    checkCommand = Command0<void>(_check);
    scanPackagesCommand = Command0<void>(_scan);
    _downloadListenable?.addListener(_onDownloadTick);
    checkCommand.addListener(_sync);
    bindDownloadHost?.call(_downloadHost);
    final snap = _readDownload?.call();
    if (snap != null) {
      _doneSeqSeen = snap.doneSeq;
      if (snap.doneTag != null) {
        _clearDoneNotice?.call();
      }
    }
    _sync();
    unawaited(checkCommand.execute());
    unawaited(scanPackagesCommand.execute());
    unawaited(_refreshChannels());
  }

  static const String _repoOwner = 'DarionDong';
  static const String _repoName = 'APRSLocus';

  final UpdateService _service;
  final LogRepository _logs;
  final UpdateDownloaderHost _downloadHost;
  final ReleasesFetcher? _fetchReleases;
  final UpdatePackagesScanner? _scanPackages;
  final UpdateSignatureVerifier? _verifySignature;
  final Listenable? _downloadListenable;
  final UpdateDownloadSnapshot Function()? _readDownload;
  final UpdateDownloadStarter? _startDownload;
  final VoidCallback? _cancelDownload;
  final VoidCallback? _clearDoneNotice;
  final UpdatePackageRemover? _removePackage;
  VoidCallback? onDownloadCompleted;

  late final Command0<void> checkCommand;
  late final Command0<void> scanPackagesCommand;

  CheckUpdateErrorKind _errorKind = CheckUpdateErrorKind.none;
  int? _errorStatusCode;
  String _errorDetail = '';
  UpdateReleaseItem? _latest;
  List<UpdateReleaseItem> _allReleases = const <UpdateReleaseItem>[];
  bool _isNewer = false;
  bool _moreOpen = false;
  List<UpdatePkgItem> _localPackages = const <UpdatePkgItem>[];
  UpdatePkgItem? _pkg;
  int _doneSeqSeen = 0;
  String? _sig;
  String? _sigFor;
  bool _disposed = false;

  Future<void> _refreshChannels() async {
    await _service.refreshUpdateChannels();
    if (_disposed) return;
    _sync();
  }

  void _onDownloadTick() {
    if (_disposed) return;
    final snap = _readDownload?.call();
    if (snap != null && snap.doneSeq != _doneSeqSeen) {
      _doneSeqSeen = snap.doneSeq;
      unawaited(_afterDownload());
      return;
    }
    _sync();
  }

  Future<void> _afterDownload() async {
    await _scan();
    if (_disposed) return;
    if (_pkg != null) {
      onDownloadCompleted?.call();
    }
  }

  void _sync() {
    if (_disposed) return;
    final snap = _readDownload?.call() ?? const UpdateDownloadSnapshot();
    final next = CheckUpdateState(
      checking: checkCommand.running,
      errorKind: _errorKind,
      errorStatusCode: _errorStatusCode,
      errorDetail: _errorDetail,
      latest: _latest,
      allReleases: List<UpdateReleaseItem>.unmodifiable(_allReleases),
      isNewer: _isNewer,
      moreOpen: _moreOpen,
      downloadingTag: snap.running ? snap.tag : null,
      progress: snap.progress,
      dlStatus: snap.statusText,
      dlError: snap.error != null,
      pkg: _pkg,
      localPackages: List<UpdatePkgItem>.unmodifiable(_localPackages),
      signatureStatus: _sig,
      updateChannelId: _service.updateChannelId,
      updateChannelName: _service.updateChannelName,
      updateChannelIcon: _service.updateChannelNow?.icon ?? '',
      channels: List<UpdateChannel>.unmodifiable(_service.updateChannels.channels),
      updatePkgAction: _service.updatePkgAction,
    );
    if (next == state) return;
    state = next;
  }

  void setMoreOpen(bool v) {
    if (_moreOpen == v) return;
    _moreOpen = v;
    _sync();
  }

  void toggleMoreOpen() => setMoreOpen(!_moreOpen);

  void setUpdateChannel(String id) {
    _service.setUpdateChannel(id);
    _sync();
    unawaited(checkCommand.execute());
  }

  void setUpdatePkgAction(String action) {
    _service.setUpdatePkgAction(action);
    _sync();
  }

  void cancelDownload() {
    _cancelDownload?.call();
    _sync();
  }

  Future<void> startDownload({
    required UpdateReleaseItem release,
    required String url,
    required bool isWindows,
  }) async {
    final starter = _startDownload;
    if (starter == null) return;
    final tag = release.tagName;
    final ver = tag.replaceAll(RegExp('^v'), '');
    final fileName = isWindows ? 'APRSLocus_$ver.exe' : 'APRSLocus_$ver.apk';
    await starter(
      url: url,
      fileName: fileName,
      versionTag: tag,
      notes: updateNotesSummary(release.body),
    );
  }

  Future<void> recheckSignature() async {
    _sigFor = null;
    _sig = null;
    await checkSignature();
  }

  Future<void> checkSignature() async {
    final p = _pkg;
    final verifier = _verifySignature;
    if (p == null || verifier == null) {
      if (_sig != null) {
        _sig = null;
        _sync();
      }
      return;
    }
    if (_sigFor == p.name && _sig != null && _sig != 'checking') return;
    final name = p.name;
    _sigFor = name;
    _sig = 'checking';
    _sync();
    final result = await verifier(p);
    if (_disposed) return;
    _logs.logLine(
      result == 'ok' ? LogLevel.info : LogLevel.warn,
      '更新校验',
      result == 'ok' ? '签名与本机一致' : '签名没对上：$result',
    );
    if (_pkg?.name != name) return;
    _sig = result;
    _sync();
  }

  Future<void> deletePackage(UpdatePkgItem p) async {
    await _removePackage?.call(p);
    if (_disposed) return;
    final path = p.path;
    if (_service.updatePkgName == p.name ||
        (path != null && _service.updatePkgPath == path)) {
      _service.forgetUpdatePackage();
    }
    await _scan();
  }

  Future<void> deleteAllPackages() async {
    for (final p in _localPackages) {
      await _removePackage?.call(p);
      if (_disposed) return;
    }
    _service.forgetUpdatePackage();
    _localPackages = const <UpdatePkgItem>[];
    _pkg = null;
    _sync();
  }

  Future<Result<void>> _scan() async {
    final scanner = _scanPackages;
    final list = scanner == null
        ? <UpdatePkgItem>[]
        : List<UpdatePkgItem>.of(await scanner(_service.updatePkgPath));
    if (_disposed) return const Ok<void>(null);
    list.sort((a, b) {
      if (a.tag.isEmpty && b.tag.isEmpty) return b.name.compareTo(a.name);
      if (a.tag.isEmpty) return 1;
      if (b.tag.isEmpty) return -1;
      return compareVersions(b.tag, a.tag);
    });
    _localPackages = list;
    _pkg = list.isEmpty ? null : list.first;
    _sync();
    unawaited(checkSignature());
    return const Ok<void>(null);
  }

  Future<Result<void>> _check() async {
    _errorKind = CheckUpdateErrorKind.none;
    _errorStatusCode = null;
    _errorDetail = '';
    _sync();
    final fetcher = _fetchReleases;
    if (fetcher == null) {
      _sync();
      return const Ok<void>(null);
    }
    try {
      final url = '${_service.updateChannelBase}/$_repoOwner/$_repoName/releases';
      final response = await fetcher(url);
      if (_disposed) return const Ok<void>(null);
      if (response.statusCode != 200) {
        _errorKind = CheckUpdateErrorKind.httpStatus;
        _errorStatusCode = response.statusCode;
        _sync();
        return const Ok<void>(null);
      }
      final data = jsonDecode(response.body);
      if (data is! List) {
        _errorKind = CheckUpdateErrorKind.invalidResponse;
        _sync();
        return const Ok<void>(null);
      }
      final releases = <UpdateReleaseItem>[];
      for (final r in data) {
        if (r is! Map) continue;
        final tag = (r['tag_name'] ?? '').toString().replaceFirst(
              RegExp(r'^[Vv]'),
              '',
            );
        releases.add(
          UpdateReleaseItem(
            tagName: tag,
            name: (r['name'] ?? (r['tag_name'] ?? '')).toString(),
            body: (r['body'] ?? '').toString(),
            prerelease: r['prerelease'] == true,
            assets: (r['assets'] as List? ?? const <Object?>[])
                .whereType<Map>()
                .map((m) => Map<String, dynamic>.from(m))
                .toList(),
          ),
        );
      }
      if (releases.isEmpty) {
        _errorKind = CheckUpdateErrorKind.noVersions;
        _sync();
        return const Ok<void>(null);
      }
      final formal = releases.where((r) => !r.prerelease).toList();
      final pool = formal.isNotEmpty ? formal : releases;
      pool.sort((a, b) => compareVersions(b.tagName, a.tagName));
      _latest = pool.first;
      _allReleases = List<UpdateReleaseItem>.of(pool);
      _isNewer = compareVersions(_latest!.tagName, AppInfo.version) > 0;
      _sync();
      return const Ok<void>(null);
    } catch (e) {
      if (_disposed) return const Ok<void>(null);
      _errorKind = CheckUpdateErrorKind.exception;
      _errorDetail = e.toString().replaceFirst('Exception: ', '');
      _sync();
      return const Ok<void>(null);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    onDownloadCompleted = null;
    _downloadListenable?.removeListener(_onDownloadTick);
    checkCommand.removeListener(_sync);
    checkCommand.dispose();
    scanPackagesCommand.dispose();
    super.dispose();
  }
}
