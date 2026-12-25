import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../domain/position/gps_debug_log.dart';
import '../../../domain/repositories/backup_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/ui_settings_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/app_info.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/smooth_scroll_controller.dart';

class GpsDebugPage extends StatefulWidget {
  const GpsDebugPage({super.key});

  @override
  State<GpsDebugPage> createState() => _GpsDebugPageState();
}

class _GpsDebugPageState extends State<GpsDebugPage> {
  Timer? _ticker;
  final _scroll = SmoothScrollController();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _ticker?.cancel();
    super.dispose();
  }

  String _fmt(DateTime t) =>
      '${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')} '
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:'
      '${t.second.toString().padLeft(2, '0')}';

  String _age(DateTime? t) {
    if (t == null) return '';
    final sec = DateTime.now().difference(t).inSeconds;
    if (sec < 0) return '0s';
    if (sec < 60) return '${sec}s';
    if (sec < 3600) return '${sec ~/ 60}m${sec % 60}s';
    return '${sec ~/ 3600}h${(sec % 3600) ~/ 60}m';
  }

  String _fileName() {
    final t = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'APRSLocus_GPS_debug_${t.year}${two(t.month)}${two(t.day)}_'
        '${two(t.hour)}${two(t.minute)}${two(t.second)}.txt';
  }

  String _exportText(
    AppLocalizations s,
    LocationRepository loc,
    UiSettingsRepository ui,
    GpsDebugLog store,
  ) {
    final sb = StringBuffer();
    sb.writeln('APRSLocus ${AppInfo.version} GPS debug');
    sb.writeln('Exported: ${DateTime.now().toIso8601String()}');
    sb.writeln(s.gpsDebugPrivacy);
    sb.writeln(
      '${s.gpsDebugService}: ${loc.locRunning ? s.gpsDebugRunning : s.gpsDebugStopped}'
      ' / ${loc.locStatus}',
    );
    sb.writeln(
      '${s.locationMode}: ${loc.locationMode} · '
      '${s.gpsSampleTitle}: ${loc.effectiveGpsIntervalSec}s',
    );
    sb.writeln(
      '${s.extGpsFixAge}: ${loc.myFixAt == null ? s.none : _fmt(loc.myFixAt!)}'
      ' (${_age(loc.myFixAt)})',
    );
    sb.writeln(
      '${s.posAccuracy}: ±${loc.myAccuracy.toStringAsFixed(0)}m · '
      '${s.beaconSatsNow}: ${loc.mySats ?? s.none}',
    );
    sb.writeln(
      s.gpsDebugCounts(
        '${store.rawCount}',
        '${store.acceptedCount}',
        '${store.ignoredCount}',
        '${store.trackCount}',
      ),
    );
    sb.writeln('---');
    for (final e in store.entries) {
      sb.writeln('${_fmt(e.time)} ${e.message}');
    }
    return sb.toString();
  }

  void _copyAll(
    BuildContext context,
    AppLocalizations s,
    LocationRepository loc,
    UiSettingsRepository ui,
    GpsDebugLog store,
  ) {
    Clipboard.setData(
      ClipboardData(text: _exportText(s, loc, ui, store)),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.copiedLogs(store.entries.length)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _shareAll(
    BuildContext context,
    BackupRepository backup,
    AppLocalizations s,
    LocationRepository loc,
    UiSettingsRepository ui,
    GpsDebugLog store,
  ) async {
    final text = _exportText(s, loc, ui, store);
    final ok = await backup.shareTextFile(
      _fileName(),
      text,
      mimeType: 'text/plain',
    );
    if (ok || !context.mounted) return;
    Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.copiedLogs(store.entries.length)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final loc = context.read<LocationRepository>();
    final ui = context.read<UiSettingsRepository>();
    final backup = context.read<BackupRepository>();
    return ListenableBuilder(
      listenable: Listenable.merge([loc, ui, GpsDebugLog.instance]),
      builder: (context, _) {
        final store = GpsDebugLog.instance;
        final entries = store.entries;
        return Scaffold(
          backgroundColor: C.pageFill,
          appBar: MaterialAppBar(
            AppBar(
              backgroundColor: C.surfaceFillStrong,
              title: Text(s.gpsDebugTitle),
              centerTitle: false,
              actions: [
                IconButton(
                  tooltip: s.shareToSystem,
                  icon: const Icon(Icons.share_rounded, size: 20),
                  onPressed: () =>
                      _shareAll(context, backup, s, loc, ui, store),
                ),
                IconButton(
                  tooltip: s.copyAllLogs,
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  onPressed: () => _copyAll(context, s, loc, ui, store),
                ),
                IconButton(
                  tooltip: s.clearLogs,
                  icon: const Icon(Icons.delete_sweep_rounded, size: 20),
                  onPressed: () {
                    GpsDebugLog.instance.clear();
                  },
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
          body: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            itemCount: 1 + entries.length,
            itemBuilder: (context, i) {
              if (i == 0) {
                return _header(s, loc, ui, store);
              }
              final e = entries[i - 1];
              return Container(
                margin: const EdgeInsets.only(top: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: C.surfaceFill,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: C.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_fmt(e.time), style: mono(9, c: C.grey)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e.message,
                        style: mono(10, c: C.ink, w: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _pill(String text, {Color? color}) {
    final c = color ?? C.slate;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: ts(10, c: c, w: FontWeight.w600)),
    );
  }

  Widget _header(
    AppLocalizations s,
    LocationRepository loc,
    UiSettingsRepository ui,
    GpsDebugLog store,
  ) {
    final fixAt = loc.myFixAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: C.surfaceFill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: C.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.gps_fixed_rounded, size: 16, color: C.green),
                  const SizedBox(width: 6),
                  Text(
                    s.gpsDebugLive,
                    style: ts(12, c: C.ink, w: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    s.gpsDebugRecord,
                    style: ts(11, c: C.slate, w: FontWeight.w600),
                  ),
                  Switch(
                    value: ui.gpsDebugOn,
                    onChanged: (v) {
                      if (v && !ui.gpsDebugOn) {
                        GpsDebugLog.instance.clear();
                        GpsDebugLog.instance.add('开启 GPS 调试记录');
                      }
                      ui.setGpsDebugOn(v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _pill(
                    '${s.gpsDebugService}: ${loc.locRunning ? s.gpsDebugRunning : s.gpsDebugStopped}',
                    color: loc.locRunning ? C.green : C.orange,
                  ),
                  _pill('${s.locationMode}: ${loc.locationMode}'),
                  _pill('${s.gpsSampleTitle}: ${loc.effectiveGpsIntervalSec}s'),
                  _pill('${s.extGpsFixAge}: ${fixAt == null ? s.none : _fmt(fixAt)} ${_age(fixAt)}'),
                  if (loc.myHasFix)
                    _pill('${s.posAccuracy}: ±${loc.myAccuracy.toStringAsFixed(0)}m'),
                  if (loc.myHasFix)
                    _pill('${s.beaconSatsNow}: ${loc.mySats ?? s.none}'),
                  if (loc.useSimLocation)
                    _pill(s.simulatedLocation, color: C.orange),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                loc.locStatus,
                style: ts(11, c: C.slate, w: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(
                s.gpsDebugCounts(
                  '${store.rawCount}',
                  '${store.acceptedCount}',
                  '${store.ignoredCount}',
                  '${store.trackCount}',
                ),
                style: mono(10, c: C.grey),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    if (ui.gpsDebugOn) {
                      GpsDebugLog.instance.add(
                        '检查定位服务：running=${loc.locRunning} 状态=${loc.locStatus}',
                      );
                    }
                    await loc.ensureLocationRunning();
                    if (ui.gpsDebugOn) {
                      GpsDebugLog.instance.add(
                        '检查后：running=${loc.locRunning} 状态=${loc.locStatus}',
                      );
                    }
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: Text(s.gpsDebugCheck),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: C.green,
                    side: BorderSide(color: C.green.withValues(alpha: 0.45)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    textStyle: ts(11, w: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                ui.gpsDebugOn ? s.gpsDebugHint : s.gpsDebugOff,
                style: ts(10, c: C.grey, h: 1.35),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: C.orange.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.privacy_tip_outlined, size: 14, color: C.orange),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        s.gpsDebugPrivacy,
                        style: ts(10, c: C.slate, h: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (store.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Center(
              child: Text(
                ui.gpsDebugOn ? s.gpsDebugEmpty : s.gpsDebugOff,
                style: ts(12, c: C.grey, h: 1.4),
              ),
            ),
          ),
      ],
    );
  }
}
