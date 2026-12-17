import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/device/device_info.dart';
import '../../l10n/app_localizations.dart';
import '../../model/station.dart';
import '../../domain/repositories/station_stats_repository.dart';
import '../theme/theme.dart';
import '../presentation/station_presentation.dart';
import 'stats_panel_view_model.dart';

class StationStatsPanel extends StatelessWidget {
  final StationStatsViewModel? viewModel;

  const StationStatsPanel({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<StationStatsViewModel>.value(
        value: vm,
        child: const _StationStatsView(),
      );
    }
    return ChangeNotifierProvider<StationStatsViewModel>(
      create: (ctx) => StationStatsViewModel(
        repo: ctx.read<StationStatsRepository>(),
        resolveDeviceClassKey: (s) => s.deviceClassKey,
      ),
      child: const _StationStatsView(),
    );
  }
}

class _StationStatsView extends StatefulWidget {
  const _StationStatsView();

  @override
  State<_StationStatsView> createState() => _StationStatsViewState();
}

class _StationStatsViewState extends State<_StationStatsView> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<StationStatsViewModel>().state;
    final loc = AppLocalizations.of(context);
    final zh =
        (Localizations.maybeLocaleOf(context)?.languageCode ?? 'zh') == 'zh';

    String typeLabel(TypeGroup t) {
      switch (t) {
        case TypeGroup.mobile:
          return loc.mobile;
        case TypeGroup.fixed:
          return loc.fixed;
        case TypeGroup.infra:
          return loc.infrastructure;
        case TypeGroup.wx:
          return loc.weather;
        case TypeGroup.fmo:
          return 'FMO';
        case TypeGroup.other:
          return loc.otherType;
      }
    }

    final typeDists = <StationStatsDist>[
      for (final d in s.types)
        StationStatsDist(
          typeLabel(TypeGroup.values
              .firstWhere((t) => StationStatsViewModel.typeName(t) == d.name)),
          d.count,
        ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 2, bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _card(
            title: loc.statsOverview,
            icon: Icons.insights_rounded,
            child: Column(children: [
              Row(children: [
                _hero(loc.statsTotalRx, _num(s.totalRx), C.blue),
                const SizedBox(width: 10),
                _hero(loc.statsStationsTotal, _num(s.total), C.ink),
              ]),
              const SizedBox(height: 14),
              _hairline(),
              const SizedBox(height: 12),
              Row(children: [
                _stat(loc.statsTotalTx, _num(s.totalTx), C.purple),
                _stat(
                  loc.statsRate,
                  s.perMin > 0 ? loc.statsPerMin('${s.perMin}') : '0',
                  C.green,
                ),
                _stat(
                  loc.statsConn,
                  s.connected ? loc.statsConnected : loc.statsDisconnected,
                  s.connected ? C.green : C.grey,
                ),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                _stat(loc.statsCap, _num(s.maxStations), C.grey),
                _stat(loc.statsAprslocusUsers, _num(s.aprslocus), C.purple),
                _stat(loc.statsMovingCount, _num(s.moving), C.blue),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                if (s.myGrid != null)
                  _stat(loc.statsMyGrid, s.myGrid!, C.cyan)
                else
                  _stat(loc.statsMovingCount, _num(s.moving), C.blue),
                _stat(loc.statsLastHeard,
                    s.lastHeard == null ? '--' : _ago(s.lastHeard!, loc), C.green,
                    sub: s.lastCall),
                _stat(
                    loc.statsFarthest,
                    s.farKm == null ? '--' : '${s.farKm!.round()} km',
                    C.orange,
                    sub: s.farCall),
              ]),
            ]),
          ),
          const SizedBox(height: 10),

          _card(
            title: loc.statsStatusDist,
            icon: Icons.pie_chart_rounded,
            child: _bars(
              [
                StationStatsDist(loc.online, s.online),
                StationStatsDist(loc.moving, s.moving),
                StationStatsDist(loc.stationary, s.stopped),
                StationStatsDist(loc.offline, s.offline),
              ],
              total: s.online + s.offline,
              colors: [C.green, C.blue, C.yellow, C.grey],
            ),
          ),
          const SizedBox(height: 10),

          _card(
            title: loc.statsTypeDist,
            icon: Icons.category_rounded,
            child: typeDists.isEmpty
                ? _empty(loc.statsNoData)
                : _bars(typeDists,
                    total: typeDists.fold(0, (a, b) => a + b.count)),
          ),
          const SizedBox(height: 10),

          _card(
            title: loc.statsGridDist,
            icon: Icons.grid_on_rounded,
            subtitle: loc.statsGridHint,
            trailing:
                s.grids.isEmpty ? null : loc.statsGridCount('${s.grids.length}'),
            child: s.grids.isEmpty
                ? _empty(loc.statsGridEmpty)
                : _bars(s.grids,
                    total: s.grids.fold(0, (a, b) => a + b.count),
                    showRank: true),
          ),
          const SizedBox(height: 10),

          _card(
            title: loc.statsDeviceDist,
            icon: Icons.devices_other_rounded,
            child: s.devs.isEmpty
                ? _empty(loc.statsNoData)
                : _bars(
                    [
                      for (final d in s.devs)
                        StationStatsDist(
                            DeviceClassNames.labelOf(d.name, zh), d.count),
                    ],
                    total: s.devs.fold(0, (a, b) => a + b.count),
                  ),
          ),
          const SizedBox(height: 10),

          _card(
            title: loc.statsOther,
            icon: Icons.speed_rounded,
            child: Row(children: [
              _stat(loc.statsOnlineRate, '${s.onlineRatePct}%', C.green),
              _stat(loc.statsGridCountLabel, _num(s.grids.length), C.cyan),
              _stat(loc.statsPackets, _num(s.packetsCount), C.slate),
            ]),
          ),
        ],
      ),
    );
  }

  static String _ago(DateTime t, AppLocalizations loc) {
    final d = DateTime.now().difference(t);
    if (d.inSeconds < 60) return loc.secondsAgo(d.inSeconds);
    if (d.inMinutes < 60) return loc.minutesAgo(d.inMinutes);
    if (d.inHours < 24) return loc.hoursAgo(d.inHours);
    return loc.daysAgo(d.inDays);
  }

  static String _num(int v) {
    final s = v.toString();
    if (s.length <= 4) return s;
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }

  Widget _hairline() => Container(
        width: double.infinity,
        height: 1,
        color: C.border,
      );

  Widget _card({
    required String title,
    required IconData icon,
    required Widget child,
    String? subtitle,
    String? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: C.surfaceFill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 14, color: C.blue),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                style: ts(12, w: FontWeight.w800),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Spacer(),
            if (trailing != null)
              Flexible(
                child: Text(
                  trailing,
                  style: ts(10, c: C.grey, w: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
          ]),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(subtitle, style: ts(9, c: C.grey)),
            ),
          const SizedBox(height: 11),
          child,
        ],
      ),
    );
  }

  Widget _empty(String msg) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(msg, style: ts(11, c: C.grey)),
      );

  Widget _hero(String label, String value, Color c) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ts(26, w: FontWeight.w900, c: c, ls: -0.5)),
          const SizedBox(height: 2),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ts(10, c: C.grey)),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color c, {String? sub}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ts(13, w: FontWeight.w800, c: c)),
          const SizedBox(height: 1),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ts(9, c: C.grey)),
          if (sub != null && sub.isNotEmpty)
            Text(sub,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(9, w: FontWeight.w700, c: C.slate)),
        ],
      ),
    );
  }

  Widget _bars(
    List<StationStatsDist> items, {
    required int total,
    List<Color>? colors,
    bool showRank = false,
  }) {
    if (items.isEmpty) return _empty('--');
    final maxN = items.first.count;
    final out = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final it = items[i];
      final col = colors != null ? colors[i % colors.length] : C.blue;
      final frac = maxN > 0 ? it.count / maxN : 0.0;
      final top3 = showRank && i < 3;
      out.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          if (showRank)
            Container(
              width: 18,
              height: 18,
              alignment: Alignment.center,
              margin: const EdgeInsets.only(right: 7),
              decoration: BoxDecoration(
                color: top3 ? C.blue.withValues(alpha: 0.14) : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('${i + 1}',
                  style: ts(9,
                      w: FontWeight.w800,
                      c: top3 ? C.blue : C.greyLight)),
            )
          else
            Container(
              width: 7,
              height: 7,
              margin: const EdgeInsets.only(left: 2, right: 9),
              decoration: BoxDecoration(color: col, shape: BoxShape.circle),
            ),
          SizedBox(
            width: showRank ? 46 : 58,
            child: Text(it.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(11,
                    w: showRank ? FontWeight.w800 : FontWeight.w600,
                    ls: showRank ? 0.4 : 0)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: frac,
                minHeight: 6,
                backgroundColor: C.greyBg,
                valueColor: AlwaysStoppedAnimation<Color>(
                    showRank && !top3 ? col.withValues(alpha: 0.45) : col),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 36,
            child: Text(_num(it.count),
                textAlign: TextAlign.right,
                style: ts(11, w: FontWeight.w700)),
          ),
        ]),
      ));
    }
    return Column(children: out);
  }
}
