import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_surface.dart';
import '../../domain/repositories/guide_repository.dart';
import '../theme/theme.dart';
import 'common_widgets.dart';
import 'guide_view_model.dart';

class Guide {
  final String id;
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const Guide({
    required this.id,
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });
}

List<Guide> allGuides(BuildContext context) {
  final t = S.of(context);
  return [
    Guide(
      id: 'home',
      icon: Icons.map_rounded,
      color: C.blue,
      title: t.guideHomeTitle,
      body: t.guideHomeBody,
    ),
    Guide(
      id: 'immersive',
      icon: Icons.fullscreen_rounded,
      color: C.indigo,
      title: t.guideImmersiveTitle,
      body: t.guideImmersiveBody,
    ),
    Guide(
      id: 'messages',
      icon: Icons.forum_rounded,
      color: C.blue,
      title: t.guideMessagesTitle,
      body: t.guideMessagesBody,
    ),
    Guide(
      id: 'device',
      icon: Icons.devices_other_rounded,
      color: C.indigo,
      title: t.guideDeviceTitle,
      body: t.guideDeviceBody,
    ),
    Guide(
      id: 'settings',
      icon: Icons.settings_rounded,
      color: C.slate,
      title: t.guideSettingsTitle,
      body: t.guideSettingsBody,
    ),
    Guide(
      id: 'offlineMap',
      icon: Icons.download_for_offline_rounded,
      color: C.green,
      title: t.guideOfflineMapTitle,
      body: t.guideOfflineMapBody,
    ),
    Guide(
      id: 'log',
      icon: Icons.receipt_long_rounded,
      color: C.slate,
      title: t.guideLogTitle,
      body: t.guideLogBody,
    ),
    Guide(
      id: 'backup',
      icon: Icons.backup_rounded,
      color: C.purple,
      title: t.guideBackupTitle,
      body: t.guideBackupBody,
    ),
    Guide(
      id: 'packets',
      icon: Icons.list_alt_rounded,
      color: C.purple,
      title: t.guidePacketsTitle,
      body: t.guidePacketsBody,
    ),
    Guide(
      id: 'stations',
      icon: Icons.format_list_bulleted_rounded,
      color: C.green,
      title: t.guideStationsTitle,
      body: t.guideStationsBody,
    ),
    Guide(
      id: 'trackHistory',
      icon: Icons.route_rounded,
      color: C.green,
      title: t.guideTrackHistoryTitle,
      body: t.guideTrackHistoryBody,
    ),
    Guide(
      id: 'theme',
      icon: Icons.palette_rounded,
      color: C.purple,
      title: t.guideThemeTitle,
      body: t.guideThemeBody,
    ),
    Guide(
      id: 'translate',
      icon: Icons.translate_rounded,
      color: C.cyan,
      title: t.guideTranslateTitle,
      body: t.guideTranslateBody,
    ),
    Guide(
      id: 'audio',
      icon: Icons.graphic_eq_rounded,
      color: C.cyan,
      title: t.guideAudioTitle,
      body: t.guideAudioBody,
    ),
    Guide(
      id: 'tncDevice',
      icon: Icons.settings_input_antenna_rounded,
      color: C.indigo,
      title: t.guideTncDeviceTitle,
      body: t.guideTncDeviceBody,
    ),
    Guide(
      id: 'pkwdwpl',
      icon: Icons.cable_rounded,
      color: C.green,
      title: t.guidePkwdwplTitle,
      body: t.guidePkwdwplBody,
    ),
  ];
}

Guide? guideOf(BuildContext context, String id) {
  for (final g in allGuides(context)) {
    if (g.id == id) return g;
  }
  return null;
}

class GuideTipCard extends StatelessWidget {
  final String guideId;
  final EdgeInsetsGeometry margin;
  final GuideViewModel? viewModel;

  const GuideTipCard({
    super.key,
    required this.guideId,
    this.margin = const EdgeInsets.fromLTRB(12, 6, 12, 0),
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<GuideViewModel>.value(
        value: vm,
        child: _GuideTipCardView(guideId: guideId, margin: margin),
      );
    }
    return ChangeNotifierProvider<GuideViewModel>(
      key: ValueKey(guideId),
      create: (ctx) => GuideViewModel(
        guides: ctx.read<GuideRepository>(),
        guideId: guideId,
      ),
      child: _GuideTipCardView(guideId: guideId, margin: margin),
    );
  }
}

