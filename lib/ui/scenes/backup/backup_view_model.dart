import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/backup_repository.dart';
import '../../../domain/result.dart';
import '../../../domain/repositories/cloud_sync_repository.dart';
import '../../../model/backup.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

enum BackupPickStatus {
  ok,
  cancelled,
  tooLarge,
  unsupported,
  readFailed,
}

class BackupPickOutcome {
  final BackupPickStatus status;
  final String name;
  final String content;

  const BackupPickOutcome({
    required this.status,
    this.name = '',
    this.content = '',
  });
}

class BackupImportOutcome {
  final BackupApplyResult? result;
  final int trackDays;

  const BackupImportOutcome({this.result, this.trackDays = 0});
}

class BackupExportOutcome {
  final bool ok;
  final String? path;
  final String? json;

  const BackupExportOutcome({
    required this.ok,
    this.path,
    this.json,
  });
}

class BackupState {
  final Set<BackupCategory> expCats;
  final Set<BackupCategory> impCats;
  final bool busy;
  final String? lastPath;
  final bool withThemeImages;
  final int trackDayCount;
  final Map<BackupCategory, int> counts;
  final BackupData? data;
  final String dataName;
  final bool syncReady;

  const BackupState({
    this.expCats = const <BackupCategory>{},
    this.impCats = const <BackupCategory>{},
    this.busy = false,
    this.lastPath,
    this.withThemeImages = true,
    this.trackDayCount = 0,
    this.counts = const <BackupCategory, int>{},
    this.data,
    this.dataName = '',
    this.syncReady = false,
  });

  bool get allExportSelected => expCats.length == kBackupGroups.length;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BackupState &&
          setEquals(other.expCats, expCats) &&
          setEquals(other.impCats, impCats) &&
          other.busy == busy &&
          other.lastPath == lastPath &&
          other.withThemeImages == withThemeImages &&
          other.trackDayCount == trackDayCount &&
          mapEquals(other.counts, counts) &&
          other.data == data &&
          other.dataName == dataName &&
          other.syncReady == syncReady;

  @override
  int get hashCode => Object.hash(
        Object.hashAllUnordered(expCats),
        Object.hashAllUnordered(impCats),
        busy,
        lastPath,
        withThemeImages,
        trackDayCount,
        counts.length,
        data,
        dataName,
        syncReady,
      );
}

typedef BackupSnapshotReader = Future<Map<BackupCategory, int>> Function(
  Set<BackupCategory> categories,
);
typedef BackupTrackDaysCounter = Future<int> Function();
typedef BackupJsonBuilder = Future<String> Function(
  Set<BackupCategory> categories, {
  required bool withThemeImages,
  required bool includeTrackDays,
});
typedef BackupFileSaver = Future<String?> Function(String json);
typedef BackupFilePicker = Future<BackupPickOutcome> Function();
typedef BackupParser = FutureOr<BackupData> Function(String content);
typedef BackupApplier = Future<BackupImportOutcome> Function(
  BackupData data,
  Set<BackupCategory> cats,
);

class BackupViewModel extends ViewModel<BackupState> {
  BackupViewModel({
    required BackupRepository repo,
    required CloudSyncRepository sync,
    BackupSnapshotReader? readCounts,
    BackupTrackDaysCounter? readTrackDays,
    BackupJsonBuilder? buildJson,
    BackupFileSaver? saveFile,
    BackupFilePicker? pickFile,
    BackupParser? parseBackup,
    BackupApplier? applySelectedBackup,
  }) : this._(
          repo,
          sync,
          readCounts,
          readTrackDays,
          buildJson,
          saveFile,
          pickFile,
          parseBackup,
          applySelectedBackup,
        );

  BackupViewModel._(
    this._repo,
    this._sync,
    this._readCounts,
    this._readTrackDays,
    this._buildJson,
    this._saveFile,
    this._pickFile,
    this._parseBackup,
    this._applySelectedBackup,
  ) : super(const BackupState()) {
    refreshCountsCommand = Command0<void>(_refreshCounts);
    exportCommand = Command1<BackupExportOutcome, bool>(_export);
    pickFileCommand = Command0<BackupPickOutcome>(_pick);
    importCommand = Command0<BackupImportOutcome>(_doImport);
    cloudUploadCommand = Command1<String, String>(_cloudUpload);
    fetchCloudBackupsCommand =
        Command0<List<Map<String, dynamic>>>(_fetchCloudBackups);
    downloadCloudBackupCommand = Command1<String, String>(_downloadCloudBackup);

    _sync.addListener(_syncState);
    exportCommand.addListener(_syncState);
    pickFileCommand.addListener(_syncState);
    importCommand.addListener(_syncState);
    cloudUploadCommand.addListener(_syncState);
    fetchCloudBackupsCommand.addListener(_syncState);
    downloadCloudBackupCommand.addListener(_syncState);

    _syncState();
    unawaited(refreshCountsCommand.execute());
  }

