import 'package:flutter/material.dart';

import '../../../utils/features.dart';
import '../satellite/satellite_overlay_controller.dart';

import '../../widgets/settings_widgets.dart';
import 'package:provider/provider.dart';

import '../../../app/feature_actions.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/settings/app_mode.dart';
import '../../../domain/settings/mini_overlay_catalog.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

class FeaturePage extends StatelessWidget {
  const FeaturePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = context.read<FeatureSettingsRepository>();
    return SettingsStateBuilder(
      state: state,
      builder: (context) => SettingsPageShell(
        title: s.featureModeTitle,
        subtitle: s.featureModeDesc,
        icon: Icons.tune_rounded,
        color: C.slate,
        body: Column(
          children: [
            _modesCard(context, s, state),
            const SizedBox(height: 16),
            _miniCard(context, s, state),
            const SizedBox(height: 16),
            _modulesCard(s, state),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _modesCard(BuildContext context, S s, FeatureSettingsRepository state) {
    final modes = <(AppMode, String, String, IconData, Color)>[
      (
        AppMode.sheet,
        s.uiLayoutSheet,
        s.uiLayoutSheetDesc,
        Icons.map_rounded,
        C.blue,
      ),
      (
        AppMode.classic,
        s.uiLayoutClassic,
        s.uiLayoutClassicDesc,
        Icons.dashboard_rounded,
        C.slate,
      ),
      (
        AppMode.light,
        s.featureLight,
        s.featureLightDesc,
        Icons.explore_rounded,
        C.purple,
      ),
      (
        AppMode.lite,
        s.featureLite,
        s.featureLiteDesc,
        Icons.bolt_rounded,
        C.orange,
      ),
      (
        AppMode.satellite,
        s.satMode,
        s.satModeDesc,
        Icons.satellite_alt_rounded,
        C.indigo,
      ),
    ];
    final cur = state.appMode;
    return SettingsSectionCard(
      title: s.featureModes,
      icon: Icons.bolt_rounded,
      color: C.blue,
      children: [
        for (final (m, name, desc, icon, color) in modes)
          GestureDetector(
            onTap: () => state.setAppMode(m),
            behavior: HitTestBehavior.opaque,
            child: Container(
              margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: cur == m ? color.withValues(alpha: 0.10) : C.bgSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: cur == m ? color : C.border,
                  width: cur == m ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: cur == m ? color : C.grey),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: ts(12.5,
                              c: cur == m ? color : C.ink,
                              w: cur == m ? FontWeight.w700 : FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(desc, style: ts(10, c: C.grey, h: 1.3)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    cur == m
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 16,
                    color: cur == m ? color : C.greyLight,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _miniCard(BuildContext context, S s, FeatureSettingsRepository state) {
    return ListenableBuilder(
      listenable: SatOverlayController.instance,
      builder: (context, _) {
        final on = SatOverlayController.instance.enabled;
        return SettingsSectionCard(
          title: s.satMini,
          icon: Icons.picture_in_picture_alt_rounded,
          color: C.blue,
          children: [
            SettingsSwitch(
              s.satMini,
              value: on,
              color: C.blue,
              onChanged: (_) {
                toggleSatOverlay(context);
              },
            ),
            SettingsHint(s.satMiniTip),
            SettingsHint(s.miniShowItemsHint),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
              child: Text(s.miniShowItems, style: ts(11, c: C.grey)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final id in MiniOverlayCatalog.itemIds)
                    FilterChip2(
                      label: _miniItemLabel(s, id),
                      selected: state.miniHas(id),
                      color: C.blue,
                      onTap: () {
                        state.toggleMiniItem(id);
                        SatOverlayController.instance.refresh();
                      },
                    ),
                ],
              ),
            ),
            SettingsChoice<String>(
              s.miniStyle,
              value: state.miniStyle,
              options: MiniOverlayCatalog.styles,
              labelOf: (v) => switch (v) {
                'compact' => s.miniStyleCompact,
                'large' => s.miniStyleLarge,
                _ => s.miniStyleStandard,
              },
              onChanged: (v) {
                state.setMiniStyle(v);
                SatOverlayController.instance.refresh();
              },
            ),
          ],
        );
      },
    );
  }

  String _miniItemLabel(S s, String id) => switch (id) {
        'speed' => s.speed,
        'course' => s.course,
        'alt' => s.altitude,
        'grid' => s.grid,
        'batt' => s.phoneBattery,
        'hr' => s.hrCardTitle,
        'beaconIn' => s.miniBeaconCountdown,
        _ => id,
      };

  Widget _modulesCard(S s, FeatureSettingsRepository state) {
    final lite = state.liteMode || state.lightMode;
    Widget row(AppFeature f, String label) => SettingsSwitch(
          label,
          value: state.featureEnabled(f),
          enabled: !lite,
          onChanged: (v) => state.setFeature(f.id, v),
        );

    return SettingsSectionCard(
      title: s.featureModules,
      icon: Icons.widgets_rounded,
      color: C.purple,
      children: [
        SettingsSwitch(
          s.featureWeather,
          value: state.weatherEnabled,
          enabled: !lite,
          onChanged: state.setWeatherEnabled,
        ),
        row(AppFeature.rank, s.sportRank),
        row(AppFeature.honor, s.honorWall),
        row(AppFeature.sponsor, s.sponsorEntry),
        row(AppFeature.lifeGuard, s.lifeGuard),
        row(AppFeature.translate, s.featureTranslate),
        row(AppFeature.tracks, s.historyTracks),
        row(AppFeature.adif, s.exportAdif),
        row(AppFeature.cloudSync, s.syncTitle),
        if (lite)
          SettingsHint(
            state.lightMode ? s.featureLightBlocks : s.featureLiteBlocks,
          ),
      ],
    );
  }
}
