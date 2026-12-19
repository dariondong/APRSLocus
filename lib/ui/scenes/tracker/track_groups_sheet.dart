import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../../model/chat_group.dart';
import '../../navigation/tracker_pages.dart';
import '../../../domain/repositories/track_group_repository.dart';
import '../../widgets/common_widgets.dart';
import 'track_groups_view_model.dart';

void showTrackGroupPicker(
  BuildContext context, {
  TrackGroupsViewModel? viewModel,
}) {
  final repo = viewModel == null ? context.read<TrackGroupRepository>() : null;
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) {
      if (viewModel != null) {
        return ChangeNotifierProvider<TrackGroupsViewModel>.value(
          value: viewModel,
          child: const _GroupPicker(),
        );
      }
      return ChangeNotifierProvider<TrackGroupsViewModel>(
        create: (_) => TrackGroupsViewModel(repo: repo!),
        child: const _GroupPicker(),
      );
    },
  );
}

class _GroupPicker extends StatelessWidget {
  const _GroupPicker();

  void _enter(BuildContext ctx, ChatGroup g) {
    Navigator.pop(ctx);
    Navigator.push(
      ctx,
      MaterialPageRoute(builder: (routeContext) => buildTrackerPage(routeContext, g)),
    );
  }

  void _quickCreate(BuildContext ctx) async {
    final vm = ctx.read<TrackGroupsViewModel>()..clearPicked();
    final g = await showModalBottomSheet<ChatGroup>(
      context: ctx,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (_) => ChangeNotifierProvider<TrackGroupsViewModel>.value(
        value: vm,
        child: const _QuickCreateSheet(),
      ),
    );
    if (g == null || !ctx.mounted) return;
    Navigator.of(ctx).pop();
    Navigator.of(ctx).push(
      MaterialPageRoute(builder: (routeContext) => buildTrackerPage(routeContext, g)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<TrackGroupsViewModel>().state;
    final groups = st.groups;
    return MaterialSurface(
      radius: 24,
      topOnly: true,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        decoration: BoxDecoration(
          color: C.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.gps_fixed_rounded, size: 20, color: C.blue),
                  const SizedBox(width: 8),
                  Text(
                    S.of(context).groupTracking,
                    style: ts(16, w: FontWeight.w800),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: C.grey),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                S.of(context).groupTrackingHint,
                style: ts(11, c: C.grey, h: 1.5),
              ),
              const SizedBox(height: 8),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _quickCreate(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: C.blueBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: C.blue.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.add_rounded, size: 18, color: C.blue),
                      const SizedBox(width: 8),
                      Text(
                        S.of(context).quickTrackCreate,
                        style: ts(13, c: C.blue, w: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (groups.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: C.bgSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    S.of(context).trackGroupsEmptyHint,
                    textAlign: TextAlign.center,
                    style: ts(12, c: C.grey, h: 1.5),
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final g in groups)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: C.bgSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              radius: 17,
                              backgroundColor: C.orangeBg,
                              child: Icon(Icons.group_rounded,
                                  size: 18, color: C.orange),
                            ),
                            title: Text(
                              g.name,
                              style: ts(13, w: FontWeight.w700),
                            ),
                            subtitle: Text(
                              S
                                  .of(context)
                                  .memberOnlineCount(
                                    g.confirmedMembers.length,
                                    st.onlineCountFor(g),
                                  ),
                              style: ts(10, c: C.grey),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: Colors.black45,
                            ),
                            onTap: () => _enter(context, g),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickCreateSheet extends StatefulWidget {
  const _QuickCreateSheet();

  @override
  State<_QuickCreateSheet> createState() => _QuickCreateSheetState();
}

class _QuickCreateSheetState extends State<_QuickCreateSheet> {
  final _nameCtrl = TextEditingController();
  final _manualCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _manualCtrl.dispose();
    super.dispose();
  }

  void _applyManual() {
    context.read<TrackGroupsViewModel>().addManualCalls(_manualCtrl.text);
  }

  void _confirm(Set<String> picked) {
    if (picked.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).quickTrackNeedMembers),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final group = context.read<TrackGroupsViewModel>().buildQuickGroup(
          _nameCtrl.text,
          fallbackName: '跟踪组',
        );
    Navigator.of(context).pop(group);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TrackGroupsViewModel>();
    final st = vm.state;
    final cands = st.candidates;
    final picked = st.pickedCalls;
    return MaterialSurface(
      radius: 24,
      topOnly: true,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: C.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.group_add_rounded, size: 20, color: C.blue),
                  const SizedBox(width: 8),
                  Text(
                    S.of(context).quickTrackCreate,
                    style: ts(16, w: FontWeight.w800),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: C.grey),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                S.of(context).quickTrackHint,
                style: ts(11, c: C.grey, h: 1.5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameCtrl,
                style: ts(13),
                decoration: InputDecoration(
                  labelText: S.of(context).quickTrackName,
                  labelStyle: ts(12, c: C.grey),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: C.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: C.border),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                S.of(context).quickTrackPickLabel,
                style: ts(12, c: C.slate, w: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              if (cands.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: C.bgSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    S.of(context).quickTrackNoStations,
                    style: ts(11, c: C.grey),
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final c in cands)
                        CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: picked.contains(c),
                          title: Text(
                            c,
                            style: ts(12, c: C.ink, w: FontWeight.w600),
                          ),
                          onChanged: (v) => vm.setPicked(c, v ?? false),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _manualCtrl,
                      style: ts(13),
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        hintText: S.of(context).quickTrackManualHint,
                        hintStyle: ts(12, c: C.greyLight),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: C.border),
                        ),
                      ),
                      onSubmitted: (_) => _applyManual(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: _applyManual,
                    icon: Icon(Icons.add_rounded, color: C.blue),
                  ),
                ],
              ),
              if (picked.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final c in picked)
                      InputChip(
                        label: Text(c, style: ts(11, w: FontWeight.w700)),
                        onDeleted: () => vm.setPicked(c, false),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: C.blueBg,
                        deleteIconColor: C.blue,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _confirm(picked),
                  icon: Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(
                    S.of(context).quickTrackStart,
                    style: ts(13, w: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: C.blue,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
