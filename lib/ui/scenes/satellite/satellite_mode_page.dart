import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/satellite_settings_repository.dart';
import '../../../domain/position/position_source.dart';
import '../../../domain/repositories/on_air_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';
import '../../../domain/satellite/orbit.dart';
import '../../../domain/satellite/satellite_coordinator.dart';
import '../../../model/sat_transponders.dart';
import '../../../model/satellite.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'sat_passes_page.dart';
import 'satellite_mode_view_model.dart';
import 'satellite_point_page.dart';
import 'satellites_page.dart';

class SatelliteModePage extends StatelessWidget {
  final bool embedded;

  final ScrollController? scrollController;

  final SatelliteModeViewModel? viewModel;

  const SatelliteModePage({
    super.key,
    this.embedded = false,
    this.scrollController,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<SatelliteModeViewModel>.value(
        value: vm,
        child: _SatelliteModeView(
          embedded: embedded,
          scrollController: scrollController,
        ),
      );
    }
    return ChangeNotifierProvider<SatelliteModeViewModel>(
      create: (ctx) => SatelliteModeViewModel(
        coordinator: ctx.read<SatelliteCoordinator>(),
        position: ctx.read<PositionSource>(),
        settings: ctx.read<SatelliteSettingsRepository>(),
        onAir: ctx.read<OnAirRepository>(),
        ticker: ctx.read<TickerRepository>(),
      ),
      child: _SatelliteModeView(
        embedded: embedded,
        scrollController: scrollController,
      ),
    );
  }
}

class _SatelliteModeView extends StatelessWidget {
  final bool embedded;

  final ScrollController? scrollController;

  const _SatelliteModeView({
    required this.embedded,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.watch<SatelliteModeViewModel>();
    final st = vm.state;
    final cards = <Widget>[
      _satCard(context, s, vm, st),
      const SizedBox(height: 16),
      _passCard(context, s, vm, st),
      const SizedBox(height: 16),
      _lookCard(context, s, vm, st),
      const SizedBox(height: 16),
      _freqCard(context, s, vm, st),
      const SizedBox(height: 16),
      _transponderCard(context, s, vm, st),
      const SizedBox(height: 16),
      _qsoCard(context, s, vm, st),
      const SizedBox(height: 24),
    ];
    if (embedded) {
      return ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
        children: cards,
      );
    }
    return SettingsPageShell(
      title: s.satMode,
      subtitle: s.satModeDesc,
      icon: Icons.satellite_alt_rounded,
      color: C.blue,
      body: Column(children: cards),
    );
  }

