import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/subscription_repository.dart';
import '../../../model/subscriptions.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/smooth_scroll_controller.dart';
import 'subscriptions_view_model.dart';

class SubscriptionsPage extends StatelessWidget {
  final SubscriptionsViewModel? viewModel;

  const SubscriptionsPage({
    super.key,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<SubscriptionsViewModel>.value(
        value: vm,
        child: const _SubscriptionsView(),
      );
    }
    return ChangeNotifierProvider<SubscriptionsViewModel>(
      create: (ctx) => SubscriptionsViewModel(
        repo: ctx.read<SubscriptionRepository>(),
      ),
      child: const _SubscriptionsView(),
    );
  }
}

class _SubscriptionsView extends StatefulWidget {
  const _SubscriptionsView();

  @override
  State<_SubscriptionsView> createState() => _SubscriptionsViewState();
}

class _SubscriptionsViewState extends State<_SubscriptionsView> {
  final _input = TextEditingController();
  final _scroll = SmoothScrollController();
  SubKind _kind = SubKind.station;
  bool _asSource = true;
  bool _asPath = false;
  SubPacket _packet = SubPacket.all;

  void _applyKindDefaults(SubKind k) {
    _kind = k;
    _asSource = k != SubKind.digi;
    _asPath = k == SubKind.digi;
  }

  String _packetLabel(S l, SubPacket p) => switch (p) {
        SubPacket.all => l.subsPacketAll,
        SubPacket.beacon => l.subsPacketBeacon,
        SubPacket.message => l.subsPacketMessage,
      };

  String _ruleSub(S l, SubRule r) {
    final bits = <String>[_kindLabel(l, r.kind)];
    if (r.kind != SubKind.keyword) {
      bits.add(r.asSource && r.asPath
          ? '${l.subsRoleSource}+${l.subsRolePath}'
          : (r.asSource ? l.subsRoleSource : l.subsRolePath));
    }
    bits.add(_packetLabel(l, r.packet));
    bits.add(l.subsHitsCount('${r.hits}'));
    return bits.join(' · ');
  }

