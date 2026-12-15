import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../model/aprs_message.dart';
import '../../../state.dart';
import '../../theme/theme.dart';

import '../../../l10n/app_localizations.dart';
import '../../widgets/common_widgets.dart';
import '../../../model/translate.dart';
import '../../../data/sources/translate_service.dart';


Widget langLabel(BuildContext context, String code) {
  final name = S.of(context).transLangName(code);
  if (!TransLang.isRtl(code)) {
    return Text(name);
  }
  return Directionality(textDirection: TextDirection.rtl, child: Text(name));
}

String langName(BuildContext context, String code) =>
    S.of(context).transLangName(code);

extension TransLangNameX on AppLocalizations {
  String transLangName(String code) => switch (code) {
        'zh' => langNameZh,
        'zh-TW' => langNameZhTw,
        'en' => langNameEn,
        'ja' => langNameJa,
        'ko' => langNameKo,
        'es' => langNameEs,
        'fr' => langNameFr,
        'de' => langNameDe,
        'ru' => langNameRu,
        'pt' => langNamePt,
        'it' => langNameIt,
        'id' => langNameId,
        'th' => langNameTh,
        'vi' => langNameVi,
        'ar' => langNameAr,
        _ => code,
      };
}

String msgKey(AprsMsg m) =>
    '${m.from}|${m.to}|${m.time.millisecondsSinceEpoch}|${m.text}';

String convKeyOf({String? groupId, String? call}) =>
    groupId != null ? 'g:$groupId' : 'c:${(call ?? '').toUpperCase()}';

enum TransSide {
  incoming,

  outgoing,
}

class ConvTransState extends ChangeNotifier {
  final Map<String, String> translations = {};

  final Map<String, String> targets = {};

  final Set<String> pending = {};

  final Map<String, String> errors = {};

  final Set<String> showingOriginal = {};

  final Set<String> sameAsSource = {};

  final Set<String> notNeeded = {};

  bool has(String key) => translations.containsKey(key);

  int get count => translations.length;

  void setTranslated(String key, String text, String target,
      {bool sameAsSource = false}) {
    translations[key] = text;
    targets[key] = target;
    pending.remove(key);
    errors.remove(key);
    this.sameAsSource.remove(key);
    notNeeded.remove(key);
    if (sameAsSource) this.sameAsSource.add(key);
    notifyListeners();
  }

  void setNotNeeded(String key) {
    pending.remove(key);
    errors.remove(key);
    translations.remove(key);
    targets.remove(key);
    sameAsSource.remove(key);
    notNeeded.add(key);
    notifyListeners();
  }

  void setPending(String key) {
    pending.add(key);
    notifyListeners();
  }

  void setError(String key, String message) {
    pending.remove(key);
    errors[key] = message;
    notifyListeners();
  }

  void toggleOriginal(String key) {
    showingOriginal.contains(key)
        ? showingOriginal.remove(key)
        : showingOriginal.add(key);
    notifyListeners();
  }

  bool hasFor(String key, String lang) =>
      translations.containsKey(key) && targets[key] == lang;

  void clear() {
    translations.clear();
    targets.clear();
    pending.clear();
    errors.clear();
    showingOriginal.clear();
    sameAsSource.clear();
    notNeeded.clear();
    notifyListeners();
  }
}

class ConvTransRegistry {
  ConvTransRegistry._();
  static final ConvTransRegistry instance = ConvTransRegistry._();
  final Map<String, ConvTransState> _states = {};

  ConvTransState of(String convKey) =>
      _states.putIfAbsent(convKey, () => ConvTransState());

  void clearAll() {
    for (final s in _states.values) {
      s.clear();
    }
  }
}

