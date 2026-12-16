import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../../model/station.dart';
import '../../../model/chat_group.dart';
import '../../../app/tracker_pages.dart';
import '../../../domain/repositories/track_group_repository.dart';
import '../../widgets/common_widgets.dart';

void showTrackGroupPicker(BuildContext context) {
  final repo = context.read<TrackGroupRepository>();
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => _GroupPicker(repo: repo),
  );
}

class _GroupPicker extends StatelessWidget {
  final TrackGroupRepository repo;
  const _GroupPicker({required this.repo});

  void _enter(BuildContext ctx, ChatGroup g) {
    Navigator.pop(ctx);
    Navigator.push(
      ctx,
      MaterialPageRoute(builder: (routeContext) => buildTrackerPage(routeContext, g)),
    );
  }

  void _quickCreate(BuildContext ctx) async {
    final g = await showModalBottomSheet<ChatGroup>(
      context: ctx,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      builder: (_) => _QuickCreateSheet(repo: repo),
    );
    if (g == null) return;
    Navigator.of(ctx).pop();
    Navigator.of(ctx).push(
      MaterialPageRoute(builder: (routeContext) => buildTrackerPage(routeContext, g)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = List<ChatGroup>.from(repo.chatGroups)
      ..sort((a, b) => a.name.compareTo(b.name));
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
                                    g.confirmedMembers.where((c) {
                                      for (final s in repo.stations) {
                                        if (s.call.toUpperCase() == c) {
                                          return s.effectiveStatus != St.offline;
                                        }
                                      }
                                      return false;
                                    }).length,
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
  final TrackGroupRepository repo;
  const _QuickCreateSheet({required this.repo});

  @override
  State<_QuickCreateSheet> createState() => _QuickCreateSheetState();
}

class _QuickCreateSheetState extends State<_QuickCreateSheet> {
  final _nameCtrl = TextEditingController();
  final _manualCtrl = TextEditingController();
  final Set<String> _picked = {};

  TrackGroupRepository get repo => widget.repo;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _manualCtrl.dispose();
    super.dispose();
  }

  List<String> get _candidates {
    final out = <String>[];
    final seen = <String>{};
    for (final s in repo.stations) {
      if (!repo.stationAllowedFor(s)) continue;
      final c = s.call.toUpperCase();
      if (c == repo.myFullCall.toUpperCase()) continue;
      if (seen.add(c)) out.add(c);
    }
    out.sort();
    return out;
  }

  void _applyManual() {
    final text = _manualCtrl.text.trim();
    if (text.isEmpty) return;
    for (final part in text.split(RegExp(r'[,\s;，；]'))) {
      final c = part.trim().toUpperCase();
      if (c.isEmpty) continue;
      if (!RegExp(r'^[A-Z0-9]+-[A-Z0-9]+$').hasMatch(c) &&
          !RegExp(r'^[A-Z0-9]+$').hasMatch(c)) {
        continue;
      }
      _picked.add(c);
    }
    setState(() {});
  }

  ChatGroup _build() {
    final name = _nameCtrl.text.trim().isEmpty
        ? '跟踪组'
        : _nameCtrl.text.trim();
    final g = ChatGroup(
      id: 'track_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      groupCall: 'T${DateTime.now().millisecondsSinceEpoch % 100000}',
      owner: repo.myCall,
    );
    for (final c in _picked) {
      g.memberStatus[c] = GroupMemberStatus.joined;
    }
    return g;
  }

  void _confirm() {
    if (_picked.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).quickTrackNeedMembers),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    Navigator.of(context).pop(_build());
  }

  @override
  Widget build(BuildContext context) {
    final cands = _candidates;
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
                          value: _picked.contains(c),
                          title: Text(
                            c,
                            style: ts(12, c: C.ink, w: FontWeight.w600),
                          ),
                          onChanged: (v) =>
                              setState(() => v! ? _picked.add(c) : _picked.remove(c)),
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
              if (_picked.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final c in _picked)
                      InputChip(
                        label: Text(c, style: ts(11, w: FontWeight.w700)),
                        onDeleted: () => setState(() => _picked.remove(c)),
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
                  onPressed: _confirm,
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
