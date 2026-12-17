import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/position_repository.dart';
import '../../../domain/result.dart';
import '../../../model/offline_region.dart';
import '../../../utils/map_math.dart' show GeoBounds;
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

enum OfflineStartResult { started, cacheDisabled, switchOff, busy }

bool _regionsEqual(List<OfflineRegion> a, List<OfflineRegion> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    final x = a[i];
    final y = b[i];
    if (x.id != y.id ||
        x.name != y.name ||
        x.status != y.status ||
        x.done != y.done ||
        x.total != y.total ||
        x.bytes != y.bytes ||
        x.failed != y.failed) {
      return false;
    }
  }
  return true;
}

int _regionsHash(List<OfflineRegion> regions) => Object.hashAll(
      regions.map(
        (r) => Object.hash(
          r.id,
          r.name,
          r.status,
          r.done,
          r.total,
          r.bytes,
          r.failed,
        ),
      ),
    );

class OfflineMapState {
  final bool tileCacheOn;
  final bool offlineOnly;
  final (int, int)? stats;
  final List<OfflineRegion> regions;
  final String? activeRegionId;
  final bool downloadPaused;
  final bool deleting;
  final int deleteDone;
  final int deleteTotal;

  const OfflineMapState({
    this.tileCacheOn = true,
    this.offlineOnly = false,
    this.stats,
    this.regions = const <OfflineRegion>[],
    this.activeRegionId,
    this.downloadPaused = false,
    this.deleting = false,
    this.deleteDone = 0,
    this.deleteTotal = 0,
  });

  bool get hasRegions => regions.isNotEmpty;

  bool get canClearCache => stats != null && stats!.$1 > 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OfflineMapState &&
          other.tileCacheOn == tileCacheOn &&
          other.offlineOnly == offlineOnly &&
          other.stats == stats &&
          _regionsEqual(other.regions, regions) &&
          other.activeRegionId == activeRegionId &&
          other.downloadPaused == downloadPaused &&
          other.deleting == deleting &&
          other.deleteDone == deleteDone &&
          other.deleteTotal == deleteTotal;

  @override
  int get hashCode => Object.hash(
        tileCacheOn,
        offlineOnly,
        stats,
        _regionsHash(regions),
        activeRegionId,
        downloadPaused,
        deleting,
        deleteDone,
        deleteTotal,
      );
}

class OfflineMapViewModel extends ViewModel<OfflineMapState> {
  OfflineMapViewModel({
    required this._settings,
    this._loadRegions,
    this._readRegions,
    this._addRegion,
    this._removeRegion,
    this._deleteRegionTiles,
    this._clearAllRegions,
    this._loadCacheStats,
    this._clearCache,
    this._isTileCacheAvailable,
    this._startDownload,
    this._pauseDownload,
    this._resumeDownload,
    this._cancelDownload,
    this._activeRegionId,
    this._isDownloadPaused,
    this._isDownloadBusy,
    this._storeChanges,
    this._downloadChanges,
  }) : super(const OfflineMapState()) {
    deleteKeepTilesCommand = Command1<void, OfflineRegion>(_deleteKeepTiles);
    deleteWithTilesCommand = Command1<void, OfflineRegion>(_deleteWithTiles);
    clearCacheCommand = Command0<void>(_clearAllCache);
    _settings.addListener(_sync);
    _storeChanges?.addListener(_sync);
    _downloadChanges?.addListener(_handleDownloadChanged);
    _sync();
    unawaited(_init());
  }

  final MapSettingsRepository _settings;
  final Future<void> Function()? _loadRegions;
  final List<OfflineRegion> Function()? _readRegions;
  final Future<void> Function(OfflineRegion region)? _addRegion;
  final Future<void> Function(String id)? _removeRegion;
  final Future<void> Function(
    OfflineRegion region,
    void Function(int done, int total) onProgress,
  )? _deleteRegionTiles;
  final Future<void> Function()? _clearAllRegions;
  final Future<(int, int)> Function()? _loadCacheStats;
  final Future<void> Function()? _clearCache;
  final bool Function()? _isTileCacheAvailable;
  final bool Function(OfflineRegion region)? _startDownload;
  final void Function()? _pauseDownload;
  final void Function()? _resumeDownload;
  final void Function()? _cancelDownload;
  final String? Function()? _activeRegionId;
  final bool Function()? _isDownloadPaused;
  final bool Function()? _isDownloadBusy;
  final Listenable? _storeChanges;
  final Listenable? _downloadChanges;

  late final Command1<void, OfflineRegion> deleteKeepTilesCommand;
  late final Command1<void, OfflineRegion> deleteWithTilesCommand;
  late final Command0<void> clearCacheCommand;

