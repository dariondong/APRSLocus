import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/k10_usage_repository.dart';
import '../../../domain/repositories/on_air_repository.dart';
import '../../../domain/repositories/position_repository.dart';
import '../../../domain/repositories/ui_settings_repository.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/satellite/satellite_coordinator.dart';
import 'map_rail.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/settings_widgets.dart';
import 'station_detail.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../../model/onair.dart';
import '../../../model/satellite.dart';
import 'onair_view_model.dart';

OnAirViewModel _createOnAirViewModel(BuildContext ctx) => OnAirViewModel(
  onAir: ctx.read<OnAirRepository>(),
  satellite: ctx.read<SatelliteCoordinator>(),
  position: ctx.read<PositionRepository>(),
  stationDetail: ctx.read<StationDetailRepository>(),
  k10: ctx.read<K10UsageRepository>(),
);

class OnAirPage extends StatelessWidget {
  final OnAirViewModel? viewModel;
  const OnAirPage({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<OnAirViewModel>.value(
        value: vm,
        child: const _OnAirPageView(),
      );
    }
    return ChangeNotifierProvider<OnAirViewModel>(
      create: _createOnAirViewModel,
      child: const _OnAirPageView(),
    );
  }
}

class _OnAirPageView extends StatelessWidget {
  const _OnAirPageView();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SettingsPageShell(
      title: s.onAirTitle,
      subtitle: s.onAirLead,
      icon: Icons.podcasts_rounded,
      color: C.green,
      body: const Column(children: [OnAirCards(), SizedBox(height: 24)]),
    );
  }
}

class OnAirCards extends StatefulWidget {
  const OnAirCards({super.key});

  @override
  State<OnAirCards> createState() => _OnAirCardsState();
}

class _OnAirCardsState extends State<OnAirCards> {
  late final TextEditingController _freq;
  late final TextEditingController _extra;
  late final TextEditingController _filter;

  late final TextEditingController _modeCtl;
  bool _customMode = false;
  static const String _kCustomMode = '__custom_mode__';
  String _mode = 'FM';
  String _fltMode = '';
  Timer? _fltDebounce;

  late final TextEditingController _ttlCtl;
  late final TextEditingController _kmCtl;
  Timer? _rangeDebounce;

  static const _modes = <String>[
    'FM',
    'NFM',
    'AM',
    'USB',
    'LSB',
    'CW',
    'C4FM',
    'DMR',
    'FT8',
  ];

  OnAirViewModel get _vm => context.read<OnAirViewModel>();
  OnAirState get _st => _vm.state;

  static const String _kAddSat = '__add_sat__';
  static const String _kDelSat = '__del_sat__';

  @override
  void initState() {
    super.initState();
    final st = _vm.state;
    _freq = TextEditingController(text: st.onAirFreq);
    _extra = TextEditingController(text: st.onAirExtra);
    _filter = TextEditingController();
    _ttlCtl = TextEditingController(text: '${st.onAirTtlMinutes}');
    _kmCtl = TextEditingController(text: '${st.onAirMaxKm}');
    _modeCtl = TextEditingController(
      text: _modes.contains(st.onAirMode) ? '' : st.onAirMode,
    );
    _customMode = st.onAirMode.isNotEmpty && !_modes.contains(st.onAirMode);
    if (_modes.contains(st.onAirMode)) _mode = st.onAirMode;
  }

  @override
  void dispose() {
    _fltDebounce?.cancel();
    _rangeDebounce?.cancel();
    _ttlCtl.dispose();
    _kmCtl.dispose();
    _freq.dispose();
    _extra.dispose();
    _filter.dispose();
    _modeCtl.dispose();
    super.dispose();
  }

