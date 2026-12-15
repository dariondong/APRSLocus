import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';
import '../../widgets/app_surface.dart';
import '../../theme/theme.dart';
import '../../widgets/web_embed.dart';
import '../../widgets/common_widgets.dart';

const String kManualBase = 'https://aprslocus.theez.top';

String manualUrlFor(String lang) {
  switch (lang) {
    case 'zh':
      return '$kManualBase/manual/index.html';
    case 'zh_TW':
      return '$kManualBase/zh-TW/manual/index.html';
    default:
      return '$kManualBase/en/manual/index.html';
  }
}

String manualLangOf(BuildContext context) =>
    Localizations.localeOf(context).toString();

Future<void> openManual(BuildContext context) async {
  final url = manualUrlFor(manualLangOf(context));
  if (!webEmbedSupported) {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
    return;
  }
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const ManualPage()),
  );
}

class ManualPage extends StatelessWidget {
  const ManualPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final url = manualUrlFor(manualLangOf(context));
    return Scaffold(
      backgroundColor: C.bg,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.ink, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_rounded, size: 16, color: C.blue),
              const SizedBox(width: 6),
              Text(s.manualTitle, style: ts(16, c: C.ink, w: FontWeight.w700)),
            ],
          ),
          centerTitle: true,
          actions: [
            IconButton(
              tooltip: s.openInBrowser,
              icon: Icon(Icons.open_in_new_rounded, color: C.ink, size: 18),
              onPressed: () => launchUrl(
                Uri.parse(url),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
        ),
      ),
      body: WebEmbed(
        url: url,
        height: double.infinity,
        radius: 0,
      ),
    );
  }
}
