import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/acn_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/acn_cards.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import '../backup/sync_cards.dart';
import 'acn_link_view_model.dart';

class AcnLinkPage extends StatelessWidget {
  const AcnLinkPage({super.key, this.viewModel});

  final AcnLinkViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<AcnLinkViewModel>.value(
        value: vm,
        child: const _AcnLinkView(),
      );
    }
    return ChangeNotifierProvider<AcnLinkViewModel>(
      create: (ctx) => AcnLinkViewModel(acn: ctx.read<AcnRepository>()),
      child: const _AcnLinkView(),
    );
  }
}

class _AcnLinkView extends StatefulWidget {
  const _AcnLinkView();

  @override
  State<_AcnLinkView> createState() => _AcnLinkViewState();
}

class _AcnLinkViewState extends State<_AcnLinkView> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<AcnLinkViewModel>().fetchAcnInfo());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cloudSyncOn = context.select<AcnLinkViewModel, bool>(
      (vm) => vm.state.cloudSyncOn,
    );
    return SettingsPageShell(
      title: s.acnCardTitle,
      subtitle: s.acnPageLead,
      icon: Icons.hub_rounded,
      color: C.purple,
      body: Column(children: [
        const AcnCards(full: true),
        if (cloudSyncOn) ...[
          const SizedBox(height: 16),
          const CloudSyncCards(),
        ],
        const SizedBox(height: 24),
      ]),
    );
  }
}
