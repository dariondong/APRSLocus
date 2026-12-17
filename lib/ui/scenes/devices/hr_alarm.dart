import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../domain/repositories/hr_alarm_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

class HrAlarmWatcher extends StatefulWidget {
  final Widget child;

  const HrAlarmWatcher({
    super.key,
    required this.child,
  });

  static const double nearbyRadiusKm = 100;

  static const int maxTargets = 5;

  @override
  State<HrAlarmWatcher> createState() => _HrAlarmWatcherState();
}

class _HrAlarmWatcherState extends State<HrAlarmWatcher> {
  int _lastSeq = 0;

  int _lastCrashSeq = 0;

  bool _showing = false;

  late final HrAlarmRepository st;

  @override
  void initState() {
    super.initState();
    st = context.read<HrAlarmRepository>();
    _lastSeq = st.hrAlarmSeq;
    _lastCrashSeq = st.crashAlarmSeq;
    st.addListener(_onState);
  }

  @override
  void dispose() {
    st.removeListener(_onState);
    super.dispose();
  }

  void _onState() {
    if (!mounted) return;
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
    final bpm = st.hrAlarm;
    final isCrash = crash || (bpm == null && st.crashAlarm != null);
    if (isCrash && st.crashAlarm == null) return;
    if (!isCrash && bpm == null) return;
    final s = S.of(context);
    _showing = true;
    final isFall = isCrash && st.crashAlarmKind == 'fall';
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
      st.clearCrashAlarm();
    } else {
      st.clearHrAlarm();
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
    st.clearHrAlarm();
    st.clearCrashAlarm();
  }

  Future<void> _sendNearby() async {
    final s = S.of(context);
    final targets = st.nearbyStations(HrAlarmWatcher.nearbyRadiusKm,
        limit: HrAlarmWatcher.maxTargets);
    if (targets.isEmpty) {
      _toast(s.hrAlarmNoNearby);
      st.clearHrAlarm();
      st.clearCrashAlarm();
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
      st.clearHrAlarm();
      st.clearCrashAlarm();
      return;
    }
    final pos = st.myPositionReportable
        ? '${st.myLat!.toStringAsFixed(4)},${st.myLng!.toStringAsFixed(4)}'
        : '--';
    final hr = st.myHr ?? 0;
    final text = st.crashAlarm != null
        ? 'SOS CRASH HR=$hr $pos'
        : 'SOS HR=${st.hrAlarm ?? hr} $pos';
    var sent = 0;
    for (final t in targets) {
      try {
        st.sendMessage(t.call, text);
        sent++;
      } catch (_) {}
    }
    if (!mounted) return;
    _toast(s.hrAlarmSent('$sent'));
    st.clearHrAlarm();
    st.clearCrashAlarm();
  }

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
