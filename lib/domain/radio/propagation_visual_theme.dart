enum PropagationBlendMode {
  multiply,
  screen,
  srcOver,
}

class PropagationTierStyle {
  const PropagationTierStyle({
    required this.fillRgb,
    required this.fillAlpha,
    required this.strokeRgb,
    required this.strokeAlpha,
    required this.strokeWidth,
    this.dashLength,
    this.dashGap,
  });

  final int fillRgb;
  final double fillAlpha;
  final int strokeRgb;
  final double strokeAlpha;
  final double strokeWidth;
  final double? dashLength;
  final double? dashGap;

  bool get isDashed =>
      dashLength != null &&
      dashGap != null &&
      dashLength! > 0 &&
      dashGap! > 0;

  int get fillArgb => 0xFF000000 | (fillRgb & 0xFFFFFF);
  int get strokeArgb => 0xFF000000 | (strokeRgb & 0xFFFFFF);

  PropagationTierStyle copyWith({
    int? fillRgb,
    double? fillAlpha,
    int? strokeRgb,
    double? strokeAlpha,
    double? strokeWidth,
    double? dashLength,
    double? dashGap,
    bool clearDash = false,
  }) {
    return PropagationTierStyle(
      fillRgb: fillRgb ?? this.fillRgb,
      fillAlpha: fillAlpha ?? this.fillAlpha,
      strokeRgb: strokeRgb ?? this.strokeRgb,
      strokeAlpha: strokeAlpha ?? this.strokeAlpha,
      strokeWidth: strokeWidth ?? this.strokeWidth,
      dashLength: clearDash ? null : (dashLength ?? this.dashLength),
      dashGap: clearDash ? null : (dashGap ?? this.dashGap),
    );
  }

  Map<String, dynamic> toJson() => {
        'fillRgb': fillRgb,
        'fillAlpha': fillAlpha,
        'strokeRgb': strokeRgb,
        'strokeAlpha': strokeAlpha,
        'strokeWidth': strokeWidth,
        if (dashLength != null) 'dashLength': dashLength,
        if (dashGap != null) 'dashGap': dashGap,
      };

  static PropagationTierStyle fromJson(Map<String, dynamic> json) {
    return PropagationTierStyle(
      fillRgb: (json['fillRgb'] as num).toInt(),
      fillAlpha: (json['fillAlpha'] as num).toDouble(),
      strokeRgb: (json['strokeRgb'] as num).toInt(),
      strokeAlpha: (json['strokeAlpha'] as num).toDouble(),
      strokeWidth: (json['strokeWidth'] as num).toDouble(),
      dashLength: (json['dashLength'] as num?)?.toDouble(),
      dashGap: (json['dashGap'] as num?)?.toDouble(),
    );
  }
}

class PropagationVisualTheme {
  const PropagationVisualTheme({
    required this.id,
    required this.blendMode,
    required this.tiers,
    this.contourCasing = false,
    this.casingArgb = 0x73000000,
    this.casingWidthDelta = 1.1,
    this.originRingArgb = 0xFFFFFFFF,
    this.originCoreArgb = 0xFF2563EB,
    this.inspectRingArgb = 0xFFFFFFFF,
    this.inspectCoreArgb = 0xFF141A26,
  });

  final String id;
  final PropagationBlendMode blendMode;
  final List<PropagationTierStyle> tiers;
  final bool contourCasing;
  final int casingArgb;
  final double casingWidthDelta;
  final int originRingArgb;
  final int originCoreArgb;
  final int inspectRingArgb;
  final int inspectCoreArgb;

  static PropagationVisualTheme _defaultLight = plumOrchidBlushLight();
  static PropagationVisualTheme _defaultDark = plumOrchidBlushDark();

  static void configureDefaults({
    PropagationVisualTheme? light,
    PropagationVisualTheme? dark,
  }) {
    if (light != null) _defaultLight = light;
    if (dark != null) _defaultDark = dark;
  }

  static PropagationVisualTheme forBasemap({required bool darkBasemap}) =>
      darkBasemap ? _defaultDark : _defaultLight;

  static PropagationVisualTheme plumOrchidBlushLight() =>
      const PropagationVisualTheme(
        id: 'plum_orchid_blush_light',
        blendMode: PropagationBlendMode.multiply,
        contourCasing: false,
        tiers: [
          PropagationTierStyle(
            fillRgb: 0x4A1A5E,
            fillAlpha: 0.34,
            strokeRgb: 0x341045,
            strokeAlpha: 0.86,
            strokeWidth: 1.8,
          ),
          PropagationTierStyle(
            fillRgb: 0x5C246E,
            fillAlpha: 0.26,
            strokeRgb: 0x461857,
            strokeAlpha: 0.80,
            strokeWidth: 1.55,
          ),
          PropagationTierStyle(
            fillRgb: 0x6E2F7D,
            fillAlpha: 0.20,
            strokeRgb: 0x562165,
            strokeAlpha: 0.76,
            strokeWidth: 1.35,
          ),
          PropagationTierStyle(
            fillRgb: 0x7E3B8A,
            fillAlpha: 0.14,
            strokeRgb: 0x642B70,
            strokeAlpha: 0.72,
            strokeWidth: 1.15,
            dashLength: 6.0,
            dashGap: 3.0,
          ),
          PropagationTierStyle(
            fillRgb: 0x8E4A98,
            fillAlpha: 0.09,
            strokeRgb: 0x73377E,
            strokeAlpha: 0.68,
            strokeWidth: 0.95,
            dashLength: 3.5,
            dashGap: 3.0,
          ),
        ],
      );

