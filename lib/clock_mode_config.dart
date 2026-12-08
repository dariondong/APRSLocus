import 'dart:convert';

enum ClockLayout { hamclock, classic, minimal, retro }

enum ClockStyle { darkSpace, amber }

/// 仪表盘信息侧重（只影响 HamClock 布局）。
enum ClockBoardMode { standard, contest, propagation }

ClockLayout clockLayoutOf(String? v) => switch (v) {
      'classic' => ClockLayout.classic,
      'minimal' => ClockLayout.minimal,
      'retro' => ClockLayout.retro,
      _ => ClockLayout.hamclock,
    };

ClockStyle clockStyleOf(String? v) =>
    v == 'amber' ? ClockStyle.amber : ClockStyle.darkSpace;

ClockBoardMode clockBoardModeOf(String? v) => switch (v) {
      'contest' => ClockBoardMode.contest,
      'propagation' => ClockBoardMode.propagation,
      _ => ClockBoardMode.standard,
    };

String clockBoardModeName(ClockBoardMode v) => switch (v) {
      ClockBoardMode.contest => 'contest',
      ClockBoardMode.propagation => 'propagation',
      ClockBoardMode.standard => 'standard',
    };

String clockLayoutName(ClockLayout v) => switch (v) {
      ClockLayout.hamclock => 'hamclock',
      ClockLayout.classic => 'classic',
      ClockLayout.minimal => 'minimal',
      ClockLayout.retro => 'retro',
    };

String clockStyleName(ClockStyle v) =>
    v == ClockStyle.amber ? 'amber' : 'darkSpace';

/// 时钟模式的显示配置（持久化到 preferences，随备份走）。
class ClockModeConfig {
  final ClockLayout layout;
  final ClockStyle style;
  final bool showSeconds;
  final bool showLocal;
  final bool showDate;
  final bool showGrid;
  final bool showBands;
  final bool showStats;
  final double fontScale;
  final ClockBoardMode boardMode;

  const ClockModeConfig({
    this.layout = ClockLayout.hamclock,
    this.style = ClockStyle.darkSpace,
    this.showSeconds = true,
    this.showLocal = true,
    this.showDate = true,
    this.showGrid = true,
    this.showBands = true,
    this.showStats = true,
    this.fontScale = 1.0,
    this.boardMode = ClockBoardMode.standard,
  });

  ClockModeConfig copyWith({
    ClockLayout? layout,
    ClockStyle? style,
    bool? showSeconds,
    bool? showLocal,
    bool? showDate,
    bool? showGrid,
    bool? showBands,
    bool? showStats,
    double? fontScale,
    ClockBoardMode? boardMode,
  }) =>
      ClockModeConfig(
        layout: layout ?? this.layout,
        style: style ?? this.style,
        showSeconds: showSeconds ?? this.showSeconds,
        showLocal: showLocal ?? this.showLocal,
        showDate: showDate ?? this.showDate,
        showGrid: showGrid ?? this.showGrid,
        showBands: showBands ?? this.showBands,
        showStats: showStats ?? this.showStats,
        fontScale: fontScale ?? this.fontScale,
        boardMode: boardMode ?? this.boardMode,
      );

  Map<String, Object?> toJson() => {
        'layout': clockLayoutName(layout),
        'style': clockStyleName(style),
        'seconds': showSeconds,
        'local': showLocal,
        'date': showDate,
        'grid': showGrid,
        'bands': showBands,
        'stats': showStats,
        'scale': fontScale,
        'board': clockBoardModeName(boardMode),
      };

  static ClockModeConfig fromJson(String? raw) {
    if (raw == null || raw.isEmpty) return const ClockModeConfig();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return ClockModeConfig(
        layout: clockLayoutOf(map['layout'] as String?),
        style: clockStyleOf(map['style'] as String?),
        showSeconds: map['seconds'] as bool? ?? true,
        showLocal: map['local'] as bool? ?? true,
        showDate: map['date'] as bool? ?? true,
        showGrid: map['grid'] as bool? ?? true,
        showBands: map['bands'] as bool? ?? true,
        showStats: map['stats'] as bool? ?? true,
        fontScale: ((map['scale'] as num?) ?? 1.0).clamp(0.7, 1.6).toDouble(),
        boardMode: clockBoardModeOf(map['board'] as String?),
      );
    } catch (_) {
      return const ClockModeConfig();
    }
  }
}
