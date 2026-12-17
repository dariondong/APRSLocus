import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/platform/backup_io.dart' if (dart.library.html) '../../../data/platform/backup_io_web.dart' as backup_io;
import '../../../data/sources/track_log_store.dart';
import '../../../domain/export/gpx_codec.dart';
import '../../../domain/repositories/map_settings_repository.dart';
import '../../../model/track_log.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'track_day_page.dart';
import 'track_history_view_model.dart';
import 'track_overlay_page.dart';

class TrackHistoryPage extends StatelessWidget {
  final TrackHistoryViewModel? viewModel;

  const TrackHistoryPage({
    super.key,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<TrackHistoryViewModel>.value(
        value: vm,
        child: const _TrackHistoryView(),
      );
    }
    return ChangeNotifierProvider<TrackHistoryViewModel>(
      create: (ctx) => TrackHistoryViewModel(
        settings: ctx.read<MapSettingsRepository>(),
        loadDays: TrackLogStore.instance.loadAll,
        deleteDay: TrackLogStore.instance.deleteDay,
        clearAll: TrackLogStore.instance.clearAll,
      ),
      child: const _TrackHistoryView(),
    );
  }
}

class _TrackHistoryView extends StatelessWidget {
  const _TrackHistoryView();

  void _openDay(BuildContext context, DayTrack d) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TrackDayPage(day: d),
      ),
    );
  }

  void _openOverlay(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const TrackOverlayPage(),
      ),
    );
  }

  Future<void> _confirmDeleteDay(
    BuildContext context,
    TrackHistoryViewModel vm,
    DayTrack d,
  ) async {
    final s = S.of(context);
    final label = dayLabelText(context, d.day);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => MaterialSurface(
        radius: 16,
        child: AlertDialog(
          backgroundColor: C.sheetFill,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(s.historyClearDay, style: ts(16, w: FontWeight.w700)),
          content: Text(
            '$label · ${fmtKm(d.distanceKm)}',
            style: ts(13, c: C.slate),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.cancel, style: ts(13, c: C.grey)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.delete, style: ts(13)),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    await vm.deleteDayCommand.execute(d.day);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.of(context).historyCleared)));
  }

  Future<String?> _pickGpxRange(BuildContext context) {
    final s = S.of(context);
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 2),
                child: Text(s.gpxRangeTitle, style: ts(16, w: FontWeight.w800)),
              ),
              _rangeRow(sheetCtx, '1', s.gpxRangeToday),
              _rangeRow(sheetCtx, '7', s.gpxRangeWeek),
              _rangeRow(sheetCtx, '30', s.gpxRangeMonth),
              _rangeRow(sheetCtx, '365', s.gpxRangeYear),
              _rangeRow(sheetCtx, 'custom', s.gpxRangeCustom),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rangeRow(BuildContext ctx, String value, String label) =>
      GestureDetector(
        onTap: () => Navigator.pop(ctx, value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Expanded(child: Text(label, style: ts(14))),
              Icon(Icons.chevron_right_rounded, size: 18, color: C.grey),
            ],
          ),
        ),
      );

  Future<void> _exportGpx(
    BuildContext context,
    TrackHistoryViewModel vm,
  ) async {
    if (vm.state.isEmpty) return;
    final picked = await _pickGpxRange(context);
    if (picked == null || !context.mounted) return;

    final today = DateTime.now();
    var fromDay = TrackLogStore.dayKey(today);
    var toDay = fromDay;
    if (picked == 'custom') {
      final first = DateTime(today.year - 5, today.month, today.day);
      final range = await showDateRangePicker(
        context: context,
        firstDate: first,
        lastDate: today,
        initialDateRange: DateTimeRange(
          start: today.subtract(const Duration(days: 6)),
          end: today,
        ),
        helpText: S.of(context).gpxRangeTitle,
      );
      if (range == null || !context.mounted) return;
      fromDay = TrackLogStore.dayKey(range.start);
      toDay = TrackLogStore.dayKey(range.end);
    } else {
      final back = int.tryParse(picked) ?? 1;
      fromDay = TrackLogStore.dayKey(
        today.subtract(Duration(days: back - 1)),
      );
    }

    final days = vm.daysInRange(fromDay, toDay);
    var points = 0;
    for (final d in days) {
      points += d.count;
    }
    if (days.isEmpty || points == 0) {
      final loc = S.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.gpxRangeEmpty)),
      );
      return;
    }

    final name = Gpx.fileName(fromDay, toDay);
    final xml = Gpx.encode(days);
    final path = await backup_io.saveBackupFile(
      name,
      xml,
      mimeType: 'application/gpx+xml',
    );
    if (!context.mounted) return;
    final loc = S.of(context);
    final nDays = days.length.toString();
    final nPoints = points.toString();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          path == null
              ? loc.gpxExportFailed
              : '${loc.gpxExported(nDays, nPoints)}\n${loc.gpxSavedTo(path)}',
        ),
        action: backup_io.shareToSystemSupported
            ? SnackBarAction(
                label: loc.shareToSystem,
                onPressed: () => backup_io.shareTextFile(
                  name,
                  xml,
                  mimeType: 'application/gpx+xml',
                ),
              )
            : null,
      ),
    );
  }

  Future<void> _confirmClearAll(
    BuildContext context,
    TrackHistoryViewModel vm,
  ) async {
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => MaterialSurface(
        radius: 16,
        child: AlertDialog(
          backgroundColor: C.sheetFill,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(s.historyClearAll, style: ts(16, w: FontWeight.w700)),
          content: Text(s.historyClearAllConfirm,
              style: ts(13, c: C.slate, h: 1.6)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(s.cancel, style: ts(13, c: C.grey)),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: C.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(s.clear, style: ts(13)),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    await vm.clearAllCommand.execute();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.of(context).historyClearedAll)));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<TrackHistoryViewModel>();
    final state = context.watch<TrackHistoryViewModel>().state;
    return SettingsPageShell(
      guideId: 'trackHistory',
      title: S.of(context).historyTracks,
      subtitle: S.of(context).historyTracksDesc,
      icon: Icons.route_rounded,
      color: C.green,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _recordCard(context, vm, state),
          const SizedBox(height: 10),
          if (state.loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (state.isEmpty)
            _emptyCard(context, state)
          else ...[
            _summaryCard(context, state),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _exportGpx(context, vm),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: C.green,
                      side: BorderSide(color: C.green.withValues(alpha: 0.4)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      textStyle: ts(13, w: FontWeight.w700),
                    ),
                    icon: const Icon(Icons.file_download_outlined, size: 17),
                    label: Text(S.of(context).historyExportGpx),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openOverlay(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: C.blue,
                      side: BorderSide(color: C.blue.withValues(alpha: 0.4)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      textStyle: ts(13, w: FontWeight.w700),
                    ),
                    icon: const Icon(Icons.layers_rounded, size: 17),
                    label: Text(S.of(context).historyOverlay),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.touch_app_rounded, size: 13, color: C.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    S.of(context).historyTapDay,
                    style: ts(10, c: C.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final d in state.days) ...[
              _dayCard(context, vm, d),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: () => _confirmClearAll(context, vm),
              style: OutlinedButton.styleFrom(
                foregroundColor: C.red,
                side: BorderSide(color: C.red.withValues(alpha: 0.4)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                textStyle: ts(13, w: FontWeight.w700),
              ),
              icon: const Icon(Icons.delete_sweep_rounded, size: 17),
              label: Text(S.of(context).historyClearAll),
            ),
          ],
        ],
      ),
    );
  }

  Widget _emptyCard(BuildContext context, TrackHistoryState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: cardDeco(),
      child: Column(
        children: [
          Icon(Icons.route_rounded, size: 34, color: C.grey),
          const SizedBox(height: 10),
          Text(
            state.trackLogOn
                ? S.of(context).historyEmpty
                : S.of(context).historyEmptyOff,
            textAlign: TextAlign.center,
            style: ts(12, c: C.slate, h: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _recordCard(
    BuildContext context,
    TrackHistoryViewModel vm,
    TrackHistoryState state,
  ) {
    final s = S.of(context);
    return SettingsSectionCard(
      title: s.historyRecord,
      icon: Icons.fiber_manual_record_rounded,
      color: C.green,
      children: [
        SettingsSwitch(
          s.historyRecord,
          value: state.trackLogOn,
          color: C.green,
          onChanged: vm.setTrackLogOn,
        ),
      ],
    );
  }

  Widget _summaryCard(BuildContext context, TrackHistoryState state) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: cardDeco(),
      child: Row(
        children: [
          Icon(Icons.insights_rounded, size: 20, color: C.green),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(S.of(context).historyTotalDistance,
                    style: ts(11, c: C.grey)),
                Text(fmtKm(state.totalDistanceKm),
                    style: ts(20, c: C.green, w: FontWeight.w800)),
              ],
            ),
          ),
          Text(
            '${state.days.length} · ${state.totalPoints}',
            style: ts(11, c: C.grey),
          ),
        ],
      ),
    );
  }

  Widget _dayCard(
    BuildContext context,
    TrackHistoryViewModel vm,
    DayTrack d,
  ) {
    return GestureDetector(
      onTap: () => _openDay(context, d),
      child: _dayCardBody(context, vm, d),
    );
  }

  Widget _dayCardBody(
    BuildContext context,
    TrackHistoryViewModel vm,
    DayTrack d,
  ) {
    final s = S.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.event_rounded, size: 16, color: C.green),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  dayLabelText(context, d.day),
                  style: ts(13, w: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${s.historyPoints} ${d.count}',
                style: ts(10, c: C.grey),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: C.grey),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, size: 18, color: C.grey),
                tooltip: s.historyClearDay,
                onPressed: () => _confirmDeleteDay(context, vm, d),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 64,
              width: double.infinity,
              color: C.bgSoft,
              child: d.count < 2
                  ? Center(
                      child: Text('${s.historyPoints} ${d.count}',
                          style: ts(10, c: C.grey)),
                    )
                  : CustomPaint(
                      painter: _DayPreviewPainter(d.points),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 18,
            runSpacing: 8,
            children: [
              _stat(s.distance, fmtKm(d.distanceKm), C.green),
              _stat(s.statsAvgSpeed,
                  '${d.avgSpeedKmh.toStringAsFixed(1)} km/h', C.blue),
              _stat(s.historyMaxSpeed,
                  '${d.maxSpeedKmh.toStringAsFixed(0)} km/h', C.orange),
              _stat(s.historyMovingTime, fmtDur(d.movingTime), C.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: ts(9, c: C.grey)),
        const SizedBox(height: 2),
        Text(value, style: ts(13, c: color, w: FontWeight.w700)),
      ],
    );
  }
}

