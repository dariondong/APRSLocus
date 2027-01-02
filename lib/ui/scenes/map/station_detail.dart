import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/network/ovital.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/station/station_coordinator.dart';
import '../../../model/aprs_telemetry.dart';
import '../../../model/onair.dart';
import '../../../model/station.dart';
import '../../../model/track_point.dart';
import '../../../utils/aprs_format.dart';
import '../../../utils/coord.dart';
import '../../../utils/coord_format.dart';
import '../../presentation/station_presentation.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/smooth_scroll_controller.dart';
import '../../widgets/station_note.dart';
import '../home/honor_wall_page.dart';
import '../home/honor_widgets.dart';
import 'huangyan_island.dart';
import 'map_links.dart';
import 'station_detail_view_model.dart';

class StationDetail extends StatelessWidget {
  final Station station;
  final StationDetailViewModel? viewModel;

  const StationDetail({
    super.key,
    required this.station,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<StationDetailViewModel>.value(
        value: vm,
        child: const _StationDetailView(),
      );
    }
    return ChangeNotifierProvider<StationDetailViewModel>(
      create: (ctx) => StationDetailViewModel(
        repo: ctx.read<StationDetailRepository>(),
        station: station,
      ),
      child: const _StationDetailView(),
    );
  }
}

class _StationDetailView extends StatefulWidget {
  const _StationDetailView();

  @override
  State<_StationDetailView> createState() => _StationDetailViewState();
}

class _StationDetailViewState extends State<_StationDetailView> {
  final _msg = TextEditingController();
  final _scroll = SmoothScrollController();

  static const _telOptions = <(int, String)>[
    (600, '10m'),
    (1800, '30m'),
    (3600, '1h'),
    (10800, '3h'),
    (0, 'All'),
  ];

  @override
  void dispose() {
    _scroll.dispose();
    _msg.dispose();
    super.dispose();
  }

