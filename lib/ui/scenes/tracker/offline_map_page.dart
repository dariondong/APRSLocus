import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/cache/tile_cache.dart';
import '../../../data/sources/offline_map_store.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../domain/repositories/position_repository.dart';
import '../../../model/offline_region.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import '../map/tile_map.dart';
import 'offline_map_view_model.dart';

OfflineMapViewModel _createOfflineMapViewModel(BuildContext ctx) {
  final store = OfflineMapStore.instance;
  final dl = OfflineDownloader.instance;
  return OfflineMapViewModel(
    settings: ctx.read<MapSettingsRepository>(),
    loadRegions: () => store.load(),
    readRegions: () => store.regions,
    addRegion: store.add,
    removeRegion: store.remove,
    deleteRegionTiles: (r, onProgress) =>
        dl.deleteTiles(r, onProgress: onProgress),
    clearAllRegions: () async {
      for (final r in store.regions) {
        r.done = 0;
        r.bytes = 0;
        r.status = OfflineStatus.pending;
      }
      await store.save();
      store.touch();
    },
    loadCacheStats: TileCache.stats,
    clearCache: () async {
      await TileCache.clear();
      TileMem.clear();
    },
    isTileCacheAvailable: () => TileCache.available,
    startDownload: dl.start,
    pauseDownload: dl.pause,
    resumeDownload: dl.resume,
    cancelDownload: dl.cancel,
    activeRegionId: () => dl.active?.id,
    isDownloadPaused: () => dl.paused,
    isDownloadBusy: () => dl.busy,
    storeChanges: store,
    downloadChanges: dl,
  );
}

class OfflineMapPage extends StatelessWidget {
  final OfflineMapViewModel? viewModel;

  const OfflineMapPage({
    super.key,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<OfflineMapViewModel>.value(
        value: vm,
        child: const _OfflineMapView(),
      );
    }
    return ChangeNotifierProvider<OfflineMapViewModel>(
      create: _createOfflineMapViewModel,
      child: const _OfflineMapView(),
    );
  }
}

