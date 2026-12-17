import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/acn_cards.dart';
import '../../widgets/settings_widgets.dart';
import '../backup/sync_cards.dart';
import '../../../domain/repositories/acn_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

class AcnLinkPage extends StatefulWidget {
  const AcnLinkPage({super.key});

  @override
  State<AcnLinkPage> createState() => _AcnLinkPageState();
}

class _AcnLinkPageState extends State<AcnLinkPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<AcnRepository>().fetchAcnInfo());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final st = context.read<AcnRepository>();
    return SettingsPageShell(
      title: s.acnCardTitle,
      subtitle: s.acnPageLead,
      icon: Icons.hub_rounded,
      color: C.purple,
      body: Column(children: [
        const AcnCards(full: true),
        if (st.cloudSyncOn) ...[
          const SizedBox(height: 16),
          const CloudSyncCards(),
        ],
        const SizedBox(height: 24),
      ]),
    );
  }
}