  (int, int)? _stats;
  bool _deleting = false;
  int _deleteDone = 0;
  int _deleteTotal = 0;
  bool _disposed = false;

  Future<void> _init() async {
    final loader = _loadRegions;
    if (loader != null) {
      await loader();
      if (_disposed) return;
      _sync();
    }
    await refreshStats();
  }

  void _handleDownloadChanged() {
    if (_disposed) return;
    _sync();
    if (_isDownloadBusy?.call() == false) {
      unawaited(refreshStats());
    }
  }

  void _sync() {
    if (_disposed) return;
    final next = OfflineMapState(
      tileCacheOn: _settings.tileCacheOn,
      offlineOnly: _settings.offlineOnly,
      stats: _stats,
      regions: List<OfflineRegion>.unmodifiable(
        _readRegions?.call() ?? const <OfflineRegion>[],
      ),
      activeRegionId: _activeRegionId?.call(),
      downloadPaused: _isDownloadPaused?.call() ?? false,
      deleting: _deleting,
      deleteDone: _deleteDone,
      deleteTotal: _deleteTotal,
    );
    if (next == state) return;
    state = next;
  }

  Future<void> refreshStats() async {
    final loader = _loadCacheStats;
    if (loader == null || _disposed) return;
    final stats = await loader();
    if (_disposed) return;
    _stats = stats;
    _sync();
  }

  void setTileCacheOn(bool value) {
    if (_disposed) return;
    _settings.setTileCacheOn(value);
    _sync();
    unawaited(refreshStats());
  }

  void setOfflineOnly(bool value) {
    if (_disposed) return;
    _settings.setOfflineOnly(value);
    _sync();
  }

  bool isTileCacheAvailable() => _isTileCacheAvailable?.call() ?? true;

  OfflineStartResult startRegionDownload(OfflineRegion region) {
    if (_disposed) return OfflineStartResult.busy;
    if (!isTileCacheAvailable()) return OfflineStartResult.cacheDisabled;
    if (!_settings.tileCacheOn) return OfflineStartResult.switchOff;
    final starter = _startDownload;
    if (starter != null && !starter(region)) {
      return OfflineStartResult.busy;
    }
    _sync();
    return OfflineStartResult.started;
  }

  Future<OfflineStartResult> addAndStartRegion(OfflineRegion region) async {
    if (_disposed) return OfflineStartResult.busy;
    final adder = _addRegion;
    if (adder != null) {
      await adder(region);
      if (_disposed) return OfflineStartResult.busy;
    }
    return startRegionDownload(region);
  }

  void pauseDownload() {
    if (_disposed) return;
    _pauseDownload?.call();
    _sync();
  }

  void resumeDownload() {
    if (_disposed) return;
    _resumeDownload?.call();
    _sync();
  }

  void cancelDownload() {
    if (_disposed) return;
    _cancelDownload?.call();
    _sync();
  }

  Future<Result<void>> _deleteKeepTiles(OfflineRegion region) async {
    final remover = _removeRegion;
    if (remover != null) {
      await remover(region.id);
    }
    if (_disposed) return const Ok<void>(null);
    await refreshStats();
    return const Ok<void>(null);
  }

  Future<Result<void>> _deleteWithTiles(OfflineRegion region) async {
    _deleting = true;
    _deleteDone = 0;
    _deleteTotal = region.tileCount;
    _sync();
    final tileDeleter = _deleteRegionTiles;
    if (tileDeleter != null) {
      await tileDeleter(region, (done, total) {
        if (_disposed) return;
        _deleteDone = done;
        _sync();
      });
    }
    if (_disposed) return const Ok<void>(null);
    final remover = _removeRegion;
    if (remover != null) {
      await remover(region.id);
    }
    if (_disposed) return const Ok<void>(null);
    _deleting = false;
    _sync();
    await refreshStats();
    return const Ok<void>(null);
  }

  Future<Result<void>> _clearAllCache() async {
    final cacheClearer = _clearCache;
    if (cacheClearer != null) {
      await cacheClearer();
    }
    if (_disposed) return const Ok<void>(null);
    final regionsClearer = _clearAllRegions;
    if (regionsClearer != null) {
      await regionsClearer();
    }
    if (_disposed) return const Ok<void>(null);
    await refreshStats();
    return const Ok<void>(null);
  }

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(_sync);
    _storeChanges?.removeListener(_sync);
    _downloadChanges?.removeListener(_handleDownloadChanged);
    deleteKeepTilesCommand.dispose();
    deleteWithTilesCommand.dispose();
    clearCacheCommand.dispose();
    super.dispose();
  }
}