  final BackupRepository _repo;
  final CloudSyncRepository _sync;
  final BackupSnapshotReader? _readCounts;
  final BackupTrackDaysCounter? _readTrackDays;
  final BackupJsonBuilder? _buildJson;
  final BackupFileSaver? _saveFile;
  final BackupFilePicker? _pickFile;
  final BackupParser? _parseBackup;
  final BackupApplier? _applySelectedBackup;

  late final Command0<void> refreshCountsCommand;
  late final Command1<BackupExportOutcome, bool> exportCommand;
  late final Command0<BackupPickOutcome> pickFileCommand;
  late final Command0<BackupImportOutcome> importCommand;
  late final Command1<String, String> cloudUploadCommand;
  late final Command0<List<Map<String, dynamic>>> fetchCloudBackupsCommand;
  late final Command1<String, String> downloadCloudBackupCommand;

  final Set<BackupCategory> _expCats = kBackupGroups.map((g) => g.id).toSet();
  final Set<BackupCategory> _impCats = <BackupCategory>{};
  String? _lastPath;
  bool _withThemeImages = true;
  int _trackDayCount = 0;
  Map<BackupCategory, int> _counts = const <BackupCategory, int>{};
  BackupData? _data;
  String _dataName = '';
  bool _parsing = false;
  int _parseSeq = 0;
  bool _disposed = false;

  void _syncState() {
    if (_disposed) return;
    final next = BackupState(
      expCats: Set<BackupCategory>.unmodifiable(_expCats),
      impCats: Set<BackupCategory>.unmodifiable(_impCats),
      busy: exportCommand.running ||
          pickFileCommand.running ||
          importCommand.running ||
          cloudUploadCommand.running ||
          fetchCloudBackupsCommand.running ||
          downloadCloudBackupCommand.running ||
          _parsing,
      lastPath: _lastPath,
      withThemeImages: _withThemeImages,
      trackDayCount: _trackDayCount,
      counts: Map<BackupCategory, int>.unmodifiable(_counts),
      data: _data,
      dataName: _dataName,
      syncReady: _sync.syncReady,
    );
    if (next == state) return;
    state = next;
  }

  void toggleExportCategory(BackupCategory cat, bool selected) {
    if (selected) {
      _expCats.add(cat);
    } else {
      _expCats.remove(cat);
    }
    _syncState();
  }

  void toggleSelectAllExport() {
    if (_expCats.length == kBackupGroups.length) {
      _expCats.clear();
    } else {
      _expCats
        ..clear()
        ..addAll(kBackupGroups.map((g) => g.id));
    }
    _syncState();
  }

  void setWithThemeImages(bool v) {
    if (_withThemeImages == v) return;
    _withThemeImages = v;
    _syncState();
  }

  void toggleImportCategory(BackupCategory cat, bool selected) {
    if (selected) {
      _impCats.add(cat);
    } else {
      _impCats.remove(cat);
    }
    _syncState();
  }

  Future<BackupErrorCode?> loadBackupContent(String name, String content) async {
    if (_disposed) return null;
    final parse = _parseBackup;
    if (parse == null) return BackupErrorCode.notBackup;
    final seq = ++_parseSeq;
    _parsing = true;
    _syncState();
    try {
      final parsed = await parse(content);
      if (_disposed || seq != _parseSeq) return null;
      _data = parsed;
      _dataName = name;
      _impCats
        ..clear()
        ..addAll(parsed.categories);
      return null;
    } on BackupException catch (e) {
      if (_disposed || seq != _parseSeq) return null;
      return e.code;
    } catch (_) {
      if (_disposed || seq != _parseSeq) return null;
      return BackupErrorCode.notBackup;
    } finally {
      if (!_disposed && seq == _parseSeq) {
        _parsing = false;
        _syncState();
      }
    }
  }

  Future<Result<void>> _refreshCounts() async {
    try {
      await _repo.persistNow();
      if (_disposed) return const Ok<void>(null);
      final cats = kBackupGroups.map((g) => g.id).toSet();
      final counts = _readCounts == null
          ? const <BackupCategory, int>{}
          : await _readCounts(cats);
      if (_disposed) return const Ok<void>(null);
      var days = 0;
      if (_readTrackDays != null) {
        try {
          days = await _readTrackDays();
        } catch (_) {
          days = 0;
        }
      }
      if (_disposed) return const Ok<void>(null);
      _counts = counts;
      _trackDayCount = days;
      _syncState();
    } catch (_) {
      return const Ok<void>(null);
    }
    return const Ok<void>(null);
  }

