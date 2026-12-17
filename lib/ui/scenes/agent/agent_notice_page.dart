import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/gate_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import 'agent_notice_view_model.dart';

class AgentNoticePage extends StatelessWidget {
  final AgentNoticeViewModel? viewModel;

  const AgentNoticePage({
    super.key,
    this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<AgentNoticeViewModel>.value(
        value: vm,
        child: const _AgentNoticeView(),
      );
    }
    return ChangeNotifierProvider<AgentNoticeViewModel>(
      create: (ctx) => AgentNoticeViewModel(gate: ctx.read<GateRepository>()),
      child: const _AgentNoticeView(),
    );
  }
}

class _AgentNoticeView extends StatelessWidget {
  const _AgentNoticeView();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<AgentNoticeViewModel>();
    return Scaffold(
      backgroundColor: C.pageFill,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 8),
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
                          child: Icon(Icons.smart_toy_rounded,
                              size: 20, color: C.purple),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            s.agentNoticeTitle,
                            style: ts(16, w: FontWeight.w800, c: C.ink),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(s.agentNoticeBody, style: ts(13, c: C.slate, h: 1.7)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: vm.decline,
                      child: Text(s.agentNoticeDecline),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: vm.accept,
                      style: FilledButton.styleFrom(backgroundColor: C.purple),
                      child: Text(s.agentNoticeAccept),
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
}