Future<void> translateMessage({
  required BuildContext context,
  required AprsMsg m,
  required TransSide side,
  required ConvTranslatePref pref,
  required ConvTransState st,
  required String convKey,
  bool persistLearned = true,
  void Function()? onPeerLangLearned,
  bool explicit = false,
}) async {
  final key = msgKey(m);
  final svc = TranslateService.instance;
  final s = S.of(context);
  final fallback = svc.config.targetLang;
  final target = side == TransSide.incoming
      ? TransDirection.targetForIncoming(pref, fallback)
      : TransDirection.targetForOutgoing(pref, fallback);
  final fromHint =
      side == TransSide.outgoing && pref.targetLang.isNotEmpty
          ? pref.targetLang
          : 'auto';

  if (side == TransSide.outgoing && pref.peerLang.isEmpty) {
    st.setError(key, s.translatePeerUnknown);
    return;
  }
  if (st.pending.contains(key)) return;

  final cached = svc.cached(m.text, 'auto', target);
  if (cached != null) {
    st.setTranslated(key, cached, target);
    return;
  }
  st.setPending(key);
  try {
    final r = await svc.translate(m.text, to: target, from: fromHint);
    if (r.skipped) {
      st.setNotNeeded(key);
      if (explicit) {
        _toast(context, s.translateNotNeeded);
      }
      return;
    }
    st.setTranslated(key, r.text, target, sameAsSource: r.sameAsSource);
    final det = r.detected;
    if (persistLearned &&
        side == TransSide.incoming &&
        det != null &&
        det.isNotEmpty &&
        det != pref.peerLang &&
        pref.targetLang != det) {
      pref.peerLang = det;
      await svc.savePref(convKey);
      onPeerLangLearned?.call();
    }
  } on TranslateException catch (e) {
    st.setError(key, explainTranslateError(s, e));
  } catch (e) {
    st.setError(key, s.translateFailed('$e'));
  }
}

void _toast(BuildContext context, String msg) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      backgroundColor: C.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

String explainTranslateError(S s, TranslateException e) {
  final msg = e.message;
  if (msg.startsWith('not-configured')) return s.translateNeedConfig;
  if (msg.startsWith('free-unavailable')) return s.translateFreeFailed(msg);
  if (msg.startsWith('auto-all-failed')) return s.translateAutoAllFailed(msg);
  if (msg.startsWith('mymemory-needs-source')) {
    return s.translateProviderMyMemoryDesc;
  }
  if (msg.startsWith('libre-unsupported-lang')) {
    return s.translateProviderLibreDesc;
  }
  if (msg.startsWith('lang-unsupported')) {
    return s.translateLangUnsupported;
  }
  return s.translateFailed(msg);
}

Future<void> showMessageActions({
  required BuildContext context,
  required AprsMsg m,
  required ConvTranslatePref pref,
  required ConvTransState st,
  required String convKey,
  void Function()? onChanged,
  VoidCallback? onOpenSettings,
}) async {
  final key = msgKey(m);
  final s = S.of(context);
  final svc = TranslateService.instance;
  final fallback = svc.config.targetLang;
  final side = m.sent ? TransSide.outgoing : TransSide.incoming;
  final targetLabel = langName(
    context,
    side == TransSide.incoming
        ? TransDirection.targetForIncoming(pref, fallback)
        : TransDirection.targetForOutgoing(pref, fallback),
  );
  final translated = st.has(key);
  final showingOriginal = st.showingOriginal.contains(key);
  final peerLabel = pref.peerLang.isEmpty
      ? s.translateLangAuto
      : langName(context, pref.peerLang);
  final configured = svc.config.ready;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      decoration: BoxDecoration(
        color: C.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.translate_rounded, size: 16, color: C.cyan),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${side == TransSide.incoming ? s.translateMyLang : s.translatePeerLang}'
                  ' → $targetLabel',
                  style: ts(13, w: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: C.cyanBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  side == TransSide.incoming
                      ? s.translateSideIncoming
                      : s.translateSideOutgoing,
                  style: ts(9, c: C.cyan, w: FontWeight.w700),
                ),
              ),
            ]),
            const SizedBox(height: 10),
            if (!configured) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: C.orangeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  Icon(Icons.info_outline_rounded, size: 15, color: C.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(s.translateNeedConfig,
                        style: ts(11, c: C.orange, h: 1.4)),
                  ),
                ]),
              ),
              const SizedBox(height: 8),
            ],
            _action(
              icon: configured
                  ? Icons.translate_rounded
                  : Icons.settings_rounded,
              color: configured ? C.cyan : C.orange,
              title: translated && configured
                  ? s.translateRetry
                  : (configured ? s.translateText : s.translateSettings),
              subtitle: configured ? targetLabel : null,
              onTap: () {
                Navigator.pop(ctx);
                if (!configured) {
                  onOpenSettings?.call();
                  return;
                }
                unawaited(translateMessage(
                  context: context,
                  m: m,
                  side: side,
                  pref: pref,
                  st: st,
                  convKey: convKey,
                  onPeerLangLearned: onChanged,
                  explicit: true,
                ));
              },
            ),
            if (translated)
              _action(
                icon: showingOriginal
                    ? Icons.visibility_rounded
                    : Icons.visibility_off_rounded,
                color: C.slate,
                title: showingOriginal
                    ? s.translateShowTranslation
                    : s.translateShowOriginal,
                onTap: () {
                  Navigator.pop(ctx);
                  st.toggleOriginal(key);
                  onChanged?.call();
                },
              ),
            _action(
              icon: Icons.copy_rounded,
              color: C.blue,
              title: s.translateCopyOriginal,
              onTap: () {
                Navigator.pop(ctx);
                _copy(context, m.text, s.copiedClipboard);
              },
            ),
            if (translated)
              _action(
                icon: Icons.copy_all_rounded,
                color: C.green,
                title: s.translateCopyResult,
                onTap: () {
                  Navigator.pop(ctx);
                  _copy(context, st.translations[key] ?? '', s.copiedClipboard);
                },
              ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '${s.translatePeerLang}: $peerLabel'
                '${pref.peerLang.isEmpty ? '（${s.translatePeerUnknownHint}）' : ''}',
                style: ts(10, c: C.grey),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void _copy(BuildContext context, String text, String toast) {
  Clipboard.setData(ClipboardData(text: text));
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(toast),
      backgroundColor: C.blue,
      duration: const Duration(seconds: 1),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

Widget _action({
  required IconData icon,
  required Color color,
  required String title,
  String? subtitle,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
      child: Row(children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 11),
        Expanded(child: Text(title, style: ts(13, w: FontWeight.w600))),
        if (subtitle != null) ...[
          Text(subtitle, style: ts(10, c: C.grey)),
          const SizedBox(width: 4),
        ],
        Icon(Icons.chevron_right_rounded, size: 16, color: C.greyLight),
      ]),
    ),
  );
}

