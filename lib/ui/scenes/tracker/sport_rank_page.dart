import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../navigation/station_pages.dart';
import '../../../domain/health/steps_status.dart';
import '../../../domain/repositories/sport_rank_repository.dart';
import '../../../domain/result.dart';
import '../../../model/station.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'sport_rank_view_model.dart';

class SportRankPage extends StatelessWidget {
  final SportRankViewModel? viewModel;

  const SportRankPage({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<SportRankViewModel>.value(
        value: vm,
        child: const _SportRankView(),
      );
    }
    return ChangeNotifierProvider<SportRankViewModel>(
      create: (ctx) =>
          SportRankViewModel(repo: ctx.read<SportRankRepository>()),
      child: const _SportRankView(),
    );
  }
}

class _SportRankView extends StatelessWidget {
  const _SportRankView();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.watch<SportRankViewModel>();
    final st = vm.state;

    if (!st.beaconIncludeSteps) {
      return SettingsPageShell(
        title: s.sportRank,
        subtitle: s.sportRankDesc,
        icon: Icons.leaderboard_rounded,
        color: C.green,
        body: Column(children: [
          _gateCard(context, vm, st),
          const SizedBox(height: 16),
          _meCard(context, vm, st),
          const SizedBox(height: 24),
        ]),
      );
    }

    final ranked = st.ranked;
    final mySteps = st.stepsToday;
    final myRank = st.myRank;
    final noSteps = st.noSteps;

    return SettingsPageShell(
      title: s.sportRank,
      subtitle: s.sportRankDesc,
      icon: Icons.leaderboard_rounded,
      color: C.green,
      body: Column(children: [
        SettingsHint(s.sportRankNote, color: C.orange),
        const SizedBox(height: 12),
        _meCard(context, vm, st),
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

  Future<void> _requestPermission(
    BuildContext context,
    SportRankViewModel vm,
  ) async {
    await vm.requestStepsPermissionCommand.execute();
    if (!context.mounted) return;
    final res = vm.requestStepsPermissionCommand.result;
    if (res is Ok<bool>) {
      final s = S.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res.value ? s.stepsGranted : s.stepsDenied),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Widget _gateCard(
    BuildContext context,
    SportRankViewModel vm,
    SportRankState st,
  ) {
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
                onPressed: st.permissionBusy
                    ? null
                    : () => _requestPermission(context, vm),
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
              onPressed: () => vm.setBeaconIncludeSteps(true),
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

  Widget _meCard(
    BuildContext context,
    SportRankViewModel vm,
    SportRankState st,
  ) {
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
                onPressed: st.permissionBusy
                    ? null
                    : () => _requestPermission(context, vm),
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
            onChanged: vm.setBeaconIncludeSteps),
        SettingsHint(
          st.beaconIncludeSteps ? s.stepsHint : s.sportRankGateWhatSent,
          color: C.grey,
        ),
      ],
    );
  }

  Widget _rankTile(
      BuildContext context, SportRankState st, int rank, Station x, int steps) {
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
      onTap: () => _open(context, x),
    );
  }

  Widget _myRankTile(
      BuildContext context, SportRankState st, int rank, int steps) {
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

  Widget _noStepsTile(BuildContext context, SportRankState st, Station x) {
    return SettingsNavRow(
      title: x.call,
      subtitle: _lineInfo(context, st, x),
      icon: Icons.person_outline_rounded,
      color: C.grey,
      onTap: () => _open(context, x),
    );
  }

  String _lineInfo(BuildContext context, SportRankState st, Station x) {
    final ago = _ago(context, x.lastHeard);
    final lat = st.myLat, lng = st.myLng;
    if (lat == null || lng == null) return ago;
    if (x.lat == 0 && x.lng == 0) return ago;
    final km = x.distKm(lat, lng);
    if (km.isNaN || km.isInfinite || km <= 0) return ago;
    return '${km.toStringAsFixed(1)}km · $ago';
  }

  void _open(BuildContext context, Station x) {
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
