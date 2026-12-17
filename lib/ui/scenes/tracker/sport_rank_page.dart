import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../model/station.dart';
import '../../widgets/settings_widgets.dart';
import '../../../app/station_pages.dart';
import '../../../domain/health/steps_status.dart';
import '../../../domain/radio/rf_to_call.dart';
import '../../../domain/repositories/sport_rank_repository.dart';
import '../map/station_detail.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

class SportRankPage extends StatefulWidget {
  const SportRankPage({super.key});

  @override
  State<SportRankPage> createState() => _SportRankPageState();
}

class _SportRankPageState extends State<SportRankPage> {
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.read<SportRankRepository>();

    if (!st.beaconIncludeSteps) {
      return SettingsPageShell(
        title: s.sportRank,
        subtitle: s.sportRankDesc,
        icon: Icons.leaderboard_rounded,
        color: C.green,
        body: Column(children: [
          _gateCard(context, st),
          const SizedBox(height: 16),
          _meCard(context, st),
          const SizedBox(height: 24),
        ]),
      );
    }

    final ranked = st.sportRank();
    final mySteps = st.stepsToday;
    final iAmListed = ranked.any((e) => e.$1.call == st.myFullCall);
    final myRank = (mySteps <= 0 || iAmListed)
        ? -1
        : 1 + ranked.where((e) => e.$2 > mySteps).length;

    final noSteps = st.stations
        .where((x) =>
            x.toCall == RfToCall.apaloc &&
            !RegExp(r'STEPS=\d+').hasMatch(x.comment ?? '') &&
            x.call != st.myFullCall)
        .toList()
      ..sort((a, b) => b.lastHeard.compareTo(a.lastHeard));