Future<void> showConvTranslateSheet({
  required BuildContext context,
  required String convKey,
  required String title,
  required IconData icon,
  required Color color,
  required String myUiLocale,
  required VoidCallback onChanged,
  VoidCallback? onOpenSettings,
  bool allowOutgoing = false,
}) async {
  final svc = TranslateService.instance;
  final pref = svc.prefFor(convKey);
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        final s = S.of(ctx);
        return Container(
          decoration: BoxDecoration(
            color: C.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.78,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, size: 17, color: color),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.translateSettings,
                              style: ts(13, w: FontWeight.w800)),
                          Text(title,
                              style: ts(11, c: C.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),

                  _langHeader(s.translateMyLang, s.translateMyLangHint),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final l in _langOptions)
                        _langChip(
                          label: l.label,
                          selected: pref.targetLang == l.code,
                          onTap: () async {
                            pref.targetLang = l.code;
                            await svc.savePref(convKey);
                            setSheet(() {});
                            onChanged();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  _langHeader(
                    s.translatePeerLang,
                    pref.peerLang.isEmpty
                        ? s.translatePeerUnknownHint
                        : s.translateLearned,
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _langChip(
                        label: s.translateLangAuto,
                        selected: pref.peerLang.isEmpty,
                        onTap: () async {
                          pref.peerLang = '';
                          await svc.savePref(convKey);
                          setSheet(() {});
                          onChanged();
                        },
                      ),
                      for (final l in _langOptions)
                        _langChip(
                          label: l.label,
                          selected: pref.peerLang == l.code,
                          onTap: () async {
                            pref.peerLang = l.code;
                            await svc.savePref(convKey);
                            setSheet(() {});
                            onChanged();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: C.bgSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: pref.auto,
                        activeThumbColor: C.green,
                        title: Text(s.translateAuto,
                            style: ts(13, w: FontWeight.w700)),
                        subtitle:
                            Text(s.translateAutoTip, style: ts(10, c: C.grey)),
                        onChanged: (v) async {
                          pref.auto = v;
                          await svc.savePref(convKey);
                          setSheet(() {});
                          onChanged();
                        },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: pref.contrast,
                        activeThumbColor: C.cyan,
                        title: Text(s.translateContrast,
                            style: ts(13, w: FontWeight.w700)),
                        subtitle: Text(s.translateContrastTip,
                            style: ts(10, c: C.grey)),
                        onChanged: (v) async {
                          pref.contrast = v;
                          await svc.savePref(convKey);
                          setSheet(() {});
                          onChanged();
                        },
                      ),
                      if (allowOutgoing)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: pref.translateOutgoing,
                          activeThumbColor: C.green,
                          title: Text(s.translateOutgoing,
                              style: ts(13, w: FontWeight.w700)),
                          subtitle: Text(s.translateOutgoingTip,
                              style: ts(10, c: C.grey)),
                          onChanged: (v) async {
                            pref.translateOutgoing = v;
                            await svc.savePref(convKey);
                            setSheet(() {});
                            onChanged();
                          },
                        ),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          onOpenSettings?.call();
                        },
                        icon: const Icon(Icons.settings_rounded, size: 15),
                        label: Text(s.translateSettings, style: ts(12)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: C.cyan,
                          side: BorderSide(color: C.cyan.withValues(alpha: 0.5)),
                        ),
                      ),
                    ),
                    if (ConvTransRegistry.instance.of(convKey).count > 0) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          ConvTransRegistry.instance.of(convKey).clear();
                          setSheet(() {});
                          onChanged();
                        },
                        child: Text(s.clearAll, style: ts(12, c: C.grey)),
                      ),
                    ],
                  ]),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

