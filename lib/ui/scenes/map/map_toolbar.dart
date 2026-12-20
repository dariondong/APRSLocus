library;

import 'dart:math' as math;

class MapToolbarLayout {
  final int cols;

  final double room;

  final double topBase;

  final double bottom;

  final double barsTop;

  final double barsBlock;

  final double rightGutter;

  const MapToolbarLayout({
    required this.cols,
    required this.room,
    required this.topBase,
    required this.bottom,
    required this.barsTop,
    required this.barsBlock,
    required this.rightGutter,
  });

  bool get roomForBottom => bottom + 8 <= barsTop;

  double get clipBottom => roomForBottom ? barsBlock : 0;
}

class MapToolbar {
  MapToolbar._();

  static const double btn = 34;
  static const double gap = 4;

  static const int toolCount = 8;
  static const int zoomCount = 4;
  static int get count => toolCount + zoomCount;

  static const int maxCols = 3;

  static const double topReserve = 100;
  static const double bottomReserve = 70;

  static const double bannerSlack = 90;

  static const double topBasePad = 14;

  static const double beaconBarH = 38;
  static const double beaconRise = 62;

  static const double coordBarH = 30;
  static const double coordRise = 14;

  static int perColumn(int cols) {
    final c = cols < 1 ? 1 : cols;
    return (count + c - 1) ~/ c;
  }

  static double height(int cols) {
    final per = perColumn(cols);
    return per * btn + (per - 1) * gap;
  }

  static double width(int cols) => cols * btn + (cols - 1) * gap;

  static int columns(double room) {
    for (var c = 1; c < maxCols; c++) {
      if (height(c) <= room) return c;
    }
    return maxCols;
  }

  static MapToolbarLayout layout({
    required double height,
    required double topInset,
    required double bottomInset,
    required double padBottom,
    required bool beaconOn,
  }) {
    final topBase = topBasePad + topInset;
    final top = math.max(topReserve, topBase + bannerSlack);
    final bottom = math.max(
      bottomReserve,
      coordRise + beaconBarH + beaconRise + padBottom + bottomInset,
    );
    final room = height - top - bottom;
    final cols = columns(room);
    final barsOwn = beaconOn ? beaconRise + beaconBarH : coordRise + coordBarH;
    return MapToolbarLayout(
      cols: cols,
      room: room,
      topBase: topBase,
      bottom: topBase + MapToolbar.height(cols),
      barsTop: height - (barsOwn + padBottom + bottomInset),
      barsBlock: barsOwn + padBottom + bottomInset,
      rightGutter: MapToolbar.topBasePad + width(cols) + 12,
    );
  }
}
