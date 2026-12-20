import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../data/platform/link_diag.dart';
import '../../domain/radio/link_error_text.dart';
import '../../domain/repositories/link_test_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../model/diag.dart';
import '../theme/theme.dart';
import 'link_test_view_model.dart';
import 'settings_widgets.dart';

export 'link_test_view_model.dart' show LinkTestSource;

class LinkTestCard extends StatelessWidget {
  final LinkTestSource source;
  final bool showHeader;
  final LinkTestViewModel? viewModel;

  const LinkTestCard({
    super.key,
    required this.source,
    this.showHeader = true,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<LinkTestViewModel>.value(
        value: vm,
        child: _LinkTestView(showHeader: showHeader),
      );
    }
    return ChangeNotifierProvider<LinkTestViewModel>(
      create: (ctx) => LinkTestViewModel(
        repo: ctx.read<LinkTestRepository>(),
        source: source,
      ),
      child: _LinkTestView(showHeader: showHeader),
    );
  }
}

class _LinkTestView extends StatefulWidget {
  final bool showHeader;

  const _LinkTestView({required this.showHeader});

  @override
  State<_LinkTestView> createState() => _LinkTestViewState();
}

class _LinkTestViewState extends State<_LinkTestView> {
  late final LinkTestViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = context.read<LinkTestViewModel>();
  }

  Future<String> _tempDir() async {
    try {
      final d = await getTemporaryDirectory();
      return d.path;
    } catch (_) {
      return '/tmp';
    }
  }

  Future<void> _run() async {
    final l = AppLocalizations.of(context);
    final isAudio = _vm.state.source == LinkTestSource.audio;
    await _vm.runDiagnostics(({
      required int sampleRate,
      required Future<DiagItem> Function(AppLocalizations l) checkAudioPlatform,
      required Future<DiagItem> Function(AppLocalizations l) checkAudioPermission,
      required Future<DiagItem> Function(AppLocalizations l) checkAudioCapture,
      required Future<DiagItem> Function(AppLocalizations l) checkAudioSpeaker,
      required Future<bool> tncSupported,
    }) async {
      var r = const DiagResult([]);
      try {
        if (isAudio) {
          r = r.plus(LinkDiag.protocolLoopbackAudio(l, sampleRate: sampleRate));
          r = r.plus(await checkAudioPlatform(l));
          r = r.plus(await checkAudioPermission(l));
          r = r.plus(await checkAudioCapture(l));
          r = r.plus(await checkAudioSpeaker(l));
          r = r.plus(await LinkDiag.audioFileIo(l, await _tempDir()));
        } else {
          r = r.plus(LinkDiag.protocolLoopbackTnc(l));
          r = r.plus(await LinkDiag.tncPlatform(l, () => tncSupported, 'KISS'));
        }
      } catch (e) {
        r = r.plus(DiagItem(l.diagTitle, '$e', ok: false));
      }
      return r;
    });
  }

  void _testTx() {
    final l = AppLocalizations.of(context);
    final err = _vm.sendTestFrame();
    if (!mounted) return;
    final msg = err == null ? l.testTxSent : l.testTxFail(linkErrorText(l, err));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: err == null ? C.green : C.red,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final st = context.watch<LinkTestViewModel>().state;
    final children = _children(l, st);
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

  List<Widget> _children(AppLocalizations l, LinkTestState st) {
    final r = st.result;
    final isAudio = st.source == LinkTestSource.audio;
    return [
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
                  style: ts(11, c: r.ok ? C.green : C.red, w: FontWeight.w700),
                ),
              ]),
            ],
          ),
        )
      else
        SettingsHint(l.diagHint),
      if (isAudio) SettingsHint(l.audioLoopbackHint),
      Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
        child: Row(children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: st.running ? null : _run,
              icon: st.running
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow_rounded, size: 16),
              label: Text(
                st.running ? l.diagRunning : l.diagRun,
                style: ts(12, c: Colors.white, w: FontWeight.w600),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: C.cyan,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: st.connected ? _testTx : null,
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
        st.connected ? l.testTxDesc : l.testTxNeedsConnect,
        color: st.connected ? C.orange : C.grey,
        icon: Icons.warning_amber_rounded,
      ),
      SettingsHint(
        l.testTxHint,
        color: C.red,
        icon: Icons.campaign_rounded,
      ),
    ];
  }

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
