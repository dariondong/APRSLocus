class DesktopMetrics {
  DesktopMetrics._();

  static ({int? cpu, int? mem})? latest;

  static DateTime? latestAt;

  static bool get supported => false;

  static Future<({int? cpu, int? mem})?> refresh({
    Duration minGap = const Duration(seconds: 15),
  }) async =>
      null;
}