class _OfflineMapView extends StatelessWidget {
  const _OfflineMapView();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<OfflineMapViewModel>();
    final state = context.watch<OfflineMapViewModel>().state;
    return SettingsPageShell(
      guideId: 'offlineMap',
      title: s.offlineMap,
      subtitle: s.offlineMapDesc,
      icon: Icons.download_for_offline_rounded,
      color: C.blue,
      body: Column(children: [
        _cacheCard(context, vm, state, s),
        const SizedBox(height: 16),
        _regionsCard(context, vm, state, s),
        const SizedBox(height: 16),
        SettingsHint(s.offlineMapFooter, color: C.grey),
      ]),
    );
  }

  Widget _cacheCard(
    BuildContext context,
    OfflineMapViewModel vm,
    OfflineMapState state,
    S s,
  ) {
    final stats = state.stats;
    final text = stats == null
        ? s.offlineLoading
        : '${s.offlineTilesDownloaded('${stats.$1}')} · ${formatBytes(stats.$2)}';
    return SettingsSectionCard(
      title: s.offlineCacheUsage,
      subtitle: s.offlineCacheUsageDesc,
      icon: Icons.sd_storage_rounded,
      color: C.purple,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(text, style: ts(12, c: C.slate)),
              ),
              if (state.deleting)
                Text(
                  s.offlineDeletingTiles(
                    '${state.deleteDone}',
                    '${state.deleteTotal}',
                  ),
                  style: ts(11, c: C.orange, w: FontWeight.w600),
                )
              else
                GestureDetector(
                  onTap: !state.canClearCache
                      ? null
                      : () => _confirmClearCache(context, vm, s),
                  child: Text(
                    s.offlineClearCache,
                    style: ts(
                      12,
                      c: !state.canClearCache ? C.grey : C.red,
                      w: FontWeight.w600,
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 12),
            SettingsSwitch(
              s.offlineCacheSwitch,
              value: state.tileCacheOn,
              color: C.blue,
              onChanged: vm.setTileCacheOn,
            ),
            SettingsHint(s.offlineCacheSwitchDesc, color: C.grey),
            SettingsSwitch(
              s.offlineOnlySwitch,
              value: state.offlineOnly,
              color: C.orange,
              onChanged: vm.setOfflineOnly,
            ),
          ]),
        ),
      ],
    );
  }

  Widget _regionsCard(
    BuildContext context,
    OfflineMapViewModel vm,
    OfflineMapState state,
    S s,
  ) {
    final regions = state.regions;
    return SettingsSectionCard(
      title: s.offlineRegions,
      subtitle: s.offlineRegionsDesc,
      icon: Icons.map_rounded,
      color: C.blue,
      trailing: GestureDetector(
        onTap: () => _openPicker(context, vm, s),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: C.blueBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.add_rounded, size: 14, color: C.blue),
            const SizedBox(width: 3),
            Text(s.offlineNew, style: ts(11, c: C.blue, w: FontWeight.w700)),
          ]),
        ),
      ),
      children: [
        if (regions.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Icon(Icons.public_off_rounded, size: 30, color: C.greyLight),
              const SizedBox(height: 8),
              Text(s.offlineNoRegions, style: ts(13, c: C.slate, w: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(s.offlineNoRegionsHint,
                  style: ts(11, c: C.grey, h: 1.4), textAlign: TextAlign.center),
            ]),
          )
        else
          for (final r in regions) _regionTile(context, vm, state, s, r),
      ],
    );
  }

  Widget _regionTile(
    BuildContext context,
    OfflineMapViewModel vm,
    OfflineMapState state,
    S s,
    OfflineRegion r,
  ) {
    final active = state.activeRegionId == r.id;
    final status = active
        ? (state.downloadPaused ? OfflineStatus.paused : OfflineStatus.running)
        : r.status;
    final color = switch (status) {
      OfflineStatus.pending => C.grey,
      OfflineStatus.running => C.blue,
      OfflineStatus.paused => C.yellow,
      OfflineStatus.done => C.green,
      OfflineStatus.canceled => C.slate,
      OfflineStatus.failed => C.red,
    };
    final statusText = switch (status) {
      OfflineStatus.pending => s.offlineStatusPending,
      OfflineStatus.running => s.offlineStatusRunning,
      OfflineStatus.paused => s.offlineStatusPaused,
      OfflineStatus.done => s.offlineStatusDone,
      OfflineStatus.canceled => s.offlineStatusCanceled,
      OfflineStatus.failed => s.offlineStatusFailed,
    };
    final showBar = status == OfflineStatus.running ||
        status == OfflineStatus.paused ||
        (status == OfflineStatus.done && r.total > 0);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: C.border, width: 0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(r.name,
                style: ts(13, w: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(statusText, style: ts(10, c: color, w: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 5),
        Text(
          '${r.type.label} · ${s.offlineZoomLevels('${r.minZoom}', '${r.maxZoom}')}'
          ' · ${formatBytes(r.sizeBytes)}',
          style: ts(11, c: C.slate),
        ),
        const SizedBox(height: 2),
        Text(r.bounds.describe(),
            style: ts(10, c: C.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
        if (showBar) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: r.progress,
              minHeight: 5,
              backgroundColor: C.greyBg,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: 4),
          Row(children: [
            Text(
              r.total > 0
                  ? s.offlineTileProgress('${r.done}', '${r.total}')
                  : s.offlineTilesDownloaded('${r.done}'),
              style: ts(10, c: C.slate),
            ),
            if (r.failed > 0) ...[
              const SizedBox(width: 8),
              Text(s.offlineFailedCount('${r.failed}'),
                  style: ts(10, c: C.orange)),
            ],
            const Spacer(),
            if (active && !state.downloadPaused)
              _action(s.offlinePause, Icons.pause_rounded, C.yellow,
                  vm.pauseDownload),
            if (active && state.downloadPaused)
              _action(s.offlineResume, Icons.play_arrow_rounded, C.blue,
                  vm.resumeDownload),
            if (!active && r.status.resumable)
              _action(s.offlineResume, Icons.download_rounded, C.blue,
                  () => _start(context, vm, r)),
            if (active)
              _action(s.offlineCancelDownload, Icons.close_rounded, C.orange,
                  vm.cancelDownload)
            else
              _action(s.delete, Icons.delete_outline_rounded, C.red,
                  () => _confirmDelete(context, vm, s, r)),
          ]),
        ] else ...[
          const SizedBox(height: 6),
          Row(children: [
            Text(s.offlineTilesDownloaded('${r.done}'), style: ts(10, c: C.slate)),
            const Spacer(),
            if (r.status.resumable)
              _action(s.offlineResume, Icons.download_rounded, C.blue,
                  () => _start(context, vm, r)),
            _action(s.delete, Icons.delete_outline_rounded, C.red,
                () => _confirmDelete(context, vm, s, r)),
          ]),
        ],
      ]),
    );
  }

  Widget _action(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 3),
          Text(label, style: ts(11, c: color, w: FontWeight.w600)),
        ]),
      ),
    );
  }

  void _start(BuildContext context, OfflineMapViewModel vm, OfflineRegion r) {
    final s = S.of(context);
    _handleStartResult(context, s, vm.startRegionDownload(r));
  }

  void _handleStartResult(
    BuildContext context,
    S s,
    OfflineStartResult result,
  ) {
    switch (result) {
      case OfflineStartResult.started:
        return;
      case OfflineStartResult.cacheDisabled:
        _snack(context, s.offlineCacheDisabled);
        return;
      case OfflineStartResult.switchOff:
        _snack(context, s.offlineSwitchFirst);
        return;
      case OfflineStartResult.busy:
        _snack(context, s.offlineDownloadBusy);
        return;
    }
  }

  Future<void> _openPicker(
    BuildContext context,
    OfflineMapViewModel vm,
    S s,
  ) async {
    if (!vm.isTileCacheAvailable()) {
      _snack(context, s.offlineCacheDisabled);
      return;
    }
    final r = await Navigator.push<OfflineRegion>(
      context,
      MaterialPageRoute(builder: (_) => const OfflineRegionPickerPage()),
    );
    if (r == null || !context.mounted) return;
    final res = await vm.addAndStartRegion(r);
    if (!context.mounted) return;
    _handleStartResult(context, s, res);
  }

  void _confirmDelete(
    BuildContext context,
    OfflineMapViewModel vm,
    S s,
    OfflineRegion r,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 16,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16)),
          ),
          child: SafeArea(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                child: Text(s.offlineDeleteRegionConfirm(r.name),
                    style: ts(13, w: FontWeight.w700), textAlign: TextAlign.center),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Text(s.offlineDeleteTileCount('${r.tileCount}'),
                    style: ts(11, c: C.grey)),
              ),
              ListTile(
                leading: Icon(Icons.link_off_rounded, color: C.slate),
                title: Text(s.offlineDeleteKeepTiles, style: ts(13)),
                onTap: () async {
                  Navigator.pop(ctx);
                  await vm.deleteKeepTilesCommand.execute(r);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete_forever_rounded, color: C.red),
                title: Text(s.offlineDeleteWithTiles,
                    style: ts(13, c: C.red, w: FontWeight.w600)),
                onTap: () async {
                  Navigator.pop(ctx);
                  await vm.deleteWithTilesCommand.execute(r);
                },
              ),
              ListTile(
                leading: Icon(Icons.close_rounded, color: C.grey),
                title: Text(s.cancel, style: ts(13)),
                onTap: () => Navigator.pop(ctx),
              ),
              const SizedBox(height: 6),
            ]),
          ),
        ),
      ),
    );
  }

  void _confirmClearCache(
    BuildContext context,
    OfflineMapViewModel vm,
    S s,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.offlineClearCacheConfirm, style: ts(16, w: FontWeight.w700)),
        content: Text(s.offlineClearCacheConfirmBody, style: ts(12, c: C.slate, h: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await vm.clearCacheCommand.execute();
            },
            child: Text(s.offlineClearCache, style: TextStyle(color: C.red)),
          ),
        ],
      ),
    );
  }

  void _snack(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }
}

