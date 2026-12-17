import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../domain/repositories/hr_alarm_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import 'hr_alarm_view_model.dart';

class HrAlarmWatcher extends StatelessWidget {
  final Widget child;
  final HrAlarmViewModel? viewModel;

  const HrAlarmWatcher({
    super.key,
    required this.child,
    this.viewModel,
  });

  static const double nearbyRadiusKm = 100;

  static const int maxTargets = 5;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<HrAlarmViewModel>.value(
        value: vm,
        child: _HrAlarmView(child: child),
      );
    }
    return ChangeNotifierProvider<HrAlarmViewModel>(
      create: (ctx) => HrAlarmViewModel(repo: ctx.read<HrAlarmRepository>()),
      child: _HrAlarmView(child: child),
    );
  }
}

class _HrAlarmView extends StatefulWidget {
  final Widget child;

  const _HrAlarmView({required this.child});

  @override
  State<_HrAlarmView> createState() => _HrAlarmViewState();
}

class _HrAlarmViewState extends State<_HrAlarmView> {
  int _lastSeq = 0;
  int _lastCrashSeq = 0;
  bool _showing = false;
  late final HrAlarmViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<HrAlarmViewModel>();
    _lastSeq = _vm.state.hrAlarmSeq;
    _lastCrashSeq = _vm.state.crashAlarmSeq;
    _vm.addListener(_onState);
  }

  @override
  void dispose() {
    _vm.removeListener(_onState);
    super.dispose();
  }

  void _onState() {
    if (!mounted) return;
    final st = _vm.state;
    final hrSeq = st.hrAlarmSeq;
    final crashSeq = st.crashAlarmSeq;
    final hrNew = hrSeq != _lastSeq;
    final crashNew = crashSeq != _lastCrashSeq;
    if (!hrNew && !crashNew) return;
    _lastSeq = hrSeq;
    _lastCrashSeq = crashSeq;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_show(crash: crashNew && !hrNew));
    });
  }

  Future<void> _show({bool crash = false}) async {
    if (_showing) return;
    final st = _vm.state;
    final bpm = st.hrAlarm;
    final isCrash = crash || (bpm == null && st.crashAlarm != null);
    if (isCrash && st.crashAlarm == null) return;
    if (!isCrash && bpm == null) return;
    final s = S.of(context);
    _showing = true;
    final isFall = isCrash && st.isFall;
    final action = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        icon: Icon(
          isCrash
              ? (isFall ? Icons.personal_injury_rounded : Icons.car_crash_rounded)
              : Icons.favorite_rounded,
          color: C.red,
          size: 34,
        ),
        title: Text(
            isCrash
                ? (isFall ? s.crashFallAlarmTitle : s.crashAlarmTitle)
                : s.hrAlarmTitle,
            style: ts(16, w: FontWeight.w800)),
        content: Text(
          isCrash
              ? (isFall ? s.crashFallAlarmBody : s.crashAlarmBody)
              : s.hrAlarmBody('$bpm', '${st.hrAlarmLow}', '${st.hrAlarmHigh}'),
          style: ts(13, h: 1.5),
        ),
        actionsAlignment: MainAxisAlignment.spaceBetween,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'dismiss'),
            child: Text(s.hrAlarmDismiss),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'sos'),
            child: Text(s.hrAlarmSendNearby,
                style: ts(13, c: C.orange, w: FontWeight.w700)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red),
            onPressed: () => Navigator.pop(ctx, 'call'),
            child: Text(s.hrAlarmCall),
          ),
        ],
      ),
    );
    _showing = false;
    if (!mounted) return;
    switch (action) {
      case 'call':
        unawaited(_call(st.emergencyTel));
      case 'sos':
        await _sendNearby();
      default:
        _clear(isCrash);
    }
  }

  void _clear(bool isCrash) {
    if (isCrash) {
      _vm.clearCrashAlarm();
    } else {
      _vm.clearHrAlarm();
    }
  }

  Future<void> _call(String number) async {
    final s = S.of(context);
    try {
      final ok = await launchUrl(Uri.parse('tel:$number'));
      if (!ok) _toast(s.hrAlarmNoDialer);
    } catch (_) {
      _toast(s.hrAlarmNoDialer);
    }
    _vm.clearAllAlarms();
  }

  Future<void> _sendNearby() async {
    final s = S.of(context);
    final targets = _vm.nearbyStations(HrAlarmWatcher.nearbyRadiusKm,
        limit: HrAlarmWatcher.maxTargets);
    if (targets.isEmpty) {
      _toast(s.hrAlarmNoNearby);
      _vm.clearAllAlarms();
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        title: Text(s.hrAlarmSendConfirmTitle, style: ts(15, w: FontWeight.w800)),
        content: Text(
          s.hrAlarmSendConfirmBody(
            '${targets.length}',
            targets.map((t) => t.call).join('、'),
          ),
          style: ts(13, h: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.orange),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.hrAlarmSendNearby),
          ),
        ],
      ),
    );
    if (ok != true) {
      _vm.clearAllAlarms();
      return;
    }
    final sent = _vm.sendNearby(targets);
    if (!mounted) return;
    _toast(s.hrAlarmSent('$sent'));
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
