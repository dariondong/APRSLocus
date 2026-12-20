import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/theme.dart';
import 'honor_wall_page.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/honor.dart';
import '../../../data/sources/achievements_store.dart';
import '../../../data/sources/honor_store.dart';

export '../../../model/honor.dart';
export '../../../data/sources/honor_store.dart';

String honorLangOf(BuildContext context) {
  final l = Localizations.maybeLocaleOf(context);
  if (l == null) return 'zh';
  if (l.languageCode == 'zh') {
    final tw = l.countryCode == 'TW' ||
        l.scriptCode == 'Hant' ||
        l.toString().toLowerCase().contains('tw');
    return tw ? 'zh-TW' : 'zh';
  }
  return 'en';
}

const Map<String, IconData> kHonorIconMap = {
  'kaishan': Icons.terrain_rounded,
  'developer': Icons.code_rounded,
  'earlyMember': Icons.workspace_premium_rounded,
  'mostBrain': Icons.psychology_rounded,
  'firstFix': Icons.military_tech_rounded,
  'jadeGift': Icons.card_giftcard_rounded,
  'sower': Icons.eco_rounded,
  'iSelfReliant': Icons.terminal_rounded,
};

IconData honorIconFor(String key) =>
    kHonorIconMap[key] ?? Icons.emoji_events_rounded;

IconData honorIconForName(String? name, String key) => name == null
    ? honorIconFor(key)
    : (kHonorIconMap[name] ?? honorIconFor(key));

extension HonorUi on Honor {
  Color get color => Color(colorValue);

  IconData get icon => honorIconForName(iconName, key);
}

String _honorBase(String call) =>
    call.trim().toUpperCase().split('-').first;

Future<void> openMemberCard(String call) async {
  final url = '$kMemberCardBase?call=${_honorBase(call)}';
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
}

class HonorBadge extends StatelessWidget {
  final String call;
  final String? symbol;
  final String? symbolTable;
  const HonorBadge(this.call, {super.key, this.symbol, this.symbolTable});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(
          [memberListVersion, AchievementCenter.instance.version]),
      builder: (context, _) {
        final keys = memberHonorKeys(call);
        if (keys.isEmpty) return const SizedBox.shrink();
        final pri = primaryHonorOf(call);
        final col = pri?.color ?? const Color(0xFFE67E22);
        final ic = pri?.icon ?? Icons.emoji_events_rounded;
        return GestureDetector(
          onTap: () => _showHonorWall(context, call),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: col.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: col.withValues(alpha: 0.6)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(ic, size: 14, color: col),
              const SizedBox(width: 4),
              Text(
                  pri?.labelOf(honorLangOf(context)) ??
                      AppLocalizations.of(context).badgeFallback,
                  style: ts(11, c: col, w: FontWeight.w800)),
              if (keys.length > 1) ...[const SizedBox(width: 3),
                Text('+${keys.length - 1}',
                    style: ts(9, c: col.withValues(alpha: 0.7), w: FontWeight.w700)),
              ],
            ]),
          ),
        );
      },
    );
  }

  void _showHonorWall(BuildContext context, String call) {
    Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => HonorWallPage(call,
              symbol: symbol, symbolTable: symbolTable)),
    );
  }
}

class _HonorWallSheet extends StatelessWidget {
  final String call;
  final ScrollController scrollCtrl;
  const _HonorWallSheet({required this.call, required this.scrollCtrl});

  @override
  Widget build(BuildContext context) {
    final base = _honorBase(call);
    return Container(
      decoration: BoxDecoration(
        color: C.bgSoft,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(
          child: Container(width: 40, height: 4, decoration: BoxDecoration(
              color: C.borderStrong,
              borderRadius: BorderRadius.circular(2))),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Text(base,
              style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'monospace',
                  fontFamilyFallback: kCjkFallback,
                  letterSpacing: 1.5,
                  height: 1.1)),
          const SizedBox(width: 12),
          Text(AppLocalizations.of(context).badgeWall,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: C.grey)),
        ]),
        const SizedBox(height: 4),
        ValueListenableBuilder<int>(
          valueListenable: memberListVersion,
          builder: (context, _, _) {
            final wall = allHonorsWithState(call);
            final ownedCount = wall.where((w) => w.owned).length;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  AppLocalizations.of(context)
                      .honoredBadges('$ownedCount', '${wall.length}'),
                  style: TextStyle(
                      fontSize: 12, color: C.grey)),
              const SizedBox(height: 12),
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.62,
                child: ValueListenableBuilder<int>(
                  valueListenable: AchievementCenter.instance.version,
                  builder: (context, _, _) {
                    final ach = AchievementCenter.instance;
                    return ListView(
                      controller: scrollCtrl,
                      children: [
                        for (final w in wall)
                          _badgeTile(context, call, w.honor, w.owned),
                        const SizedBox(height: 8),
                        Row(children: [
                          Icon(Icons.emoji_events_outlined,
                              size: 15, color: C.grey),
                          const SizedBox(width: 6),
                          Text(AppLocalizations.of(context).achievementWall,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: C.slate)),
                          SizedBox(width: 8),
                          Expanded(
                              child: Divider(color: C.border, height: 1)),
                        ]),
                        const SizedBox(height: 10),
                        for (final a in AchievementCenter.all)
                          _achievementTile(context, a, ach.isUnlocked(a.key)),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                ),
              ),
            ]);
          },
        ),
      ]),
    );
  }
}

Widget _badgeTile(BuildContext context, String call, Honor h, bool owned) {
  final c = owned ? h.color : C.greyLight;
  final col = owned ? h.color : C.grey;
  return GestureDetector(
    onTap: owned ? () => openMemberCard(call) : null,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: C.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: owned ? c.withValues(alpha: 0.35) : C.border),
      ),
      child: Row(children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: owned ? c.withValues(alpha: 0.13) : C.greyBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(owned ? h.icon : Icons.lock_rounded, color: col, size: 23),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(h.labelOf(honorLangOf(context)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: owned ? C.ink : C.grey)),
            const SizedBox(height: 3),
            Text(
                owned
                    ? h.descOf(honorLangOf(context))
                    : AppLocalizations.of(context).notLit,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: owned ? C.slate : C.greyLight)),
          ]),
        ),
        const SizedBox(width: 10),
        if (owned)
          Icon(Icons.open_in_new_rounded,
              size: 16, color: C.grey)
        else
          Icon(Icons.circle_outlined, color: C.borderStrong, size: 18),
      ]),
    ),
  );
}

Widget _achievementTile(
    BuildContext context, Achievement a, bool unlocked) {
  final lang = honorLangOf(context);
  final Color c = unlocked ? a.color : C.greyLight;
  final Color col = unlocked ? a.color : C.grey;
  return Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: C.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
          color: unlocked ? c.withValues(alpha: 0.35) : C.border),
    ),
    child: Row(children: [
      Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: unlocked ? c.withValues(alpha: 0.13) : C.greyBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(unlocked ? a.icon : Icons.lock_rounded, color: col, size: 23),
      ),
      const SizedBox(width: 13),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(a.titleOf(lang),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: unlocked ? C.ink : C.grey)),
          const SizedBox(height: 3),
          Text(a.descOf(lang),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 12,
                  height: 1.35,
                  color: unlocked ? C.slate : C.greyLight)),
        ]),
      ),
      const SizedBox(width: 10),
      if (unlocked)
        Icon(Icons.check_circle_rounded, size: 18, color: C.green)
      else
        Icon(Icons.circle_outlined, color: C.borderStrong, size: 18),
    ]),
  );
}