  void _rangeChanged() {
    _rangeDebounce?.cancel();
    _rangeDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      final ttl = int.tryParse(_ttlCtl.text.trim());
      final km = int.tryParse(_kmCtl.text.trim());
      if (ttl != null) _vm.setOnAirTtlMinutes(ttl);
      if (km != null) _vm.setOnAirMaxKm(km);
    });
  }

  void _toast(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  void _save() {
    final s = S.of(context);
    final mode = _customMode ? _modeCtl.text.trim().toUpperCase() : _mode;
    if (!isValidOnAirMode(mode)) {
      _toast(s.onAirModeBad);
      return;
    }
    final vm = _vm;
    final ok = vm.saveOnAir(freq: _freq.text, mode: mode, extra: _extra.text);
    if (!ok) {
      _toast(S.of(context).onAirFreqBad);
      return;
    }
    final next = vm.state;
    _freq.text = next.onAirFreq;
    setState(() {
      _mode = next.onAirMode;
      if (_customMode) _modeCtl.text = next.onAirMode;
    });
    _toast(S.of(context).onAirSaved);
  }

  Future<void> _compose(OnAirFriend f) async {
    final s = S.of(context);
    final ctrl = TextEditingController();
    final qsyFreq = _st.onAirFreq.isNotEmpty ? _st.onAirFreq : f.info.freq;
    ctrl.text = 'QSY ${qsyFreq}MHz?';
    ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
    final text = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: MaterialSurface(
          radius: 24,
          topOnly: true,
          child: Container(
            decoration: BoxDecoration(
              color: C.sheetFill,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${s.onAirQso} · ${f.call}',
                  style: ts(13, w: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(f.info.label, style: ts(11.5, c: C.slate)),
                const SizedBox(height: 10),
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  style: ts(13),
                  minLines: 1,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: s.onAirQsoHint,
                    hintStyle: ts(13, c: C.grey),
                    filled: true,
                    fillColor: C.surfaceFill,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: C.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: C.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: C.blue, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        child: Text(S.of(ctx).cancel, style: ts(13)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: C.blue,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                        child: Text(s.onAirQsoSend, style: ts(13)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    ctrl.dispose();
    if (text == null || text.isEmpty || !mounted) return;
    if (!_vm.state.msgLinkUp) {
      _toast(S.of(context).onAirQsoNoLink);
      return;
    }
    _vm.sendMessage(f.call, text);
    _toast(S.of(context).onAirQsoSent);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.watch<OnAirViewModel>().state;
    final all = st.onAirFriends;
    final modes = onAirModesOf(all);
    final q = _filter.text.trim().toLowerCase();
    final list = all.where((f) {
      if (_fltMode.isNotEmpty &&
          (f.info.mode.isEmpty ? 'FM' : f.info.mode) != _fltMode) {
        return false;
      }
      if (q.isEmpty) return true;
      return f.info.freq.contains(q) ||
          f.call.toLowerCase().contains(q) ||
          f.info.mode.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        SettingsSectionCard(
          title: s.onAirEnable,
          icon: Icons.podcasts_rounded,
          color: C.green,
          trailing: SettingsSwitch(
            '',
            value: st.onAirOn,
            color: C.green,
            onChanged: _vm.setOnAirOn,
          ),
          children: [
            if (st.onAirOn) ...[
              SettingsInput(
                s.onAirFreq,
                _freq,
                hint: '145.500',
                badge: st.onAirFreq.isEmpty ? s.oobeDoneUnset : null,
              ),
              SettingsChoice<String>(
                s.onAirMode,
                value: _customMode ? _kCustomMode : _mode,
                options: [..._modes, _kCustomMode],
                labelOf: (m) => m == _kCustomMode ? s.onAirModeCustom : m,
                onChanged: (v) => setState(() {
                  if (v == _kCustomMode) {
                    _customMode = true;
                    if (_modeCtl.text.isEmpty && !_modes.contains(_mode)) {
                      _modeCtl.text = _mode;
                    }
                  } else {
                    _customMode = false;
                    _mode = v;
                  }
                }),
              ),
              if (_customMode)
                SettingsInput(
                  s.onAirModeCustom,
                  _modeCtl,
                  hint: s.onAirModeCustomHint,
                ),
              SettingsInput(
                s.onAirExtra,
                _extra,
                hint: s.onAirExtraHint,
                onChanged: (_) => setState(() {}),
              ),
              SettingsSwitch(
                s.onAirLegacyCompat,
                value: st.onAirLegacyCompat,
                color: C.orange,
                onChanged: _vm.setOnAirLegacyCompat,
              ),
              SettingsHint(s.onAirLegacyCompatHint),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: C.green,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        onPressed: _save,
                        child: Text(s.onAirSave, style: ts(13)),
                      ),
                    ),
                  ],
                ),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Text(s.onAirLead, style: ts(12, c: C.slate)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _satCard(),
        const SizedBox(height: 16),
        SettingsSectionCard(
          title: s.onAirFriends,
          icon: Icons.people_alt_rounded,
          color: C.green,
          subtitle: s.onAirTtlNote,
          trailing: Text(
            _fltMode.isEmpty && q.isEmpty
                ? '${all.length}'
                : '${list.length}/${all.length}',
            style: ts(13, w: FontWeight.w700),
          ),
          children: [
            SettingsInput(
              s.onAirTtlMinutes,
              _ttlCtl,
              hint: '30',
              onChanged: (_) => _rangeChanged(),
            ),
            SettingsInput(
              s.onAirMaxKm,
              _kmCtl,
              hint: s.onAirRangeHint,
              onChanged: (_) => _rangeChanged(),
            ),
            SettingsHint(s.onAirRangeHint),
            if (all.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _modeChip(s.onAirFilterAll, _fltMode.isEmpty, ''),
                      for (final m in modes) _modeChip(m, _fltMode == m, m),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
                child: TextField(
                  controller: _filter,
                  style: ts(13),
                  onChanged: (_) {
                    _fltDebounce?.cancel();
                    _fltDebounce = Timer(const Duration(milliseconds: 250), () {
                      if (mounted) setState(() {});
                    });
                  },
                  decoration: InputDecoration(
                    hintText: s.onAirFilterFreq,
                    hintStyle: ts(13, c: C.grey),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: C.grey,
                    ),
                    filled: true,
                    fillColor: C.surfaceFill,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: C.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: C.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: C.blue, width: 1.5),
                    ),
                  ),
                ),
              ),
            ],
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Text(s.onAirEmpty, style: ts(12, c: C.grey)),
              )
            else
              _friendList(list),
          ],
        ),
      ],
    );
  }

  Widget _friendList(List<OnAirFriend> list) {
    if (list.length <= 8) {
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: list.length,
        itemBuilder: (_, i) => _friendRow(list[i]),
      );
    }
    return SizedBox(
      height: 420,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: list.length,
        itemBuilder: (_, i) => _friendRow(list[i]),
      ),
    );
  }

  Widget _satCard() {
    final s = S.of(context);
    final st = _st;
    final names = <String>[];
    for (final t in st.satTles) {
      final n = normalizeSatName(t.name);
      if (n.isNotEmpty && !names.contains(n)) names.add(n);
    }
    names.sort();
    final passes = st.satQsoOn ? _vm.satPasses() : const <SatPass>[];
    final pass = st.satQsoOn ? st.satPickedPass : null;
    final synced = DateTime.tryParse(st.satSyncedAt);
    return SettingsSectionCard(
      title: s.satQso,
      icon: Icons.satellite_alt_rounded,
      color: C.blue,
      trailing: SettingsSwitch(
        '',
        value: st.satQsoOn,
        color: C.blue,
        onChanged: _vm.setSatQsoOn,
      ),
      children: [
        if (!st.satQsoOn)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Text(s.satLead, style: ts(12, c: C.slate)),
          )
        else ...[
          _satPickRow(names),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
            child: Row(
              children: [
                Text(s.satNextPass, style: ts(12, c: C.slate)),
                const Spacer(),
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _scrollLine(
                      names.isEmpty
                          ? s.satNeedSync
                          : pass == null
                          ? s.satNoPass
                          : s.satPass(
                              _utcHm(pass.tca),
                              pass.maxElevation.toStringAsFixed(0),
                            ),
                      ts(
                        12.5,
                        w: pass == null ? FontWeight.w500 : FontWeight.w700,
                        c: pass == null ? C.grey : C.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (passes.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 2),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < passes.length; i++)
                      _passChip(passes[i], i == _st.satPassIndex, i),
                  ],
                ),
              ),
            ),
          if (pass != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
              child: Text(s.satEstimate, style: ts(10.5, c: C.grey)),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: C.blue,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                    onPressed: st.satSyncing ? null : _syncSat,
                    child: st.satSyncing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(s.satSync, style: ts(13)),
                  ),
                ),
                if (synced != null) ...[
                  const SizedBox(width: 10),
                  Text(_ago(context, synced), style: ts(10.5, c: C.grey)),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _satPickRow(List<String> names) {
    final s = S.of(context);
    final chosen = names.contains(_st.satName);
    return InkWell(
      onTap: () => _pickSat(names),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            Text(s.satSatellite, style: ts(13)),
            const Spacer(),
            Text(
              chosen ? _st.satName : s.oobeDoneUnset,
              style: ts(13, w: FontWeight.w700, c: chosen ? C.ink : C.grey),
            ),
            const SizedBox(width: 4),
            Icon(Icons.expand_more_rounded, size: 18, color: C.grey),
          ],
        ),
      ),
    );
  }

  Widget _passChip(SatPass p, bool active, int i) {
    final t = p.tca.toUtc();
    final mo = t.month.toString().padLeft(2, '0');
    final dd = t.day.toString().padLeft(2, '0');
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    final el = p.maxElevation.toStringAsFixed(0);
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () => _vm.setSatPassIndex(i),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: active ? C.blueBg : C.greyBg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active ? C.blue.withValues(alpha: 0.45) : C.border,
            ),
          ),
          child: Text(
            '$mo-$dd $hh:${mm}Z · $el°',
            style: ts(
              11,
              w: active ? FontWeight.w700 : FontWeight.w500,
              c: active ? C.blue : C.slate,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickSat(List<String> names) async {
    final vm = _vm;
    final st = vm.state;
    final pick = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => MaterialSurface(
        radius: 24,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      S.of(ctx).satSatellite,
                      style: ts(13, w: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, _kAddSat),
                    child: Text(
                      S.of(ctx).satAddTle,
                      style: ts(12.5, c: C.blue, w: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: names.length,
                  itemBuilder: (_, i) {
                    final n = names[i];
                    final on = n == st.satName;
                    final custom = vm.satIsCustom(n);
                    return InkWell(
                      onTap: () => Navigator.pop(ctx, n),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                n,
                                style: ts(
                                  13,
                                  w: on ? FontWeight.w700 : FontWeight.w500,
                                  c: on ? C.blue : C.ink,
                                ),
                                maxLines: 1,
                              ),
                            ),
                            if (custom)
                              InkResponse(
                                onTap: () => Navigator.pop(ctx, '$_kDelSat$n'),
                                radius: 18,
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: C.grey,
                                  ),
                                ),
                              ),
                            if (on)
                              Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: C.blue,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (pick == null || !mounted) return;
    if (pick == _kAddSat) {
      await _addSatTle();
      return;
    }
    if (pick.startsWith(_kDelSat)) {
      vm.removeSatCustomTle(pick.substring(_kDelSat.length));
      return;
    }
    vm.setSatName(pick);
  }

  Future<void> _addSatTle() async {
    final ctrl = TextEditingController();
    final blob = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.of(ctx).satAddTle, style: ts(15, w: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          minLines: 3,
          maxLines: 6,
          style: ts(12.5),
          decoration: InputDecoration(
            hintText: S.of(ctx).satTlePaste,
            hintStyle: ts(12, c: C.grey),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.of(ctx).cancel, style: ts(13)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: Text(S.of(ctx).satAddTle, style: ts(13)),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (blob == null || blob.trim().isEmpty || !mounted) return;
    if (!_vm.addSatCustomTle(blob)) {
      _toast(S.of(context).satTleBad);
    }
  }

  Future<void> _syncSat() async {
    final ok = await _vm.syncSatEphemeris();
    if (!mounted) return;
    _toast(ok ? S.of(context).satSyncOk : S.of(context).satSyncFail);
  }

  String _utcHm(DateTime t) {
    final u = t.toUtc();
    final hh = u.hour.toString().padLeft(2, '0');
    final mm = u.minute.toString().padLeft(2, '0');
    return '$hh:${mm}Z';
  }

  Widget _modeChip(String label, bool active, String value) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () => setState(() => _fltMode = value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: active ? C.greenBg : C.greyBg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active ? C.green.withValues(alpha: 0.45) : C.border,
            ),
          ),
          child: Text(
            label,
            style: ts(
              11.5,
              w: active ? FontWeight.w700 : FontWeight.w500,
              c: active ? C.green : C.slate,
            ),
          ),
        ),
      ),
    );
  }

  String _ago(BuildContext context, DateTime at) {
    final s = S.of(context);
    final d = DateTime.now().difference(at);
    if (d.inSeconds < 60) return s.secondsAgo(d.inSeconds);
    if (d.inMinutes < 60) return s.minutesAgo(d.inMinutes);
    if (d.inHours < 24) return s.hoursAgo(d.inHours);
    return s.daysAgo(d.inDays);
  }

  Widget _scrollLine(String text, TextStyle style) =>
      HScroll(text, style: style);

  Widget _friendRow(OnAirFriend f) {
    final extra = f.info.extra;
    final note = (f.station.comment ?? '').trim();
    final hasPos = f.station.lat != 0 || f.station.lng != 0;
    final g = hasPos ? f.station.grid : '';
    String? place;
    if (hasPos) {
      final bits = <String>[];
      if (g.isNotEmpty) bits.add(g);
      final st = _st;
      if (st.myLat != null && st.myLng != null) {
        bits.add(
          '${f.station.distKm(st.myLat!, st.myLng!).toStringAsFixed(1)} km',
        );
      }
      if (bits.isNotEmpty) place = bits.join(' · ');
    }
    return InkWell(
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => StationDetail(station: f.station),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: C.border, width: 0.4)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                  color: C.greenBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  f.info.mode.isEmpty ? 'FM' : f.info.mode,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: ts(10, w: FontWeight.w700, c: C.green),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _scrollLine(f.call, ts(13, w: FontWeight.w700)),
                  const SizedBox(height: 2),
                  _scrollLine(
                    extra.isEmpty
                        ? '${f.info.freq} MHz'
                        : '${f.info.freq} MHz · $extra',
                    ts(11, c: C.slate),
                  ),
                  if (note.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    _scrollLine(note, ts(10.5, c: C.slate)),
                  ],
                  if (place != null) ...[
                    const SizedBox(height: 2),
                    _scrollLine(place, ts(10.5, c: C.grey)),
                  ],
                  if (f.sat != null) ...[
                    const SizedBox(height: 2),
                    _scrollLine(
                      S.of(context).satFriend(f.sat!.name, f.sat!.label),
                      ts(10.5, c: C.blue, w: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(_ago(context, f.seen), style: ts(10, c: C.grey)),
            const SizedBox(width: 6),
            InkResponse(
              onTap: () => unawaited(_compose(f)),
              radius: 20,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(Icons.forum_rounded, size: 18, color: C.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnAirChip extends StatelessWidget {
  final OnAirViewModel? viewModel;
  const OnAirChip({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<OnAirViewModel>.value(
        value: vm,
        child: const _OnAirChipView(),
      );
    }
    return ChangeNotifierProvider<OnAirViewModel>(
      create: _createOnAirViewModel,
      child: const _OnAirChipView(),
    );
  }
}

class _OnAirChipView extends StatelessWidget {
  const _OnAirChipView();

  @override
  Widget build(BuildContext context) {
    final st = context.watch<OnAirViewModel>().state;
    final showOnCard = context.watch<UiSettingsRepository>().onAirShowCard;
    if (!st.onAirVisible || !showOnCard) return const SizedBox.shrink();
    final s = S.of(context);
    final up = st.onAirServerUp;
    final on = st.onAirOn && up;
    final friends = on ? st.onAirFriends.length : 0;
    final same = on
        ? st.onAirFriends
              .where(
                (f) =>
                    f.info.freq == st.onAirFreq &&
                    (f.info.mode.isEmpty ? 'FM' : f.info.mode) ==
                        (st.onAirMode.isEmpty ? 'FM' : st.onAirMode),
              )
              .length
        : 0;
    final status = !up
        ? s.onAirNeedServer
        : !st.onAirOn
        ? s.onAirOff
        : st.onAirFreq.isEmpty
        ? s.onAirNoFreq
        : '${st.onAirInfo.label} · ${s.onAirSameFreq('$same')}';
    final accent = on ? C.green : C.grey;
    return MapRailItem(
      icon: Icons.podcasts_rounded,
      iconColor: accent,
      borderColor: on ? accent.withValues(alpha: 0.30) : null,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const OnAirPage()),
      ),
      label: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                s.onAirTitle,
                style: ts(10.5, c: on ? C.green : C.grey, w: FontWeight.w700),
              ),
              const Spacer(),
              if (friends > 0)
                Text(
                  s.onAirFriendCount('$friends'),
                  style: ts(10, c: C.green, w: FontWeight.w700),
                ),
            ],
          ),
          const SizedBox(height: 2),
          HScroll(
            status,
            style: ts(
              on ? 12.5 : 12,
              c: on ? C.ink : C.grey,
              w: on ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 16,
        color: on ? C.green : C.grey,
      ),
    );
  }
}
