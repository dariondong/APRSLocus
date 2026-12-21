import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/gate_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import 'data_notice_view_model.dart';

class DataNoticePage extends StatelessWidget {
  final DataNoticeViewModel? viewModel;
  final VoidCallback? onFinished;

  const DataNoticePage({
    super.key,
    this.viewModel,
    this.onFinished,
  });

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<DataNoticeViewModel>.value(
        value: vm,
        child: _DataNoticeView(onFinished: onFinished),
      );
    }
    return ChangeNotifierProvider<DataNoticeViewModel>(
      create: (ctx) => DataNoticeViewModel(gate: ctx.read<GateRepository>()),
      child: _DataNoticeView(onFinished: onFinished),
    );
  }
}

class _DataNoticeView extends StatelessWidget {
  const _DataNoticeView({this.onFinished});

  final VoidCallback? onFinished;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.read<DataNoticeViewModel>();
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
                            color: C.blue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(Icons.privacy_tip_rounded,
                              size: 20, color: C.blue),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            s.dataNoticeTitle,
                            style: ts(16, w: FontWeight.w800, c: C.ink),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(s.dataNoticeBody, style: ts(13, c: C.slate, h: 1.7)),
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
                      onPressed: () {
                        vm.decline();
                        onFinished?.call();
                      },
                      child: Text(s.dataNoticeDecline),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        vm.accept();
                        onFinished?.call();
                      },
                      style: FilledButton.styleFrom(backgroundColor: C.blue),
                      child: Text(s.dataNoticeAccept),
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
