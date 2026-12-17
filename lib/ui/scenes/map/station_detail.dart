import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import 'huangyan_island.dart';

import '../../../model/station.dart';
import '../../../model/track_point.dart';


import 'map_links.dart';
import '../../../domain/messaging/messaging_coordinator.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/station/station_coordinator.dart';
import '../../widgets/common_widgets.dart';
import '../../../utils/coord.dart';
import '../../../utils/coord_format.dart';
import '../../../data/network/ovital.dart';
import '../home/honor_widgets.dart';
import '../home/honor_wall_page.dart';
import '../../widgets/station_note.dart';

import '../../presentation/station_presentation.dart';
import '../../../model/aprs_telemetry.dart';
import '../../../model/onair.dart';
import '../../../model/satellite.dart';
import '../../../utils/aprs_format.dart';

class StationDetail extends StatefulWidget {
  final Station station;
  const StationDetail({super.key, required this.station});
  @override
  State<StationDetail> createState() => _StationDetailState();
}

class _StationDetailState extends State<StationDetail> {
  final _msg = TextEditingController();
  late final StationDetailRepository _repo;

  int _telSec = 1800;
  static const _telOptions = <(int, String)>[
    (600, '10m'),
    (1800, '30m'),
    (3600, '1h'),
    (10800, '3h'),
    (0, 'All'),
  ];

  @override
  void initState() {
    super.initState();
    _repo = context.read<StationDetailRepository>();
  }

  @override
  void dispose() {
    _msg.dispose();
    super.dispose();
  }

