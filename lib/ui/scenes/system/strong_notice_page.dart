import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../domain/system/update_service.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../../model/strong_notice.dart';

class StrongNoticePage extends StatelessWidget {
  final StrongNotice notice;

  const StrongNoticePage({super.key, required this.notice});

  Color get _accent => switch (notice.level) {
    'critical' => C.red,
    'warn' => C.orange,
    _ => C.blue,
  };

  Color get _accentBg => switch (notice.level) {
    'critical' => C.redBg,
    'warn' => C.orangeBg,
    _ => C.blueBg,
  };

  IconData get _icon => switch (notice.level) {
    'critical' => Icons.report_gmailerrorred_rounded,
    'warn' => Icons.campaign_rounded,
    _ => Icons.notifications_active_rounded,
  };

  Widget _block(NoticeBlock b) {
    switch (b.kind) {
      case NoticeBlockKind.heading:
        return Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 6),
          child: Text(b.text, style: ts(14.5, w: FontWeight.w800, h: 1.4)),
        );
      case NoticeBlockKind.bullet:
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('· ', style: ts(14, c: C.grey)),
              Expanded(child: Text(b.text, style: ts(14, h: 1.7))),
            ],
          ),
        );
      case NoticeBlockKind.mono:
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: C.greyBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(
            b.text,
            style: ts(
              11.5,
              c: C.slate,
              h: 1.5,
            ).copyWith(fontFamily: 'monospace'),
          ),
        );
      case NoticeBlockKind.paragraph:
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(b.text, style: ts(14, h: 1.75)),
        );
    }
  }

  Future<void> _open(String url) async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  void _close(BuildContext context) {
    context.read<UpdateService>().dismissStrongNotice(notice);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !notice.hard,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _close(context);
      },
      child: Scaffold(
        backgroundColor: C.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _accentBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(_icon, size: 22, color: _accent),
                ),
                const SizedBox(height: 16),
                Text(notice.title, style: ts(22, w: FontWeight.w800, h: 1.35)),
                if (notice.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(notice.subtitle, style: ts(11.5, c: C.grey, ls: 0.4)),
                ],
                const SizedBox(height: 14),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final b in parseNoticeBody(notice.body)) _block(b),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final a in notice.actions) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _accent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        if (a.url.isEmpty) {
                          _close(context);
                          return;
                        }
                        await _open(a.url);
                      },
                      child: Text(
                        a.label,
                        style: ts(14, c: Colors.white, w: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: C.slate,
                      side: BorderSide(color: C.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => _close(context),
                    child: Text(S.of(context).gotIt, style: ts(14)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
