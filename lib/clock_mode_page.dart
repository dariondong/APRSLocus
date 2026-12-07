import 'dart:async';
import 'dart:math' as math;

import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'clock_mode_config.dart';
import 'hf.dart';
import 'settings_widgets.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

/// 横屏信息板：呼号 + UTC 时钟 + 传播。三种布局、两套配色，无动画。
class ClockModePage extends StatefulWidget {
  final AppState state;
  const ClockModePage({super.key, required this.state});

  @override
  State<ClockModePage> createState() => _ClockModePageState();
}

class _ClockModePageState extends State<ClockModePage> {
  final ValueNotifier<DateTime> _now = ValueNotifier(DateTime.now());
  Timer? _ticker;
  bool _controls = true;
  Timer? _hideTimer;

  AppState get st => widget.state;
  ClockModeConfig get cfg => st.clockMode;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    unawaited(HfCenter.instance.load());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _now.value = DateTime.now();
    });
    _scheduleHide();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _hideTimer?.cancel();
    _now.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
        overlays: SystemUiOverlay.values);
    super.dispose();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 6), () {
      if (mounted) setState(() => _controls = false);
    });
  }

  void _tap() {
    setState(() => _controls = !_controls);
    if (_controls) _scheduleHide();
  }

  Future<void> _openSettings() async {
    final s = S.of(context);
    final v = await showModalBottomSheet<ClockModeConfig>(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.pageFill,
      builder: (sheetContext) => _ClockConfigSheet(config: cfg, s: s),
    );
    if (v != null && mounted) st.setClockMode(v);
  }

  @override
  Widget build(BuildContext context) {
    final style = _Palette.of(cfg.style);
    return Scaffold(
      backgroundColor: style.bg,
      body: GestureDetector(
        onTap: _tap,
        behavior: HitTestBehavior.opaque,
        child: Stack(children: [
          Positioned.fill(
            child: ListenableBuilder(
              listenable: HfCenter.instance.version,
              builder: (context, _) => _layout(context, style, HfCenter.instance.now),
            ),
          ),
          if (_controls) _topBar(style),
        ]),
      ),
    );
  }

  Widget _layout(BuildContext context, _Palette p, HfNow? hf) {
    final s = S.of(context);
    return switch (cfg.layout) {
      ClockLayout.hamclock => _hamclock(s, p, hf),
      ClockLayout.classic => _classic(s, p, hf),
      ClockLayout.minimal => _minimal(s, p, hf),
      ClockLayout.retro => _retro(s, p, hf),
    };
  }

  Widget _topBar(_Palette p) => Positioned(
        top: 10,
        right: 10,
        child: Row(children: [
          _iconButton(Icons.settings_rounded, p, _openSettings),
          const SizedBox(width: 8),
          _iconButton(Icons.close_rounded, p, () => Navigator.pop(context)),
        ]),
      );

  Widget _iconButton(IconData icon, _Palette p, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: p.fg.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.fg.withValues(alpha: 0.18)),
          ),
          child: Icon(icon, size: 20, color: p.fg.withValues(alpha: 0.8)),
        ),
      );

  // ── 0. HamClock 风格仪表盘（参考 BI9BEH 的板子）──
  Widget _hamclock(S s, _Palette p, HfNow? hf) {
    final fs = cfg.fontScale;
    final now = _now.value;
    final utc = now.toUtc();
    final off = now.timeZoneOffset;
    return LayoutBuilder(builder: (context, c) {
      final compact = c.maxHeight < 560;
      final pad = compact ? 12.0 : 18.0;
      return Padding(
        padding: EdgeInsets.all(pad),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // 顶部：国旗 + 呼号 + 网格
          Row(children: [
            _flag(p, compact ? 34 : 44),
            const SizedBox(width: 10),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  st.myFullCall,
                  style: TextStyle(
                    fontSize: (compact ? 44 : 62) * fs,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    color: const Color(0xFF8B7CFF),
                    shadows: const [Shadow(color: Color(0xFF3B2FBF), offset: Offset(0, 2))],
                  ),
                ),
              ),
            ),
            if (cfg.showGrid && st.myGrid.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(st.myGrid,
                  style: _font(p, (compact ? 14 : 18) * fs,
                      c: const Color(0xFFFFA630), w: FontWeight.w700, spacing: 1)),
            ],
          ]),
          SizedBox(height: compact ? 8 : 12),
          // 时钟区 + 指数卡
          Expanded(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(
                flex: 5,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _hamClockLine('UTC', '${utc.hour.toString().padLeft(2, '0')}:${utc.minute.toString().padLeft(2, '0')}:${utc.second.toString().padLeft(2, '0')}',
                      const Color(0xFF3EDBF0), _zone(off), fs, compact),
                  SizedBox(height: compact ? 6 : 10),
                  _hamClockLine('LOC', '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}',
                      const Color(0xFFFF3EC8), _zone(off, local: true), fs, compact),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 4,
                child: Column(children: [
                  Expanded(
                    child: Row(children: [
                      Expanded(child: _statCard('SFI', hf?.sfi ?? '--', const Color(0xFF19C3E6), fs, compact)),
                      const SizedBox(width: 8),
                      Expanded(child: _statCard('SUN', hf?.sunspots ?? '--', const Color(0xFF2E7BFF), fs, compact)),
                    ]),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Row(children: [
                      Expanded(child: _statCard('K', hf?.kIndex ?? '--', const Color(0xFFD62EC8), fs, compact)),
                      const SizedBox(width: 8),
                      Expanded(child: _statCard('A', hf?.aIndex ?? '--', const Color(0xFF8B5CF6), fs, compact)),
                    ]),
                  ),
                ]),
              ),
            ]),
          ),
          SizedBox(height: compact ? 8 : 10),
          // 波段条件
          if (cfg.showBands) _bandChips(hf, fs, compact),
          SizedBox(height: compact ? 6 : 8),
          // 七日报：日期 + 日出/日落
          _forecast(s, p, fs, compact),
        ]),
      );
    });
  }

  Widget _flag(_Palette p, double h) => Container(
        width: h * 1.5,
        height: h,
        decoration: BoxDecoration(
          color: const Color(0xFFDE2910),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: p.fg.withValues(alpha: 0.25)),
        ),
        child: Stack(children: [
          Positioned(
            left: h * 0.14,
            top: h * 0.18,
            child: Icon(Icons.star_rounded, color: const Color(0xFFFFDE00), size: h * 0.34),
          ),
          Positioned(
            left: h * 0.12,
            top: h * 0.5,
            child: Row(children: [
              Icon(Icons.star_rounded, color: const Color(0xFFFFDE00), size: h * 0.16),
              SizedBox(width: h * 0.04),
              Icon(Icons.star_rounded, color: const Color(0xFFFFDE00), size: h * 0.16),
            ]),
          ),
        ]),
      );

  Widget _hamClockLine(String label, String time, Color color, String zone,
      double fs, bool compact) =>
      Row(children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              color: color,
              child: Text(label,
                  style: TextStyle(
                      color: const Color(0xFF06121C),
                      fontSize: (compact ? 10 : 13) * fs,
                      fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 2),
            Text(zone,
                style: _font(const _Palette(Color(0xFF070B10), Color(0xFF8FA6BB),
                    Color(0xFF8FA6BB), Color(0xFF8FA6BB)), 9 * fs,
                    c: Color(0xFF8FA6BB))),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(time,
                style: TextStyle(
                    color: color,
                    fontSize: (compact ? 54 : 72) * fs,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    shadows: [Shadow(color: color.withValues(alpha: 0.45), blurRadius: 12)])),
          ),
        ),
      ]);

  Widget _statCard(String label, String value, Color color, double fs, bool compact) =>
      Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: compact ? 4 : 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: TextStyle(
                      color: color,
                      fontSize: (compact ? 26 : 34) * fs,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()])),
            ),
          ),
          const SizedBox(width: 4),
          Text(label,
              style: _font(const _Palette(Color(0xFF070B10), Color(0xFF9FB3C8),
                  Color(0xFF9FB3C8), Color(0xFF9FB3C8)), (compact ? 9 : 11) * fs,
                  c: const Color(0xFF9FB3C8), w: FontWeight.w700, spacing: 1)),
        ]),
      );

  static const _bands = ['40m', '30m', '20m', '17m', '15m', '12m', '10m'];

  Widget _bandChips(HfNow? hf, double fs, bool compact) {
    String cond(String band) {
      final src = switch (band) {
        '40m' || '30m' => hf?.band('80m-40m') ?? hf?.band('30m-20m'),
        '20m' => hf?.band('30m-20m'),
        '17m' || '15m' => hf?.band('17m-15m'),
        _ => hf?.band('12m-10m'),
      };
      return src?.best ?? '';
    }

    Color colorOf(String c) {
      final u = c.toUpperCase();
      if (u.contains('GOOD')) return const Color(0xFF35D07F);
      if (u.contains('FAIR')) return const Color(0xFFE8D44D);
      if (u.contains('POOR') || u.contains('CLOSED')) return const Color(0xFFE5484D);
      return const Color(0xFF4B5563);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final b in _bands)
          Expanded(
            child: Container(
              height: (compact ? 26 : 34) * fs,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorOf(cond(b)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(b,
                  style: TextStyle(
                      color: const Color(0xFF08111A),
                      fontSize: (compact ? 10 : 12) * fs,
                      fontWeight: FontWeight.w800)),
            ),
          ),
      ],
    );
  }

  Widget _forecast(S s, _Palette p, double fs, bool compact) {
    final lat = st.myLat ?? 0, lng = st.myLng ?? 0;
    final today = DateTime.now();
    final items = <Widget>[];
    for (var i = 0; i < 7; i++) {
      final d = DateTime(today.year, today.month, today.day + i);
      final sun = _sunTimes(d, lat, lng);
      final label = i == 0 ? 'NOW' : _weekday(s, d);
      items.add(Expanded(
        child: Column(children: [
          Text(label, style: _font(p, (compact ? 9 : 11) * fs, w: FontWeight.w800)),
          const SizedBox(height: 2),
          Text('${d.month}/${d.day}', style: _font(p, (compact ? 8 : 10) * fs, c: p.dim)),
          const SizedBox(height: 2),
          Text('☀ ${_hm(sun.$1)}', style: _font(p, (compact ? 8 : 10) * fs, c: const Color(0xFFFFC857))),
          Text('☾ ${_hm(sun.$2)}', style: _font(p, (compact ? 8 : 10) * fs, c: const Color(0xFF9AD0FF))),
        ]),
      ));
    }
    return Row(children: items);
  }

  String _hm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  String _weekday(S s, DateTime d) {
    const zh = ['一', '二', '三', '四', '五', '六', '日'];
    return '周${zh[d.weekday - 1]}';
  }

  String _zone(Duration off, {bool local = false}) {
    final sign = off.isNegative ? '-' : '+';
    final h = off.inHours.abs().toString().padLeft(2, '0');
    final m = (off.inMinutes.abs() % 60).toString().padLeft(2, '0');
    return local ? '$sign$h:$m' : '$sign$h';
  }

  /// 简化 NOAA 日出/日落（分钟精度，用于信息板展示）。
  (DateTime, DateTime) _sunTimes(DateTime date, double lat, double lng) {
    final n = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    double rad(double d) => d * math.pi / 180;
    final gamma = 2 * math.pi / 365 * (n - 1);
    final eqTime = 229.18 *
        (0.000075 +
            0.001868 * math.cos(gamma) -
            0.032077 * math.sin(gamma) -
            0.014615 * math.cos(2 * gamma) -
            0.040849 * math.sin(2 * gamma));
    final decl = 0.006918 -
        0.399912 * math.cos(gamma) +
        0.070257 * math.sin(gamma) -
        0.006758 * math.cos(2 * gamma) +
        0.000907 * math.sin(2 * gamma) -
        0.002697 * math.cos(3 * gamma) +
        0.00148 * math.sin(3 * gamma);
    final cosHa = (math.cos(rad(90.833)) / (math.cos(rad(lat)) * math.cos(decl))) -
        math.tan(rad(lat)) * math.tan(decl);
    if (cosHa < -1 || cosHa > 1) {
      // 极昼/极夜：给个近似，不让信息板空着。
      return (DateTime(date.year, date.month, date.day, 6), DateTime(date.year, date.month, date.day, 18));
    }
    final ha = math.acos(cosHa) * 180 / math.pi;
    final sunriseUtc = 720 - 4 * (lng + ha) - eqTime;
    final sunsetUtc = 720 - 4 * (lng - ha) - eqTime;
    DateTime local(double minutes) {
      final base = DateTime.utc(date.year, date.month, date.day).add(Duration(minutes: minutes.round()));
      return base.toLocal();
    }
    return (local(sunriseUtc), local(sunsetUtc));
  }

  // ── A. 经典双栏 ──
  Widget _classic(S s, _Palette p, HfNow? hf) {
    final fs = cfg.fontScale;
    return LayoutBuilder(builder: (context, c) {
      final narrow = c.maxWidth < 760;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: narrow ? 22 : 44, vertical: narrow ? 14 : 26),
        child: Column(children: [
          Expanded(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(
                flex: 3,
                child: _callsignBlock(s, p, fs * (narrow ? 0.85 : 1), alignEnd: false),
              ),
              Expanded(
                flex: 4,
                child: _clockBlock(s, p, fs * (narrow ? 0.72 : 1), center: true),
              ),
              if (cfg.showBands || cfg.showStats)
                Expanded(flex: 3, child: _propBlock(s, p, hf, fs * (narrow ? 0.7 : 0.86))),
            ]),
          ),
          const SizedBox(height: 12),
          _statusLine(s, p, fs * 0.8),
        ]),
      );
    });
  }

  // ── B. 极简大字 ──
  Widget _minimal(S s, _Palette p, HfNow? hf) {
    final fs = cfg.fontScale;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 28, vertical: 18),
      child: Column(children: [
        Row(children: [
          Text(st.myFullCall, style: _font(p, 26 * fs, w: FontWeight.w800)),
          const Spacer(),
          if (cfg.showGrid && st.myGrid.isNotEmpty)
            Text(st.myGrid, style: _font(p, 16 * fs, c: p.dim)),
        ]),
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ValueListenableBuilder<DateTime>(
                valueListenable: _now,
                builder: (_, now, __) => Text(
                  _utc(now),
                  style: _font(p, 150 * fs, w: FontWeight.w200, spacing: 4),
                ),
              ),
            ),
          ),
        ),
        Row(children: [
          if (cfg.showDate) Text(_date(s, _now.value), style: _font(p, 16 * fs, c: p.dim)),
          if (cfg.showLocal) ...[
            const SizedBox(width: 18),
            Text(_local(s, _now.value), style: _font(p, 16 * fs, c: p.dim)),
          ],
          const Spacer(),
          if (hf != null) ...[
            _index(s, 'SFI', hf.sfi, p, fs),
            const SizedBox(width: 10),
            _index(s, 'A', hf.aIndex, p, fs),
            const SizedBox(width: 10),
            _index(s, 'K', hf.kIndex, p, fs),
          ],
        ]),
        const SizedBox(height: 6),
        _statusLine(s, p, fs * 0.8),
      ]),
    );
  }

  // ── D. 复古电台面板 ──
  Widget _retro(S s, _Palette p, HfNow? hf) {
    final fs = cfg.fontScale;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: p.fg.withValues(alpha: 0.25), width: 1.2),
          borderRadius: BorderRadius.circular(14),
          color: p.fg.withValues(alpha: 0.03),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
          child: Column(children: [
            Row(children: [
              Text(st.myFullCall, style: _font(p, 30 * fs, w: FontWeight.w800, spacing: 1)),
              const Spacer(),
              Text('UTC', style: _font(p, 14 * fs, c: p.dim)),
              const SizedBox(width: 10),
              ValueListenableBuilder<DateTime>(
                valueListenable: _now,
                builder: (_, now, __) => Text(_utc(now),
                    style: _font(p, 46 * fs, w: FontWeight.w300, spacing: 2)),
              ),
            ]),
            const Divider(height: 22),
            Expanded(
              child: Row(children: [
                Expanded(
                  child: _gauges(hf, p, fs),
                ),
                const SizedBox(width: 18),
                Expanded(child: _propBlock(s, p, hf, fs * 0.82)),
              ]),
            ),
            const Divider(height: 18),
            Row(children: [
              if (cfg.showDate) Text(_date(s, _now.value), style: _font(p, 13 * fs, c: p.dim)),
              if (cfg.showLocal) ...[
                const SizedBox(width: 16),
                Text(_local(s, _now.value), style: _font(p, 13 * fs, c: p.dim)),
              ],
              const Spacer(),
              Text(_stats(s), style: _font(p, 13 * fs, c: p.dim)),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _gauges(HfNow? hf, _Palette p, double fs) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _gauge(hf?.sfiValue ?? -1, 300, 'SFI', p, fs),
          _gauge(hf?.aValue ?? -1, 50, 'A', p, fs),
          _gauge(hf?.kValue ?? -1, 9, 'K', p, fs),
        ],
      );

  Widget _gauge(int value, int max, String label, _Palette p, double fs) =>
      SizedBox(
        width: 108 * fs,
        child: CustomPaint(
          painter: _GaugePainter(value, max, p),
          child: Padding(
            padding: EdgeInsets.only(top: 78 * fs),
            child: Column(children: [
              Text(value < 0 ? '--' : '$value', style: _font(p, 20 * fs, w: FontWeight.w700)),
              Text(label, style: _font(p, 12 * fs, c: p.dim)),
            ]),
          ),
        ),
      );

  Widget _callsignBlock(S s, _Palette p, double fs, {required bool alignEnd}) => Column(
        crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
            child: Text(st.myFullCall, style: _font(p, 64 * fs, w: FontWeight.w800, spacing: 1)),
          ),
          const SizedBox(height: 6),
          Text(_date(s, _now.value), style: _font(p, 15 * fs, c: p.dim)),
          if (cfg.showGrid && st.myGrid.isNotEmpty)
            Text(st.myGrid, style: _font(p, 15 * fs, c: p.accent)),
        ],
      );

  Widget _clockBlock(S s, _Palette p, double fs, {required bool center}) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Text('UTC', style: _font(p, 14 * fs, c: p.dim, spacing: 6)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: ValueListenableBuilder<DateTime>(
              valueListenable: _now,
              builder: (_, now, __) => Text(_utc(now),
                  style: _font(p, 96 * fs, w: FontWeight.w200, spacing: 2)),
            ),
          ),
          if (cfg.showLocal) ...[
            const SizedBox(height: 4),
            Text(_local(s, _now.value), style: _font(p, 16 * fs, c: p.dim)),
          ],
        ],
      );

  Widget _propBlock(S s, _Palette p, HfNow? hf, double fs) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cfg.showBands) ...[
          Text('PROPAGATION', style: _font(p, 12 * fs, c: p.dim, spacing: 4)),
          const SizedBox(height: 6),
          if (hf == null)
            Text('--', style: _font(p, 16 * fs, c: p.dim))
          else
            for (final b in hf.bands.take(6))
              _bandRow(b.name, b.day, b.night, p, fs),
        ],
        if (cfg.showStats) ...[
          const SizedBox(height: 10),
          Text(_stats(s), style: _font(p, 12 * fs, c: p.dim)),
        ],
      ],
    );
  }

  Widget _bandRow(String band, String day, String night, _Palette p, double fs) {
    Widget dot(String v) {
      final u = v.toUpperCase();
      final c = u.contains('GOOD')
          ? const Color(0xFF4ADE80)
          : u.contains('FAIR')
              ? const Color(0xFFFACC15)
              : u.contains('POOR')
                  ? const Color(0xFFF87171)
                  : p.dim;
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.2 * fs),
      child: Row(children: [
        SizedBox(width: 40, child: Text(band, style: _font(p, 12 * fs, c: p.dim))),
        dot(day),
        const SizedBox(width: 4),
        Expanded(
          child: Text(day.isEmpty ? '--' : day,
              style: _font(p, 11 * fs, c: p.fg.withValues(alpha: 0.75)),
              overflow: TextOverflow.ellipsis),
        ),
        dot(night),
        const SizedBox(width: 4),
        Expanded(
          child: Text(night.isEmpty ? '--' : night,
              style: _font(p, 11 * fs, c: p.fg.withValues(alpha: 0.55)),
              overflow: TextOverflow.ellipsis),
        ),
      ]),
    );
  }

  Widget _index(S s, String label, String value, _Palette p, double fs) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: _font(p, 11 * fs, c: p.dim)),
          const SizedBox(width: 5),
          Text(value.isEmpty ? '--' : value, style: _font(p, 17 * fs, w: FontWeight.w700)),
        ],
      );

  Widget _statusLine(S s, _Palette p, double fs) => Row(children: [
        Icon(Icons.fiber_manual_record_rounded,
            size: 9, color: st.igateActive ? const Color(0xFF4ADE80) : p.dim),
        const SizedBox(width: 6),
        Text(st.igateActive ? 'APRS-IS' : 'APRS-IS off',
            style: _font(p, 11 * fs, c: p.dim)),
        const SizedBox(width: 14),
        Text('${st.packetsRx} / ${st.stations.length}',
            style: _font(p, 11 * fs, c: p.dim)),
        const Spacer(),
        if (cfg.showSeconds)
          Text(_utc(_now.value), style: _font(p, 11 * fs, c: p.dim)),
      ]);

  String _stats(S s) => 'RX ${st.packetsRx} · ST ${st.stations.length}';

  String _utc(DateTime t) {
    final u = t.toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    return cfg.showSeconds
        ? '${two(u.hour)}:${two(u.minute)}:${two(u.second)}'
        : '${two(u.hour)}:${two(u.minute)}';
  }

  String _local(S s, DateTime t) {
    String two(int v) => v.toString().padLeft(2, '0');
    final off = t.timeZoneOffset;
    final sign = off.isNegative ? '-' : '+';
    final h = off.inHours.abs();
    final m = off.inMinutes.abs() % 60;
    final zone = '$sign${h.toString().padLeft(2, '0')}${m == 0 ? '' : ':${two(m)}'}';
    return '${two(t.hour)}:${two(t.minute)}  $zone';
  }

  String _date(S s, DateTime t) {
    final u = t.toUtc();
    const wd = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    String two(int v) => v.toString().padLeft(2, '0');
    return '${u.year}-${two(u.month)}-${two(u.day)} ${wd[u.weekday - 1]}';
  }

  TextStyle _font(_Palette p, double size,
          {Color? c, FontWeight w = FontWeight.w500, double spacing = 0}) =>
      TextStyle(
        color: c ?? p.fg,
        fontSize: size,
        fontWeight: w,
        letterSpacing: spacing,
        height: 1.1,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

class _Palette {
  final Color bg, fg, dim, accent;
  const _Palette(this.bg, this.fg, this.dim, this.accent);

  static _Palette of(ClockStyle style) => switch (style) {
        ClockStyle.darkSpace => const _Palette(
            Color(0xFF070B10), Color(0xFFE2F0FF), Color(0xFF5B6B7C), Color(0xFF38BDF8)),
        ClockStyle.amber => const _Palette(
            Color(0xFF0F0900), Color(0xFFFFB000), Color(0xFF8A6A2A), Color(0xFFFFD166)),
      };
}

class _GaugePainter extends CustomPainter {
  final int value;
  final int max;
  final _Palette p;
  _GaugePainter(this.value, this.max, this.p);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.9);
    final radius = math.min(size.width / 2, size.height * 0.8);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = p.fg.withValues(alpha: 0.10);
    canvas.drawArc(rect, math.pi, math.pi, false, bg);
    if (value >= 0) {
      final ok = value / max;
      final fg = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = p.accent;
      canvas.drawArc(rect, math.pi, math.pi * ok.clamp(0.0, 1.0), false, fg);
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.value != value || old.max != max || old.p.fg != p.fg;
}

class _ClockConfigSheet extends StatefulWidget {
  final ClockModeConfig config;
  final S s;
  const _ClockConfigSheet({required this.config, required this.s});

  @override
  State<_ClockConfigSheet> createState() => _ClockConfigSheetState();
}

class _ClockConfigSheetState extends State<_ClockConfigSheet> {
  late ClockModeConfig _c = widget.config;

  void _set(ClockModeConfig v) => setState(() => _c = v);

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
        child: Column(children: [
          SettingsSectionCard(
            title: s.clockLayout,
            icon: Icons.dashboard_customize_rounded,
            color: C.blue,
            children: [
              SettingsChoice<ClockLayout>(
                s.clockLayout,
                value: _c.layout,
                options: ClockLayout.values,
                labelOf: (v) => switch (v) {
                  ClockLayout.hamclock => s.clockLayoutHamclock,
                  ClockLayout.classic => s.clockLayoutClassic,
                  ClockLayout.minimal => s.clockLayoutMinimal,
                  ClockLayout.retro => s.clockLayoutRetro,
                },
                onChanged: (v) => _set(_c.copyWith(layout: v)),
              ),
              SettingsChoice<ClockStyle>(
                s.clockStyle,
                value: _c.style,
                options: ClockStyle.values,
                labelOf: (v) => v == ClockStyle.amber
                    ? s.clockStyleAmber
                    : s.clockStyleDark,
                onChanged: (v) => _set(_c.copyWith(style: v)),
              ),
              SettingsSwitch(s.clockShowSeconds,
                  value: _c.showSeconds, onChanged: (v) => _set(_c.copyWith(showSeconds: v))),
              SettingsSwitch(s.clockShowLocal,
                  value: _c.showLocal, onChanged: (v) => _set(_c.copyWith(showLocal: v))),
              SettingsSwitch(s.clockShowDate,
                  value: _c.showDate, onChanged: (v) => _set(_c.copyWith(showDate: v))),
              SettingsSwitch(s.clockShowGrid,
                  value: _c.showGrid, onChanged: (v) => _set(_c.copyWith(showGrid: v))),
              SettingsSwitch(s.clockShowBands,
                  value: _c.showBands, onChanged: (v) => _set(_c.copyWith(showBands: v))),
              SettingsSwitch(s.clockShowStats,
                  value: _c.showStats, onChanged: (v) => _set(_c.copyWith(showStats: v))),
            ],
          ),
          const SizedBox(height: 14),
          SettingsActionButton(
            label: s.clockApply,
            icon: Icons.check_rounded,
            onPressed: () => Navigator.pop(context, _c),
          ),
        ]),
      ),
    );
  }
}
