import 'desktop_metrics_io.dart'
    if (dart.library.html) 'desktop_metrics_web.dart' as impl;

class DesktopMetrics {
  DesktopMetrics._();

  static ({int? cpu, int? mem})? get latest => impl.DesktopMetrics.latest;

  static bool get supported => impl.DesktopMetrics.supported;

  static Future<({int? cpu, int? mem})?> refresh({
    Duration minGap = const Duration(seconds: 15),
  }) =>
      impl.DesktopMetrics.refresh(minGap: minGap);
}
