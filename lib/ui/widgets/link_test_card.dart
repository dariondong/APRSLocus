import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';


import '../../domain/radio/link_error_text.dart';
import '../../domain/repositories/link_test_repository.dart';
import '../../l10n/app_localizations.dart';
import 'settings_widgets.dart';
import '../theme/theme.dart';
import '../../model/diag.dart';
import '../../data/platform/link_diag.dart';

enum LinkTestSource { tnc, audio }

class LinkTestCard extends StatefulWidget {
  final LinkTestSource source;

  final bool showHeader;

  const LinkTestCard({
    super.key,
    required this.source,
    this.showHeader = true,
  });

  @override
  State<LinkTestCard> createState() => _LinkTestCardState();
}

class _LinkTestCardState extends State<LinkTestCard> {
  DiagResult? _result;
  bool _running = false;
  late final LinkTestRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = context.read<LinkTestRepository>();
  }

  bool get _isAudio => widget.source == LinkTestSource.audio;

  Future<void> _run() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _running = true;
      _result = null;
    });
    var r = DiagResult(const []);
    try {
      if (_isAudio) {
        final a = _repo.audio;
        r = r.plus(LinkDiag.protocolLoopbackAudio(l, sampleRate: a.config.afsk.sampleRate));
        r = r.plus(await LinkDiag.audioPlatform(l, a));
        r = r.plus(await LinkDiag.audioPermission(l, a));
        r = r.plus(await LinkDiag.audioCapture(l, a));
        r = r.plus(await LinkDiag.audioSpeaker(l, a));
        r = r.plus(await LinkDiag.audioFileIo(l, await _tempDir()));
      } else {
        final t = _repo.tnc;
        r = r.plus(LinkDiag.protocolLoopbackTnc(l));
        r = r.plus(await LinkDiag.tncPlatform(l, t.supported, 'KISS'));
      }
    } catch (e) {
      r = r.plus(DiagItem(l.diagTitle, '$e', ok: false));
    }
    if (!mounted) return;
    setState(() {
      _running = false;
      _result = r;
    });
  }

  Future<String> _tempDir() async {
    try {
      final d = await getTemporaryDirectory();
      return d.path;
    } catch (_) {
      return '/tmp';
    }
  }

  Future<void> _testTx() async {
    final l = AppLocalizations.of(context);
    final err = _repo.sendTestFrame();
    if (!mounted) return;
    final msg = err == null
        ? l.testTxSent
        : l.testTxFail(linkErrorText(l, err));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: err == null ? C.green : C.red,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final children = _children(l, _result);
    if (!widget.showHeader) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
    }
    return SettingsSectionCard(
      title: l.diagTitle,
      subtitle: l.diagSubtitle,
      icon: Icons.health_and_safety_rounded,
      color: C.cyan,
      children: children,
    );
  }

  List<Widget> _children(AppLocalizations l, DiagResult? r) => [
    if (r != null)
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in r.items) _row(item),
            const SizedBox(height: 6),
            Row(children: [
              Icon(
                r.ok ? Icons.check_circle_rounded : Icons.error_rounded,
                size: 14,
                color: r.ok ? C.green : C.red,
              ),
              const SizedBox(width: 5),
              Text(
                [
                  l.diagPassed(r.passed),
                  if (r.failures > 0) l.diagFailed(r.failures),
                ].join(' · '),
                style: ts(11,
                    c: r.ok ? C.green : C.red, w: FontWeight.w700),
              ),
            ]),
          ],
        ),
      )
    else
      SettingsHint(l.diagHint),
    if (_isAudio) SettingsHint(l.audioLoopbackHint),
    Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
      child: Row(children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: _running ? null : _run,
            icon: _running
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.play_arrow_rounded, size: 16),
            label: Text(_running ? l.diagRunning : l.diagRun,
                style: ts(12, c: Colors.white, w: FontWeight.w600)),
            style: FilledButton.styleFrom(
              backgroundColor: C.cyan,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _repo.connected ? _testTx : null,
            icon: const Icon(Icons.wifi_tethering_rounded, size: 16),
            label: Text(l.testTxAction, style: ts(12, w: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              foregroundColor: C.orange,
              side: BorderSide(color: C.orange.withValues(alpha: 0.5)),
            ),
          ),
        ),
      ]),
    ),
    SettingsHint(
      _repo.connected ? l.testTxDesc : l.testTxNeedsConnect,
      color: _repo.connected ? C.orange : C.grey,
      icon: Icons.warning_amber_rounded,
    ),
        SettingsHint(l.testTxHint, color: C.red, icon: Icons.campaign_rounded),
  ];

  Widget _row(DiagItem item) {
    final col = item.ok ? (item.warn ? C.orange : C.green) : C.red;
    final icon = item.ok
        ? (item.warn ? Icons.info_rounded : Icons.check_circle_rounded)
        : Icons.cancel_rounded;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: col),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.label, style: ts(12, w: FontWeight.w700, c: col)),
                const SizedBox(height: 1),
                Text(item.detail, style: ts(10, c: C.slate, h: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
