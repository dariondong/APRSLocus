import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/health_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'life_guard_view_model.dart';

class LifeGuardPage extends StatelessWidget {
  final LifeGuardViewModel? viewModel;

  const LifeGuardPage({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<LifeGuardViewModel>.value(
        value: vm,
        child: const _LifeGuardView(),
      );
    }
    return ChangeNotifierProvider<LifeGuardViewModel>(
      create: (ctx) =>
          LifeGuardViewModel(health: ctx.read<HealthRepository>()),
      child: const _LifeGuardView(),
    );
  }
}

class _LifeGuardView extends StatelessWidget {
  const _LifeGuardView();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.watch<LifeGuardViewModel>();
    return SettingsPageShell(
      title: s.lifeGuard,
      subtitle: s.lifeGuardSubtitle,
      icon: Icons.health_and_safety_rounded,
      color: C.red,
      body: Column(children: [
        SettingsSectionCard(
          title: s.lifeGuardIntroTitle,
          subtitle: s.lifeGuardBeta,
          icon: Icons.info_outline_rounded,
          color: C.orange,
          children: [
            SettingsHint(s.lifeGuardIntroBody, color: C.grey),
          ],
        ),
        const SizedBox(height: 16),
        SettingsSectionCard(
          title: s.lifeGuardCondTitle,
          subtitle: s.lifeGuardCondSubtitle,
          icon: Icons.checklist_rounded,
          color: C.blue,
          children: [
            SettingsHint(s.lifeGuardCondBody, color: C.grey),
            SettingsHint(s.lifeGuardNearbyNote, color: C.orange),
            SettingsHint(s.lifeGuardStrongHint, color: C.blue),
          ],
        ),
        const SizedBox(height: 16),
        _CrashCard(vm: vm),
        const SizedBox(height: 16),
        _HrAlarmCard(vm: vm),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _HrAlarmCard extends StatefulWidget {
  final LifeGuardViewModel vm;
  const _HrAlarmCard({required this.vm});

  @override
  State<_HrAlarmCard> createState() => _HrAlarmCardState();
}

class _HrAlarmCardState extends State<_HrAlarmCard> {
  LifeGuardViewModel get vm => widget.vm;
  LifeGuardState get st => vm.state;

  late final TextEditingController _high;
  late final TextEditingController _low;
  late final TextEditingController _tel;
  late final FocusNode _highFocus;
  late final FocusNode _lowFocus;
  late final FocusNode _telFocus;

  @override
  void initState() {
    super.initState();
    _high = TextEditingController(text: '${st.hrAlarmHigh}');
    _low = TextEditingController(text: '${st.hrAlarmLow}');
    _tel = TextEditingController(text: st.emergencyTel);
    _highFocus = FocusNode()..addListener(_onBlur);
    _lowFocus = FocusNode()..addListener(_onBlur);
    _telFocus = FocusNode()..addListener(_onBlur);
  }

  void _onBlur() {
    if (_highFocus.hasFocus || _lowFocus.hasFocus || _telFocus.hasFocus) return;
    _normalize();
  }

  @override
  void dispose() {
    for (final f in [_highFocus, _lowFocus, _telFocus]) {
      f.dispose();
    }
    for (final c in [_high, _low, _tel]) {
      c.dispose();
    }
    super.dispose();
  }

  void _live() {
    final hi = int.tryParse(_high.text.trim());
    final lo = int.tryParse(_low.text.trim());
    if (hi != null || lo != null) {
      vm.setHrAlarmThresholds(high: hi, low: lo);
    }
    if (_tel.text.trim().isNotEmpty) vm.setEmergencyTel(_tel.text);
  }

  void _normalize() {
    _live();
    final hi = '${st.hrAlarmHigh}';
    final lo = '${st.hrAlarmLow}';
    final tel = st.emergencyTel;
    if (_high.text != hi) _high.text = hi;
    if (_low.text != lo) _low.text = lo;
    if (_tel.text != tel) _tel.text = tel;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SettingsSectionCard(
      title: s.hrAlarmCard,
      subtitle: s.hrAlarmCardSub,
      icon: Icons.warning_amber_rounded,
      color: C.red,
      trailing: st.hrAlarmEnabled
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: C.red.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(s.lifeGuardBeta,
                  style: ts(10, c: C.red, w: FontWeight.w700)),
            )
          : null,
      children: [
        SettingsSwitch(s.hrAlarmEnabled, value: st.hrAlarmEnabled,
            color: C.red, onChanged: vm.setHrAlarmEnabled),
        SettingsHint(s.hrAlarmEnabledTip, color: C.grey),
        if (st.hrAlarmEnabled) ...[
          SettingsRow2(
            s.hrAlarmCurrent,
            '${st.hrAlarmLow} ~ ${st.hrAlarmHigh} bpm',
            valueColor: C.red,
          ),
          SettingsInput(s.hrAlarmHighLabel, _high,
              tip: s.hrAlarmHighTip,
              focusNode: _highFocus,
              onChanged: (_) => _live(),
              onEditingComplete: _normalize),
          SettingsInput(s.hrAlarmLowLabel, _low,
              tip: s.hrAlarmLowTip,
              focusNode: _lowFocus,
              onChanged: (_) => _live(),
              onEditingComplete: _normalize),
          SettingsInput(s.hrAlarmTelLabel, _tel,
              tip: s.hrAlarmTelTip,
              focusNode: _telFocus,
              onChanged: (_) => _live(),
              onEditingComplete: _normalize),
          SettingsHint(s.hrAlarmRangeNote, color: C.grey),
        ],
      ],
    );
  }
}

class _CrashCard extends StatelessWidget {
  final LifeGuardViewModel vm;
  const _CrashCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = vm.state;
    return SettingsSectionCard(
      title: s.crashCard,
      subtitle: s.crashCardSub,
      icon: Icons.car_crash_rounded,
      color: C.orange,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: C.orange.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(s.lifeGuardBeta,
            style: ts(10, c: C.orange, w: FontWeight.w700)),
      ),
      children: [
        SettingsSwitch(s.crashEnabled,
            value: st.crashDetectEnabled,
            color: C.orange,
            onChanged: vm.setCrashDetectEnabled),
        if (st.crashDetectEnabled)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.crashSensitivity, style: ts(12, c: C.slate)),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                          value: 'gentle', label: Text(s.crashSensGentle)),
                      ButtonSegment(
                          value: 'standard',
                          label: Text(s.crashSensStandard)),
                      ButtonSegment(
                          value: 'firm', label: Text(s.crashSensFirm)),
                    ],
                    selected: {st.crashSensitivity},
                    onSelectionChanged: (v) => vm.setCrashSensitivity(v.first),
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      textStyle:
                          WidgetStatePropertyAll(ts(11, w: FontWeight.w600)),
                      foregroundColor: WidgetStateProperty.resolveWith((sel) =>
                          sel.contains(WidgetState.selected)
                              ? Colors.white
                              : C.orange),
                      backgroundColor: WidgetStateProperty.resolveWith((sel) =>
                          sel.contains(WidgetState.selected)
                              ? C.orange
                              : Colors.transparent),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(s.crashSensHint, style: ts(11, c: C.grey, h: 1.4)),
              ],
            ),
          ),
        SettingsHint(s.crashHowItWorks, color: C.grey),
        SettingsHint(s.crashKindHint, color: C.grey),
        if (!st.hasCrashSensor && st.crashDetectEnabled)
          SettingsHint(s.crashNoSensor, color: C.orange),
        if (st.crashDetectEnabled && st.impactPending)
          SettingsRow2(s.crashPending, s.hrAlarmCurrent,
              valueColor: C.orange),
        SettingsHint(s.crashFalsePositive, color: C.grey),
      ],
    );
  }
}
