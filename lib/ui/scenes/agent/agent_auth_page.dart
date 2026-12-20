import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/sources/agent_allow_store.dart';
import '../../../domain/repositories/gate_repository.dart';
import '../../../domain/result.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import 'agent_auth_view_model.dart';

class AgentAuthPage extends StatelessWidget {
  final AgentAuthViewModel? viewModel;

  const AgentAuthPage({
    super.key,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<AgentAuthViewModel>.value(
        value: vm,
        child: const _AgentAuthView(),
      );
    }
    return ChangeNotifierProvider<AgentAuthViewModel>(
      create: (ctx) => AgentAuthViewModel(gate: ctx.read<GateRepository>()),
      child: const _AgentAuthView(),
    );
  }
}

class _AgentAuthView extends StatefulWidget {
  const _AgentAuthView();

  @override
  State<_AgentAuthView> createState() => _AgentAuthViewState();
}

class _AgentAuthViewState extends State<_AgentAuthView> {
  bool _opening = false;

  Future<void> _open(String url) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } on Object catch (error) {
      debugPrint('AgentAuthPage launchUrl failed: $error');
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _recheck() async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final vm = context.read<AgentAuthViewModel>();
    await vm.recheckCommand.execute();
    if (!mounted) return;
    final res = vm.recheckCommand.result;
    if (res is! Ok<bool>) return;
    final ok = res.value;
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok ? s.agentAuthGranted : s.agentAuthStillPending),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: ok ? C.green : C.ink,
      ),
    );
  }

  void _download() {
    _open(Uri.parse(AgentAllow.kBase).resolve(AgentAllow.kCommitmentZh).toString());
  }

  void _mailto() {
    final s = S.of(context);
    final call = context.read<AgentAuthViewModel>().state.myFullCall;
    final subject = Uri.encodeComponent('${s.agentAuthMailSubject} $call');
    final body = Uri.encodeComponent('${s.agentAuthMailBody}\n\n$call\n');
    _open('mailto:${AgentAllow.kApplyEmail}?subject=$subject&body=$body');
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<AgentAuthViewModel>();
    final state = context.watch<AgentAuthViewModel>().state;
    return Scaffold(
      backgroundColor: C.pageFill,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: C.purple.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(Icons.verified_user_rounded,
                                size: 20, color: C.purple),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(s.agentAuthTitle,
                                style: ts(16, w: FontWeight.w800, c: C.ink)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(s.agentAuthBody, style: ts(13, c: C.slate, h: 1.75)),
                      const SizedBox(height: 16),
                      _kv(s.agentAuthCallLabel, state.myFullCall),
                      const SizedBox(height: 18),
                      _step(
                        '1',
                        s.agentAuthStep1Title,
                        s.agentAuthStep1Desc,
                      ),
                      const SizedBox(height: 12),
                      _step(
                        '2',
                        s.agentAuthStep2Title,
                        '${s.agentAuthStep2Desc} ${AgentAllow.kApplyEmail}',
                      ),
                      const SizedBox(height: 12),
                      _step(
                        '3',
                        s.agentAuthStep3Title,
                        s.agentAuthStep3Desc,
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _opening ? null : _download,
                            icon: const Icon(Icons.description_outlined, size: 16),
                            label: Text(s.agentAuthDownload),
                          ),
                          OutlinedButton.icon(
                            onPressed: _opening ? null : _mailto,
                            icon: const Icon(Icons.mail_outline_rounded, size: 16),
                            label: Text(s.agentAuthEmail),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SelectableText(
                        '${s.agentAuthMailTo} ${AgentAllow.kApplyEmail}',
                        style: ts(12, c: C.ink, h: 1.6)
                            .copyWith(fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: vm.dismiss,
                      child: Text(s.agentAuthBack),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: C.purple),
                      onPressed: state.checking ? null : _recheck,
                      icon: state.checking
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(state.checking
                          ? s.agentAuthChecking
                          : s.agentAuthRecheck),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: ts(11, c: C.grey, w: FontWeight.w700)),
          const SizedBox(height: 3),
          SelectableText(v,
              style: ts(13, c: C.ink, h: 1.5)
                  .copyWith(fontFamily: 'monospace')),
        ],
      );

  Widget _step(String n, String title, String desc) => Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        decoration: BoxDecoration(
          color: C.surfaceFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.border, width: 0.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: C.purple.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Text(n,
                  style: ts(12, c: C.purple, w: FontWeight.w800)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: ts(13, c: C.ink, w: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(desc, style: ts(12, c: C.slate, h: 1.6)),
                ],
              ),
            ),
          ],
        ),
      );
}
