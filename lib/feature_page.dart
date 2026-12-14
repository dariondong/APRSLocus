import 'package:flutter/material.dart';

import 'features.dart';
import 'sat_overlay.dart';
import 'settings_widgets.dart';
import 'state.dart';
import 'theme.dart';
import 'widgets.dart';

class FeaturePage extends StatelessWidget {
  final AppState state;
  const FeaturePage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SettingsStateBuilder(
      state: state,
      builder: (context) => SettingsPageShell(
        title: s.featureModeTitle,
        subtitle: s.featureModeDesc,
        icon: Icons.tune_rounded,
        color: C.slate,
        body: Column(
          children: [
            _modesCard(context, s),
            const SizedBox(height: 16),
            _miniCard(context, s),
            const SizedBox(height: 16),
            _modulesCard(s),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _modesCard(BuildContext context, S s) {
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

  /// 小窗不依赖卫星模式：1.0 / 2.0 / 精简下也能开，
  /// 没选卫星时显示本机链路/呼号，选了卫星就显示过境信息。
  Widget _miniCard(BuildContext context, S s) {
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
                SatOverlayController.instance.toggle(context, state);
              },
            ),
            SettingsHint(s.satMiniTip),
            // ── 小窗显示内容：勾选要显示哪些读数（默认速度 + 发射倒计时）──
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
                  for (final id in AppState.kMiniItemIds)
                    FilterChip2(
                      label: _miniItemLabel(s, id),
                      selected: state.miniHas(id),
                      color: C.blue,
                      onTap: () {
                        state.toggleMiniItem(id);
                        // 立刻推一帧，不用等下一秒的 tick
                        SatOverlayController.instance.refresh();
                      },
                    ),
                ],
              ),
            ),
            // ── 小窗样式：标准 / 紧凑 / 大号（原生按档改字号与宽度）──
            SettingsChoice<String>(
              s.miniStyle,
              value: state.miniStyle,
              options: AppState.kMiniStyles,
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

  /// 小窗可选读数 id → 当前语言的名字（开关/标签都用它）。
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

  Widget _modulesCard(S s) {
    // 精简 / 轻便模式下模块一律不显示在界面上，开关也就该置灰 —— 留着能点
    // 会让人以为「点了就回来了」，而下一次冷启动它还是灰的。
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
        // 天气不是一个独立页面，而是顶栏与外壳上的一条读数，开关一直挂在
        // 显示设置里 —— 这里只是把它摆到同一张单子上，写的是同一个状态。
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
