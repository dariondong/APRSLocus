import 'package:flutter/material.dart';

import '../../model/strategy_map.dart';

const List<Color> strategyPalette = [
  Color(0xFFE53935),
  Color(0xFF1E88E5),
  Color(0xFF43A047),
  Color(0xFFFB8C00),
  Color(0xFF8E24AA),
  Color(0xFF00ACC1),
];

Color strategyColorAt(int index) =>
    index >= 0 && index < strategyPalette.length
        ? strategyPalette[index]
        : strategyPalette.first;

extension StrategyItemPresentation on StrategyItem {
  Color get color => strategyColorAt(colorIndex);
}
