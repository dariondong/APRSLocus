import 'package:flutter/material.dart';

import '../../widgets/common_widgets.dart';
import '../../../model/propagation_overlay_settings.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import 'propagation_controller.dart';

class PropagationDock extends StatelessWidget {
  const PropagationDock({
    super.key,
    required this.controller,
    required this.onOpenConfig,
  });

  final PropagationController controller;
  final VoidCallback onOpenConfig;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cfg = controller.config;
    final hour = controller.forecastHour;
    final localTime = controller.selectedTimeUtc.toLocal();
    final hh = localTime.hour.toString().padLeft(2, '0');
    final mm = localTime.minute.toString().padLeft(2, '0');
    final timeLabel = hour == 0 ? '$hh:$mm' : '+${hour}h $hh:$mm';

    return MaterialSurface(
      radius: 14,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: C.surfaceFillStrong,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: C.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        if (cfg.vhfEnabled) ...[
                          for (final band in PropagationBand.vhfUhfBands)
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: _PillButton(
                                label: band.label,
                                selected: cfg.activeVhfBand == band,
                                onTap: () => controller.updateConfig(
                                  cfg.copyWith(activeVhfBand: band),
                                ),
                              ),
                            ),
                        ],
                        if (cfg.hfEnabled) ...[
                          for (final band in PropagationBand.hfBands)
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: _PillButton(
                                label: band.label,
                                selected: cfg.activeHfBand == band,
                                onTap: () => controller.updateConfig(
                                  cfg.copyWith(activeHfBand: band),
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (cfg.vhfEnabled) ...[
                  const SizedBox(width: 6),
                  _ModeToggle(
                    mode: cfg.mode,
                    rxLabel: s.propModeRx,
                    txLabel: s.propModeTx,
                    onChanged: (next) => controller.updateConfig(
                      cfg.copyWith(mode: next),
                    ),
                  ),
                  const SizedBox(width: 4),
                  _IconAction(
                    icon: Icons.tune_rounded,
                    onTap: onOpenConfig,
                  ),
                ],
                _IconAction(
                  icon: Icons.close_rounded,
                  onTap: () => controller.updateConfig(
                    cfg.copyWith(vhfEnabled: false, hfEnabled: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                _IconAction(
                  icon: controller.playing
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  onTap: controller.togglePlayback,
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 6,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 14,
                      ),
                      activeTrackColor: C.blue,
                      inactiveTrackColor: C.borderStrong,
                      thumbColor: C.blue,
                    ),
                    child: Slider(
                      min: 0,
                      max: controller.maxForecastHour.toDouble(),
                      divisions: controller.maxForecastHour > 0
                          ? controller.maxForecastHour
                          : null,
                      value: hour.toDouble().clamp(
                            0,
                            controller.maxForecastHour.toDouble(),
                          ),
                      onChanged: (v) => controller.setForecastHour(v.round()),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 68),
                  child: Text(
                    timeLabel,
                    textAlign: TextAlign.right,
                    style: ts(11, w: FontWeight.w600, c: C.ink),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 34),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? C.blueBg : C.controlFill,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? C.blue : C.border,
          ),
        ),
        child: Text(
          label,
          style: ts(
            11,
            w: selected ? FontWeight.w700 : FontWeight.w500,
            c: selected ? C.blue : C.ink,
          ),
        ),
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({
    required this.mode,
    required this.rxLabel,
    required this.txLabel,
    required this.onChanged,
  });

  final PropagationMode mode;
  final String rxLabel;
  final String txLabel;
  final ValueChanged<PropagationMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: C.controlFill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: C.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _seg(rxLabel, mode == PropagationMode.rx, () => onChanged(PropagationMode.rx)),
          _seg(txLabel, mode == PropagationMode.tx, () => onChanged(PropagationMode.tx)),
        ],
      ),
    );
  }

  Widget _seg(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: active ? C.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: ts(
            11,
            w: FontWeight.w600,
            c: active ? C.white : C.ink,
          ),
        ),
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 38,
        height: 38,
        child: Center(
          child: Icon(icon, size: 18, color: C.ink),
        ),
      ),
    );
  }
}