List<TransLang> get _langOptions =>
    TransLang.all.where((l) => l.code != 'auto').toList();

Widget _langHeader(String title, String hint) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Text(title, style: ts(12, c: C.cyan, w: FontWeight.w700)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(hint,
              style: ts(10, c: C.grey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
      ]),
    );

Widget _langChip({
  required String label,
  required bool selected,
  required VoidCallback onTap,
}) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? C.cyanBg : C.bgSoft,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? C.cyan : C.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: ts(11,
              c: selected ? C.cyan : C.slate,
              w: selected ? FontWeight.w700 : FontWeight.w500),
        ),
      ),
    );

Widget translationBlock({
  required BuildContext context,
  required AprsMsg m,
  required ConvTransState st,
  required ConvTranslatePref pref,
}) {
  final key = msgKey(m);
  final s = S.of(context);
  if (st.pending.contains(key)) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(children: [
        const SizedBox(
          width: 11,
          height: 11,
          child: CircularProgressIndicator(strokeWidth: 1.6),
        ),
        const SizedBox(width: 6),
        Text(s.translateTranslating, style: ts(10, c: C.grey)),
      ]),
    );
  }
  final err = st.errors[key];
  if (err != null) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(children: [
        Icon(Icons.error_outline_rounded, size: 12, color: C.red),
        const SizedBox(width: 5),
        Expanded(
          child: Text(err,
              style: ts(10, c: C.red, h: 1.35),
              maxLines: 3,
              overflow: TextOverflow.ellipsis),
        ),
      ]),
    );
  }
  if (st.notNeeded.contains(key)) return const SizedBox.shrink();
  final t = st.translations[key];
  if (t == null) return const SizedBox.shrink();
  if (!pref.contrast || st.showingOriginal.contains(key)) {
    return const SizedBox.shrink();
  }
  if (st.sameAsSource.contains(key)) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 11, color: C.grey),
          const SizedBox(width: 4),
          Expanded(
            child: Text(s.translateSameLang,
                style: ts(10, c: C.grey, h: 1.35)),
          ),
        ],
      ),
    );
  }
  final target = st.targets[key] ?? '';
  return Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(child: Container(height: 1, color: C.border)),
          const SizedBox(width: 6),
          if (target.isNotEmpty)
            Text(
              '${m.sent ? s.translateToPeerTag : s.translateToMeTag}'
              ' · ${langName(context, target)}',
              style: ts(9, c: C.grey),
            ),
        ]),
        const SizedBox(height: 5),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.translate_rounded, size: 11, color: C.cyan),
            const SizedBox(width: 4),
            Expanded(child: Text(t, style: ts(12, c: C.cyan, h: 1.4))),
          ],
        ),
      ],
    ),
  );
}

Widget sentAsBlock({
  required BuildContext context,
  required AprsMsg m,
}) {
  final text = m.sentAs;
  if (text == null || !m.translated) return const SizedBox.shrink();
  final s = S.of(context);
  return Padding(
    padding: const EdgeInsets.only(top: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.outbox_rounded, size: 11, color: C.green),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            s.translateSentAs(text),
            style: ts(10, c: C.green, h: 1.35),
          ),
        ),
      ],
    ),
  );
}

String? displayTranslationOf({
  required AprsMsg m,
  required ConvTransState st,
  required ConvTranslatePref pref,
}) {
  if (pref.contrast) return null;
  final key = msgKey(m);
  if (st.showingOriginal.contains(key)) return null;
  return st.translations[key];
}

Widget translateChip({
  required BuildContext context,
  required int count,
  required VoidCallback onTap,
  Color? color,
}) {
  final c = color ?? C.cyan;
  return GestureDetector(
    onTap: onTap,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.translate_rounded, size: 15, color: c),
        ),
        if (count > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('$count',
                  style: ts(9, c: Colors.white, w: FontWeight.w700)),
            ),
          ),
      ],
    ),
  );
}