  (List<_TrendPt>, List<_TrendPt>) _telData(Station s, int telSec) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final fromMs = telSec > 0 ? nowMs - telSec * 1000 : 0;
    final speed = <_TrendPt>[];
    final alt = <_TrendPt>[];
    for (final t in s.telemetry) {
      final ms = t.time.millisecondsSinceEpoch;
      if (ms < fromMs) continue;
      if (t.speed != null) speed.add(_TrendPt(t.time, t.speed!));
      if (t.alt != null) alt.add(_TrendPt(t.time, t.alt!));
    }
    return (speed, alt);
  }

  Widget _aprsTelemetryCard(AprsTelemetry t) {
    final l = S.of(context);
    final analog = <Widget>[];
    for (var i = 0; i < t.analog.length && i < 5; i++) {
      final raw = t.analog[i];
      final value = t.analogValue(i);
      final unit = t.analogUnit(i);
      final changed = (value - raw).abs() > 0.0001;
      analog.add(
        Container(
          constraints: const BoxConstraints(minWidth: 78),
          padding: const EdgeInsets.fromLTRB(8, 5, 8, 6),
          decoration: BoxDecoration(
            color: C.bgSoft.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: C.border.withValues(alpha: 0.7)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.analogName(i),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(9, c: C.slate, w: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _telNum(value),
                    style: ts(13.5, c: C.ink, w: FontWeight.w800),
                  ),
                  if (unit.isNotEmpty) ...[
                    const SizedBox(width: 2),
                    Text(unit, style: ts(8.5, c: C.grey)),
                  ],
                ],
              ),
              if (changed)
                Text('raw ${_telNum(raw)}', style: ts(8, c: C.grey)),
            ],
          ),
        ),
      );
    }

    final bits = <Widget>[];
    for (var i = 0; i < t.bits.length && i < 8; i++) {
      final on = t.bitActive(i);
      final label = t.bitLabel(i);
      bits.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
          decoration: BoxDecoration(
            color: on ? C.greenBg : C.bgSoft,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: on
                  ? C.green.withValues(alpha: 0.28)
                  : C.border.withValues(alpha: 0.7),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                on
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 12,
                color: on ? C.green : C.grey,
              ),
              const SizedBox(width: 3),
              Text(
                t.bitName(i),
                style: ts(10, c: on ? C.green : C.slate, w: FontWeight.w600),
              ),
              if (label.isNotEmpty) ...[
                const SizedBox(width: 3),
                Text(
                  on ? label : l.tncSwitchOff,
                  style: ts(8.5, c: on ? C.green : C.grey),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final timeText = t.at == null ? '' : _telTime(t.at!);
    return _sectionCard(
      icon: Icons.sensors_rounded,
      color: C.blue,
      title: l.aprsTelemetry,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (t.sequence.isNotEmpty)
            Text('T#${t.sequence}', style: mono(9, c: C.slate)),
          if (t.sequence.isNotEmpty && timeText.isNotEmpty)
            const SizedBox(width: 5),
          if (timeText.isNotEmpty) Text(timeText, style: ts(8.5, c: C.grey)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (t.project.isNotEmpty)
            Text(
              '${l.telemetryProject}: ${t.project}',
              style: ts(9.5, c: C.slate),
            ),
          if (!t.hasData) ...[
            if (t.project.isNotEmpty) const SizedBox(height: 5),
            Text(l.telemetryWaiting, style: ts(10, c: C.grey)),
          ],
          if (t.hasData) ...[
            if (analog.isNotEmpty) ...[
              if (t.project.isNotEmpty) const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: analog),
            ],
            if (bits.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: bits),
            ],
            if (!t.hasMeta) ...[
              const SizedBox(height: 5),
              Text(l.telemetryRawOnly, style: ts(9, c: C.grey)),
            ],
          ],
        ],
      ),
    );
  }

  String _telNum(double v) {
    if (v.isNaN || v.isInfinite) return '—';
    if (v.abs() >= 1000 || v == v.roundToDouble()) {
      return v.toStringAsFixed(0);
    }
    if (v.abs() >= 10) return v.toStringAsFixed(1);
    return v.toStringAsFixed(2);
  }

  String _telTime(DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(t.hour)}:${two(t.minute)}';
  }

  Widget _trendChartCard(StationDetailViewModel vm, StationDetailState state) {
    final s = state.station;
    final telSec = state.trendRangeSec;
    final (speed, alt) = _telData(s, telSec);
    if (speed.isEmpty && alt.isEmpty) return const SizedBox.shrink();
    final labelOf = <int, String>{
      600: S.of(context).range10m,
      1800: S.of(context).range30m,
      3600: S.of(context).range1h,
      10800: S.of(context).range3h,
      0: S.of(context).rangeAll,
    };
    return _sectionCard(
      icon: Icons.show_chart_rounded,
      color: C.blue,
      title: S.of(context).telemetryTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (sec, label) in _telOptions)
                GestureDetector(
                  onTap: () => vm.setTrendRangeSec(sec),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: telSec == sec ? C.blue : C.bgSoft,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: telSec == sec
                            ? C.blue
                            : C.border.withValues(alpha: 0.7),
                      ),
                    ),
                    child: Text(
                      labelOf[sec] ?? label,
                      style: ts(
                        9.5,
                        c: telSec == sec ? Colors.white : C.slate,
                        w: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 1),
          if (speed.isNotEmpty) ...[
            _trendSubtitle(S.of(context).speedLabel, C.blue, 'km/h'),
            SizedBox(
              height: 82,
              width: double.infinity,
              child: CustomPaint(
                painter: _TrendPainter(
                  data: speed,
                  color: C.blue,
                  fromZero: true,
                ),
              ),
            ),
          ],
          if (speed.isNotEmpty && alt.isNotEmpty) const SizedBox(height: 6),
          if (alt.isNotEmpty) ...[
            _trendSubtitle(S.of(context).altitude, C.purple, 'm'),
            SizedBox(
              height: 82,
              width: double.infinity,
              child: CustomPaint(
                painter: _TrendPainter(data: alt, color: C.purple),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _trendSubtitle(String title, Color c, String unit) => Padding(
    padding: const EdgeInsets.only(top: 9, bottom: 0),
    child: Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          '$title ($unit)',
          style: ts(10.5, c: C.slate, w: FontWeight.w600),
        ),
      ],
    ),
  );

  Widget _noteBlock(
    IconData icon,
    Color color,
    String label,
    Widget value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: ts(10, c: C.grey, w: FontWeight.w600, ls: 0.3),
              ),
              const SizedBox(height: 3),
              value,
            ],
          ),
        ),
      ],
    );
  }

  Widget? _textCard(BuildContext context, Station s) {
    final note = (s.comment ?? '').trim();
    final status = (s.statusText ?? '').trim();
    if (note.isEmpty && status.isEmpty) return null;
    final l = S.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: C.surfaceFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.border.withValues(alpha: 0.6)),
        boxShadow: softShadow(blur: 12, y: 2, alpha: 0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (note.isNotEmpty)
            _noteBlock(
              Icons.notes_rounded,
              C.blue,
              l.callComment,
              StationNote(note, style: ts(12.5, c: C.slate)),
            ),
          if (note.isNotEmpty && status.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Container(
                height: 1,
                color: C.border.withValues(alpha: 0.7),
              ),
            ),
          if (status.isNotEmpty)
            _noteBlock(
              Icons.campaign_rounded,
              C.purple,
              l.txPartStatus,
              StationNote(status, style: ts(12.5, c: C.purple)),
            ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required Color color,
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 8, 11, 10),
      decoration: BoxDecoration(
        color: C.surfaceFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.border.withValues(alpha: 0.6)),
        boxShadow: softShadow(blur: 10, y: 2, alpha: 0.04),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(icon, size: 13, color: color),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(12, c: C.ink, w: FontWeight.w700),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 6),
                trailing,
              ],
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _heroCard(Station s, {required Widget child}) {
    final sc = statusColor(s.effectiveStatus);
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(sc.withValues(alpha: 0.16), C.surfaceFill),
            C.surfaceFill,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: sc.withValues(alpha: 0.20)),
        boxShadow: softShadow(blur: 16, y: 3, alpha: 0.06),
      ),
      child: child,
    );
  }

  Widget _heroIcon(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: C.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.border.withValues(alpha: 0.7)),
      ),
      child: Icon(icon, size: 19, color: C.slate),
    );
  }

  Widget _composer(StationDetailViewModel vm, Station s) {
    final l = S.of(context);
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: C.controlFill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: C.border.withValues(alpha: 0.7)),
            ),
            child: TextField(
              controller: _msg,
              style: ts(13),
              decoration: InputDecoration(
                hintText: l.sendMessageTo(s.call),
                hintStyle: ts(13, c: C.grey),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => _sendMessage(vm),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [C.blue, C.blueDark],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: softShadow(blur: 12, y: 3, alpha: 0.12),
            ),
            child: const Icon(
              Icons.send_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }

  void _sendMessage(StationDetailViewModel vm) {
    if (_msg.text.isEmpty) return;
    vm.sendMessage(_msg.text);
    _msg.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(S.of(context).messageSent),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _metricsCard(Station s, double? distKm, double? bearingDeg) {
    final l = S.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
      decoration: BoxDecoration(
        color: C.surfaceFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.border.withValues(alpha: 0.6)),
        boxShadow: softShadow(blur: 12, y: 2, alpha: 0.05),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _metricCell(
                  l.speedLabel,
                  s.speedStr,
                  Icons.speed_rounded,
                  C.blue,
                ),
              ),
              _metricDivider(),
              Expanded(
                child: _metricCell(
                  l.altitude,
                  s.altStr,
                  Icons.height_rounded,
                  C.purple,
                ),
              ),
              _metricDivider(),
              Expanded(
                child: _metricCell(
                  l.courseLabel,
                  s.course != null ? '${s.course!.toStringAsFixed(0)}°' : '--',
                  Icons.navigation_rounded,
                  C.cyan,
                ),
              ),
            ],
          ),
          if (distKm != null && bearingDeg != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: C.blueBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.near_me_rounded, size: 14, color: C.blue),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l.distanceBearing(
                          distKm.toStringAsFixed(1),
                          bearingDeg.toStringAsFixed(0),
                        ),
                        style: ts(11.5, c: C.blue, w: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _metricDivider() => Container(
        width: 1,
        height: 36,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        color: C.border.withValues(alpha: 0.6),
      );

  Widget _metricCell(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(10, c: C.slate, w: FontWeight.w600, ls: 0.2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: ts(18, c: color, w: FontWeight.w800, ls: -0.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionsCard(StationDetailViewModel vm, StationDetailState state) {
    final s = state.station;
    final l = S.of(context);
    final actions = <(IconData, String, VoidCallback)>[
      (
        Icons.content_copy_rounded,
        l.copyCoords,
        () {
          Clipboard.setData(ClipboardData(text: s.posStr));
          _toast(l.copiedCoordsValue(s.posStr));
        }
      ),
      (
        Icons.grid_4x4_rounded,
        l.copyGrid,
        () {
          Clipboard.setData(ClipboardData(text: s.grid));
          _toast(l.copiedGridValue(s.grid));
        }
      ),
      (
        Icons.map_rounded,
        l.openInMap,
        () {
          vm.focusOnMap();
          Navigator.pop(context);
        }
      ),
      (
        Icons.navigation_rounded,
        l.navigate,
        () {
          _openNavigation(s);
        }
      ),
      (
        Icons.explore_rounded,
        l.openInOvital,
        () {
          _openOvital(s);
        }
      ),
      (
        Icons.badge_rounded,
        l.lookupQrz,
        () {
          _openUrl('https://www.qrz.com/db/${s.baseCall}');
        }
      ),
      (
        Icons.public_rounded,
        l.lookupAprsFi,
        () {
          _openUrl('https://aprs.fi/info/a/${s.call}');
        }
      ),
      (
        Icons.travel_explore_rounded,
        l.aprsTv,
        () {
          _showAprsTvSheet(s);
        }
      ),
      (
        Icons.map_rounded,
        l.viewOnOtherMaps,
        () {
          openOnOtherMaps(
            context,
            label: s.call,
            lat: s.lat,
            lng: s.lng,
          );
        }
      ),
    ];
    return _sectionCard(
      icon: Icons.grid_view_rounded,
      color: C.blue,
      title: l.stationActions,
      child: LayoutBuilder(
        builder: (context, c) {
          final cols = (c.maxWidth / 68).floor().clamp(3, 8).toInt();
          final w = (c.maxWidth - (cols - 1) * 8) / cols;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in actions) _actionTile(a.$1, a.$2, a.$3, w),
            ],
          );
        },
      ),
    );
  }

  Widget _actionTile(
    IconData icon,
    String label,
    VoidCallback onTap,
    double width,
  ) {
    return SizedBox(
      width: width,
      height: 80,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: C.bgSoft.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: C.border.withValues(alpha: 0.6)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: C.blue.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 15, color: C.blue),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: ts(10.5, c: C.slate, w: FontWeight.w600, h: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _relatedCard(List<Station> related) {
    return _sectionCard(
      icon: Icons.link_rounded,
      color: C.cyan,
      title: '${S.of(context).relatedStations} (${related.length})',
      child: Wrap(
        spacing: 5,
        runSpacing: 5,
        children: [
          for (final r in related)
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  builder: (_) => StationDetail(station: r),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: C.cyanBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: C.cyan.withValues(alpha: 0.22)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: r.status == St.offline ? C.grey : C.green,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      r.call,
                      style: ts(10.5, c: C.cyan, w: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _weatherCard(String wx) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color.alphaBlend(C.cyan.withValues(alpha: 0.08), C.surfaceFill),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.cyan.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: C.cyan.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(Icons.cloud_rounded, size: 16, color: C.cyan),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              S.of(context).weatherDataValue(wx),
              style: ts(12.5, c: C.cyan, w: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _baseInfoCard(
    BuildContext context,
    Station s,
    StationDetailState state,
    String? satText,
  ) {
    final l = S.of(context);
    final cells = <(IconData, String, String)>[
      (Icons.grid_4x4_rounded, l.grid, s.grid),
      if (satText != null)
        (Icons.satellite_alt_rounded, l.satSatellite, satText),
      (Icons.explore_rounded, l.latitude, fmtLat(s.lat, state.coordFmt)),
      (Icons.explore_rounded, l.longitude, fmtLng(s.lng, state.coordFmt)),
      (Icons.access_time_rounded, l.lastSeen, localizedLastSeen(context, s)),
      (
        Icons.tag_rounded,
        l.symbolLabel,
        '${s.symbol}  ${localizedAprsSymbolName(context, s.symbol)}',
      ),
    ];
    return _sectionCard(
      icon: Icons.info_outline_rounded,
      color: C.blue,
      title: l.stationDetail,
      child: LayoutBuilder(
        builder: (context, c) {
          final two = c.maxWidth >= 250;
          final w = two ? (c.maxWidth - 8) / 2 : c.maxWidth;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final cell in cells)
                SizedBox(
                  width: w,
                  child: _infoTile(cell.$1, cell.$2, cell.$3),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
      decoration: BoxDecoration(
        color: C.bgSoft.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: C.border.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: C.blue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(icon, size: 12, color: C.blue),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(9.5, c: C.grey, w: FontWeight.w600, ls: 0.2),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ts(12, w: FontWeight.w700, h: 1.25),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pathCard(StationDetailViewModel vm, Station s) {
    return _sectionCard(
      icon: Icons.route_rounded,
      color: C.orange,
      title: S.of(context).forwardingPath,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 2,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: _buildPathHops(vm, _pathHops(s.path!)),
          ),
          const SizedBox(height: 6),
          Text(
            S.of(context).digipeaterTapHint,
            style: ts(8.5, c: C.greyLight),
          ),
        ],
      ),
    );
  }

  Widget _entryRows(Map<String, String> entries) {
    final list = entries.entries.toList();
    return Column(
      children: [
        for (var i = 0; i < list.length; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: C.bgSoft.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: C.border.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    list[i].key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(11, c: C.slate),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: Text(
                    list[i].value,
                    textAlign: TextAlign.right,
                    style: ts(11.5, c: C.ink, w: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _copyButton(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 26,
        height: 26,
        child: Icon(Icons.copy_rounded, size: 14, color: C.grey),
      ),
    );
  }

  Widget _fmoCard(Station s) {
    final l = S.of(context);
    return _sectionCard(
      icon: Icons.radio_rounded,
      color: C.green,
      title: l.fmoInfo,
      trailing: _copyButton(() {
        final txt = s.fmo!.entries
            .map((e) => '${e.key}: ${e.value}')
            .join('\n');
        Clipboard.setData(ClipboardData(text: txt));
        _toast(l.copiedFmoInfo);
      }),
      child: _entryRows(s.fmo!),
    );
  }

  Widget _aprslocusCard(Station s) {
    final l = S.of(context);
    return _sectionCard(
      icon: Icons.terminal_rounded,
      color: C.blue,
      title: l.aprslocusInfo,
      trailing: _copyButton(() {
        final txt = (s.aprslocus ?? _aprslocusFromComment(s))
            .entries
            .map((e) => '${e.key}: ${e.value}')
            .join('\n');
        Clipboard.setData(ClipboardData(text: txt));
        _toast(l.copiedAprslocusInfo);
      }),
      child: _entryRows(_aprslocusEntries(s)),
    );
  }

  Widget _trackCard(Station s) {
    return _sectionCard(
      icon: Icons.route_rounded,
      color: s.color,
      title: S.of(context).trackPoints(s.track.length),
      child: Container(
        height: 92,
        width: double.infinity,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: C.bgSoft.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(12),
        ),
        child: CustomPaint(painter: _TrackPainter(s.track, s.color, s.trackRev)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<StationDetailViewModel>();
    final state = context.watch<StationDetailViewModel>().state;
    final s = state.station;
    final satInfo = state.satInfo;
    final pkt = state.recentPackets;
    final telemetry = state.telemetry;
    final related = state.relatedStations;
    final distKm = state.distanceKm;
    final bearingDeg = state.bearingDeg;
    final satText = satInfo == null
        ? null
        : '${satInfo.name} · ${satInfo.label}';

    return FractionallySizedBox(
      heightFactor: 0.92,
      child: SafeArea(
        child: MaterialSurface(
          radius: 22,
          topOnly: true,
          child: Container(
            decoration: BoxDecoration(
              color: C.sheetFill,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 7, bottom: 1),
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.greyLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _heroCard(
                          s,
                          child: Row(
                            children: [
                              SymbolBadge(s, size: 60),
                              const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 5,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        s.call,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: ts(
                                          22,
                                          w: FontWeight.w800,
                                          ls: -0.5,
                                        ),
                                      ),
                                      StatusBadge(s.effectiveStatus),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      SourceBadge(s.heardVia,
                                          remote: s.remote),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          localizedAprsSymbolName(
                                            context,
                                            s.symbol,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: ts(
                                            11.5,
                                            c: C.slate,
                                            w: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: S.of(context).stationActions,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              onSelected: (v) => _onStationAction(vm, state, v),
                              child: _heroIcon(Icons.more_horiz),
                              itemBuilder: (ctx) => [
                                PopupMenuItem(
                                  value: 'fav',
                                  child: Row(
                                    children: [
                                      Icon(
                                        state.favorite
                                            ? Icons.star_rounded
                                            : Icons.star_border_rounded,
                                        size: 18,
                                        color: C.orange,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        state.favorite
                                            ? S.of(ctx).unfavorite
                                            : S.of(ctx).favorite,
                                        style: ts(13),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'copy',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.copy_rounded,
                                        size: 18,
                                        color: C.blue,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        S.of(ctx).copyCallsign,
                                        style: ts(13),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'share',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.share_location_rounded,
                                        size: 18,
                                        color: C.cyan,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        S.of(ctx).shareStation,
                                        style: ts(13),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'sub',
                                  child: Row(
                                    children: [
                                      Icon(
                                        state.subscribed
                                            ? Icons.notifications_off_rounded
                                            : Icons.notifications_active_rounded,
                                        size: 18,
                                        color: C.blue,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        state.subscribed
                                            ? S.of(ctx).subsMenuOff
                                            : S.of(ctx).subsMenuOn,
                                        style: ts(13),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.delete_outline_rounded,
                                        size: 18,
                                        color: C.red,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        S.of(ctx).deleteStation,
                                        style: ts(13, c: C.red),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 4),
                            Tooltip(
                              message: S.of(context).close,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => Navigator.pop(context),
                                child: _heroIcon(Icons.close_rounded),
                              ),
                            ),
                          ],
                        ),
                        ),
                        const SizedBox(height: 10),
                        _composer(vm, s),
                        _honorRow(s.call),
                        if (isHuangyanCall(s.call)) ...[
                          const SizedBox(height: 10),
                          const HuangyanIntroCard(),
                        ],
                        if (related.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _relatedCard(related),
                        ],
                        const SizedBox(height: 10),
                        _metricsCard(s, distKm, bearingDeg),
                        if (AprsPhg.decode(s.comment ?? '') case final phg?) ...[
                          const SizedBox(height: 10),
                          _phgCard(S.of(context), phg),
                        ],
                        if (OnAirInfo.decode(s.comment ?? '') case final air?) ...[
                          const SizedBox(height: 10),
                          _onAirCard(air),
                        ],
                        const SizedBox(height: 10),
                        _actionsCard(vm, state),
                        if (_textCard(context, s) != null) ...[
                          const SizedBox(height: 10),
                          _textCard(context, s)!,
                        ],
                        if (_deviceCard(context, s) != null) ...[
                          const SizedBox(height: 10),
                          _deviceCard(context, s)!,
                        ],
                        if (s.wx != null) ...[
                          const SizedBox(height: 10),
                          _weatherCard(s.wx!),
                        ],
                        if (telemetry != null) ...[
                          const SizedBox(height: 10),
                          _aprsTelemetryCard(telemetry),
                        ],
                        const SizedBox(height: 10),
                        _baseInfoCard(context, s, state, satText),
                        if (s.path != null && s.path!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _pathCard(vm, s),
                        ],
                        if (s.fmo != null && s.fmo!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _fmoCard(s),
                        ],
                        if (s.isAprslocusStation) ...[
                          const SizedBox(height: 10),
                          _aprslocusCard(s),
                        ],
                        const SizedBox(height: 10),
                        _trackCard(s),
                        if (s.telemetry.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _trendChartCard(vm, state),
                        ],
                        if (pkt.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _sectionCard(
                            icon: Icons.receipt_long_rounded,
                            color: C.indigo,
                            title: S.of(context).recentPackets,
                            child: Column(
                              children: [
                                for (var i = 0; i < pkt.length; i++) ...[
                                  if (i > 0) const SizedBox(height: 6),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: C.bgSoft.withValues(alpha: 0.8),
                                      borderRadius: BorderRadius.circular(11),
                                      border: Border.all(
                                        color: C.border.withValues(alpha: 0.6),
                                      ),
                                    ),
                                    child: Text(
                                      pkt[i].raw,
                                      style: mono(10, c: C.slate),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _deviceCard(BuildContext context, Station s) {
    final dev = s.device;
    final toCall = (s.toCall ?? '').trim();
    final showCall = toCall.isNotEmpty &&
        toCall.toUpperCase() != 'APRS' &&
        toCall.toUpperCase() != 'BEACON';
    final isSelf = (s.aprslocus?.isNotEmpty ?? false);
    if (dev == null && (!showCall || isSelf)) return null;
    final name = s.deviceName;
    final clsKey = s.deviceClassKey;
    final clsLabel = clsKey == null ? '' : s.deviceClassLabel(context);
    final l = S.of(context);
    return _sectionCard(
      icon: Icons.devices_rounded,
      color: C.indigo,
      title: l.deviceInfoTitle,
      child: Column(
        children: [
          if (showCall && !isSelf) ...[
            KV(l.deviceToCall, toCall, icon: Icons.tag_rounded),
            if (name != null || clsLabel.isNotEmpty) const SizedBox(height: 6),
          ],
          if (name != null) ...[
            KV(l.deviceModel, name, icon: Icons.router_rounded),
            if (clsLabel.isNotEmpty) const SizedBox(height: 6),
          ],
          if (clsLabel.isNotEmpty)
            KV(l.deviceClass, clsLabel, icon: Icons.category_rounded),
        ],
      ),
    );
  }

  Future<void> _showAprsTvSheet(Station s) async {
    final loc = S.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 22,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(22),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 7, bottom: 1),
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.greyLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 9, 16, 4),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: C.blue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          Icons.travel_explore_rounded,
                          size: 14,
                          color: C.blue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.aprsTv,
                              style: ts(13.5, w: FontWeight.w800),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              s.call,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ts(10.5, c: C.grey, w: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                _aprsTvOption(
                  ctx,
                  icon: Icons.article_rounded,
                  label: loc.aprsTvInfo,
                  url: 'https://aprs.tv/info/${s.call}',
                ),
                _aprsTvOption(
                  ctx,
                  icon: Icons.map_rounded,
                  label: loc.aprsTvMap,
                  url: 'https://aprs.tv/?call=${s.call}',
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _aprsTvOption(
    BuildContext sheetCtx, {
    required IconData icon,
    required String label,
    required String url,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pop(sheetCtx);
        _openUrl(url);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: C.blueBg,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 14, color: C.blue),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: ts(12, w: FontWeight.w700)),
                  const SizedBox(height: 1),
                  Text(
                    url.replaceFirst('https://', ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(9.5, c: C.grey),
                  ),
                ],
              ),
            ),
            Icon(Icons.open_in_new_rounded, size: 14, color: C.grey),
          ],
        ),
      ),
    );
  }

  Future<void> _openUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
      await launchUrl(uri);
    } on Object catch (_) {
      if (mounted) _toast(S.of(context).linkOpenFailed);
    }
  }

  Future<void> _openOvital(Station s) async {
    final ok = await openInOvital(s.lat, s.lng);
    if (!mounted) return;
    if (ok) {
      _toast(S.of(context).ovitalOpened);
      return;
    }
    await Clipboard.setData(ClipboardData(text: s.posStr));
    if (!mounted) return;
    _toast(S.of(context).ovitalFallback);
  }

  Future<void> _openNavigation(Station s) async {
    final (gLat, gLng) = Gcj.wgsToGcj(s.lat, s.lng);
    final name = Uri.encodeComponent(s.call);

    Future<bool> tryLaunch(
      Uri uri, {
      LaunchMode mode = LaunchMode.externalApplication,
    }) async {
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: mode);
          return true;
        }
        await launchUrl(uri, mode: mode);
        return true;
      } on Object catch (_) {
        return false;
      }
    }

    final gaodeUri = Uri.parse(
      'androidamap://navi?sourceApplication=aprslocus'
      '&lat=${gLat.toStringAsFixed(6)}'
      '&lon=${gLng.toStringAsFixed(6)}'
      '&poiname=$name&style=2&dev=0',
    );
    if (await tryLaunch(gaodeUri)) return;
    final amapUri = Uri.parse(
      'amapuri://route/plan/?dname=$name'
      '&dlat=${gLat.toStringAsFixed(6)}'
      '&dlon=${gLng.toStringAsFixed(6)}&dev=0&t=0',
    );
    if (await tryLaunch(amapUri)) return;

    final geoUri = Uri.parse(
      'geo:${s.lat},${s.lng}?q=${s.lat},${s.lng}($name)',
    );
    if (await tryLaunch(geoUri)) return;

    final osmUri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=${s.lat}&mlon=${s.lng}#map=16/${s.lat}/${s.lng}',
    );
    if (await tryLaunch(osmUri)) {
      return;
    }
    if (mounted) _toast(S.of(context).navigationUnavailable);
  }

  Map<String, String> _aprslocusFromComment(Station s) {
    final map = <String, String>{S.of(context).software: 'APRSlocus'};
    final c = s.comment ?? '';
    final vm = RegExp(
      r'APRSLOCUS\s*v?(\d[\d.]*)',
      caseSensitive: false,
    ).firstMatch(c);
    if (vm != null) map[S.of(context).version] = 'v${vm.group(1)}';
    final pm = RegExp(
      r'APRSLOCUS\s*v?[\d.]+\s+(Win|Mac|iOS|Android|Linux|Web|Fuchsia)',
      caseSensitive: false,
    ).firstMatch(c);
    if (pm != null) {
      final raw = pm.group(1)!;
      map[S.of(context).platform] = raw.toLowerCase() == 'ios'
          ? 'iOS'
          : raw[0].toUpperCase() + raw.substring(1).toLowerCase();
    }
    final bm = RegExp(r'Bat:(\d+)%', caseSensitive: false).firstMatch(c);
    if (bm != null) map[S.of(context).phoneBattery] = '${bm.group(1)}%';
    if (s.alt != null && s.alt! > 0) {
      map[S.of(context).altitude] = '${s.alt!.toStringAsFixed(0)}m';
    }
    if (s.speed != null && s.speed! > 0) {
      map[S.of(context).speed] = '${s.speed!.toStringAsFixed(0)}km/h';
    }
    return map;
  }

  Map<String, String> _aprslocusEntries(Station s) {
    if (s.aprslocus != null && s.aprslocus!.isNotEmpty) {
      return s.aprslocus!;
    }
    return _aprslocusFromComment(s);
  }

  Widget _honorRow(String call) {
    return ValueListenableBuilder<int>(
      valueListenable: memberListVersion,
      builder: (context, _, _) {
        final honors = honorsOf(call);
        if (honors.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final h in honors)
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => HonorWallPage(call,
                            symbol: null,
                            symbolTable: null,
                            showAchievements: false)));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: h.color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: h.color.withValues(alpha: 0.32)),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(h.icon, size: 12, color: h.color),
                      const SizedBox(width: 4),
                      Text(h.labelOf(honorLangOf(context)),
                          style: ts(10, c: h.color, w: FontWeight.w700)),
                    ]),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _shareStation(
    StationDetailViewModel vm,
    StationDetailState state,
  ) async {
    final s = state.station;
    final loc = S.of(context);
    final partners = vm.sharePartners();
    if (!state.connected) {
      _toast(loc.chatNeedConnect);
      return;
    }
    final target = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 22,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(22),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 7, bottom: 1),
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.greyLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 9, 16, 4),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: C.cyan.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          Icons.share_location_rounded,
                          size: 14,
                          color: C.cyan,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          loc.shareStationPick,
                          style: ts(13, w: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
                if (partners.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
                    child: Text(loc.noConversations, style: ts(11.5, c: C.grey)),
                  )
                else
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                      children: [
                        for (final p in partners)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: () => Navigator.pop(ctx, p),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: C.bgSoft.withValues(alpha: 0.8),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: C.border.withValues(alpha: 0.6),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: C.blue.withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.person_rounded,
                                        size: 13,
                                        color: C.blue,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        p,
                                        style: ts(12, w: FontWeight.w600),
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 16,
                                      color: C.grey,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (target == null || !mounted) return;
    if (vm.shareLocationTo(target)) {
      _toast(loc.shareStationSent(s.call));
    } else {
      _toast(loc.needFixToSendLocation);
    }
  }

  Future<void> _onStationAction(
    StationDetailViewModel vm,
    StationDetailState state,
    String action,
  ) async {
    final s = state.station;
    if (action == 'share') {
      await _shareStation(vm, state);
      return;
    }
    if (action == 'fav') {
      vm.toggleFavorite();
      return;
    }
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: s.call));
      if (!mounted) return;
      _toast(S.of(context).callsignCopied);
      return;
    }
    if (action == 'sub') {
      final on = vm.toggleSubscription();
      if (!mounted) return;
      _toast(on ? S.of(context).subsAdded(s.baseCall) : S.of(context).subsRemoved);
      return;
    }
    if (action != 'delete') return;
    final loc = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.deleteStation, style: T.h2),
        content: Text(loc.deleteStationConfirm(s.call), style: ts(13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.cancel, style: ts(13, c: C.slate)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.delete, style: ts(13)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    vm.removeStation();
    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(loc.stationDeleted),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  List<({String call, bool isClickable})> _pathHops(String path) {
    final hops = <({String call, bool isClickable})>[];
    for (final raw in path.split(',')) {
      var hop = raw.trim().replaceAll('*', '');
      if (hop.isEmpty) continue;
      final qm = RegExp(r'^(q[A-Z]+)[:_-]').firstMatch(hop);
      final base0 = hop.split(':').first.split('-').first.toUpperCase();
      const skip = {
        'WIDE',
        'TRACE',
        'RELAY',
        'TCPIP',
        'APRS',
        'NOGATE',
        'SAT',
        'ARISS',
        'T2CS',
        'T2HUB',
        'T2PHX',
        'T2NZ',
        'T2EUROPE',
        'T2ANZ',
      };
      final isT2Node = base0.startsWith('T2');
      final isQConf = qm != null || base0.startsWith('QA');
      final isNumeric = RegExp(r'^\d+$').hasMatch(base0);
      final isClickable =
          !skip.contains(base0) &&
          !isT2Node &&
          !isQConf &&
          !isNumeric &&
          StationCoordinator.isValidCallsign(hop);
      hops.add((call: hop, isClickable: isClickable));
    }
    return hops;
  }

  List<Widget> _buildPathHops(
    StationDetailViewModel vm,
    List<({String call, bool isClickable})> hops,
  ) {
    final widgets = <Widget>[];
    for (var i = 0; i < hops.length; i++) {
      if (i > 0) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Icon(
              Icons.chevron_right_rounded,
              size: 12,
              color: C.greyLight,
            ),
          ),
        );
      }
      final hop = hops[i];
      if (hop.isClickable) {
        widgets.add(
          GestureDetector(
            onTap: () => _jumpToHop(vm, hop.call),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: C.orangeBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: C.orange.withValues(alpha: 0.28)),
              ),
              child: Text(
                hop.call,
                style: ts(10.5, c: C.orange, w: FontWeight.w700),
              ),
            ),
          ),
        );
      } else {
        widgets.add(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: C.greyBg,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              hop.call,
              style: ts(9.5, c: C.grey, w: FontWeight.w500),
            ),
          ),
        );
      }
    }
    return widgets;
  }

  void _jumpToHop(StationDetailViewModel vm, String call) {
    final target = vm.findStationByCall(call);
    if (target == null) {
      _toast(S.of(context).stationNoData(call));
      return;
    }
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StationDetail(station: target),
    );
  }

  Widget _onAirCard(OnAirInfo air) {
    final l = S.of(context);
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Color.alphaBlend(C.green.withValues(alpha: 0.08), C.surfaceFill),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.green.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: C.green.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.podcasts_rounded, size: 14, color: C.green),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.onAirFreq,
                  style: ts(9, c: C.slate, w: FontWeight.w600, ls: 0.3),
                ),
                const SizedBox(height: 1),
                Text(
                  air.label,
                  style: ts(11.5, c: C.green, w: FontWeight.w700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _phgCard(S l, ({int watts, int heightM, int gainDb, String dir}) phg) {
    final cells = <(String, String)>[
      (l.phgPower, '${phg.watts} W'),
      (l.phgHeight, '${phg.heightM} m'),
      (l.phgGain, '${phg.gainDb} dB'),
      (l.phgDirection, phg.dir == '360°' ? l.phgOmni : phg.dir),
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color.alphaBlend(C.orange.withValues(alpha: 0.07), C.surfaceFill),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: C.orange.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: C.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(Icons.bolt_rounded, size: 15, color: C.orange),
              ),
              const SizedBox(width: 9),
              Text(
                l.phgTitle,
                style: ts(12.5, c: C.orange, w: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 300 ? 4 : 2;
              final w = (c.maxWidth - (cols - 1) * 6) / cols;
              return Wrap(
                spacing: 6,
                runSpacing: 7,
                children: [
                  for (final cell in cells)
                    SizedBox(
                      width: w,
                      child: _phgCell(cell.$1, cell.$2),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _phgCell(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ts(10, c: C.slate, w: FontWeight.w600, ls: 0.2),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ts(14, c: C.orange, w: FontWeight.w800),
          ),
        ],
      );
}

class _TrackPainter extends CustomPainter {
  final List<TrackPt> pts;
  final Color color;
  final int rev;
  _TrackPainter(this.pts, this.color, this.rev);
  @override
  void paint(Canvas canvas, Size size) {
    if (pts.length < 2) return;
    final minLat = pts.map((p) => p.lat).reduce((a, b) => a < b ? a : b);
    final maxLat = pts.map((p) => p.lat).reduce((a, b) => a > b ? a : b);
    final minLng = pts.map((p) => p.lng).reduce((a, b) => a < b ? a : b);
    final maxLng = pts.map((p) => p.lng).reduce((a, b) => a > b ? a : b);
    final dLat = (maxLat - minLat).clamp(0.0001, 1.0);
    final dLng = (maxLng - minLng).clamp(0.0001, 1.0);

    Offset map(double lat, double lng) => Offset(
      (lng - minLng) / dLng * (size.width - 16) + 8,
      size.height - 8 - (lat - minLat) / dLat * (size.height - 16),
    );

    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    bool first = true;
    for (final p in pts) {
      final pos = map(p.lat, p.lng);
      if (first) {
        path.moveTo(pos.dx, pos.dy);
        first = false;
      } else {
        path.lineTo(pos.dx, pos.dy);
      }
    }
    canvas.drawPath(path, paint);
    canvas.drawCircle(
      map(pts.first.lat, pts.first.lng),
      3,
      Paint()..color = C.greyLight,
    );
    canvas.drawCircle(
      map(pts.last.lat, pts.last.lng),
      4,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _TrackPainter old) =>
      old.rev != rev || old.pts != pts || old.color != color;
}

class _TrendPt {
  final DateTime time;
  final double value;
  const _TrendPt(this.time, this.value);
}

class _TrendPainter extends CustomPainter {
  final List<_TrendPt> data;
  final Color color;
  final bool fromZero;
  _TrendPainter({required this.data, required this.color, this.fromZero = false});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    const padL = 34.0, padR = 8.0, padT = 8.0, padB = 16.0;
    final w = size.width, h = size.height;
    final plotW = w - padL - padR, plotH = h - padT - padB;
    if (plotW <= 0 || plotH <= 0) return;

    var minV = data.map((d) => d.value).reduce((a, b) => a < b ? a : b);
    var maxV = data.map((d) => d.value).reduce((a, b) => a > b ? a : b);
    if (fromZero && minV > 0) minV = 0;
    var span = maxV - minV;
    if (span <= 0) span = maxV > 0 ? maxV * 0.5 : 1.0;
    final yMin = minV - span * 0.2;
    final yMax = maxV + span * 0.2;
    final t0 = data.first.time.millisecondsSinceEpoch;
    final t1 = data.last.time.millisecondsSinceEpoch;
    final tSpan = (t1 - t0) <= 0 ? 1.0 : (t1 - t0).toDouble();

    double x(DateTime t) =>
        (t.millisecondsSinceEpoch - t0) / tSpan * plotW + padL;
    double y(double v) => h - padB - (v - yMin) / (yMax - yMin) * plotH;

    final gridPaint = Paint()
      ..color = C.border.withValues(alpha: 0.6)
      ..strokeWidth = 0.6;
    final labelStyle = ts(9, c: C.greyLight);
    for (var i = 0; i <= 3; i++) {
      final vy = yMin + (yMax - yMin) * i / 3;
      final yy = y(vy);
      canvas.drawLine(Offset(padL, yy), Offset(w - padR, yy), gridPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: vy >= 100 ? vy.round().toString() : vy.toStringAsFixed(1),
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(padL - tp.width - 4, yy - tp.height / 2));
    }

    String fmt(int ms) {
      final d = DateTime.fromMillisecondsSinceEpoch(ms);
      final hh = d.hour.toString().padLeft(2, '0');
      final mm = d.minute.toString().padLeft(2, '0');
      return '$hh:$mm';
    }
    final leftLabel = TextPainter(
      text: TextSpan(text: fmt(t0), style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    leftLabel.paint(canvas, Offset(padL, h - padB + 3));
    final rightLabel = TextPainter(
      text: TextSpan(text: fmt(t1), style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    rightLabel.paint(canvas, Offset(w - padR - rightLabel.width, h - padB + 3));

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    bool first = true;
    for (final d in data) {
      final px = x(d.time), py = y(d.value);
      if (first) {
        path.moveTo(px, py);
        first = false;
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(path, linePaint);

    final fillPath = Path.from(path)
      ..lineTo(x(data.last.time), h - padB)
      ..lineTo(x(data.first.time), h - padB)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.18),
            color.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, padT, w, plotH)),
    );

    final step = (data.length / 40).ceil().clamp(1, 5).toInt();
    final dot = Paint()..color = color;
    for (var i = 0; i < data.length; i += step) {
      canvas.drawCircle(Offset(x(data[i].time), y(data[i].value)), 1.6, dot);
    }
    final last = data.last;
    canvas.drawCircle(Offset(x(last.time), y(last.value)), 3.5, Paint()..color = color);
    canvas.drawCircle(
      Offset(x(last.time), y(last.value)),
      1.5,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) =>
      old.data != data || old.color != color || old.fromZero != fromZero;
}