  Widget _satCard(
    BuildContext context,
    S s,
    SatelliteModeViewModel vm,
    SatelliteModeState st,
  ) {
    return SettingsSectionCard(
      title: s.satSatellite,
      icon: Icons.satellite_alt_rounded,
      color: C.blue,
      children: [
        SettingsNavRow(
          title: s.satCatalog,
          trailing: st.satName.isEmpty ? s.satNeedSync : st.satName,
          icon: Icons.satellite_alt_rounded,
          color: C.blue,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SatellitesPage()),
          ),
        ),
        SettingsNavRow(
          title: s.satPasses,
          icon: Icons.format_list_bulleted_rounded,
          color: C.indigo,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SatPassesPage()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: C.blue,
                padding: const EdgeInsets.symmetric(vertical: 11),
              ),
              onPressed: st.syncing ? null : () => _sync(context, vm),
              child: st.syncing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(s.satSync, style: ts(13)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _passCard(
    BuildContext context,
    S s,
    SatelliteModeViewModel vm,
    SatelliteModeState st,
  ) {
    final pass = st.pickedPass;
    final tle = st.selected;
    final lat = st.myLat;
    final lng = st.myLng;
    final canPlot = tle != null && lat != null && lng != null;
    return SettingsSectionCard(
      title: s.satNextPass,
      icon: Icons.upcoming_rounded,
      color: C.indigo,
      children: [
        if (st.satName.isEmpty)
          SettingsHint(s.satNeedSync, color: C.orange)
        else if (pass == null)
          SettingsHint(s.satNoPass, color: C.orange)
        else ...[
          if (canPlot) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
              child: Center(
                child: ValueListenableBuilder<int>(
                  valueListenable: vm.tick,
                  builder: (_, _, _) => SizedBox(
                    width: 210,
                    height: 210,
                    child: _SkyPlot(
                      tle: tle,
                      lat: lat,
                      lng: lng,
                      pass: pass,
                      now: DateTime.now(),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _legendDot(C.green, s.satAos),
                  const SizedBox(width: 12),
                  _legendDot(C.orange, 'TCA'),
                  const SizedBox(width: 12),
                  _legendDot(C.red, s.satLos),
                ],
              ),
            ),
          ],
          SettingsRow2(
            s.satNextPass,
            s.satPass(_hm(pass.tca), pass.maxElevation.toStringAsFixed(0)),
            valueColor: C.ink,
          ),
          SettingsRow2(
            '${s.satAos} / ${s.satLos}',
            '${_hm(pass.aos)} / ${_hm(pass.los)}',
          ),
          SettingsHint(s.satEstimate),
        ],
      ],
    );
  }

  Widget _legendDot(Color c, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(label, style: ts(9.5, c: C.grey)),
        ],
      );

  Widget _lookCard(
    BuildContext context,
    S s,
    SatelliteModeViewModel vm,
    SatelliteModeState st,
  ) {
    final t = st.selected;
    final lat = st.myLat;
    final lng = st.myLng;
    if (t == null || lat == null || lng == null) {
      return SettingsSectionCard(
        title: s.satDoppler,
        icon: Icons.my_location_rounded,
        color: C.cyan,
        children: [SettingsHint(s.satNoPosition, color: C.orange)],
      );
    }
    return ValueListenableBuilder<int>(
      valueListenable: vm.tick,
      builder: (context, _, _) {
        final look = lookAt(t, lat, lng, DateTime.now());
        final dUp = dopplerHz(st.upMhz, look.rangeRateKmS);
        final dDown = dopplerHz(st.downMhz, look.rangeRateKmS);
        final up = st.upMhz - dUp / 1e6;
        final down = st.downMhz + dDown / 1e6;
        return SettingsSectionCard(
          title: s.satDoppler,
          icon: Icons.my_location_rounded,
          color: C.cyan,
          children: [
            SettingsRow2(s.satElevation,
                '${look.elevationDeg.toStringAsFixed(1)}°'),
            SettingsRow2(s.bearing, '${look.azimuthDeg.toStringAsFixed(0)}°'),
            SettingsRow2(s.satRange, '${look.rangeKm.toStringAsFixed(0)} km'),
            SettingsRow2(s.satRangeRate,
                '${look.rangeRateKmS.toStringAsFixed(2)} km/s'),
            SettingsRow2(s.satUplink,
                '${up.toStringAsFixed(3)} MHz · ${_hz(-dUp)}'),
            SettingsRow2(s.satDownlink,
                '${down.toStringAsFixed(3)} MHz · ${_hz(dDown)}'),
            SettingsHint(s.satDopplerHint),
            SettingsNavRow(
              title: s.satPoint,
              subtitle: s.satPointHint,
              icon: Icons.explore_rounded,
              color: C.orange,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SatellitePointPage(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _freqCard(
    BuildContext context,
    S s,
    SatelliteModeViewModel vm,
    SatelliteModeState st,
  ) {
    return SettingsSectionCard(
      title: s.satPath,
      icon: Icons.tune_rounded,
      color: C.orange,
      children: [
        SettingsNavRow(
          title: s.satUplink,
          trailing: '${st.upMhz.toStringAsFixed(3)} MHz',
          icon: Icons.north_rounded,
          color: C.blue,
          onTap: () => _editFreq(context, s, vm, true),
        ),
        SettingsNavRow(
          title: s.satDownlink,
          trailing: '${st.downMhz.toStringAsFixed(3)} MHz',
          icon: Icons.south_rounded,
          color: C.green,
          onTap: () => _editFreq(context, s, vm, false),
        ),
        SettingsNavRow(
          title: s.satPath,
          trailing: st.path,
          icon: Icons.alt_route_rounded,
          color: C.purple,
          onTap: () => _editPath(context, s, vm),
        ),
        SettingsHint(s.satPathHint),
        SettingsNavRow(
          title: s.satTone,
          trailing: st.tone.isEmpty ? '—' : st.tone,
          icon: Icons.music_note_rounded,
          color: C.cyan,
          onTap: () => _editTone(context, s, vm),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              avatar: Icon(Icons.bolt_rounded, size: 14, color: C.orange),
              label: Text('APRS 145.825 MHz', style: ts(11)),
              onPressed: () => vm.setFreqs(up: 145.825, down: 145.825),
            ),
          ),
        ),
        SettingsSwitch(
          s.satAutoDoppler,
          value: st.autoDoppler,
          color: C.green,
          onChanged: vm.setAutoDoppler,
        ),
        SettingsHint(s.satAutoDopplerHint),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _copyDown(context, s, st),
                  icon: const Icon(Icons.copy_rounded, size: 14),
                  label: Text(s.satCopyDown, style: ts(11.5)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: C.green),
                  onPressed: () => _useAsOnAir(context, s, vm, st),
                  child: Text(s.satUseAsOnAir, style: ts(11.5)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _transponderCard(
    BuildContext context,
    S s,
    SatelliteModeViewModel vm,
    SatelliteModeState st,
  ) {
    final list = transpondersFor(st.satName);
    return SettingsSectionCard(
      title: s.satTransponders,
      icon: Icons.settings_input_antenna_rounded,
      color: C.purple,
      children: [
        if (st.satName.isEmpty)
          SettingsHint(s.satNeedSync, color: C.orange)
        else if (list.isEmpty)
          SettingsHint(s.satNoTransponders)
        else
          for (final t in list)
            InkWell(
              onTap: () => _applyTransponder(context, vm, t),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
                decoration: BoxDecoration(
                  border: Border(
                      bottom: BorderSide(color: C.border, width: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(t.name,
                              style: ts(12.5, w: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        Text(t.mode, style: ts(9.5, c: C.grey)),
                        if (t.invert) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: C.orange.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text('INV',
                                style: ts(8, c: C.orange, w: FontWeight.w800)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          'U ${t.upMhz.toStringAsFixed(3)}  ·  '
                          'D ${t.downMhz.toStringAsFixed(3)}',
                          style: ts(10.5, c: C.slate),
                        ),
                        if (t.tone.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Text('T ${t.tone}',
                              style: ts(10.5, c: C.cyan, w: FontWeight.w600)),
                        ],
                        const Spacer(),
                        Text(s.satApply,
                            style: ts(9.5, c: C.blue, w: FontWeight.w700)),
                      ],
                    ),
                    if (t.note.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(t.note, style: ts(8.5, c: C.grey)),
                    ],
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Widget _qsoCard(
    BuildContext context,
    S s,
    SatelliteModeViewModel vm,
    SatelliteModeState st,
  ) {
    return SettingsSectionCard(
      title: s.satQso,
      icon: Icons.campaign_rounded,
      color: C.purple,
      children: [
        SettingsSwitch(
          s.satQso,
          value: st.qsoOn,
          color: C.blue,
          onChanged: vm.setQsoOn,
        ),
        SettingsHint(s.satLead),
      ],
    );
  }

  void _applyTransponder(
    BuildContext context,
    SatelliteModeViewModel vm,
    SatTransponder t,
  ) {
    vm.setFreqs(up: t.upMhz, down: t.downMhz);
    vm.setTone(t.tone);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${t.name} · U ${t.upMhz.toStringAsFixed(3)} / '
          'D ${t.downMhz.toStringAsFixed(3)}'
          '${t.tone.isEmpty ? '' : ' · T ${t.tone}'}',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _sync(BuildContext context, SatelliteModeViewModel vm) async {
    final s = S.of(context);
    final ok = await vm.syncEphemeris();
    if (!context.mounted) return;
    _toast(context, ok ? s.satSyncOk : s.satSyncFail);
  }

  Future<void> _editFreq(
    BuildContext context,
    S s,
    SatelliteModeViewModel vm,
    bool up,
  ) async {
    final st = vm.state;
    final ctrl = TextEditingController(
      text: (up ? st.upMhz : st.downMhz).toStringAsFixed(3),
    );
    final v = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        title: Text(up ? s.satUplink : s.satDownlink,
            style: ts(15, w: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: ts(14),
          decoration: const InputDecoration(suffixText: 'MHz'),
          onSubmitted: (t) {
            final x = double.tryParse(t.trim());
            if (x != null) Navigator.pop(ctx, x);
          },
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(ctx).cancel)),
          FilledButton(
            onPressed: () {
              final x = double.tryParse(ctrl.text.trim());
              if (x != null) Navigator.pop(ctx, x);
            },
            child: Text(S.of(ctx).save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (v == null || !context.mounted) return;
    vm.setFreqs(up: up ? v : null, down: up ? null : v);
  }

  Future<void> _editPath(
    BuildContext context,
    S s,
    SatelliteModeViewModel vm,
  ) async {
    final ctrl = TextEditingController(text: vm.state.path);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        title: Text(s.satPath, style: ts(15, w: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          style: ts(14),
          decoration: const InputDecoration(hintText: 'ARISS'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(ctx).cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(S.of(ctx).save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (v == null || v.isEmpty || !context.mounted) return;
    vm.setPath(v);
  }

  Future<void> _editTone(
    BuildContext context,
    S s,
    SatelliteModeViewModel vm,
  ) async {
    final ctrl = TextEditingController(text: vm.state.tone);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        title: Text(s.satTone, style: ts(15, w: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: ts(14),
          decoration: const InputDecoration(hintText: '67.0 / T107'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.of(ctx).cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(S.of(ctx).save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (v == null || !context.mounted) return;
    vm.setTone(v);
  }

  double _correctedDown(SatelliteModeState st) {
    final t = st.selected;
    final lat = st.myLat;
    final lng = st.myLng;
    if (t == null || lat == null || lng == null) return st.downMhz;
    final look = lookAt(t, lat, lng, DateTime.now());
    return st.downMhz + dopplerHz(st.downMhz, look.rangeRateKmS) / 1e6;
  }

  Future<void> _copyDown(
    BuildContext context,
    S s,
    SatelliteModeState st,
  ) async {
    final f = _correctedDown(st).toStringAsFixed(3);
    await Clipboard.setData(ClipboardData(text: '$f MHz'));
    if (context.mounted) _toast(context, s.satCopied);
  }

  void _useAsOnAir(
    BuildContext context,
    S s,
    SatelliteModeViewModel vm,
    SatelliteModeState st,
  ) {
    final ok = vm.saveOnAir(
      freq: _correctedDown(st).toStringAsFixed(3),
      mode: 'FM',
      extra: '',
    );
    if (!context.mounted) return;
    _toast(context, ok ? s.qsySetDone : s.onAirFreqBad);
  }

  String _hm(DateTime t) {
    final l = t.toLocal();
    return '${l.hour.toString().padLeft(2, '0')}:'
        '${l.minute.toString().padLeft(2, '0')}';
  }

  String _hz(double hz) {
    final k = hz / 1000.0;
    return '${k >= 0 ? '+' : ''}${k.toStringAsFixed(1)} kHz';
  }

  void _toast(BuildContext context, String m) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), behavior: SnackBarBehavior.floating),
    );
  }
}

class _SkyPlot extends StatelessWidget {
  final Tle tle;
  final double lat, lng;
  final SatPass pass;
  final DateTime now;

  const _SkyPlot({
    required this.tle,
    required this.lat,
    required this.lng,
    required this.pass,
    required this.now,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _SkyPlotPainter(
          tle: tle,
          lat: lat,
          lng: lng,
          pass: pass,
          now: now,
        ),
      );
}

class _SkyPlotPainter extends CustomPainter {
  final Tle tle;
  final double lat, lng;
  final SatPass pass;
  final DateTime now;

  const _SkyPlotPainter({
    required this.tle,
    required this.lat,
    required this.lng,
    required this.pass,
    required this.now,
  });

  Offset _point(Size size, double azDeg, double elDeg) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy) - 12;
    final rr = r * (1 - elDeg.clamp(0.0, 90.0) / 90);
    final a = azDeg * math.pi / 180;
    return Offset(cx + rr * math.sin(a), cy - rr * math.cos(a));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy) - 12;
    final center = Offset(cx, cy);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = C.border;
    canvas.drawCircle(center, r, ring);
    for (final el in const [30.0, 60.0]) {
      canvas.drawCircle(
        center,
        r * (1 - el / 90),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = C.border.withValues(alpha: 0.55),
      );
    }

    void label(String text, Offset at) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(fontSize: 10, color: C.grey),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    }

    label('N', Offset(cx, cy - r - 8));
    label('E', Offset(cx + r + 8, cy));
    label('S', Offset(cx, cy + r + 8));
    label('W', Offset(cx - r - 8, cy));

    final pts = <Offset>[];
    for (var t = pass.aos;
        t.isBefore(pass.los);
        t = t.add(const Duration(seconds: 20))) {
      final look = lookAt(tle, lat, lng, t);
      if (look.elevationDeg < 0) continue;
      pts.add(_point(size, look.azimuthDeg, look.elevationDeg));
    }
    if (pts.length > 1) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = C.blue,
      );
    }

    void dot(DateTime at, Color color) {
      final look = lookAt(tle, lat, lng, at);
      if (look.elevationDeg < -1) return;
      canvas.drawCircle(
        _point(size, look.azimuthDeg, look.elevationDeg.clamp(0.0, 90.0)),
        3.5,
        Paint()..color = color,
      );
    }

    dot(pass.aos, C.green);
    dot(pass.tca, C.orange);
    dot(pass.los, C.red);

    if (!now.isBefore(pass.aos) && !now.isAfter(pass.los)) {
      final look = lookAt(tle, lat, lng, now);
      if (look.elevationDeg >= 0) {
        final p = _point(size, look.azimuthDeg, look.elevationDeg);
        canvas.drawCircle(p, 6, Paint()..color = Colors.white);
        canvas.drawCircle(p, 4, Paint()..color = C.blue);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SkyPlotPainter old) =>
      old.now != now || old.pass != pass || old.tle != tle;
}