  @override
  void initState() {
    super.initState();
    final vm = context.read<SubscriptionsViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) vm.markRead();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _input.dispose();
    super.dispose();
  }

  String _kindLabel(S l, SubKind k) => switch (k) {
        SubKind.station => l.subsKindStation,
        SubKind.digi => l.subsKindDigi,
        SubKind.keyword => l.subsKindKeyword,
      };

  String _fieldHint(S l, SubKind k) => switch (k) {
        SubKind.station => l.subsFieldStation,
        SubKind.digi => l.subsFieldDigi,
        SubKind.keyword => l.subsFieldKeyword,
      };

  IconData _kindIcon(SubKind k) => switch (k) {
        SubKind.station => Icons.cell_tower_rounded,
        SubKind.digi => Icons.route_rounded,
        SubKind.keyword => Icons.tag_rounded,
      };

  Color _kindColor(SubKind k) => switch (k) {
        SubKind.station => C.blue,
        SubKind.digi => C.orange,
        SubKind.keyword => C.cyan,
      };

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _editSheet({SubRule? rule}) async {
    final vm = context.read<SubscriptionsViewModel>();
    final s = S.of(context);
    final editing = rule != null;
    _input.text = rule?.value ?? '';
    if (editing) {
      _kind = rule.kind;
      _asSource = rule.asSource;
      _asPath = rule.asPath;
      _packet = rule.packet;
    } else {
      _applyKindDefaults(SubKind.station);
      _packet = SubPacket.all;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: MaterialSurface(
            radius: 24,
            topOnly: true,
            child: Container(
              decoration: BoxDecoration(
                color: C.sheetFill,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(editing ? s.subsEdit : s.subsAdd,
                      style: ts(16, w: FontWeight.w800)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in SubKind.values)
                        _chip(
                          label: _kindLabel(s, k),
                          icon: _kindIcon(k),
                          color: _kindColor(k),
                          on: _kind == k,
                          onTap: () => setSheet(() => _applyKindDefaults(k)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _input,
                    autofocus: true,
                    textCapitalization: _kind == SubKind.keyword
                        ? TextCapitalization.none
                        : TextCapitalization.characters,
                    style: ts(13, w: FontWeight.w600),
                    decoration: InputDecoration(
                      hintText: _fieldHint(s, _kind),
                      hintStyle: ts(12, c: C.greyLight),
                      isDense: true,
                      filled: true,
                      fillColor: C.bgSoft,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: C.border),
                      ),
                    ),
                    onSubmitted: (_) => _submit(ctx, vm, rule),
                  ),
                  if (_kind != SubKind.keyword) ...[
                    const SizedBox(height: 14),
                    Text(s.subsRoleTitle,
                        style: ts(11, c: C.grey, w: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _chip(
                          label: s.subsRoleSource,
                          icon: Icons.cell_tower_rounded,
                          color: C.blue,
                          on: _asSource,
                          onTap: () => setSheet(() {
                            if (_asSource && !_asPath) return;
                            _asSource = !_asSource;
                          }),
                        ),
                        _chip(
                          label: s.subsRolePath,
                          icon: Icons.route_rounded,
                          color: C.orange,
                          on: _asPath,
                          onTap: () => setSheet(() {
                            if (_asPath && !_asSource) return;
                            _asPath = !_asPath;
                          }),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(s.subsPacketTitle,
                      style: ts(11, c: C.grey, w: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in SubPacket.values)
                        _chip(
                          label: _packetLabel(s, p),
                          color: C.cyan,
                          on: _packet == p,
                          onTap: () => setSheet(() => _packet = p),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: GestureDetector(
                      onTap: () => _submit(ctx, vm, rule),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: C.blue,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: elev2(),
                        ),
                        child: Text(editing ? s.save : s.subsAdd,
                            style: ts(13,
                                c: Colors.white, w: FontWeight.w800)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    vm.markRead();
  }

  Widget _chip({
    required String label,
    IconData? icon,
    required bool on,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: on ? color : C.bgSoft,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: on ? color : C.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: on ? Colors.white : C.grey),
              const SizedBox(width: 5),
            ],
            Text(label,
                style: ts(12,
                    c: on ? Colors.white : C.slate, w: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  void _submit(
    BuildContext ctx,
    SubscriptionsViewModel vm,
    SubRule? rule,
  ) {
    final s = S.of(context);
    final value = _input.text.trim();
    if (value.isEmpty) return;
    if (rule == null) {
      final ok = vm.addRule(
        _kind,
        value,
        asSource: _asSource,
        asPath: _asPath,
        packet: _packet,
      );
      Navigator.pop(ctx);
      _toast(ok ? s.subsAdded(value) : s.subsExists(value));
      return;
    }
    vm.updateRule(
      rule.id,
      kind: _kind,
      value: value,
      asSource: _asSource,
      asPath: _asPath,
      packet: _packet,
    );
    Navigator.pop(ctx);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<SubscriptionsViewModel>();
    final state = context.watch<SubscriptionsViewModel>().state;
    final rules = state.rules;
    final hits = state.hits;
    return Scaffold(
      backgroundColor: C.bg,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          leading: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              s.back,
              style: ts(13, c: C.blue, w: FontWeight.w600),
            ),
          ),
          leadingWidth: 56,
          title: Text(s.subsTitle,
              style: ts(16, w: FontWeight.w800, h: 1.0)),
          actions: [
            if (state.hasHits)
              TextButton(
                onPressed: vm.clearHits,
                child: Text(s.subsClear,
                    style: ts(12, c: C.grey, w: FontWeight.w600)),
              ),
          ],
        ),
      ),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Text(s.subsLead,
              style: ts(12, c: C.slate, h: 1.6)),
          const SizedBox(height: 12),
          _notifyRow(s, vm, state),
          const SizedBox(height: 14),
          if (!state.hasRules)
            SoftCard(
              child: Column(
                children: [
                  Icon(Icons.notifications_none_rounded,
                      size: 26, color: C.greyLight),
                  const SizedBox(height: 8),
                  Text(s.subsEmpty,
                      style: ts(13, w: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(s.subsEmptyNote,
                      textAlign: TextAlign.center,
                      style: ts(11, c: C.grey, h: 1.5)),
                ],
              ),
            )
          else
            SoftCard(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                children: [
                  for (var i = 0; i < rules.length; i++) ...[
                    if (i > 0)
                      Divider(height: 0.6, color: C.border, thickness: 0.6),
                    _ruleRow(s, vm, rules[i]),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 12),
          _addRow(s),
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(Icons.inbox_rounded, size: 14, color: C.slate),
              const SizedBox(width: 6),
              Text(s.subsHitsTitle,
                  style: ts(12, c: C.slate, w: FontWeight.w700)),
              const Spacer(),
              if (state.hasHits)
                Text(s.subsHitsCount('${hits.length}'),
                    style: ts(11, c: C.grey)),
            ],
          ),
          const SizedBox(height: 8),
          if (!state.hasHits)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(s.subsNoHits, style: ts(11, c: C.grey)),
            )
          else
            for (final h in hits) _hitRow(state, s, h),
        ],
      ),
    );
  }

  Widget _ruleRow(S s, SubscriptionsViewModel vm, SubRule r) {
    final c = _kindColor(r.kind);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(_kindIcon(r.kind), size: 16, color: c),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () => _editSheet(rule: r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(13, w: FontWeight.w800, ls: 0.4)),
                  const SizedBox(height: 2),
                  Text(
                    _ruleSub(s, r),
                    style: ts(10, c: C.grey),
                  ),
                ],
              ),
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: r.enabled,
              onChanged: (v) => vm.setRuleEnabled(r.id, v),
            ),
          ),
          GestureDetector(
            onTap: () => vm.removeRule(r.id),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(Icons.close_rounded, size: 16, color: C.greyLight),
            ),
          ),
        ],
      ),
    );
  }

  Widget _notifyRow(S s, SubscriptionsViewModel vm, SubscriptionsState state) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
      decoration: BoxDecoration(
        color: C.surfaceFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.border, width: 0.6),
      ),
      child: Row(
        children: [
          Icon(Icons.notifications_active_rounded, size: 16, color: C.orange),
          const SizedBox(width: 8),
          Expanded(
            child: Text(s.subsNotify,
                style: ts(12, c: C.slate, w: FontWeight.w600)),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: state.subsNotify,
              onChanged: vm.setSubsNotify,
            ),
          ),
        ],
      ),
    );
  }

  Widget _addRow(S s) {
    return GestureDetector(
      onTap: () => _editSheet(),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: C.blue.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.blue.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, size: 16, color: C.blue),
            const SizedBox(width: 4),
            Text(s.subsAdd,
                style: ts(13, c: C.blue, w: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  String _hitTag(S s, SubHit h, SubRule? rule) {
    final bits = <String>[];
    if (rule == null || rule.kind != SubKind.keyword) {
      final r = h.role;
      if (r != null) {
        bits.add(r == SubRole.source ? s.subsHitSource : s.subsHitPath);
      }
    }
    if (h.packet == 'beacon') bits.add(s.subsPacketBeacon);
    if (h.packet == 'message') bits.add(s.subsPacketMessage);
    return bits.join(' · ');
  }

  Widget _hitRow(SubscriptionsState state, S s, SubHit h) {
    final rule = state.ruleForHit(h);
    final c = rule == null ? C.grey : _kindColor(rule.kind);
    final hhmm =
        '${h.time.hour.toString().padLeft(2, '0')}:${h.time.minute.toString().padLeft(2, '0')}';
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(h.call, style: ts(12, w: FontWeight.w800)),
              const SizedBox(width: 8),
              if (rule != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: c.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(rule.value,
                      style: ts(9, c: c, w: FontWeight.w700)),
                ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _hitTag(s, h, rule),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(9, c: C.grey, w: FontWeight.w700),
                ),
              ),
              Text(hhmm, style: ts(10, c: C.grey)),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: h.raw));
                  _toast(s.subsCopied);
                },
                child: Icon(Icons.copy_rounded, size: 14, color: C.grey),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(h.raw,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: ts(10, c: C.slate, h: 1.45)),
        ],
      ),
    );
  }
}
