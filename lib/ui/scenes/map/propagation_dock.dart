import 'package:flutter/material.dart';

import '../../../model/propagation_overlay_settings.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import 'propagation_controller.dart';

class PropagationDock extends StatefulWidget {
  const PropagationDock({
    super.key,
    required this.controller,
    required this.onOpenConfig,
  });

  final PropagationController controller;
  final VoidCallback onOpenConfig;

  @override
  State<PropagationDock> createState() => _PropagationDockState();
}

class _PropagationDockState extends State<PropagationDock> {
  bool _bandPickerOpen = false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final ctrl = widget.controller;
    final cfg = ctrl.config;
    final hour = ctrl.forecastHour;
    final localTime = ctrl.selectedTimeUtc.toLocal();
    final hh = localTime.hour.toString().padLeft(2, '0');
    final mm = localTime.minute.toString().padLeft(2, '0');
    final fullTimeLabel = hour == 0 ? '$hh:$mm' : '+${hour}h $hh:$mm';
    final shortTimeLabel = hour == 0 ? '$hh:$mm' : '+${hour}h';

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;
        return MaterialSurface(
          radius: 14,
          blurSigma: C.chipBlur,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 10,
              vertical: compact ? 5 : 6,
            ),
            decoration: BoxDecoration(
              color: C.chipFill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: C.border),
              boxShadow: elev1(),
            ),
            child: compact
                ? _buildCompact(context, s, ctrl, cfg, hour, shortTimeLabel)
                : _buildWide(context, s, ctrl, cfg, hour, fullTimeLabel),
          ),
        );
      },
    );
  }

  Widget _buildCompact(
    BuildContext context,
    S s,
    PropagationController ctrl,
    PropagationOverlayConfig cfg,
    int hour,
    String timeLabel,
  ) {
    final modeLabel =
        cfg.mode == PropagationMode.rx ? s.propModeRx : s.propModeTx;
    final summary = cfg.vhfEnabled && cfg.hfEnabled
        ? '${cfg.activeVhfBand.label} / ${cfg.activeHfBand.label}'
        : cfg.vhfEnabled
            ? '${cfg.activeVhfBand.label} $modeLabel'
            : cfg.activeHfBand.label;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSize(
          duration: (C.perfMode || MediaQuery.disableAnimationsOf(context))
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.bottomCenter,
          child: _bandPickerOpen
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildBandStrip(ctrl, cfg),
                      if (cfg.vhfEnabled) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: _ModeToggle(
                                mode: cfg.mode,
                                rxLabel: s.propModeRx,
                                txLabel: s.propModeTx,
                                expand: true,
                                onChanged: (next) => ctrl.updateConfig(
                                  cfg.copyWith(mode: next),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Row(
          children: [
            _SummaryPill(
              label: summary,
              expanded: _bandPickerOpen,
              onTap: () => setState(() => _bandPickerOpen = !_bandPickerOpen),
            ),
            const SizedBox(width: 2),
            _IconAction(
              icon: ctrl.playing
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              onTap: ctrl.togglePlayback,
            ),
            Expanded(
              child: _buildSlider(context, ctrl, hour, compact: true),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 38),
              child: Text(
                timeLabel,
                textAlign: TextAlign.right,
                style: ts(11, w: FontWeight.w600, c: C.ink),
              ),
            ),
            if (cfg.vhfEnabled)
              _IconAction(
                icon: Icons.tune_rounded,
                onTap: widget.onOpenConfig,
              ),
            _IconAction(
              icon: Icons.close_rounded,
              onTap: () => ctrl.updateConfig(
                cfg.copyWith(vhfEnabled: false, hfEnabled: false),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWide(
    BuildContext context,
    S s,
    PropagationController ctrl,
    PropagationOverlayConfig cfg,
    int hour,
    String timeLabel,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: _buildBandStrip(ctrl, cfg)),
            if (cfg.vhfEnabled) ...[
              const SizedBox(width: 6),
              _ModeToggle(
                mode: cfg.mode,
                rxLabel: s.propModeRx,
                txLabel: s.propModeTx,
                onChanged: (next) => ctrl.updateConfig(
                  cfg.copyWith(mode: next),
                ),
              ),
              const SizedBox(width: 4),
              _IconAction(
                icon: Icons.tune_rounded,
                onTap: widget.onOpenConfig,
              ),
            ],
            _IconAction(
              icon: Icons.close_rounded,
              onTap: () => ctrl.updateConfig(
                cfg.copyWith(vhfEnabled: false, hfEnabled: false),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            _IconAction(
              icon: ctrl.playing
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              onTap: ctrl.togglePlayback,
            ),
            Expanded(
              child: _buildSlider(context, ctrl, hour, compact: false),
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
    );
  }

  Widget _buildBandStrip(
    PropagationController ctrl,
    PropagationOverlayConfig cfg,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          if (cfg.vhfEnabled) ...[
            for (final band in PropagationBand.vhfUhfBands)
              Padding(
                padding: const EdgeInsets.only(right: 5),
                child: _PillButton(
                  label: band.label,
                  selected: cfg.activeVhfBand == band,
                  onTap: () => ctrl.updateConfig(
                    cfg.copyWith(activeVhfBand: band),
                  ),
                ),
              ),
          ],
          if (cfg.hfEnabled) ...[
            for (final band in PropagationBand.hfBands)
              Padding(
                padding: const EdgeInsets.only(right: 5),
                child: _PillButton(
                  label: band.label,
                  selected: cfg.activeHfBand == band,
                  onTap: () => ctrl.updateConfig(
                    cfg.copyWith(activeHfBand: band),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildSlider(
    BuildContext context,
    PropagationController ctrl,
    int hour, {
    required bool compact,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) {},
      child: SizedBox(
        height: compact ? 36 : 40,
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(
              enabledThumbRadius: 6,
            ),
            overlayShape: RoundSliderOverlayShape(
              overlayRadius: compact ? 12 : 14,
            ),
            activeTrackColor: C.blue,
            inactiveTrackColor: C.borderStrong,
            thumbColor: C.blue,
          ),
          child: Slider(
            min: 0,
            max: ctrl.maxForecastHour.toDouble(),
            divisions: ctrl.maxForecastHour > 0 ? ctrl.maxForecastHour : null,
            value: hour.toDouble().clamp(0, ctrl.maxForecastHour.toDouble()),
            onChanged: (v) => ctrl.setForecastHour(v.round()),
          ),
        ),
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.label,
    required this.expanded,
    required this.onTap,
  });

  final String label;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduce = C.perfMode || MediaQuery.disableAnimationsOf(context);
    final dur = reduce ? Duration.zero : const Duration(milliseconds: 120);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: dur,
        curve: Curves.easeOut,
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: expanded ? C.blueBg : C.controlFill,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: expanded ? C.blue : C.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: ts(
                11,
                w: FontWeight.w700,
                c: expanded ? C.blue : C.ink,
              ),
            ),
            const SizedBox(width: 2),
            AnimatedRotation(
              turns: expanded ? 0.5 : 0.0,
              duration:
                  reduce ? Duration.zero : const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              child: Icon(
                Icons.keyboard_arrow_up_rounded,
                size: 15,
                color: expanded ? C.blue : C.slate,
              ),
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
    final dur = (C.perfMode || MediaQuery.disableAnimationsOf(context))
        ? Duration.zero
        : const Duration(milliseconds: 120);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: dur,
        curve: Curves.easeOut,
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? C.blueBg : C.controlFill,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? C.blue : C.border,
          ),
        ),
        alignment: Alignment.center,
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
    this.expand = false,
  });

  final PropagationMode mode;
  final String rxLabel;
  final String txLabel;
  final ValueChanged<PropagationMode> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final dur = (C.perfMode || MediaQuery.disableAnimationsOf(context))
        ? Duration.zero
        : const Duration(milliseconds: 160);
    final rxSeg = _seg(
      rxLabel,
      mode == PropagationMode.rx,
      dur,
      () => onChanged(PropagationMode.rx),
    );
    final txSeg = _seg(
      txLabel,
      mode == PropagationMode.tx,
      dur,
      () => onChanged(PropagationMode.tx),
    );
    final inner = Stack(
      children: [
        Positioned.fill(
          child: AnimatedAlign(
            alignment: mode == PropagationMode.rx
                ? Alignment.centerLeft
                : Alignment.centerRight,
            duration: dur,
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: C.blue,
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(child: rxSeg),
            Expanded(child: txSeg),
          ],
        ),
      ],
    );
    return Container(
      decoration: BoxDecoration(
        color: C.controlFill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: C.border),
      ),
      child: expand ? inner : IntrinsicWidth(child: inner),
    );
  }

  Widget _seg(
    String label,
    bool active,
    Duration dur,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        constraints: const BoxConstraints(minHeight: 34),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        alignment: Alignment.center,
        child: AnimatedDefaultTextStyle(
          duration: dur,
          curve: Curves.easeOut,
          style: ts(
            11,
            w: FontWeight.w600,
            c: active ? C.white : C.ink,
          ),
          child: Text(label),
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
