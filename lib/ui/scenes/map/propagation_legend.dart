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

class PropagationLegend extends StatelessWidget {
  const PropagationLegend({
    super.key,
    required this.controller,
  });

  final PropagationController controller;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cfg = controller.config;
    final state = controller.state;
    final inspected = controller.inspectedPoint;
    final elevM = controller.effectiveStationElevationM;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (inspected != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _InspectionCard(
              readout: inspected,
              onClose: controller.clearInspection,
            ),
          ),
        MaterialSurface(
          radius: 12,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 184),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: C.surfaceFillStrong,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: C.border),
            ),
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
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        '${cfg.activeVhfBand.label} · ${cfg.radiusKm.round()}km · ${elevM.round()}m',
                        style: ts(10, c: C.slate),
                      ),
                    ),
                  if (state case PropagationReady(:final atmosphere, :final weatherWarning))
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
                  Text(
                    '${s.propLegendHfTitle} ${cfg.activeHfBand.label}',
                    style: ts(11, w: FontWeight.w600, c: C.ink),
                  ),
                  const SizedBox(height: 5),
                  _buildHfRows(s),
                ],
              ],
            ),
          ),
        ),
      ],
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
    return Row(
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
      ],
    );
  }

  List<Widget> _buildVhfRows(PropagationOverlayConfig cfg) {
    final tiers = PathLossColormap.legendTiers(
      mode: cfg.mode,
      rxTiers: cfg.rxTiers,
      palette: cfg.palette,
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
                  color: Color(tier.argb).withValues(alpha: cfg.opacity.clamp(0.35, 0.85)),
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(
                    color: Color(tier.argb),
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
    return Text(
      '$label k=${atmo.kFactor.toStringAsFixed(2)}',
      style: ts(11, w: FontWeight.w600, c: color),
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
          onTap: controller.forceRefresh,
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

  Widget _buildHfRows(S s) {
    final items = <(Color, String)>[
      (hfQualityColor(HfQuality.good), s.hfQGood),
      (hfQualityColor(HfQuality.fair), s.hfQFair),
      (hfQualityColor(HfQuality.poor), s.hfQPoor),
      (C.orange, s.propagationGrayline),
    ];
    return Wrap(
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
    );
  }
}

class _InspectionCard extends StatelessWidget {
  const _InspectionCard({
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
      child: Container(
        constraints: const BoxConstraints(maxWidth: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: C.surfaceFillStrong,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${readout.distanceKm.toStringAsFixed(1)} km  ${readout.bearingDeg.round()}°',
                    style: ts(11, w: FontWeight.w700, c: C.ink),
                  ),
                ),
                GestureDetector(
                  onTap: onClose,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: Center(
                      child: Icon(Icons.close_rounded, size: 15, color: C.slate),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${s.propInspectLoss} ${readout.pathLossDb.toStringAsFixed(1)} dB',
              style: ts(11, c: C.ink),
            ),
            Text(
              '${s.propInspectRx} ${readout.predictedRxDbm.toStringAsFixed(1)} dBm',
              style: ts(11, c: C.ink),
            ),
            Text(
              '${s.propInspectReqTx} $reqStr',
              style: ts(11, w: FontWeight.w600, c: C.blue),
            ),
          ],
        ),
      ),
    );
  }
}