  static PropagationVisualTheme plumOrchidBlushDark() =>
      const PropagationVisualTheme(
        id: 'plum_orchid_blush_dark',
        blendMode: PropagationBlendMode.screen,
        contourCasing: true,
        casingArgb: 0x73000000,
        casingWidthDelta: 1.1,
        tiers: [
          PropagationTierStyle(
            fillRgb: 0xB86BC2,
            fillAlpha: 0.34,
            strokeRgb: 0xCFA0D8,
            strokeAlpha: 0.88,
            strokeWidth: 1.8,
          ),
          PropagationTierStyle(
            fillRgb: 0xA659B3,
            fillAlpha: 0.26,
            strokeRgb: 0xBE85C8,
            strokeAlpha: 0.82,
            strokeWidth: 1.55,
          ),
          PropagationTierStyle(
            fillRgb: 0x9348A2,
            fillAlpha: 0.20,
            strokeRgb: 0xAC6BB8,
            strokeAlpha: 0.76,
            strokeWidth: 1.35,
          ),
          PropagationTierStyle(
            fillRgb: 0x803A90,
            fillAlpha: 0.14,
            strokeRgb: 0x9956A6,
            strokeAlpha: 0.72,
            strokeWidth: 1.15,
            dashLength: 6.0,
            dashGap: 3.0,
          ),
          PropagationTierStyle(
            fillRgb: 0x6D2E7D,
            fillAlpha: 0.10,
            strokeRgb: 0x864494,
            strokeAlpha: 0.66,
            strokeWidth: 0.95,
            dashLength: 3.5,
            dashGap: 3.0,
          ),
        ],
      );

  PropagationTierStyle tierAt(int index) {
    if (tiers.isEmpty) {
      throw StateError('PropagationVisualTheme requires at least one tier');
    }
    final clamped = index < 0
        ? 0
        : (index >= tiers.length ? tiers.length - 1 : index);
    return tiers[clamped];
  }

  PropagationVisualTheme copyWith({
    String? id,
    PropagationBlendMode? blendMode,
    List<PropagationTierStyle>? tiers,
    bool? contourCasing,
    int? casingArgb,
    double? casingWidthDelta,
    int? originRingArgb,
    int? originCoreArgb,
    int? inspectRingArgb,
    int? inspectCoreArgb,
  }) {
    return PropagationVisualTheme(
      id: id ?? this.id,
      blendMode: blendMode ?? this.blendMode,
      tiers: tiers ?? this.tiers,
      contourCasing: contourCasing ?? this.contourCasing,
      casingArgb: casingArgb ?? this.casingArgb,
      casingWidthDelta: casingWidthDelta ?? this.casingWidthDelta,
      originRingArgb: originRingArgb ?? this.originRingArgb,
      originCoreArgb: originCoreArgb ?? this.originCoreArgb,
      inspectRingArgb: inspectRingArgb ?? this.inspectRingArgb,
      inspectCoreArgb: inspectCoreArgb ?? this.inspectCoreArgb,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'blendMode': blendMode.name,
        'contourCasing': contourCasing,
        'casingArgb': casingArgb,
        'casingWidthDelta': casingWidthDelta,
        'originRingArgb': originRingArgb,
        'originCoreArgb': originCoreArgb,
        'inspectRingArgb': inspectRingArgb,
        'inspectCoreArgb': inspectCoreArgb,
        'tiers': [for (final t in tiers) t.toJson()],
      };

  static PropagationVisualTheme fromJson(Map<String, dynamic> json) {
    final modeName = json['blendMode'] as String?;
    final mode = PropagationBlendMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => PropagationBlendMode.multiply,
    );
    final rawTiers = (json['tiers'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(PropagationTierStyle.fromJson)
        .toList();
    return PropagationVisualTheme(
      id: json['id'] as String,
      blendMode: mode,
      tiers: rawTiers,
      contourCasing: (json['contourCasing'] as bool?) ?? false,
      casingArgb: (json['casingArgb'] as num?)?.toInt() ?? 0x73000000,
      casingWidthDelta: (json['casingWidthDelta'] as num?)?.toDouble() ?? 1.1,
      originRingArgb: (json['originRingArgb'] as num?)?.toInt() ?? 0xFFFFFFFF,
      originCoreArgb: (json['originCoreArgb'] as num?)?.toInt() ?? 0xFF2563EB,
      inspectRingArgb:
          (json['inspectRingArgb'] as num?)?.toInt() ?? 0xFFFFFFFF,
      inspectCoreArgb:
          (json['inspectCoreArgb'] as num?)?.toInt() ?? 0xFF141A26,
    );
  }
}
