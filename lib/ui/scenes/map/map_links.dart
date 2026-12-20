import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';
import '../../widgets/app_surface.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

String aprsTvUrl(String call) => 'https://aprs.tv/?call=${Uri.encodeComponent(call)}';

String googleMapsUrl(double lat, double lng, String label) =>
    'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

String osmUrl(double lat, double lng) =>
    'https://www.openstreetmap.org/?mlat=$lat&mlon=$lng#map=16/$lat/$lng';

String amapUrl(double lat, double lng, String label) =>
    'https://uri.amap.com/marker?position=$lng,$lat&name=${Uri.encodeComponent(label)}&coordinate=wgs84&callnative=0';

String baiduMapsUrl(double lat, double lng, String label) =>
    'https://api.map.baidu.com/marker?location=$lat,$lng&title=${Uri.encodeComponent(label)}&content=${Uri.encodeComponent(label)}&output=html&coord_type=wgs84&src=aprslocus';

Future<void> openOnAprsTv(BuildContext context, String call) =>
    _launch(context, aprsTvUrl(call));

Future<void> openOnOtherMaps(
  BuildContext context, {
  required String label,
  required double lat,
  required double lng,
}) async {
  final s = S.of(context);
  final choice = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => MaterialSurface(
      radius: 24,
      topOnly: true,
      child: SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: C.sheetFill,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: C.greyLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: [
                  Icon(Icons.map_rounded, size: 18, color: C.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${s.viewOnOtherMaps} · $label',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.h3,
                    ),
                  ),
                ],
              ),
            ),
            _row(sheetContext, Icons.public_rounded, s.mapGoogle, 'google'),
            _row(sheetContext, Icons.public_rounded, s.mapOsm, 'osm'),
            _row(sheetContext, Icons.public_rounded, s.mapAmap, 'amap'),
            _row(sheetContext, Icons.public_rounded, s.mapBaidu, 'baidu'),
            const SizedBox(height: 10),
          ],
        ),
      ),
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  final url = switch (choice) {
    'google' => googleMapsUrl(lat, lng, label),
    'osm' => osmUrl(lat, lng),
    'amap' => amapUrl(lat, lng, label),
    _ => baiduMapsUrl(lat, lng, label),
  };
  await _launch(context, url);
}

Widget _row(BuildContext ctx, IconData icon, String label, String id) => InkWell(
      onTap: () => Navigator.pop(ctx, id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: C.blueBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: C.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: ts(13, w: FontWeight.w700)),
            ),
            Icon(Icons.open_in_new_rounded, size: 16, color: C.grey),
          ],
        ),
      ),
    );

Future<void> _launch(BuildContext context, String url) async {
  final uri = Uri.parse(url);
  try {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    await launchUrl(uri);
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(S.of(context).linkOpenFailed),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
