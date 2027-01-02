import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/radio/path_loss_colormap.dart';
import '../../../domain/radio/path_loss_grid.dart';
import '../../../model/hf_state.dart';
import '../../../model/propagation_overlay_settings.dart';
import '../../presentation/hf_presentation.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import 'propagation_controller.dart';

class PropagationLegend extends StatefulWidget {
  const PropagationLegend({
    super.key,
    required this.controller,
    this.compact = false,
    this.maxHeight = 260.0,
  });

  final PropagationController controller;
  final bool compact;
  final double maxHeight;

  @override
  State<PropagationLegend> createState() => _PropagationLegendState();
}

class _PropagationLegendState extends State<PropagationLegend> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = !widget.compact;
  }

  @override
  void didUpdateWidget(covariant PropagationLegend oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.compact != widget.compact) {
      _expanded = !widget.compact;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final ctrl = widget.controller;
    final cfg = ctrl.config;
    final state = ctrl.state;
    final elevM = ctrl.effectiveStationElevationM;
    final reduce = C.perfMode || MediaQuery.disableAnimationsOf(context);
    final collapsed = widget.compact && !_expanded;

    return AnimatedSize(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomRight,
      child: AnimatedSwitcher(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 130),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: collapsed
            ? KeyedSubtree(
                key: const ValueKey('collapsed'),
                child: _buildCollapsedPill(s, cfg, state),
              )
            : KeyedSubtree(
                key: const ValueKey('expanded'),
                child: _buildExpandedCard(context, s, ctrl, cfg, state, elevM),
              ),
      ),
    );
  }

  Widget _buildExpandedCard(
    BuildContext context,
    S s,
    PropagationController ctrl,
    PropagationOverlayConfig cfg,
    PropagationState state,
    double? elevM,
  ) {
    return MaterialSurface(
      radius: 12,
      blurSigma: C.chipBlur,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: cfg.hfEnabled ? 216 : 196,
          maxHeight: math.max(96.0, widget.maxHeight),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: C.chipFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.border),
          boxShadow: elev1(),
        ),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (cfg.vhfEnabled) ...[
                _buildVhfHeader(s, cfg, state),
                const SizedBox(height: 6),
                ..._buildVhfRows(cfg),
                if (elevM != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(height: 1, color: C.border),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 10,
                          runSpacing: 2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              cfg.activeVhfBand.label,
                              style: ts(11, w: FontWeight.w700, c: C.ink),
                            ),
                            Text(
                              '${cfg.radiusKm.round()} km',
                              style: ts(10, c: C.slate),
                            ),
                            Text(
                              '${elevM.round()} m',
                              style: ts(10, c: C.slate),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                if (state
                    case PropagationReady(
                      :final atmosphere,
                      :final weatherWarning,
                    ))
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: _buildAtmoLine(s, atmosphere, weatherWarning),
                  ),
                if (state case PropagationError(:final kind, :final detail))
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: _buildErrorLine(s, kind, detail),
                  ),
              ],
              if (cfg.vhfEnabled && cfg.hfEnabled)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Divider(height: 1, color: C.border),
                ),
              if (cfg.hfEnabled) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${s.propLegendHfTitle} ${cfg.activeHfBand.label}',
                        style: ts(11, w: FontWeight.w600, c: C.ink),
                      ),
                    ),
                    if (!cfg.vhfEnabled && widget.compact)
                      _collapseIcon(),
                  ],
                ),
                const SizedBox(height: 5),
                _buildHfRows(context, s, ctrl, cfg),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCollapsedPill(
    S s,
    PropagationOverlayConfig cfg,
    PropagationState state,
  ) {
    final tiers = cfg.vhfEnabled
        ? PathLossColormap.legendTiers(
            mode: cfg.mode,
            rxTiers: cfg.rxTiers,
            theme: widget.controller.activeVisualTheme,
          )
        : const <LegendTier>[];

    final hasError = state is PropagationError;
    final String primaryText;
    String? secondaryText;
    if (hasError) {
      primaryText = state.kind == PropagationErrorKind.demOfflineMiss
          ? s.propErrDemOffline
          : s.propErrDemLoad;
    } else if (cfg.vhfEnabled) {
      primaryText = '${cfg.radiusKm.round()} km';
      secondaryText = switch (state) {
        PropagationReady(:final atmosphere, :final weatherWarning)
            when weatherWarning == null =>
          'k ${atmosphere.kFactor.toStringAsFixed(2)}',
        _ => null,
      };
    } else {
      primaryText = s.propLegendHfTitle;
      secondaryText = cfg.activeHfBand.label;
    }

    return GestureDetector(
      onTap: () => setState(() => _expanded = true),
      behavior: HitTestBehavior.opaque,
      child: MaterialSurface(
        radius: 10,
        blurSigma: C.chipBlur,
        child: Container(
          constraints: const BoxConstraints(minHeight: 32, maxWidth: 240),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          decoration: BoxDecoration(
            color: C.chipFill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: hasError ? C.red : C.border),
            boxShadow: elev1(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state is PropagationLoading) ...[
                SizedBox(
                  width: 11,
                  height: 11,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: C.blue,
                  ),
                ),
                const SizedBox(width: 6),
              ] else if (tiers.isNotEmpty) ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < tiers.length; i++)
                      Container(
                        width: 8,
                        height: 8,
                        margin: EdgeInsets.only(right: i == tiers.length - 1 ? 0 : 1.5),
                        decoration: BoxDecoration(
                          color: Color(tiers[i].argb).withValues(
                            alpha: (tiers[i].fillAlpha * 2.2).clamp(0.18, 0.85),
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  primaryText,
                  style: ts(
                    11,
                    w: FontWeight.w700,
                    c: hasError ? C.red : C.ink,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (secondaryText != null) ...[
                const SizedBox(width: 8),
                Text(
                  secondaryText,
                  style: ts(11, w: FontWeight.w500, c: C.slate),
                ),
              ],
              if (hasError) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: widget.controller.forceRefresh,
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    s.propRetry,
                    style: ts(11, w: FontWeight.w700, c: C.blue),
                  ),
                ),
              ] else ...[
                const SizedBox(width: 2),
                Icon(Icons.unfold_more_rounded, size: 14, color: C.slate),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _collapseIcon() {
    return GestureDetector(
      onTap: () => setState(() => _expanded = false),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Icon(Icons.unfold_less_rounded, size: 15, color: C.slate),
      ),
    );
  }

  Widget _buildVhfHeader(
    S s,
    PropagationOverlayConfig cfg,
    PropagationState state,
  ) {
    final title = cfg.mode == PropagationMode.rx
        ? s.propLegendRxTitle
        : s.propLegendTxTitle;
    return GestureDetector(
      onTap: widget.compact ? () => setState(() => _expanded = false) : null,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: ts(11, w: FontWeight.w600, c: C.ink),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (state is PropagationLoading)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: SizedBox(
                width: 11,
                height: 11,
                child: CircularProgressIndicator(
                  strokeWidth: 1.8,
                  color: C.blue,
                ),
              ),
            ),
          if (widget.compact) _collapseIcon(),
        ],
      ),
    );
  }

  List<Widget> _buildVhfRows(PropagationOverlayConfig cfg) {
    final tiers = PathLossColormap.legendTiers(
      mode: cfg.mode,
      rxTiers: cfg.rxTiers,
      theme: widget.controller.activeVisualTheme,
    );
    return [
      for (final tier in tiers)
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Color(tier.argb).withValues(
                    alpha: (tier.fillAlpha * 2.2).clamp(0.18, 0.85),
                  ),
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(
                    color: Color(tier.strokeArgb),
                    width: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                tier.label,
                style: ts(11, c: C.ink),
              ),
            ],
          ),
        ),
    ];
  }

  Widget _buildAtmoLine(
    S s,
    AtmosphereProfile atmo,
    String? weatherWarning,
  ) {
    if (weatherWarning != null) {
      return Text(
        s.propWeatherStdHint,
        style: ts(11, c: C.slate),
      );
    }
    final label = switch (atmo.condition) {
      TropoCondition.subRefraction => s.propTropoSub,
      TropoCondition.standard => s.propTropoStd,
      TropoCondition.superRefraction => s.propTropoSuper,
      TropoCondition.ductingLikely => s.propTropoDuct,
    };
    final color = switch (atmo.condition) {
      TropoCondition.ductingLikely => C.orange,
      TropoCondition.superRefraction => C.blue,
      TropoCondition.standard => C.slate,
      TropoCondition.subRefraction => C.slate,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: ts(10, c: C.slate)),
        const SizedBox(width: 6),
        Text(
          'k ${atmo.kFactor.toStringAsFixed(2)}',
          style: ts(11, w: FontWeight.w600, c: color),
        ),
      ],
    );
  }

  Widget _buildErrorLine(S s, PropagationErrorKind kind, String detail) {
    final base = kind == PropagationErrorKind.demOfflineMiss
        ? s.propErrDemOffline
        : s.propErrDemLoad;
    final msg = detail.isNotEmpty && kind == PropagationErrorKind.demHttpError
        ? '$base ($detail)'
        : base;
    return Row(
      children: [
        Expanded(
          child: Text(
            msg,
            style: ts(11, w: FontWeight.w600, c: C.red),
          ),
        ),
        GestureDetector(
          onTap: widget.controller.forceRefresh,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Text(
              s.propRetry,
              style: ts(11, w: FontWeight.w600, c: C.blue),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHfRows(
    BuildContext context,
    S s,
    PropagationController ctrl,
    PropagationOverlayConfig cfg,
  ) {
    final hf = ctrl.hfNow;
    final items = <(Color, String)>[
      (hfQualityColor(HfQuality.good), s.hfQGood),
      (hfQualityColor(HfQuality.fair), s.hfQFair),
      (hfQualityColor(HfQuality.poor), s.hfQPoor),
      (C.orange, s.propagationGrayline),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                child: Text(s.hfBand, style: ts(10, c: C.slate)),
              ),
              Expanded(
                child: Text(s.hfDay, style: ts(10, c: C.slate)),
              ),
              Expanded(
                child: Text(s.hfNight, style: ts(10, c: C.slate)),
              ),
            ],
          ),
        ),
        for (final band in PropagationBand.hfBands)
          _buildHfBandRow(
            context,
            s,
            ctrl,
            cfg,
            band,
            hf?.band(band.forecastBandName),
          ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (color, label) in items)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: color, width: 1),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(label, style: ts(11, c: C.ink)),
                ],
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildHfBandRow(
    BuildContext context,
    S s,
    PropagationController ctrl,
    PropagationOverlayConfig cfg,
    PropagationBand band,
    HfBand? data,
  ) {
    final active = cfg.activeHfBand == band;
    final dayQ = hfQualityOf(data?.day ?? '');
    final nightQ = hfQualityOf(data?.night ?? '');
    final reduce = C.perfMode || MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      onTap: () => ctrl.updateConfig(cfg.copyWith(activeHfBand: band)),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        decoration: BoxDecoration(
          color: active ? C.blueBg : Colors.transparent,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 34,
              child: Text(
                band.label,
                style: ts(
                  11,
                  w: active ? FontWeight.w700 : FontWeight.w600,
                  c: active ? C.blue : C.ink,
                ),
              ),
            ),
            Expanded(child: _hfQualityCell(dayQ, s)),
            Expanded(child: _hfQualityCell(nightQ, s)),
          ],
        ),
      ),
    );
  }

  Widget _hfQualityCell(HfQuality q, S s) {
    final color = hfQualityColor(q);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            hfQualityLabel(q, s),
            style: ts(10, w: FontWeight.w600, c: C.ink),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class PropagationInspectStrip extends StatelessWidget {
  const PropagationInspectStrip({
    super.key,
    required this.readout,
    required this.onClose,
  });

  final PointPropagationReadout readout;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final reqStr = readout.requiredRemoteWatts >= 1000
        ? '>1 kW'
        : readout.requiredRemoteWatts >= 10
            ? '${readout.requiredRemoteWatts.round()} W'
            : '${readout.requiredRemoteWatts.toStringAsFixed(1)} W';

    return MaterialSurface(
      radius: 12,
      blurSigma: C.chipBlur,
      child: Container(
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.only(left: 12, right: 2, top: 6, bottom: 6),
        decoration: BoxDecoration(
          color: C.chipFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.border),
          boxShadow: elev1(),
        ),
        child: Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _metricCell(
                      s.distance,
                      '${readout.distanceKm.toStringAsFixed(1)} km ${readout.bearingDeg.round()}°',
                    ),
                    _hairline(),
                    _metricCell(
                      s.propInspectLoss,
                      '${readout.pathLossDb.toStringAsFixed(1)} dB',
                    ),
                    _hairline(),
                    _metricCell(
                      s.propInspectRx,
                      '${readout.predictedRxDbm.toStringAsFixed(1)} dBm',
                    ),
                    _hairline(),
                    _metricCell(
                      s.propInspectReqTx,
                      reqStr,
                      valueColor: C.blue,
                    ),
                  ],
                ),
              ),
            ),
            GestureDetector(
              onTap: onClose,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 38,
                height: 38,
                child: Center(
                  child: Icon(Icons.close_rounded, size: 16, color: C.slate),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricCell(String label, String value, {Color? valueColor}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: ts(9.5, c: C.slate)),
        const SizedBox(height: 1),
        Text(
          value,
          style: ts(
            12,
            w: FontWeight.w700,
            c: valueColor ?? C.ink,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }

  Widget _hairline() => Container(
        width: 1,
        height: 24,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        color: C.border,
      );
}
