import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../widgets/app_surface.dart';
import '../../../model/station.dart';
import '../../theme/theme.dart';
import '../../widgets/web_embed.dart';
import '../../widgets/common_widgets.dart';


const List<String> huangyanKeywords = [
  '黄岩岛',
  '黃岩島',
  '黄岩',
  '黃岩',
  'huangyan',
  'bs7h',
  'scarborough',
  '民主礁',
];

bool isHuangyanQuery(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return false;
  return huangyanKeywords.any(q.contains);
}

bool isHuangyanCall(String call) => call.toUpperCase() == 'BS7H';

Station huangyanStation(AppLocalizations s) => Station(
  call: 'BS7H',
  symbol: '&',
  alias: s.huangyanTitle,
  lat: 15.1500,
  lng: 117.7667,
  alt: 0,
  comment: s.huangyanShort,
  status: St.online,
  lastHeard: DateTime.now(),
  toCall: 'APRS',
);

class HuangyanIntroCard extends StatelessWidget {
  const HuangyanIntroCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.anchor_rounded, size: 16, color: C.blue),
              const SizedBox(width: 6),
              Text(
                s.huangyanTitle,
                style: ts(13, c: C.blue, w: FontWeight.w800),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.huangyanBadge,
                  style: ts(10, c: C.grey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(s.huangyanTagline, style: ts(11, c: C.slate)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: C.blue,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () =>
                  Navigator.of(context).push(HuangyanIntroPage.route()),
              icon: const Icon(Icons.public_rounded, size: 16),
              label: Text(
                s.huangyanOpen,
                style: ts(12, c: Colors.white, w: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HuangyanIntroPage extends StatelessWidget {
  const HuangyanIntroPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const HuangyanIntroPage());

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      backgroundColor: C.bg,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.ink, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.anchor_rounded, size: 16, color: C.blue),
              const SizedBox(width: 6),
              Text(
                s.huangyanTitle,
                style: ts(16, c: C.ink, w: FontWeight.w700),
              ),
            ],
          ),
          centerTitle: true,
        ),
      ),
      body: webEmbedSupported
          ? WebEmbed(
              url: huangyanIntroUrl(s),
              html: huangyanIntroHtml(s),
              height: double.infinity,
              radius: 0,
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _nativeIntro(s),
            ),
    );
  }
}

Widget _nativeIntro(AppLocalizations s) {
  Widget head(String t) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(t, style: ts(13, c: C.blue, w: FontWeight.w800)),
  );
  Widget body(String t) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(t, style: ts(13, c: C.slate)),
  );
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(s.huangyanTitle, style: ts(18, c: C.ink, w: FontWeight.w800)),
      const SizedBox(height: 2),
      Text('BS7H · 15.1500°N 117.7667°E', style: ts(12, c: C.grey)),
      const SizedBox(height: 6),
      body(s.huangyanTagline),
      head(s.huangyanGeoHead),
      body(s.huangyanGeoBody),
      head(s.huangyanHistoryHead),
      body(s.huangyanHistory1),
      body(s.huangyanHistory2),
      head(s.huangyanHamHead),
      body(s.huangyanHamBody),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: C.greyBg,
          borderRadius: BorderRadius.circular(6),
          border: Border(left: BorderSide(color: C.blue, width: 3)),
        ),
        child: Text(s.huangyanLegal, style: ts(12, c: C.ink)),
      ),
      const SizedBox(height: 16),
      Text(s.huangyanFootNote, style: ts(11, c: C.grey)),
    ],
  );
}

String huangyanIntroUrl(AppLocalizations s) =>
    'data:text/html;charset=utf-8,${Uri.encodeComponent(huangyanIntroHtml(s))}';

String huangyanIntroHtml(AppLocalizations s) {
  String hex(Color c) {
    final r = (c.r * 255).round().clamp(0, 255);
    final g = (c.g * 255).round().clamp(0, 255);
    final b = (c.b * 255).round().clamp(0, 255);
    return '#${((r << 16) | (g << 8) | b).toRadixString(16).padLeft(6, '0')}';
  }

  final bg = hex(C.bg);
  final ink = hex(C.ink);
  final slate = hex(C.slate);
  final grey = hex(C.grey);
  final soft = hex(C.greyBg);
  final border = hex(C.border);
  final blue = hex(C.blue);
  final scheme = C.dark ? 'dark' : 'light';

  return '''
<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
  :root { color-scheme: $scheme; }
  body {
    margin: 0; padding: 16px;
    font-family: -apple-system, "PingFang SC", "Noto Sans SC",
                 "Microsoft YaHei", system-ui, sans-serif;
    background: $bg; color: $ink;
    font-size: 14px; line-height: 1.7; -webkit-text-size-adjust: 100%;
  }
  h1 { font-size: 19px; margin: 2px 0; letter-spacing: .3px; }
  .call { font-family: ui-monospace, Menlo, Consolas, monospace;
          color: $blue; font-weight: 700; letter-spacing: 1px; }
  .coord { color: $grey; font-size: 12px; margin-bottom: 12px;
           font-family: ui-monospace, Menlo, Consolas, monospace; }
  h2 { font-size: 14px; margin: 18px 0 6px; color: $blue; }
  p { margin: 6px 0; }
  .note { border-left: 3px solid $blue; padding: 8px 12px;
          background: $soft; border-radius: 6px; color: $ink; }
  .row { display: flex; flex-wrap: wrap; gap: 6px; margin: 8px 0; }
  .tag { font-size: 11px; padding: 2px 8px; border-radius: 999px;
         background: $soft; color: $slate; border: 1px solid $border; }
  .foot { margin-top: 16px; color: $grey; font-size: 11px; }
</style>
</head>
<body>
  <h1>${s.huangyanTitle}</h1>
  <div class="call">BS7H</div>
  <div class="coord">15.1500°N 117.7667°E · Maidenhead ${s.huangyanGrid}</div>

  <h2>${s.huangyanGeoHead}</h2>
  <p>${s.huangyanGeoBody}</p>

  <h2>${s.huangyanHistoryHead}</h2>
  <p>${s.huangyanHistory1}</p>
  <p>${s.huangyanHistory2}</p>

  <h2>${s.huangyanHamHead}</h2>
  <p>${s.huangyanHamBody}</p>

  <div class="note">${s.huangyanLegal}</div>

  <div class="row">
    <span class="tag">${s.huangyanTagReef}</span>
    <span class="tag">${s.huangyanTagDxcc}</span>
    <span class="tag">${s.huangyanTagAxis}</span>
    <span class="tag">BS7H</span>
  </div>

  <div class="foot">${s.huangyanFootNote}</div>
</body>
</html>
''';
}