  Future<Result<BackupExportOutcome>> _export(bool toFile) async {
    String? json;
    String? path;
    try {
      await _repo.flushForBackup();
      if (_disposed) return const Ok(BackupExportOutcome(ok: false));
      if (_buildJson != null) {
        json = await _buildJson(
          _expCats.toSet(),
          withThemeImages: _withThemeImages,
          includeTrackDays: true,
        );
      }
      if (_disposed) return const Ok(BackupExportOutcome(ok: false));
      if (toFile && json != null && _saveFile != null) {
        path = await _saveFile(json);
      }
    } catch (_) {
      json = null;
      path = null;
    }
    if (_disposed) return const Ok(BackupExportOutcome(ok: false));
    _lastPath = path;
    _syncState();
    return Ok(BackupExportOutcome(
      ok: json != null && (!toFile || path != null),
      path: path,
      json: json,
    ));
  }

  Future<Result<BackupPickOutcome>> _pick() async {
    final picker = _pickFile;
    if (picker == null) {
      return const Ok(BackupPickOutcome(status: BackupPickStatus.readFailed));
    }
    BackupPickOutcome result;
    try {
      result = await picker();
    } catch (_) {
      result = const BackupPickOutcome(status: BackupPickStatus.readFailed);
    }
    if (_disposed) return Ok(result);
    _syncState();
    return Ok(result);
  }

  Future<Result<BackupImportOutcome>> _doImport() async {
    final data = _data;
    final apply = _applySelectedBackup;
    if (data == null || apply == null) {
      return const Ok(BackupImportOutcome());
    }
    final cats = _impCats.where((c) => data.groups.containsKey(c)).toSet();
    if (cats.isEmpty) {
      return const Ok(BackupImportOutcome());
    }
    BackupImportOutcome outcome = const BackupImportOutcome();
    try {
      outcome = await apply(data, cats);
      if (_disposed) return const Ok(BackupImportOutcome());
      final res = outcome.result;
      if (res != null && (res.applied > 0 || outcome.trackDays > 0)) {
        await _repo.reloadFromPrefs();
      }
    } catch (_) {
      outcome = const BackupImportOutcome();
    }
    if (_disposed) return const Ok(BackupImportOutcome());
    if (outcome.result != null) {
      await _refreshCounts();
      if (_disposed) return Ok(outcome);
      _data = null;
      _impCats.clear();
      _syncState();
    }
    return Ok(outcome);
  }

  Future<Result<String>> _cloudUpload(String platform) async {
    if (!_sync.syncReady || _expCats.isEmpty || _buildJson == null) {
      return const Ok<String>('error:precondition');
    }
    String? json;
    try {
      await _repo.flushForBackup();
      if (_disposed) return const Ok<String>('error:disposed');
      json = await _buildJson(
        _expCats.toSet(),
        withThemeImages: _withThemeImages,
        includeTrackDays: false,
      );
    } catch (_) {
      json = null;
    }
    if (_disposed) return const Ok<String>('error:disposed');
    if (json == null) {
      return const Ok<String>('error:export-failed');
    }
    final code = await _sync.syncUploadBackup(json, platform);
    if (_disposed) return const Ok<String>('error:disposed');
    _syncState();
    return Ok<String>(code);
  }

  Future<Result<List<Map<String, dynamic>>>> _fetchCloudBackups() async {
    if (!_sync.syncReady) return const Ok<List<Map<String, dynamic>>>(<Map<String, dynamic>>[]);
    var list = const <Map<String, dynamic>>[];
    try {
      list = await _sync.syncListBackups();
    } catch (_) {
      list = const <Map<String, dynamic>>[];
    }
    if (_disposed) return const Ok<List<Map<String, dynamic>>>(<Map<String, dynamic>>[]);
    _syncState();
    return Ok<List<Map<String, dynamic>>>(list);
  }

  Future<Result<String>> _downloadCloudBackup(String id) async {
    if (id.isEmpty) return const Ok<String>('');
    final text = await _sync.syncDownloadBackup(id);
    if (_disposed) return const Ok<String>('');
    _syncState();
    return Ok<String>(text);
  }

  @override
  void dispose() {
    _disposed = true;
    _parseSeq++;
    _sync.removeListener(_syncState);
    exportCommand.removeListener(_syncState);
    pickFileCommand.removeListener(_syncState);
    importCommand.removeListener(_syncState);
    cloudUploadCommand.removeListener(_syncState);
    fetchCloudBackupsCommand.removeListener(_syncState);
    downloadCloudBackupCommand.removeListener(_syncState);
    refreshCountsCommand.dispose();
    exportCommand.dispose();
    pickFileCommand.dispose();
    importCommand.dispose();
    cloudUploadCommand.dispose();
    fetchCloudBackupsCommand.dispose();
    downloadCloudBackupCommand.dispose();
    super.dispose();
  }
}
