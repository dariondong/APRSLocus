import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/radio/path_loss_colormap.dart';
import '../../widgets/common_widgets.dart';
import '../../../model/propagation_overlay_settings.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import 'propagation_controller.dart';

class PropagationConfigSheet extends StatefulWidget {
  const PropagationConfigSheet({
    super.key,
    required this.controller,
  });

  final PropagationController controller;

  @override
  State<PropagationConfigSheet> createState() => _PropagationConfigSheetState();
}

class _PropagationConfigSheetState extends State<PropagationConfigSheet> {
  static const List<double> _powerPresetsW = [1.0, 5.0, 25.0, 50.0];
  static const List<double> _radiusPresetsKm = [30.0, 60.0, 120.0, 200.0];

  bool _powerInDbm = false;
  late TextEditingController _powerCtrl;
  late TextEditingController _freqCtrl;
  late TextEditingController _txHeightCtrl;
  late TextEditingController _rxHeightCtrl;
  late TextEditingController _txGainCtrl;
  late TextEditingController _rxGainCtrl;
  late TextEditingController _cableLossCtrl;
  late TextEditingController _rxSensCtrl;
  late List<TextEditingController> _tierCtrls;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _powerCtrl = TextEditingController();
    _freqCtrl = TextEditingController();
    _txHeightCtrl = TextEditingController();
    _rxHeightCtrl = TextEditingController();
    _txGainCtrl = TextEditingController();
    _rxGainCtrl = TextEditingController();
    _cableLossCtrl = TextEditingController();
    _rxSensCtrl = TextEditingController();
    _tierCtrls = [];
    _syncFieldsFromConfig(widget.controller.config);
  }

  void _syncFieldsFromConfig(PropagationOverlayConfig cfg) {
    final rf = cfg.activeBandConfig;
    _powerCtrl.text = _powerInDbm
        ? rf.txPowerDbm.toStringAsFixed(1)
        : _fmtNum(rf.txPowerWatts);
    _freqCtrl.text = rf.freqMhz.toStringAsFixed(2);
    _txHeightCtrl.text = _fmtNum(rf.txHeightM);
    _rxHeightCtrl.text = _fmtNum(rf.rxHeightM);
    _txGainCtrl.text = _fmtNum(rf.txGainDbi);
    _rxGainCtrl.text = _fmtNum(rf.rxGainDbi);
    _cableLossCtrl.text = _fmtNum(rf.cableLossDb);
    _rxSensCtrl.text = _fmtNum(rf.rxSensitivityDbm);
    for (final c in _tierCtrls) {
      c.dispose();
    }
    _tierCtrls = [
      for (final tier in cfg.rxTiers)
        TextEditingController(text: _fmtNum(tier.maxWatts)),
    ];
  }

  static String _fmtNum(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  @override
  void dispose() {
    _powerCtrl.dispose();
    _freqCtrl.dispose();
    _txHeightCtrl.dispose();
    _rxHeightCtrl.dispose();
    _txGainCtrl.dispose();
    _rxGainCtrl.dispose();
    _cableLossCtrl.dispose();
    _rxSensCtrl.dispose();
    for (final c in _tierCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _togglePowerUnit(bool toDbm, S s) {
    if (_powerInDbm == toDbm) return;
    final parsed = double.tryParse(_powerCtrl.text.trim());
    if (parsed == null || !parsed.isFinite || (toDbm && parsed <= 0)) {
      setState(() => _validationError = s.propInvalidRange);
      return;
    }
    setState(() {
      _validationError = null;
      _powerInDbm = toDbm;
      if (toDbm) {
        final dbm = 30.0 + 10.0 * (math.log(parsed) / math.ln10);
        _powerCtrl.text = dbm.toStringAsFixed(1);
      } else {
        final watts = math.pow(10.0, (parsed - 30.0) / 10.0).toDouble();
        _powerCtrl.text = _fmtNum(watts);
      }
    });
  }

  void _applyPresetPower(double watts) {
    setState(() {
      _validationError = null;
      _powerCtrl.text = _powerInDbm
          ? (30.0 + 10.0 * (math.log(watts) / math.ln10)).toStringAsFixed(1)
          : _fmtNum(watts);
    });
    final cfg = widget.controller.config;
    widget.controller.updateConfig(
      cfg.withActiveBandConfig(
        cfg.activeBandConfig.copyWith(txPowerWatts: watts),
      ),
    );
  }

  void _applyNumericChanges(S s) {
    final cfg = widget.controller.config;
    final rawPower = double.tryParse(_powerCtrl.text.trim());
    final freq = double.tryParse(_freqCtrl.text.trim());
    final txH = double.tryParse(_txHeightCtrl.text.trim());
    final rxH = double.tryParse(_rxHeightCtrl.text.trim());
    final txG = double.tryParse(_txGainCtrl.text.trim());
    final rxG = double.tryParse(_rxGainCtrl.text.trim());
    final loss = double.tryParse(_cableLossCtrl.text.trim());
    final sens = double.tryParse(_rxSensCtrl.text.trim());

    if (rawPower == null ||
        freq == null ||
        txH == null ||
        rxH == null ||
        txG == null ||
        rxG == null ||
        loss == null ||
        sens == null) {
      setState(() => _validationError = s.propInvalidRange);
      return;
    }

    final watts = _powerInDbm
        ? math.pow(10.0, (rawPower - 30.0) / 10.0).toDouble()
        : rawPower;

    final nextTiers = <RxPowerTier>[];
    for (final c in _tierCtrls) {
      final w = double.tryParse(c.text.trim());
      if (w == null || !w.isFinite || w <= 0) {
        setState(() => _validationError = s.propInvalidTiers);
        return;
      }
      if (nextTiers.isNotEmpty && w <= nextTiers.last.maxWatts) {
        setState(() => _validationError = s.propInvalidTiers);
        return;
      }
      nextTiers.add(RxPowerTier(maxWatts: w));
    }

    if (watts <= 0 ||
        watts > 2000.0 ||
        freq < 30.0 ||
        freq > 6000.0 ||
        txH < 1.0 ||
        txH > 3000.0 ||
        rxH < 1.0 ||
        rxH > 3000.0 ||
        txG < -10.0 ||
        txG > 40.0 ||
        rxG < -10.0 ||
        rxG > 40.0 ||
        loss < 0.0 ||
        loss > 30.0 ||
        sens < -150.0 ||
        sens > -50.0) {
      setState(() => _validationError = s.propInvalidRange);
      return;
    }

    setState(() => _validationError = null);
    final updatedRf = cfg.activeBandConfig.copyWith(
      freqMhz: freq,
      txPowerWatts: watts,
      txHeightM: txH,
      rxHeightM: rxH,
      txGainDbi: txG,
      rxGainDbi: rxG,
      cableLossDb: loss,
      rxSensitivityDbm: sens,
    );
    widget.controller.updateConfig(
      cfg.withActiveBandConfig(updatedRf).copyWith(rxTiers: nextTiers),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final cfg = widget.controller.config;
        final rf = cfg.activeBandConfig;
        final rxSwatches = PathLossColormap.legendTiers(
          mode: PropagationMode.rx,
          rxTiers: cfg.rxTiers,
          palette: cfg.palette,
        );
        final bottomInset = MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom;

        return MaterialSurface(
          radius: 18,
          topOnly: true,
          child: Container(
            decoration: BoxDecoration(
              color: C.sheetFill,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              border: Border(top: BorderSide(color: C.border)),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.propConfigTitle,
                          style: ts(15, w: FontWeight.w700, c: C.ink),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final preset = BandRfConfig.preset(cfg.activeVhfBand);
                          final next = cfg
                              .withActiveBandConfig(preset)
                              .copyWith(
                                rxTiers:
                                    PropagationOverlayConfig.defaultRxTiers(),
                              );
                          widget.controller.updateConfig(next);
                          setState(() {
                            _validationError = null;
                            _syncFieldsFromConfig(next);
                          });
                        },
                        child: Text(
                          s.propResetDefaults,
                          style: ts(12, w: FontWeight.w600, c: C.slate),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: C.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final band in PropagationBand.vhfUhfBands)
                            _ChoiceChip(
                              label: band.label,
                              selected: cfg.activeVhfBand == band,
                              onTap: () {
                                final next = cfg.copyWith(activeVhfBand: band);
                                widget.controller.updateConfig(next);
                                setState(() {
                                  _validationError = null;
                                  _syncFieldsFromConfig(next);
                                });
                              },
                            ),
                        ],
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _ChoiceChip(
                            label: s.propModeRx,
                            selected: cfg.mode == PropagationMode.rx,
                            onTap: () => widget.controller.updateConfig(
                              cfg.copyWith(mode: PropagationMode.rx),
                            ),
                          ),
                          _ChoiceChip(
                            label: s.propModeTx,
                            selected: cfg.mode == PropagationMode.tx,
                            onTap: () => widget.controller.updateConfig(
                              cfg.copyWith(mode: PropagationMode.tx),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.propTxPower,
                          style: ts(12, w: FontWeight.w600, c: C.ink),
                        ),
                      ),
                      _ChoiceChip(
                        label: 'W',
                        selected: !_powerInDbm,
                        onTap: () => _togglePowerUnit(false, s),
                      ),
                      const SizedBox(width: 4),
                      _ChoiceChip(
                        label: 'dBm',
                        selected: _powerInDbm,
                        onTap: () => _togglePowerUnit(true, s),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      SizedBox(
                        width: 108,
                        child: _NumField(
                          controller: _powerCtrl,
                          suffix: _powerInDbm ? 'dBm' : 'W',
                          onSubmitted: () => _applyNumericChanges(s),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final w in _powerPresetsW)
                              _ChoiceChip(
                                label: '${w.round()}W',
                                selected: (rf.txPowerWatts - w).abs() < 0.05,
                                onTap: () => _applyPresetPower(w),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    s.propRxTiers,
                    style: ts(12, w: FontWeight.w600, c: C.ink),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < _tierCtrls.length; i++)
                        SizedBox(
                          width: 92,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: Color(rxSwatches[i].argb),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: _NumField(
                                  controller: _tierCtrls[i],
                                  suffix: 'W',
                                  onSubmitted: () => _applyNumericChanges(s),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _LabeledField(
                          label: s.propFrequency,
                          controller: _freqCtrl,
                          onSubmitted: () => _applyNumericChanges(s),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _LabeledField(
                          label: s.propRxSensitivity,
                          controller: _rxSensCtrl,
                          onSubmitted: () => _applyNumericChanges(s),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _LabeledField(
                          label: s.propTxHeight,
                          controller: _txHeightCtrl,
                          onSubmitted: () => _applyNumericChanges(s),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _LabeledField(
                          label: s.propRxHeight,
                          controller: _rxHeightCtrl,
                          onSubmitted: () => _applyNumericChanges(s),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: _LabeledField(
                          label: s.propTxGain,
                          controller: _txGainCtrl,
                          onSubmitted: () => _applyNumericChanges(s),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _LabeledField(
                          label: s.propRxGain,
                          controller: _rxGainCtrl,
                          onSubmitted: () => _applyNumericChanges(s),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _LabeledField(
                          label: s.propCableLoss,
                          controller: _cableLossCtrl,
                          onSubmitted: () => _applyNumericChanges(s),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    s.propNoiseEnv,
                    style: ts(12, w: FontWeight.w600, c: C.ink),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final env in NoiseEnvironment.values)
                        _ChoiceChip(
                          label: _noiseLabel(s, env),
                          selected: rf.noiseEnv == env,
                          onTap: () => widget.controller.updateConfig(
                            cfg.withActiveBandConfig(
                              rf.copyWith(noiseEnv: env),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    s.propRadius,
                    style: ts(12, w: FontWeight.w600, c: C.ink),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final r in _radiusPresetsKm)
                        _ChoiceChip(
                          label: '${r.round()} km',
                          selected: (cfg.radiusKm - r).abs() < 1.0,
                          onTap: () => widget.controller.updateConfig(
                            cfg.copyWith(radiusKm: r),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Text(
                        '${s.propOpacity} ${(cfg.opacity * 100).round()}%',
                        style: ts(12, w: FontWeight.w600, c: C.ink),
                      ),
                      Expanded(
                        child: Slider(
                          min: 0.15,
                          max: 0.75,
                          value: cfg.opacity.clamp(0.15, 0.75),
                          onChanged: (v) => widget.controller.updateConfig(
                            cfg.copyWith(opacity: v),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        s.propPalette,
                        style: ts(12, w: FontWeight.w600, c: C.ink),
                      ),
                      _ChoiceChip(
                        label: s.propPaletteStandard,
                        selected: cfg.palette == PropagationPalette.standard,
                        onTap: () => widget.controller.updateConfig(
                          cfg.copyWith(palette: PropagationPalette.standard),
                        ),
                      ),
                      _ChoiceChip(
                        label: s.propPaletteColorblind,
                        selected: cfg.palette == PropagationPalette.colorblind,
                        onTap: () => widget.controller.updateConfig(
                          cfg.copyWith(palette: PropagationPalette.colorblind),
                        ),
                      ),
                    ],
                  ),
                  if (_validationError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        _validationError!,
                        style: ts(12, w: FontWeight.w600, c: C.red),
                      ),
                    ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: FilledButton(
                      onPressed: () {
                        _applyNumericChanges(s);
                        if (_validationError == null) {
                          Navigator.of(context).pop();
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: C.blue,
                        foregroundColor: C.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        s.propApply,
                        style: ts(13, w: FontWeight.w600, c: C.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _noiseLabel(S s, NoiseEnvironment env) {
    return switch (env) {
      NoiseEnvironment.quietRural => s.propNoiseQuietRural,
      NoiseEnvironment.rural => s.propNoiseRural,
      NoiseEnvironment.suburban => s.propNoiseSuburban,
      NoiseEnvironment.urban => s.propNoiseUrban,
    };
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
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
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? C.blueBg : C.controlFill,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? C.blue : C.border),
        ),
        child: Text(
          label,
          style: ts(
            12,
            w: selected ? FontWeight.w600 : FontWeight.w500,
            c: selected ? C.blue : C.ink,
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.controller,
    required this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: ts(11, c: C.slate)),
        const SizedBox(height: 4),
        _NumField(
          controller: controller,
          onSubmitted: onSubmitted,
        ),
      ],
    );
  }
}

class _NumField extends StatelessWidget {
  const _NumField({
    required this.controller,
    this.suffix,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final String? suffix;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      style: ts(12, w: FontWeight.w600, c: C.ink),
      onSubmitted: (_) => onSubmitted(),
      decoration: InputDecoration(
        isDense: true,
        suffixText: suffix,
        suffixStyle: ts(11, c: C.slate),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        filled: true,
        fillColor: C.controlFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: C.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: C.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: C.blue, width: 1.4),
        ),
      ),
    );
  }
}
