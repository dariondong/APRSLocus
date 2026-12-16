import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/check_update_page.dart';
import '../../../data/network/pinned_http.dart';
import '../../../domain/system/update_service.dart';
import '../../../model/app_info.dart';
import '../../theme/theme.dart';
import '../../../utils/version_compare.dart';
import '../../widgets/common_widgets.dart';

Future<void> maybePromptUpdate({
  required BuildContext context,
  required UpdateService service,
}) async {
  try {
    final latest = await _fetchLatestTag(service.updateChannelBase);
    if (latest == null) return;
    if (compareVersions(latest, AppInfo.version) <= 0) return;

    final p = await SharedPreferences.getInstance();
    if (p.getString('updatePromptedVersion') == latest) return;
    await p.setString('updatePromptedVersion', latest);

    if (!context.mounted) return;
    await _showUpdateDialog(context, latest);
  } catch (_) {
  }
}

Future<String?> _fetchLatestTag(String base) async {
  final url = '$base/DarionDong/APRSLocus/releases';
  final client = HttpClient(context: pinnedContextFor(url))
    ..connectionTimeout = const Duration(seconds: 10);
  try {
    final req = await client
        .getUrl(Uri.parse(url))
        .timeout(const Duration(seconds: 15));
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    req.headers.set(
        HttpHeaders.userAgentHeader, 'APRSlocus/${AppInfo.version}');
    final resp = await req.close().timeout(const Duration(seconds: 15));
    if (resp.statusCode != 200) return null;
    final body = await resp.transform(utf8.decoder).join();
    final data = jsonDecode(body);
    if (data is! List) return null;

    final tags = <String>[];
    for (final r in data) {
      if (r is! Map) continue;
      if (r['prerelease'] == true) continue;
      final tag = (r['tag_name'] ?? '')
          .toString()
          .replaceFirst(RegExp(r'^[Vv]'), '');
      if (tag.isNotEmpty) tags.add(tag);
    }
    if (tags.isEmpty) return null;
    tags.sort((a, b) => compareVersions(b, a));
    return tags.first;
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}

Future<void> _showUpdateDialog(BuildContext context, String tag) {
  final s = S.of(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.system_update_rounded, color: C.blue, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(s.newVersionTitle(tag),
                style: ts(16, w: FontWeight.w700)),
          ),
        ],
      ),
      content: Text(s.newVersionFound, style: ts(13, c: C.slate, h: 1.5)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(s.backupLater, style: ts(13, c: C.grey)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: C.blue,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () {
            Navigator.pop(ctx);
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CheckUpdatePage()),
            );
          },
          child: Text(s.checkUpdate,
              style: ts(13, c: Colors.white, w: FontWeight.w600)),
        ),
      ],
    ),
  );
}

