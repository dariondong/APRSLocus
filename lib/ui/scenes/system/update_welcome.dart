import 'dart:io';

import 'package:flutter/material.dart';

import '../../../domain/system/update_service.dart';
import '../../../model/app_info.dart';
import '../../theme/theme.dart';

import '../../../utils/version_compare.dart';
import '../../widgets/common_widgets.dart';
import '../../../data/platform/update_installer.dart';

Future<void> maybePromptUpdateWelcome({
  required BuildContext context,
  required UpdateService service,
}) async {
  final tag = service.updatePkgTag;
  if (tag.isEmpty) return;
  final cmp = compareVersions(AppInfo.version, tag);
  if (cmp < 0) return;
  if (cmp > 0) {
    service.forgetUpdatePackage();
    return;
  }

  await UpdateInstaller.cleanCache();

  if (service.updatePkgWelcomeSeen != tag && context.mounted) {
    service.markUpdatePkgWelcomeSeen(tag);
    await _showWelcome(context, service, tag);
  }

  if (service.updatePkgAsked == tag) return;
  final name = service.updatePkgName;
  if (name.isEmpty) {
    service.forgetUpdatePackage();
    return;
  }

  if (service.updatePkgAction == 'delete') {
    await deleteUpdatePackage(service);
    service.markUpdatePkgAsked(tag);
    return;
  }
  if (service.updatePkgAction == 'keep') {
    service.markUpdatePkgAsked(tag);
    return;
  }

  if (!context.mounted) return;
  await _askKeepPackage(context, service, tag);
}

Future<void> _showWelcome(
  BuildContext context,
  UpdateService service,
  String tag,
) async {
  final s = S.of(context);
  final notes = service.updatePkgNotes;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: C.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.celebration_rounded, color: C.blue, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              s.updatePkgWelcomeTitle(AppInfo.version),
              style: ts(16, w: FontWeight.w700),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.updatePkgWelcomeHello, style: ts(13, h: 1.6)),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                s.updatePkgWhatsNew,
                style: ts(12, w: FontWeight.w700, c: C.slate),
              ),
              const SizedBox(height: 6),
              for (final line in notes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('· ', style: ts(12, c: C.grey)),
                      Expanded(child: Text(line, style: ts(12, h: 1.5))),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: C.blue,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => Navigator.pop(ctx),
          child: Text(
            s.gotIt,
            style: ts(13, c: Colors.white, w: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

Future<void> _askKeepPackage(
  BuildContext context,
  UpdateService service,
  String tag,
) async {
  final s = S.of(context);
  final name = service.updatePkgName;
  var remember = false;
  final del = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        backgroundColor: C.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          s.updatePkgDeleteTitle,
          style: ts(16, w: FontWeight.w700),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.updatePkgWelcomeBody, style: ts(13, h: 1.6)),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: C.greyBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: ts(12, w: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${s.updatePkgInDownloads} · '
                      '${_fmtSize(service.updatePkgSize)}',
                      style: ts(11, c: C.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              InkWell(
                onTap: () => setLocal(() => remember = !remember),
                child: Row(
                  children: [
                    Checkbox(
                      value: remember,
                      onChanged: (v) => setLocal(() => remember = v ?? false),
                    ),
                    Expanded(
                      child: Text(
                        s.updatePkgRemember,
                        style: ts(12, c: C.slate),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.updatePkgKeep, style: ts(13, c: C.grey)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: C.blue,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              s.updatePkgDelete,
              style: ts(13, c: Colors.white, w: FontWeight.w600),
            ),
          ),
        ],
      ),
    ),
  );
  if (del == null) return;
  if (remember) service.setUpdatePkgAction(del ? 'delete' : 'keep');
  if (del) {
    await deleteUpdatePackage(service);
    if (context.mounted) _toast(context, s.packageDeleted);
  } else {
    service.markUpdatePkgAsked(tag);
    if (context.mounted) _toast(context, s.updatePkgKept);
  }
}

Future<bool> deleteUpdatePackage(UpdateService service) async {
  final name = service.updatePkgName;
  final path = service.updatePkgPath;
  var ok = false;
  if (name.isNotEmpty && UpdateInstaller.isAndroid) {
    ok = await UpdateInstaller.remove(name);
  }
  if (path.isNotEmpty) {
    try {
      final f = File(path);
      if (await f.exists()) {
        await f.delete();
        ok = true;
      }
    } catch (_) {}
  }
  service.forgetUpdatePackage();
  return ok;
}

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(content: Text(text)),
  );
}

String _fmtSize(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }
  if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '$bytes B';
}