class OfflineRegionPickerState {
  final String mapType;
  final bool tileCacheOn;
  final bool offlineOnly;
  final bool myHasFix;
  final double? myLat;
  final double? myLng;
  final bool tileCacheAvailable;
  final String selectedMapType;
  final int minZoom;
  final int maxZoom;
  final GeoBounds? bounds;
  final int tileCount;
  final int maxOfflineTiles;

  const OfflineRegionPickerState({
    this.mapType = 'gaode',
    this.tileCacheOn = true,
    this.offlineOnly = false,
    this.myHasFix = false,
    this.myLat,
    this.myLng,
    this.tileCacheAvailable = true,
    this.selectedMapType = 'gaode',
    this.minZoom = 8,
    this.maxZoom = 16,
    this.bounds,
    this.tileCount = 0,
    this.maxOfflineTiles = 200000,
  });

  bool get tooManyTiles => tileCount > maxOfflineTiles;

  bool get canStart =>
      bounds != null &&
      bounds!.isValid &&
      !tooManyTiles &&
      tileCount > 0 &&
      tileCacheAvailable &&
      tileCacheOn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OfflineRegionPickerState &&
          other.mapType == mapType &&
          other.tileCacheOn == tileCacheOn &&
          other.offlineOnly == offlineOnly &&
          other.myHasFix == myHasFix &&
          other.myLat == myLat &&
          other.myLng == myLng &&
          other.tileCacheAvailable == tileCacheAvailable &&
          other.selectedMapType == selectedMapType &&
          other.minZoom == minZoom &&
          other.maxZoom == maxZoom &&
          other.bounds == bounds &&
          other.tileCount == tileCount &&
          other.maxOfflineTiles == maxOfflineTiles;

  @override
  int get hashCode => Object.hash(
        mapType,
        tileCacheOn,
        offlineOnly,
        myHasFix,
        myLat,
        myLng,
        tileCacheAvailable,
        selectedMapType,
        minZoom,
        maxZoom,
        bounds,
        tileCount,
        maxOfflineTiles,
      );
}

class OfflineRegionPickerViewModel extends ViewModel<OfflineRegionPickerState> {
  OfflineRegionPickerViewModel({
    required this._settings,
    required this._position,
    this._isTileCacheAvailable,
    this._generateRegionId,
    this._maxOfflineTiles = 200000,
    String? initialSelectedMapType,
  }) : super(
          OfflineRegionPickerState(
            selectedMapType: initialSelectedMapType ?? _settings.mapType,
            maxOfflineTiles: _maxOfflineTiles,
          ),
        ) {
    _selectedMapType = initialSelectedMapType ?? _settings.mapType;
    _settings.addListener(_sync);
    _sync();
  }

  final MapSettingsRepository _settings;
  final PositionRepository _position;
  final bool Function()? _isTileCacheAvailable;
  final String Function()? _generateRegionId;
  final int _maxOfflineTiles;

  String _selectedMapType = 'gaode';
  int _minZoom = 8;
  int _maxZoom = 16;
  GeoBounds? _bounds;
  int _tileCount = 0;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = OfflineRegionPickerState(
      mapType: _settings.mapType,
      tileCacheOn: _settings.tileCacheOn,
      offlineOnly: _settings.offlineOnly,
      myHasFix: _position.myHasFix,
      myLat: _position.myLat,
      myLng: _position.myLng,
      tileCacheAvailable: _isTileCacheAvailable?.call() ?? true,
      selectedMapType: _selectedMapType,
      minZoom: _minZoom,
      maxZoom: _maxZoom,
      bounds: _bounds,
      tileCount: _tileCount,
      maxOfflineTiles: _maxOfflineTiles,
    );
    if (next == state) return;
    state = next;
  }

  void setSelectedMapType(String mapType) {
    if (_disposed) return;
    _selectedMapType = mapType;
    _sync();
  }

  void setZoomRange(int minZoom, int maxZoom) {
    if (_disposed) return;
    _minZoom = minZoom;
    _maxZoom = maxZoom;
    _sync();
  }

  void updateViewport({
    required GeoBounds? bounds,
    required int tileCount,
  }) {
    if (_disposed) return;
    _bounds = bounds;
    _tileCount = tileCount;
    _sync();
  }

  OfflineRegion? buildRegion(String rawName) {
    final bounds = _bounds;
    if (_disposed || bounds == null || !bounds.isValid) return null;
    final name = rawName.trim();
    final id = _generateRegionId?.call() ??
        DateTime.now().microsecondsSinceEpoch.toString();
    return OfflineRegion(
      id: id,
      name: name.isEmpty ? DateTime.now().toString().substring(0, 10) : name,
      mapType: _selectedMapType,
      bounds: bounds,
      minZoom: _minZoom,
      maxZoom: _maxZoom,
      status: OfflineStatus.pending,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(_sync);
    super.dispose();
  }
}
