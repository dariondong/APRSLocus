import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../model/hf_state.dart';
import '../widgets/weather_widget.dart';

String hfQualityLabel(HfQuality q, AppLocalizations s) {
  switch (q) {
    case HfQuality.good:
      return s.hfQGood;
    case HfQuality.fair:
      return s.hfQFair;
    case HfQuality.poor:
      return s.hfQPoor;
    case HfQuality.closed:
      return s.hfQClosed;
    case HfQuality.unknown:
      return HfNow.none;
  }
}

Color hfQualityColor(HfQuality q) {
  switch (q) {
    case HfQuality.good:
      return const Color(0xFF16A34A);
    case HfQuality.fair:
      return const Color(0xFFD97706);
    case HfQuality.poor:
      return const Color(0xFFE11D48);
    case HfQuality.closed:
    case HfQuality.unknown:
      return const Color(0xFF94A3B8);
  }
}



List<HamTip> hfTips(HfNow? hf, AppLocalizations s, {DateTime? now}) {
  if (hf == null) return const [];
  final t = now ?? DateTime.now();
  const cGood = Color(0xFF16A34A);
  const cWarn = Color(0xFFD97706);
  const cTip = Color(0xFF2563EB);
  const cViolet = Color(0xFF7C3AED);

  final warn = <HamTip>[];
  final good = <HamTip>[];
  final tip = <HamTip>[];

  if (hf.geomagStorm) {
    warn.add(HamTip(Icons.public_off_rounded, s.hfTipStorm, cWarn,
        TipLevel.warn));
  } else if (hf.geomagActive) {
    tip.add(HamTip(Icons.public_rounded, s.hfTipGeomagActive, cTip,
        TipLevel.tip));
  }

  if (hf.lowSolarFlux) {
    tip.add(HamTip(Icons.wb_twilight_rounded, s.hfTipLowSfi, cTip,
        TipLevel.tip));
  } else if (hf.sfiValue >= 150) {
    good.add(HamTip(Icons.auto_awesome_rounded, s.hfTipHighSfi, cGood,
        TipLevel.good));
  }

  if (hf.highNoise) {
    tip.add(HamTip(Icons.hearing_disabled_rounded, s.hfTipHighNoise, cViolet,
        TipLevel.tip));
  }

  final best = hf.bestBandAt(t);
  if (best != null) {
    final q = hfQualityOf(hfIsDaytime(t) ? best.day : best.night);
    if (q == HfQuality.good) {
      good.add(HamTip(Icons.cell_tower_rounded,
          s.hfTipBandGood(best.label), cGood, TipLevel.good));
    } else if (q == HfQuality.poor || q == HfQuality.closed) {
      tip.add(HamTip(Icons.trending_down_rounded,
          s.hfTipBandPoor(best.label), cTip, TipLevel.tip));
    }
  }

  return [...warn, ...good, ...tip];
}