class OfflineRegionPickerPage extends StatelessWidget {
  final OfflineRegionPickerViewModel? viewModel;

  const OfflineRegionPickerPage({
    super.key,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<OfflineRegionPickerViewModel>.value(
        value: vm,
        child: const _OfflineRegionPickerView(),
      );
    }
    return ChangeNotifierProvider<OfflineRegionPickerViewModel>(
      create: (ctx) {
        final settings = ctx.read<MapSettingsRepository>();
        var t = mapTypeByName(settings.mapType);
        if (!t.canDownloadOffline) t = MapType.gaode;
        return OfflineRegionPickerViewModel(
          settings: settings,
          position: ctx.read<PositionRepository>(),
          isTileCacheAvailable: () => TileCache.available,
          generateRegionId: newOfflineRegionId,
          maxOfflineTiles: kMaxOfflineTiles,
          initialSelectedMapType: t.name,
        );
      },
      child: const _OfflineRegionPickerView(),
    );
  }
}

class _OfflineRegionPickerView extends StatefulWidget {
  const _OfflineRegionPickerView();

  @override
  State<_OfflineRegionPickerView> createState() =>
      _OfflineRegionPickerViewState();
}

class _OfflineRegionPickerViewState extends State<_OfflineRegionPickerView> {
  double _zoom = 12;
  Offset _pan = Offset.zero;
  late double _centerLat;
  late double _centerLng;
  late final TextEditingController _name;
  Size _viewSize = Size.zero;