  (List<_TrendPt>, List<_TrendPt>) _telData(Station s) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final fromMs = _telSec > 0 ? nowMs - _telSec * 1000 : 0;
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
          constraints: const BoxConstraints(minWidth: 92),
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          decoration: BoxDecoration(
            color: C.bgSoft,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: C.blue.withValues(alpha: 0.2)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.analogName(i),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(10, c: C.slate, w: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_telNum(value),
                      style: ts(14, c: C.ink, w: FontWeight.w800)),
                  if (unit.isNotEmpty) ...[
                    const SizedBox(width: 3),
                    Text(unit, style: ts(9, c: C.grey)),
                  ],
                ],
              ),
              if (changed)
                Text('raw ${_telNum(raw)}', style: ts(8.5, c: C.grey)),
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
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: on ? C.greenBg : C.bgSoft,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: on ? C.green.withValues(alpha: 0.3) : C.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                on
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 13,
                color: on ? C.green : C.grey,
              ),
              const SizedBox(width: 4),
              Text(
                t.bitName(i),
                style: ts(10, c: on ? C.green : C.slate, w: FontWeight.w600),
              ),
              if (label.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  on ? label : l.tncSwitchOff,
                  style: ts(9, c: on ? C.green : C.grey),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final timeText = t.at == null ? '' : _telTime(t.at!);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: C.surfaceFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.blue.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.sensors_rounded, size: 18, color: C.blue),
              const SizedBox(width: 6),
              Text(l.aprsTelemetry,
                  style: ts(12, c: C.blue, w: FontWeight.w800)),
              const Spacer(),
              if (t.sequence.isNotEmpty)
                Text('T#${t.sequence}', style: mono(9.5, c: C.slate)),
              if (timeText.isNotEmpty) ...[
                const SizedBox(width: 6),
                Text(timeText, style: ts(9, c: C.grey)),
              ],
            ],
          ),
          if (t.project.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text('${l.telemetryProject}: ${t.project}',
                style: ts(10, c: C.slate)),
          ],
          if (!t.hasData) ...[
            const SizedBox(height: 6),
            Text(l.telemetryWaiting, style: ts(10.5, c: C.grey)),
          ],
          if (t.hasData) ...[
            if (analog.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: analog),
            ],
            if (bits.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: bits),
            ],
            if (!t.hasMeta) ...[
              const SizedBox(height: 6),
              Text(l.telemetryRawOnly, style: ts(9.5, c: C.grey)),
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

  Widget _trendChartCard(Station s) {
    final (speed, alt) = _telData(s);
    if (speed.isEmpty && alt.isEmpty) return const SizedBox.shrink();
    final labelOf = <int, String>{
      600: S.of(context).range10m,
      1800: S.of(context).range30m,
      3600: S.of(context).range1h,
      10800: S.of(context).range3h,
      0: S.of(context).rangeAll,
    };
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart_rounded, size: 16, color: C.blue),
              SizedBox(width: 6),
              Text(
                S.of(context).telemetryTitle,
                style: ts(12, w: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (sec, label) in _telOptions)
                GestureDetector(
                  onTap: () => setState(() => _telSec = sec),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _telSec == sec ? C.blue : C.bgSoft,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _telSec == sec
                            ? C.blue
                            : C.border.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      labelOf[sec] ?? label,
                      style: ts(
                        9,
                        c: _telSec == sec ? Colors.white : C.slate,
                        w: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 2),
          if (speed.isNotEmpty) ...[
            _trendSubtitle(S.of(context).speedLabel, C.blue, 'km/h'),
            SizedBox(
              height: 84,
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
          if (speed.isNotEmpty && alt.isNotEmpty) SizedBox(height: 10),
          if (alt.isNotEmpty) ...[
            _trendSubtitle(S.of(context).altitude, C.purple, 'm'),
            SizedBox(
              height: 84,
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
    padding: const EdgeInsets.only(top: 8, bottom: 2),
    child: Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        SizedBox(width: 5),
        Text(
          '$title ($unit)',
          style: ts(10, c: C.slate, w: FontWeight.w600),
        ),
      ],
    ),
  );

  Widget _noteLine(String label, Widget value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 62,
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Text(label, style: ts(10, c: C.greyLight)),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: value),
      ],
    );
  }

  Widget? _textCard(BuildContext context, Station s) {
    final note = (s.comment ?? '').trim();
    final status = (s.statusText ?? '').trim();
    if (note.isEmpty && status.isEmpty) return null;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (note.isNotEmpty)
            _noteLine(
              S.of(context).callComment,
              StationNote(note, style: ts(12, c: C.slate)),
            ),
          if (note.isNotEmpty && status.isNotEmpty) const SizedBox(height: 8),
          if (status.isNotEmpty)
            _noteLine(
              S.of(context).txPartStatus,
              StationNote(
                status,
                style: ts(12, c: C.purple),
                icon: Icons.campaign_rounded,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    final satInfo = SatQso.decode(s.comment);
    final pkt = _repo.packets
        .where((p) => p.src == s.call)
        .take(5)
        .toList();
    final telemetry = _repo.telemetryFor(s.call);

    final related =
        _repo.stations
            .where((x) => x.baseCall == s.baseCall && x.call != s.call)
            .toList()
          ..sort((a, b) => a.call.compareTo(b.call));

    return FractionallySizedBox(
      heightFactor: 0.92,
      child: SafeArea(
        child: MaterialSurface(
          radius: 24,
          topOnly: true,
          child: Container(
            decoration: BoxDecoration(
              color: C.sheetFill,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.greyLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SymbolBadge(s, size: 56),
                            SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        s.call,
                                        style: ts(
                                          20,
                                          w: FontWeight.w800,
                                          ls: -0.4,
                                        ),
                                      ),
                                      StatusBadge(s.effectiveStatus),
                                      SourceBadge(s.heardVia,
                                          remote: s.remote),
                                    ],
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    localizedAprsSymbolName(context, s.symbol),
                                    style: ts(12, c: C.slate),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: Icon(
                                Icons.more_vert_rounded,
                                color: C.grey,
                              ),
                              tooltip: S.of(context).stationActions,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              onSelected: (v) => _onStationAction(v, s),
                              itemBuilder: (ctx) => [
                                PopupMenuItem(
                                  value: 'fav',
                                  child: Row(
                                    children: [
                                      Icon(
                                        s.favorite
                                            ? Icons.star_rounded
                                            : Icons.star_border_rounded,
                                        size: 18,
                                        color: C.orange,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        s.favorite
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
                                        _repo
                                                .isSubscribedStation(s.call)
                                            ? Icons.notifications_off_rounded
                                            : Icons.notifications_active_rounded,
                                        size: 18,
                                        color: C.blue,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        _repo
                                                .isSubscribedStation(s.call)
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
                            IconButton(
                              icon: Icon(Icons.close_rounded, color: C.grey),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _msg,
                                style: ts(13),
                                decoration: InputDecoration(
                                  hintText: S.of(context).sendMessageTo(s.call),
                                  hintStyle: ts(13, c: C.grey),
                                  filled: true,
                                  fillColor: C.bgSoft,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                if (_msg.text.isNotEmpty) {
                                  _repo.sendMessage(
                                    s.call,
                                    _msg.text.trim(),
                                  );
                                  _msg.clear();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(S.of(context).messageSent),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: C.blue,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: elev2(),
                                ),
                                child: const Icon(
                                  Icons.send_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),
                        _honorRow(s.call),
                        if (isHuangyanCall(s.call)) ...[
                          const SizedBox(height: 14),
                          const HuangyanIntroCard(),
                        ],
                        if (related.isNotEmpty) ...[
                          SizedBox(height: 14),
                          SoftCard(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.link_rounded,
                                      size: 15,
                                      color: C.cyan,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      '${S.of(context).relatedStations} (${related.length})',
                                      style: ts(
                                        12,
                                        c: C.cyan,
                                        w: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final r in related)
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.pop(context);
                                          showModalBottomSheet(
                                            context: context,
                                            backgroundColor: Colors.transparent,
                                            isScrollControlled: true,
                                            builder: (_) =>
                                                StationDetail(station: r),
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: C.cyanBg,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: C.cyan.withValues(
                                                alpha: 0.3,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 7,
                                                height: 7,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: r.status == St.offline
                                                      ? C.grey
                                                      : C.green,
                                                ),
                                              ),
                                              SizedBox(width: 5),
                                              Text(
                                                r.call,
                                                style: ts(
                                                  11,
                                                  c: C.cyan,
                                                  w: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _metric(
                                S.of(context).speedLabel,
                                s.speedStr,
                                Icons.speed_rounded,
                                C.blue,
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: _metric(
                                S.of(context).altitude,
                                s.altStr,
                                Icons.height_rounded,
                                C.purple,
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: _metric(
                                S.of(context).courseLabel,
                                s.course != null
                                    ? '${s.course!.toStringAsFixed(0)}°'
                                    : '--',
                                Icons.navigation_rounded,
                                C.cyan,
                              ),
                            ),
                          ],
                        ),
                        if (AprsPhg.decode(s.comment ?? '') case final phg?) ...[
                          const SizedBox(height: 12),
                          _phgCard(S.of(context), phg),
                        ],
                        if (OnAirInfo.decode(s.comment ?? '') case final air?) ...[
                          const SizedBox(height: 12),
                          _onAirCard(air),
                        ],
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _action(
                              Icons.content_copy_rounded,
                              S.of(context).copyCoords,
                              () {
                                Clipboard.setData(ClipboardData(text: s.posStr));
                                _toast(S.of(context).copiedCoordsValue(s.posStr));
                              },
                            ),
                            _action(
                              Icons.grid_4x4_rounded,
                              S.of(context).copyGrid,
                              () {
                                Clipboard.setData(ClipboardData(text: s.grid));
                                _toast(S.of(context).copiedGridValue(s.grid));
                              },
                            ),
                            _action(
                              Icons.map_rounded,
                              S.of(context).openInMap,
                              () {
                                _repo.focusOnMap(s);
                                Navigator.pop(context);
                              },
                            ),
                            _action(
                              Icons.navigation_rounded,
                              S.of(context).navigate,
                              () {
                                _openNavigation(s);
                              },
                            ),
                            _action(
                              Icons.explore_rounded,
                              S.of(context).openInOvital,
                              () => _openOvital(s),
                            ),
                            _action(
                              Icons.badge_rounded,
                              S.of(context).lookupQrz,
                              () => _openUrl(
                                'https://www.qrz.com/db/${s.baseCall}',
                              ),
                            ),
                            _action(
                              Icons.public_rounded,
                              S.of(context).lookupAprsFi,
                              () => _openUrl(
                                'https://aprs.fi/info/a/${s.call}',
                              ),
                            ),
                            _action(
                              Icons.travel_explore_rounded,
                              S.of(context).aprsTv,
                              () => _showAprsTvSheet(s),
                            ),
                            _action(
                              Icons.map_rounded,
                              S.of(context).viewOnOtherMaps,
                              () => openOnOtherMaps(
                                context,
                                label: s.call,
                                lat: s.lat,
                                lng: s.lng,
                              ),
                            ),
                          ],
                        ),
                        if (_textCard(context, s) != null) ...[
                          SizedBox(height: 14),
                          _textCard(context, s)!,
                        ],
                        if (_deviceCard(context, s) != null) ...[
                          SizedBox(height: 14),
                          _deviceCard(context, s)!,
                        ],
                        if (_repo.myStation != null) ...[
                          SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: C.blueBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: C.blue.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.navigation_rounded,
                                  color: C.blue,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  S
                                      .of(context)
                                      .distanceBearing(
                                        s
                                            .distKm(
                                              _repo.myLat!,
                                              _repo.myLng!,
                                            )
                                            .toStringAsFixed(1),
                                        s
                                            .bearingFrom(
                                              _repo.myLat!,
                                              _repo.myLng!,
                                            )
                                            .toStringAsFixed(0),
                                      ),
                                  style: ts(12, c: C.blue, w: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (s.wx != null) ...[
                          SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: C.cyanBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: C.cyan.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.cloud_rounded,
                                  color: C.cyan,
                                  size: 20,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    S.of(context).weatherDataValue(s.wx!),
                                    style: ts(12, c: C.cyan, w: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (telemetry != null) ...[
                          SizedBox(height: 12),
                          _aprsTelemetryCard(telemetry),
                        ],
                        SizedBox(height: 16),
                        SoftCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              KV(
                                S.of(context).grid,
                                s.grid,
                                icon: Icons.grid_4x4_rounded,
                              ),
                              SizedBox(height: 8),
                              if (satInfo != null) ...[
                                KV(
                                  S.of(context).satSatellite,
                                  '${satInfo.name} · ${satInfo.label}',
                                  icon: Icons.satellite_alt_rounded,
                                ),
                                SizedBox(height: 8),
                              ],
                              KV(
                                S.of(context).latitude,
                                fmtLat(s.lat, _repo.coordFmt),
                                icon: Icons.explore_rounded,
                              ),
                              SizedBox(height: 8),
                              KV(
                                S.of(context).longitude,
                                fmtLng(s.lng, _repo.coordFmt),
                                icon: Icons.explore_rounded,
                              ),
                              SizedBox(height: 8),
                              KV(
                                S.of(context).lastSeen,
                                localizedLastSeen(context, s),
                                icon: Icons.access_time_rounded,
                              ),
                              SizedBox(height: 8),
                              KV(
                                S.of(context).symbolLabel,
                                '${s.symbol}  ${localizedAprsSymbolName(context, s.symbol)}',
                                icon: Icons.tag_rounded,
                              ),
                            ],
                          ),
                        ),
                        if (s.path != null && s.path!.isNotEmpty) ...[
                          SizedBox(height: 14),
                          SoftCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.route_rounded,
                                      size: 14,
                                      color: C.orange,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      S.of(context).forwardingPath,
                                      style: ts(
                                        12,
                                        c: C.orange,
                                        w: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10),
                                Wrap(
                                  spacing: 2,
                                  runSpacing: 8,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: _buildPathHops(_pathHops(s.path!)),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  S.of(context).digipeaterTapHint,
                                  style: ts(9, c: C.greyLight),
                                ),
                              ],
                            ),
                          ),
                        ],
                        SizedBox(height: 14),
                        if (s.fmo != null && s.fmo!.isNotEmpty) ...[
                          SoftCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: C.greenBg,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.radio_rounded,
                                        color: C.green,
                                        size: 15,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      S.of(context).fmoInfo,
                                      style: ts(
                                        13,
                                        c: C.green,
                                        w: FontWeight.w700,
                                      ),
                                    ),
                                    Spacer(),
                                    GestureDetector(
                                      onTap: () {
                                        final txt = s.fmo!.entries
                                            .map((e) => '${e.key}: ${e.value}')
                                            .join('\n');
                                        Clipboard.setData(
                                          ClipboardData(text: txt),
                                        );
                                        _toast(S.of(context).copiedFmoInfo);
                                      },
                                      child: Icon(
                                        Icons.copy_rounded,
                                        color: C.grey,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10),
                                ...s.fmo!.entries.map(
                                  (e) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        Text(e.key, style: ts(11, c: C.slate)),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            e.value,
                                            textAlign: TextAlign.right,
                                            style: ts(
                                              11,
                                              c: C.ink,
                                              w: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 14),
                        ],
                        if (s.isAprslocusStation) ...[
                          SoftCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: C.blueBg,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.terminal_rounded,
                                        color: C.blue,
                                        size: 15,
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      S.of(context).aprslocusInfo,
                                      style: ts(
                                        13,
                                        c: C.blue,
                                        w: FontWeight.w700,
                                      ),
                                    ),
                                    Spacer(),
                                    GestureDetector(
                                      onTap: () {
                                        final txt =
                                            (s.aprslocus ??
                                                    _aprslocusFromComment(s))
                                                .entries
                                                .map(
                                                  (e) => '${e.key}: ${e.value}',
                                                )
                                                .join('\n');
                                        Clipboard.setData(
                                          ClipboardData(text: txt),
                                        );
                                        _toast(S.of(context).copiedAprslocusInfo);
                                      },
                                      child: Icon(
                                        Icons.copy_rounded,
                                        color: C.grey,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 10),
                                ..._aprslocusEntries(s).entries.map(
                                  (e) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      children: [
                                        Text(e.key, style: ts(11, c: C.slate)),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            e.value,
                                            textAlign: TextAlign.right,
                                            style: ts(
                                              11,
                                              c: C.ink,
                                              w: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 14),
                        ],
                        SoftCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.route_rounded,
                                    size: 16,
                                    color: C.slate,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    S.of(context).trackPoints(s.track.length),
                                    style: ts(12, c: C.slate, w: FontWeight.w600),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10),
                              SizedBox(
                                height: 90,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: _TrackPainter(s.track, s.color),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (s.telemetry.isNotEmpty) ...[
                          SizedBox(height: 14),
                          _trendChartCard(s),
                        ],
                        SizedBox(height: 14),
                        if (pkt.isNotEmpty) ...[
                          Text(
                            S.of(context).recentPackets,
                            style: ts(13, w: FontWeight.w600),
                          ),
                          SizedBox(height: 8),
                          ...pkt.map(
                            (p) => Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: C.bgSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                p.raw,
                                style: mono(10, c: C.slate),
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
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
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.devices_rounded, size: 14, color: C.indigo),
              SizedBox(width: 6),
              Text(
                S.of(context).deviceInfoTitle,
                style: ts(12, c: C.indigo, w: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 10),
          if (showCall && !isSelf)
            ...[KV(S.of(context).deviceToCall, toCall, icon: Icons.tag_rounded), SizedBox(height: 8)],
          if (name != null) ...[KV(S.of(context).deviceModel, name, icon: Icons.router_rounded), SizedBox(height: 8)],
          if (clsLabel.isNotEmpty)
            KV(S.of(context).deviceClass, clsLabel, icon: Icons.category_rounded),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) {
    final w = (MediaQuery.of(context).size.width - 64) / 4;
    return SizedBox(
      width: w.clamp(70.0, 110.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: C.bgSoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: C.border),
          ),
          child: Column(
            children: [
              Icon(icon, size: 16, color: C.blue),
              SizedBox(height: 3),
              Text(
                label,
                style: ts(10, c: C.slate, w: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAprsTvSheet(Station s) async {
    final loc = S.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.greyLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.travel_explore_rounded,
                        size: 18,
                        color: C.blue,
                      ),
                      const SizedBox(width: 8),
                      Text(loc.aprsTv, style: T.h3),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          s.call,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(12, c: C.grey, w: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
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
                const SizedBox(height: 10),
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: C.blueBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: C.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: ts(13, w: FontWeight.w700)),
                  const SizedBox(height: 1),
                  Text(
                    url.replaceFirst('https://', ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(10, c: C.grey),
                  ),
                ],
              ),
            ),
            Icon(Icons.open_in_new_rounded, size: 16, color: C.grey),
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
    } catch (_) {
      _toast(S.of(context).linkOpenFailed);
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
      } catch (_) {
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
    _toast(S.of(context).navigationUnavailable);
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
          padding: const EdgeInsets.only(top: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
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
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: h.color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: h.color.withValues(alpha: 0.5)),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(h.icon, size: 14, color: h.color),
                      const SizedBox(width: 5),
                      Text(h.labelOf(honorLangOf(context)),
                          style: TextStyle(
                              fontSize: 11,
                              color: h.color,
                              fontWeight: FontWeight.w700)),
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

  Future<void> _shareStation(Station s) async {
    final st = _repo;
    final loc = S.of(context);
    final partners = MessagingCoordinator.partnersOf(
        st.messages, st.chatGroups, st.stations)
      ..remove(s.call);
    if (!st.connected) {
      _toast(loc.chatNeedConnect);
      return;
    }
    final target = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 18,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          loc.shareStationPick,
                          style: ts(14, w: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
                if (partners.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    child: Text(loc.noConversations, style: ts(12, c: C.grey)),
                  )
                else
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final p in partners)
                          ListTile(
                            dense: true,
                            leading: Icon(Icons.person_rounded,
                                size: 18, color: C.blue),
                            title: Text(p, style: ts(13, w: FontWeight.w600)),
                            onTap: () => Navigator.pop(ctx, p),
                          ),
                        const SizedBox(height: 6),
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
    if (st.sendLocation(target, s.lat, s.lng, asStation: s.call)) {
      _toast(loc.shareStationSent(s.call));
    } else {
      _toast(loc.needFixToSendLocation);
    }
  }

  Future<void> _onStationAction(String action, Station s) async {
    final st = _repo;
    if (action == 'share') {
      await _shareStation(s);
      return;
    }
    if (action == 'fav') {
      st.toggleFavorite(s.call);
      if (!mounted) return;
      setState(() {});
      return;
    }
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: s.call));
      if (!mounted) return;
      _toast(S.of(context).callsignCopied);
      return;
    }
    if (action == 'sub') {
      final on = st.toggleStationSubscription(s.call);
      if (!mounted) return;
      setState(() {});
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
    st.removeContact(s.call);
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

  List<Widget> _buildPathHops(List<({String call, bool isClickable})> hops) {
    final widgets = <Widget>[];
    for (var i = 0; i < hops.length; i++) {
      if (i > 0) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              Icons.arrow_forward_rounded,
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
            onTap: () => _jumpToHop(hop.call),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: C.orangeBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: C.orange.withValues(alpha: 0.35)),
              ),
              child: Text(
                hop.call,
                style: ts(11, c: C.orange, w: FontWeight.w700),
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
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              hop.call,
              style: ts(10, c: C.grey, w: FontWeight.w500),
            ),
          ),
        );
      }
    }
    return widgets;
  }

  void _jumpToHop(String call) {
    final target = _repo.stations
        .where((s) => s.call.toUpperCase() == call.toUpperCase())
        .firstOrNull;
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: C.green.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.green.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          Icon(Icons.radio_rounded, size: 16, color: C.green),
          const SizedBox(width: 8),
          Text(l.onAirFreq, style: ts(11, c: C.slate, w: FontWeight.w600)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              air.label,
              style: ts(12, c: C.green, w: FontWeight.w700),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _phgCard(S l, ({int watts, int heightM, int gainDb, String dir}) phg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: C.orangeBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.orange.withValues(alpha: 0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.bolt_rounded, size: 15, color: C.orange),
          const SizedBox(width: 6),
          Text(l.phgTitle,
              style: ts(12, c: C.orange, w: FontWeight.w800, ls: 0.3)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _phgCell(l.phgPower, '${phg.watts} W')),
          Expanded(child: _phgCell(l.phgHeight, '${phg.heightM} m')),
          Expanded(child: _phgCell(l.phgGain, '${phg.gainDb} dB')),
          Expanded(
            child: _phgCell(
              l.phgDirection,
              phg.dir == '360°' ? l.phgOmni : phg.dir,
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _phgCell(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: ts(9, c: C.slate, ls: 0.2)),
          const SizedBox(height: 2),
          Text(value,
              style: ts(13, c: C.orange, w: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      );

  Widget _metric(String label, String value, IconData icon, Color c) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Icon(icon, color: c, size: 18),
          SizedBox(height: 6),
          Text(
            value,
            style: ts(13, c: c, w: FontWeight.w700),
          ),
          Text(
            label,
            style: ts(9, c: C.grey, w: FontWeight.w600, ls: 0.8),
          ),
        ],
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  final List<TrackPt> pts;
  final Color color;
  _TrackPainter(this.pts, this.color);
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
  bool shouldRepaint(covariant _TrackPainter old) => old.pts != pts;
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