    return SettingsPageShell(
      title: s.sportRank,
      subtitle: s.sportRankDesc,
      icon: Icons.leaderboard_rounded,
      color: C.green,
      body: Column(children: [
        SettingsHint(s.sportRankNote, color: C.orange),
        const SizedBox(height: 12),
        _meCard(context, st),
        const SizedBox(height: 16),
        SettingsSectionCard(
          title: s.sportRankToday,
          icon: Icons.emoji_events_rounded,
          color: C.green,
          children: [
            if (ranked.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Text(s.sportRankEmpty,
                    style: ts(12, c: C.grey, h: 1.5)),
              )
            else ...[
              for (var i = 0; i < ranked.length; i++) ...[
                if (myRank == i + 1)
                  _myRankTile(context, st, myRank, mySteps),
                _rankTile(context, st, i + 1, ranked[i].$1, ranked[i].$2),
              ],
              if (myRank == ranked.length + 1)
                _myRankTile(context, st, myRank, mySteps),
            ],
          ],
        ),
        if (noSteps.isNotEmpty) ...[
          const SizedBox(height: 16),
          SettingsSectionCard(
            title: s.sportRankNoSteps,
            icon: Icons.person_search_rounded,
            color: C.grey,
            children: [
              for (final x in noSteps.take(10)) _noStepsTile(context, st, x),
            ],
          ),
        ],
        const SizedBox(height: 24),
      ]),
    );
  }

  Widget _gateCard(BuildContext context, SportRankRepository st) {
    final s = S.of(context);
    return SettingsSectionCard(
      title: s.sportRankGateTitle,
      subtitle: s.sportRankGateSubtitle,
      icon: Icons.lock_outline_rounded,
      color: C.orange,
      children: [
        SettingsHint(s.sportRankGateBody, color: C.orange),
        SettingsHint(s.sportRankGateWhatSent, color: C.grey),
        if (!st.hasStepSensor)
          SettingsHint(s.sportRankGateNoSensor, color: C.grey)
        else if (st.stepsRaw < 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final ok = await st.requestStepsPermission();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(ok ? s.stepsGranted : s.stepsDenied),
                    behavior: SnackBarBehavior.floating,
                  ));
                  setState(() {});
                },
                icon: const Icon(Icons.directions_walk_rounded, size: 16),
                label: Text(s.stepsGrant),
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.orange,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  textStyle: ts(12, w: FontWeight.w600),
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
          child: SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton.icon(
              onPressed: () => setState(() => st.setBeaconIncludeSteps(true)),
              icon: const Icon(Icons.upload_rounded, size: 18),
              label: Text(s.sportRankGateEnable),
              style: FilledButton.styleFrom(
                backgroundColor: C.green,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _meCard(BuildContext context, SportRankRepository st) {
    final s = S.of(context);
    return SettingsSectionCard(
      title: s.sportRankMe,
      subtitle: st.myFullCall,
      icon: Icons.directions_walk_rounded,
      color: C.blue,
      children: [
        SettingsRow2(
          s.stepsTodayLabel,
          switch (st.stepsStatus) {
            StepsStatus.ok => s.stepsCount('${st.stepsToday}'),
            StepsStatus.waiting => s.stepsWaiting,
            StepsStatus.needPermission => s.stepsNeedPermission,
            StepsStatus.unsupported => s.stepsUnsupported,
          },
          valueColor: switch (st.stepsStatus) {
            StepsStatus.ok => C.green,
            StepsStatus.waiting => C.slate,
            StepsStatus.needPermission => C.orange,
            StepsStatus.unsupported => C.grey,
          },
        ),
        if (st.stepsStatus == StepsStatus.needPermission)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final ok = await st.requestStepsPermission();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(ok ? s.stepsGranted : s.stepsDenied),
                    behavior: SnackBarBehavior.floating,
                  ));
                  setState(() {});
                },
                icon: const Icon(Icons.directions_walk_rounded, size: 16),
                label: Text(s.stepsGrant),
                style: OutlinedButton.styleFrom(
                  foregroundColor: C.orange,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  textStyle: ts(12, w: FontWeight.w600),
                ),
              ),
            ),
          ),
        SettingsSwitch(s.beaconIncludeSteps,
            value: st.beaconIncludeSteps,
            onChanged: (v) =>
                setState(() => st.setBeaconIncludeSteps(v))),
        SettingsHint(
          st.beaconIncludeSteps ? s.stepsHint : s.sportRankGateWhatSent,
          color: C.grey,
        ),
      ],
    );
  }

  Widget _rankTile(
      BuildContext context, SportRankRepository st, int rank, Station x, int steps) {
    final s = S.of(context);
    final medal = switch (rank) {
      1 => const Color(0xFFC9A227),
      2 => const Color(0xFF9CA3AF),
      3 => const Color(0xFFB45309),
      _ => C.grey,
    };
    final mine = x.call == st.myFullCall;
    return SettingsNavRow(
      title: '$rank. ${x.call}${mine ? ' · ${s.sportRankMe}' : ''}',
      subtitle: _lineInfo(context, st, x),
      icon: rank <= 3 ? Icons.emoji_events_rounded : Icons.person_rounded,
      color: medal,
      trailing: s.stepsCount('$steps'),
      onTap: () => _open(context, st, x),
    );
  }

  Widget _myRankTile(BuildContext context, SportRankRepository st, int rank, int steps) {
    final s = S.of(context);
    final medal = switch (rank) {
      1 => const Color(0xFFC9A227),
      2 => const Color(0xFF9CA3AF),
      3 => const Color(0xFFB45309),
      _ => C.green,
    };
    return SettingsNavRow(
      title: '$rank. ${st.myFullCall} · ${s.sportRankMe}',
      subtitle: s.stepsTodayLabel,
      icon: rank <= 3 ? Icons.emoji_events_rounded : Icons.person_rounded,
      color: medal,
      trailing: s.stepsCount('$steps'),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(s.stepsHint, style: ts(12, c: Colors.white)),
          backgroundColor: C.ink,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      },
    );
  }

  Widget _noStepsTile(BuildContext context, SportRankRepository st, Station x) {
    return SettingsNavRow(
      title: x.call,
      subtitle: _lineInfo(context, st, x),
      icon: Icons.person_outline_rounded,
      color: C.grey,
      onTap: () => _open(context, st, x),
    );
  }

  String _lineInfo(BuildContext context, SportRankRepository st, Station x) {
    final ago = _ago(context, x.lastHeard);
    final lat = st.myLat, lng = st.myLng;
    if (lat == null || lng == null) return ago;
    if (x.lat == 0 && x.lng == 0) return ago;
    final km = x.distKm(lat, lng);
    if (km.isNaN || km.isInfinite || km <= 0) return ago;
    return '${km.toStringAsFixed(1)}km · $ago';
  }

  void _open(BuildContext context, SportRankRepository st, Station x) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => buildStationDetail(sheetContext, x),
    );
  }

  String _ago(BuildContext context, DateTime t) {
    final s = S.of(context);
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return s.timeJustNow;
    if (d.inMinutes < 60) return s.minutesAgo(d.inMinutes);
    if (d.inHours < 24) return s.hoursAgo(d.inHours);
    return s.daysAgo(d.inDays);
  }
}