  @override
  void initState() {
    super.initState();
    final st = context.read<OfflineRegionPickerViewModel>().state;
    _centerLat = st.myHasFix && st.myLat != null ? st.myLat! : 39.9042;
    _centerLng = st.myHasFix && st.myLng != null ? st.myLng! : 116.4074;
    _zoom = st.myHasFix ? 12 : 11;
    _name = TextEditingController(text: DateTime.now().toString().substring(0, 10));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  MapType _typeOf(OfflineRegionPickerState state) {
    final t = mapTypeByName(state.selectedMapType);
    return t.canDownloadOffline ? t : MapType.gaode;
  }

  void _recompute(
    OfflineRegionPickerViewModel vm,
    Size size, {
    MapType? typeOverride,
    int? minZoomOverride,
    int? maxZoomOverride,
  }) {
    if (size.width <= 0 || size.height <= 0) return;
    _viewSize = size;
    final state = vm.state;
    final type = typeOverride ?? _typeOf(state);
    final proj = projectionFor(type);
    final gcj = isGcjMapType(type);
    final bounds = viewBounds(
      centerLat: _centerLat,
      centerLng: _centerLng,
      zoom: _zoom,
      pan: _pan,
      size: size,
      proj: proj,
      gcj: gcj,
    );
    final minZ = minZoomOverride ?? state.minZoom;
    final maxZ = maxZoomOverride ?? state.maxZoom;
    final tiles = countTilesIn(bounds, minZ, maxZ, proj);
    vm.updateViewport(bounds: bounds, tileCount: tiles);
  }

  void _panDelta(OfflineRegionPickerViewModel vm, Offset d) {
    setState(() => _pan += d);
    _recompute(vm, _viewSize);
  }

  void _setView(OfflineRegionPickerViewModel vm, double zoom, Offset pan) {
    setState(() {
      _zoom = zoom;
      _pan = pan;
    });
    _recompute(vm, _viewSize);
  }

  void _goMyLocation(OfflineRegionPickerViewModel vm) {
    final st = vm.state;
    if (!st.myHasFix || st.myLat == null || st.myLng == null) return;
    setState(() {
      _centerLat = st.myLat!;
      _centerLng = st.myLng!;
      _pan = Offset.zero;
      if (_zoom < 11) _zoom = 12;
    });
    _recompute(vm, _viewSize);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<OfflineRegionPickerViewModel>();
    final state = context.watch<OfflineRegionPickerViewModel>().state;
    final type = _typeOf(state);
    final bounds = state.bounds;
    final tiles = state.tileCount;
    final tooMany = state.tooManyTiles;
    final canStart = state.canStart;

    return Scaffold(
      backgroundColor: C.pageFill,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.slate),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(s.offlineNew, style: ts(16, w: FontWeight.w700)),
        ),
      ),
      body: Column(children: [
        Expanded(
          child: LayoutBuilder(builder: (ctx, cons) {
            final size = Size(cons.maxWidth, cons.maxHeight);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && (_viewSize != size || state.bounds == null)) {
                _recompute(vm, size);
              }
            });
            return Stack(children: [
              TileMapView(
                centerLat: _centerLat,
                centerLng: _centerLng,
                zoom: _zoom,
                pan: _pan,
                onPan: (d) => _panDelta(vm, d),
                onViewChanged: (z, p) => _setView(vm, z, p),
                onZoomRequest: (z, p) => _setView(vm, z, p),
                onTap: (_) {},
                minZoom: 2,
                maxZoom: 19,
                mapType: type,
                cacheEnabled: state.tileCacheOn,
                offlineOnly: state.offlineOnly,
              ),
              IgnorePointer(
                child: Container(
                  margin: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: C.blue.withValues(alpha: 0.55), width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              Positioned(
                left: 16, top: 16,
                child: _chip(s.offlineAreaHint, C.blue),
              ),
              if (state.offlineOnly)
                Positioned(
                  left: 16, right: 16, bottom: 12,
                  child: _chip(s.offlineOnlyWarn, C.orange),
                ),
              Positioned(
                right: 14, bottom: 14,
                child: GestureDetector(
                  onTap: () => _goMyLocation(vm),
                  child: MaterialSurface(
                    radius: 24,
                    blurSigma: C.chipBlur,
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: C.chipFill,
                        shape: BoxShape.circle,
                        border: Border.all(color: C.border),
                      ),
                      child: Icon(Icons.my_location_rounded,
                          size: 18, color: C.blue),
                    ),
                  ),
                ),
              ),
            ]);
          }),
        ),
        MaterialSurface(
          radius: 0,
          child: Container(
            decoration: BoxDecoration(
              color: C.surfaceFillStrong,
              border: Border(top: BorderSide(color: C.border, width: 0.6)),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(s.offlineName, style: ts(12, c: C.slate)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _name,
                        textAlign: TextAlign.right,
                        style: ts(13, w: FontWeight.w600),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: s.offlineNameHint,
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Divider(height: 1, color: C.border),
                  const SizedBox(height: 10),
                  Text(s.offlineSource, style: ts(12, c: C.slate)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final t in MapType.values.where((t) => t.canDownloadOffline))
                      GestureDetector(
                        onTap: () {
                          vm.setSelectedMapType(t.name);
                          _recompute(vm, _viewSize, typeOverride: t);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: type == t ? C.blue : C.bgSoft,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: type == t ? C.blue : C.border),
                          ),
                          child: Text(localizedMapTypeLabel(context, t.name),
                              style: ts(11,
                                  c: type == t ? Colors.white : C.slate,
                                  w: FontWeight.w600)),
                        ),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Text(s.offlineZoomLevels('${state.minZoom}', '${state.maxZoom}'),
                        style: ts(12, c: C.slate, w: FontWeight.w600)),
                    const Spacer(),
                    Text(
                      bounds == null
                          ? ''
                          : s.offlineEstimate(
                              '$tiles', formatBytes(tiles * kTileBytesEstimate)),
                      style: ts(11, c: tooMany ? C.red : C.grey),
                    ),
                  ]),
                  RangeSlider(
                    values: RangeValues(
                      state.minZoom.toDouble(),
                      state.maxZoom.toDouble(),
                    ),
                    min: 0,
                    max: 19,
                    divisions: 19,
                    labels: RangeLabels('${state.minZoom}', '${state.maxZoom}'),
                    activeColor: C.blue,
                    onChanged: (v) {
                      final minZ = v.start.round();
                      final maxZ = v.end.round();
                      vm.setZoomRange(minZ, maxZ);
                      _recompute(
                        vm,
                        _viewSize,
                        minZoomOverride: minZ,
                        maxZoomOverride: maxZ,
                      );
                    },
                  ),
                  if (tooMany)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SettingsHint(s.offlineTooManyTiles('$tiles'),
                          color: C.red, icon: Icons.warning_amber_rounded),
                    ),
                  if (state.offlineOnly)
                    SettingsHint(s.offlineOnlyWarn, color: C.orange),
                  if (!state.tileCacheAvailable)
                    SettingsHint(s.offlineCacheDisabled, color: C.red),
                  if (state.tileCacheAvailable && !state.tileCacheOn)
                    SettingsHint(s.offlineSwitchFirst, color: C.orange),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: canStart ? () => _start(vm) : null,
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: Text(s.offlineStartDownload,
                          style: ts(13, w: FontWeight.w700)),
                      style: FilledButton.styleFrom(
                        backgroundColor: C.blue,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _chip(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: ts(11, c: Colors.white, w: FontWeight.w600)),
      );

  void _start(OfflineRegionPickerViewModel vm) {
    final region = vm.buildRegion(_name.text);
    if (region == null) return;
    Navigator.pop(context, region);
  }
}
