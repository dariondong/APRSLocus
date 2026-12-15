import 'dart:convert';

import 'package:flutter/services.dart';

import '../../data/platform/app_widget_bridge.dart';

import 'weather_widget.dart';
import '../../l10n/app_localizations.dart';
import '../../model/hf_state.dart';
import '../../data/network/hf_service.dart';
import '../presentation/hf_presentation.dart';


const int kHfWidgetSnapshotVersion = 2;

const int kHfWidgetSummaryCells = 3;

const int kHfWidgetBandRows = 4;

const Color _kGood = Color(0xFF16A34A);
const Color _kFair = Color(0xFFD97706);
const Color _kPoor = Color(0xFFE11D48);

int _kpArgb(int k) {
  if (k < 0) return 0;
  if (k <= 3) return colorToArgb(_kGood);
  if (k == 4) return colorToArgb(_kFair);
  return colorToArgb(_kPoor);
}

int _aArgb(int a) {
  if (a < 0) return 0;
  if (a <= 15) return colorToArgb(_kGood);
  if (a <= 30) return colorToArgb(_kFair);
  return colorToArgb(_kPoor);
}

Map<String, Object?> _bandRow(HfBand b, AppLocalizations s) {
  final dq = hfQualityOf(b.day);
  final nq = hfQualityOf(b.night);
  return <String, Object?>{
    'name': b.label,
    'dayLabel': hfQualityLabel(dq, s),
    'dayLevel': dq.name,
    'nightLabel': hfQualityLabel(nq, s),
    'nightLevel': nq.name,
  };
}

Map<String, Object?> buildHfWidgetSnapshot({
  required HfCenter hf,
  required AppLocalizations s,
  DateTime? now,
}) {
  final snap = <String, Object?>{
    'v': kHfWidgetSnapshotVersion,
    'ts': (now ?? DateTime.now()).millisecondsSinceEpoch,
    'hasData': false,
    'title': s.hfTitle,
    'indices': <Map<String, Object?>>[],
    'dayLabel': s.hfDay,
    'nightLabel': s.hfNight,
    'nowPrefix': s.hfNow,
    'dayFrom': kHfDayFromHour,
    'dayTo': kHfDayToHour,
    'bands': <Map<String, Object?>>[],
    'emptyLabel': s.hfNoData,
    'tip': null,
  };

  final h = hf.now;
  if (h == null) return snap;

  snap['hasData'] = true;
  snap['indices'] = <Map<String, Object?>>[
    <String, Object?>{'label': s.hfSfi, 'value': h.sfi, 'color': 0},
    <String, Object?>{
      'label': s.hfKp,
      'value': h.kIndex,
      'color': _kpArgb(h.kValue),
    },
    <String, Object?>{
      'label': s.hfAIndex,
      'value': h.aIndex,
      'color': _aArgb(h.aValue),
    },
  ];
  snap['bands'] = <Map<String, Object?>>[
    for (final b in h.bands.take(kHfWidgetBandRows)) _bandRow(b, s),
  ];
  final tips = hfTips(h, s, now: now);
  if (tips.isNotEmpty) {
    final t = tips.first;
    snap['tip'] = <String, Object?>{
      'iconName': widgetTipIconName(t.icon),
      'levelLabel': hamLevelLabel(t.level, s),
      'level': t.level.name,
      'color': colorToArgb(t.color),
      'text': t.text,
      'shortText': shortTipText(t.text),
    };
  }
  final six = hfSixMeter(h);
  snap['six'] = <String, Object?>{
    'title': s.hfSixMeter,
    'es': s.hfEs,
    'esValue': hfQualityLabel(hfQualityOf(six.es), s),
    'aurora': s.hfAurora,
    'auroraValue': hfQualityLabel(hfQualityOf(six.aurora), s),
    'f2': s.hfF2,
    'f2Value': six.f2 ? s.hfQGood : HfNow.none,
    'level': six.quality.name,
    'label': hfQualityLabel(six.quality, s),
    'color': colorToArgb(hfQualityColor(six.quality)),
  };
  return snap;
}

class HfWidgetBridge {
  HfWidgetBridge._();

  static const MethodChannel _ch = MethodChannel(kAppWidgetChannel);

  static String? _lastFingerprint;

  static Future<void> push({
    required AppLocalizations s,
    required HfCenter hf,
  }) async {
    final payload = jsonEncode(buildHfWidgetSnapshot(hf: hf, s: s));
    if (payload == _lastFingerprint) return;

    try {
      await _ch.invokeMethod<void>('updateHf', payload);
      _lastFingerprint = payload;
    } on MissingPluginException {
      _lastFingerprint = payload;
    } on PlatformException {
    }
  }

  static Future<void> clear() async {
    _lastFingerprint = null;
    try {
      await _ch.invokeMethod<void>('clearHf');
    } on MissingPluginException {
    } on PlatformException {
    }
  }
}