class _DayPreviewPainter extends CustomPainter {
  final List<TrackLogPoint> pts;
  _DayPreviewPainter(this.pts);

  @override
  void paint(Canvas canvas, Size size) {
    if (pts.length < 2) return;
    var minLat = pts.first.lat, maxLat = pts.first.lat;
    var minLng = pts.first.lng, maxLng = pts.first.lng;
    for (final p in pts) {
      if (p.lat < minLat) minLat = p.lat;
      if (p.lat > maxLat) maxLat = p.lat;
      if (p.lng < minLng) minLng = p.lng;
      if (p.lng > maxLng) maxLng = p.lng;
    }
    final spanLat = (maxLat - minLat).abs();
    final spanLng = (maxLng - minLng).abs();
    final span = spanLat > spanLng ? spanLat : spanLng;
    if (span <= 0) return;
    const pad = 8.0;
    final w = size.width - pad * 2;
    final h = size.height - pad * 2;
    if (w <= 0 || h <= 0) return;
    final scale = (w < h ? w : h) / span;
    final offX = pad + (w - spanLng * scale) / 2;
    final offY = pad + (h - spanLat * scale) / 2;
    double sx(double lng) => offX + (lng - minLng) * scale;
    double sy(double lat) => offY + (maxLat - lat) * scale;

    final path = Path()..moveTo(sx(pts.first.lng), sy(pts.first.lat));
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(sx(pts[i].lng), sy(pts[i].lat));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = C.green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
        Offset(sx(pts.first.lng), sy(pts.first.lat)), 2.6, Paint()..color = C.green);
    canvas.drawCircle(Offset(sx(pts.last.lng), sy(pts.last.lat)), 3.2,
        Paint()..color = C.orange);
  }

  @override
  bool shouldRepaint(covariant _DayPreviewPainter old) =>
      !identical(old.pts, pts);
}
