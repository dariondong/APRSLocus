import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/guide.dart';
import '../../widgets/settings_widgets.dart';
import 'guide_center_view_model.dart';

class GuideCenterPage extends StatelessWidget {
  const GuideCenterPage({super.key, this.viewModel});

  final GuideCenterViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<GuideCenterViewModel>.value(
        value: vm,
        child: const _GuideCenterView(),
      );
    }
    return ChangeNotifierProvider<GuideCenterViewModel>(
      create: (ctx) => GuideCenterViewModel(
        lifecycle: ctx.read<AppLifecycleRepository>(),
      ),
      child: const _GuideCenterView(),
    );
  }
}

class _GuideCenterView extends StatelessWidget {
  const _GuideCenterView();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final guides = allGuides(context);
    return Scaffold(
      backgroundColor: C.pageFill,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.slate),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(s.guideTitle, style: ts(16, w: FontWeight.w800)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          SettingsSectionCard(
            title: s.quickTipsTitle,
            icon: Icons.touch_app_rounded,
            color: C.blue,
            children: [
              _tip(Icons.map_rounded, s.tipMapGestures),
              _tip(Icons.forum_rounded, s.tipChatGestures),
              _tip(Icons.chat_bubble_outline_rounded, s.tipMessageActions),
              _tip(Icons.content_copy_rounded, s.tipCopyRaw),
              _tip(Icons.search_rounded, s.tipSettingsSearch),
              _tip(Icons.send_rounded, s.tipBeacon),
            ],
          ),
          const SizedBox(height: 16),
          for (final g in guides)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GuideCardView(guide: g, showClose: false),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                context.read<GuideCenterViewModel>().restartOobe();
                Navigator.of(context).popUntil((r) => r.isFirst);
              },
              icon: const Icon(Icons.restart_alt_rounded, size: 16),
              label: Text(s.restartWizard),
              style: OutlinedButton.styleFrom(
                foregroundColor: C.blue,
                side: BorderSide(color: C.blue.withValues(alpha: 0.45)),
                padding: const EdgeInsets.symmetric(vertical: 11),
                textStyle: ts(12, w: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tip(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 7, 14, 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: C.blue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: ts(11.5, c: C.slate, h: 1.45)),
          ),
        ],
      ),
    );
  }
}
