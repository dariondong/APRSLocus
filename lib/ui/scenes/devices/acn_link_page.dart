import 'dart:async';

import 'package:flutter/material.dart';

import '../../widgets/acn_cards.dart';
import '../../widgets/settings_widgets.dart';
import '../backup/sync_cards.dart';
import '../../../state.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

class AcnLinkPage extends StatefulWidget {
  final AppState state;
  const AcnLinkPage({super.key, required this.state});

  @override
  State<AcnLinkPage> createState() => _AcnLinkPageState();
}

class _AcnLinkPageState extends State<AcnLinkPage> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.state.fetchAcnInfo());
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SettingsPageShell(
      title: s.acnCardTitle,
      subtitle: s.acnPageLead,
      icon: Icons.hub_rounded,
      color: C.purple,
      body: Column(children: [
        AcnCards(state: widget.state, full: true),
        if (widget.state.cloudSyncOn) ...[
          const SizedBox(height: 16),
          CloudSyncCards(state: widget.state),
        ],
        const SizedBox(height: 24),
      ]),
    );
  }
}
