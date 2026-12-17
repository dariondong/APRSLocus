import 'dart:convert';

import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../model/system_widget_snapshot.dart';
import '../../domain/device/device_sources.dart';
import '../../domain/repositories/widget_sync_repository.dart';
import 'app_widget_bridge.dart';

const int _cOk = 0xFF16A34A;
const int _cPending = 0xFFD97706;
const int _cOff = 0xFF94A3B8;

List<SysLinkTile> sysLinkTiles(WidgetSyncRepository st, AppLocalizations s) {
  SysLinkTile one(String src, String name) {
    if (!st.enabledSources.contains(src)) {
      return (name: name, state: s.sysLinkOff, color: _cOff);
    }
    if (st.isUp(src)) {
      return (name: name, state: s.connected, color: _cOk);
    }
    return (name: name, state: s.connecting, color: _cPending);
  }

  return [
    one(DeviceSources.aprsIs, 'APRS-IS'),
    one(DeviceSources.acn, 'APRSNETCN'),
    one(DeviceSources.tnc, 'TNC'),
    one(DeviceSources.audio,
        st.icomLanOn ? st.audio.config.icomLan.model.id : s.sysLinkAudio),
    one(DeviceSources.pkwdwpl, 'WPL'),
  ];
}

String _agoText(Duration d, AppLocalizations s) {
  if (d.inSeconds < 60) return s.secondsAgo(d.inSeconds);
  if (d.inMinutes < 60) return s.minutesAgo(d.inMinutes);
  if (d.inHours < 24) return s.hoursAgo(d.inHours);
  return s.daysAgo(d.inDays);
}

Map<String, Object?> buildSysWidgetSnapshot({
  required WidgetSyncRepository st,
  required AppLocalizations s,
  DateTime? now,
}) {
  final snap = <String, Object?>{
    'v': kSysWidgetSnapshotVersion,
    'ts': (now ?? DateTime.now()).millisecondsSinceEpoch,
    'title': s.sysTitle,
    'call': st.myFullCall,
    'fixState': st.myHasFix ? s.sysFixOk : s.beaconWaitingFix,
    'grid': st.myGrid,
    'links': <Map<String, Object?>>[
      for (final t in sysLinkTiles(st, s))
        <String, Object?>{
          'name': t.name,
          'state': t.state,
          'color': t.color,
        },
    ],
    'rx': s.sysRx('${st.packetsRx}'),
    'tx': s.sysTx('${st.packetsTx}'),
    'beacon': s.sysBeacon(st.nextBeaconIn),
    'stations': s.sysStations('${st.stations.length}'),
    'recentLabel': s.sysRecentLabel,
    'recentCall': '',
    'recentAgo': '',
    'emptyLabel': s.sysEmpty,
  };
  final list = st.stations;
  if (list.isNotEmpty) {
    var newest = list.first;
    for (final each in list) {
      if (each.lastHeard.isAfter(newest.lastHeard)) newest = each;
    }
    snap['recentCall'] = newest.call;
    snap['recentAgo'] = _agoText(
      (now ?? DateTime.now()).difference(newest.lastHeard), s,
    );
  }
  return snap;
}

class SysWidgetBridge {
  SysWidgetBridge._();

  static const MethodChannel _ch = MethodChannel(kAppWidgetChannel);

  static String? _lastFingerprint;

  static Future<void> push({
    required AppLocalizations s,
    required WidgetSyncRepository st,
  }) async {
    final payload = jsonEncode(buildSysWidgetSnapshot(st: st, s: s));
    if (payload == _lastFingerprint) return;
    try {
      await _ch.invokeMethod<void>('updateSys', payload);
      _lastFingerprint = payload;
    } on MissingPluginException {
      _lastFingerprint = payload;
    } on PlatformException {
    }
  }

  static Future<void> clear() async {
    _lastFingerprint = null;
    try {
      await _ch.invokeMethod<void>('clearSys');
    } on MissingPluginException {
    } on PlatformException {
    }
  }
}
