import 'package:flutter/material.dart';

import '../../widgets/hr_card.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/settings_widgets.dart';
import 'life_guard_page.dart';
import '../../../state.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

class HrDevicePage extends StatelessWidget {
  final AppState state;
  const HrDevicePage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.pageFill,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.ink, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(S.of(context).hrCardTitle, style: ts(16, w: FontWeight.w700)),
          centerTitle: true,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
        children: [
          SettingsSectionCard(
            title: S.of(context).hrCardTitle,
            subtitle: S.of(context).hrCardSubtitle,
            icon: Icons.favorite_rounded,
            color: C.red,
            children: [HrSettingsCard(state: state)],
          ),
          const SizedBox(height: 16),
          SettingsSectionCard(
            title: S.of(context).lifeGuard,
            subtitle: S.of(context).lifeGuardMovedHint,
            icon: Icons.health_and_safety_rounded,
            color: C.red,
            children: [
              SettingsNavRow(
                title: S.of(context).lifeGuard,
                subtitle: S.of(context).hrAlarmCardSub,
                icon: Icons.health_and_safety_rounded,
                color: C.red,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => LifeGuardPage(state: state)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