class _GuideTipCardView extends StatelessWidget {
  final String guideId;
  final EdgeInsetsGeometry margin;

  const _GuideTipCardView({
    required this.guideId,
    required this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final seen = context.select<GuideViewModel, bool>(
      (vm) => vm.state.seen,
    );
    if (seen) return const SizedBox.shrink();
    final g = guideOf(context, guideId);
    if (g == null) return const SizedBox.shrink();
    return Padding(
      padding: margin,
      child: GuideCardView(
        guide: g,
        onClose: () => context.read<GuideViewModel>().markSeen(guideId),
      ),
    );
  }
}

class GuideCardView extends StatelessWidget {
  final Guide guide;
  final VoidCallback? onClose;
  final bool showClose;

  const GuideCardView({
    super.key,
    required this.guide,
    this.onClose,
    this.showClose = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 8, 9),
      decoration: BoxDecoration(
        color: guide.color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: guide.color.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: guide.color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(guide.icon, size: 15, color: guide.color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(guide.title, style: ts(12.5, w: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(guide.body, style: ts(11.5, c: C.slate, h: 1.45)),
              ],
            ),
          ),
          if (showClose && onClose != null)
            TextButton(
              onPressed: onClose,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 28),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: guide.color,
              ),
              child: Text(
                S.of(context).guideGotIt,
                style: ts(11.5, c: guide.color, w: FontWeight.w700),
              ),
            )
          else
            const SizedBox(width: 6),
        ],
      ),
    );
  }
}

class GuideSheetOnce extends StatelessWidget {
  final String guideId;
  final bool enabled;
  final GuideViewModel? viewModel;

  const GuideSheetOnce({
    super.key,
    required this.guideId,
    this.enabled = true,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<GuideViewModel>.value(
        value: vm,
        child: _GuideSheetOnceView(guideId: guideId, enabled: enabled),
      );
    }
    return ChangeNotifierProvider<GuideViewModel>(
      key: ValueKey(guideId),
      create: (ctx) => GuideViewModel(
        guides: ctx.read<GuideRepository>(),
        guideId: guideId,
      ),
      child: _GuideSheetOnceView(guideId: guideId, enabled: enabled),
    );
  }
}

class _GuideSheetOnceView extends StatefulWidget {
  final String guideId;
  final bool enabled;

  const _GuideSheetOnceView({
    required this.guideId,
    required this.enabled,
  });

  @override
  State<_GuideSheetOnceView> createState() => _GuideSheetOnceViewState();
}

class _GuideSheetOnceViewState extends State<_GuideSheetOnceView> {
  bool _fired = false;
  bool _checked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_checked) {
      _checked = true;
      _maybeFire();
    }
  }

  @override
  void didUpdateWidget(covariant _GuideSheetOnceView old) {
    super.didUpdateWidget(old);
    if (widget.enabled && !old.enabled) _maybeFire();
  }

  void _maybeFire() {
    if (_fired || !widget.enabled) return;
    final vm = context.read<GuideViewModel>();
    if (vm.seen) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _fired || !context.mounted) return;
      _fired = true;
      vm.markSeen(widget.guideId);
      showGuideSheet(context, widget.guideId);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class GuideHelpButton extends StatelessWidget {
  final String guideId;

  const GuideHelpButton({super.key, required this.guideId});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: S.of(context).guideShowAgain,
      icon: const Icon(Icons.help_outline_rounded, size: 20),
      onPressed: () => showGuideSheet(context, guideId),
    );
  }
}

Future<void> showGuideSheet(BuildContext context, String guideId) async {
  final g = guideOf(context, guideId);
  if (g == null) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => MaterialSurface(
      radius: 24,
      topOnly: true,
      child: Container(
        decoration: BoxDecoration(
          color: C.sheetFill,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: g.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(g.icon, size: 19, color: g.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.of(ctx).guideTitle,
                          style: ts(11, c: C.grey, w: FontWeight.w600, ls: 0.6),
                        ),
                        const SizedBox(height: 1),
                        Text(g.title, style: ts(15, w: FontWeight.w800)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: C.grey, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(g.body, style: ts(13, c: C.slate, h: 1.7)),
              const SizedBox(height: 10),
              Text(
                S.of(ctx).guideMoreInSettings,
                style: ts(11, c: C.grey, h: 1.5),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: g.color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    S.of(ctx).guideGotIt,
                    style: ts(13, c: Colors.white, w: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    ),
  );
}
