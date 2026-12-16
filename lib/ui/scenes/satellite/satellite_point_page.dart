import 'dart:async';

import 'package:flutter/material.dart';


import 'package:provider/provider.dart';

import 'satellite_compass.dart';

import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../../data/platform/motion_service.dart';
import '../../../model/satellite.dart';
import '../../../domain/satellite/orbit.dart';
import 'satellite_view_model.dart';

class SatellitePointPage extends StatefulWidget {
  const SatellitePointPage({super.key});

  @override
  State<SatellitePointPage> createState() => _SatellitePointPageState();
}

class _SatellitePointPageState extends State<SatellitePointPage> {
  Timer? _timer;
  bool _motionAcquired = false;
  double _heading = -1;
  bool _hasCompass = false;
  double _pitch = 0;
  bool _hasPitch = false;

  SatPass? _trailPass;
  double? _trailLat;
  double? _trailLng;
  List<SkyPoint> _trail = const [];

  @override
  void initState() {
    super.initState();
    _startSensors();
  }

  Future<void> _startSensors() async {
    _motionAcquired = true;
    await MotionService.instance.acquire(motion: true);
    if (!mounted) {
      _releaseMotion();
      return;
    }
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) async {
      final sample = await MotionService.instance.refresh();
      if (!mounted) return;
      setState(() {
        _heading = sample.heading;
        _hasCompass = sample.hasCompass && sample.heading >= 0;
        _pitch = sample.pitch.abs();
        _hasPitch = sample.available;
      });
    });
  }

  void _releaseMotion() {
    if (!_motionAcquired) return;
    _motionAcquired = false;
    unawaited(MotionService.instance.release());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    _releaseMotion();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.watch<SatelliteViewModel>();
    final sat = vm.state;
    final tle = sat.selected;
    final lat = vm.latitude;
    final lng = vm.longitude;
    if (tle == null || lat == null || lng == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.satPoint)),
        body: Center(child: Text(s.satNoPosition, style: ts(13, c: C.grey))),
      );
    }
    final now = DateTime.now();
    final look = lookAt(tle, lat, lng, now);
    final above = look.elevationDeg >= 0;
    final heading = _hasCompass ? _heading : 0.0;
    final rel = _relative(look.azimuthDeg, heading);
    final pass = sat.pickedPass;
    final altKm = subPoint(tle, now).altKm;

    if (pass != null &&
        (_trailPass?.aos != pass.aos ||
            _trailPass?.los != pass.los ||
            _trailLat != lat ||
            _trailLng != lng)) {
      _trailPass = pass;
      _trailLat = lat;
      _trailLng = lng;
      _trail = passTrack(tle, lat, lng, pass);
    } else if (pass == null && _trail.isNotEmpty) {
      _trailPass = null;
      _trail = const [];
    }

    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(
        backgroundColor: C.bg,
        title: Text('${s.satPoint} · ${sat.name}'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: AspectRatio(
                aspectRatio: 1,
                child: CustomPaint(
                  painter: SatelliteCompassPainter(
                    heading: _hasCompass ? _heading : 0,
                    targetAz: look.azimuthDeg,
                    targetEl: look.elevationDeg,
                    hasCompass: _hasCompass,
                    above: above,
                    trail: _trail,
                    now: now,
                    rangeKm: look.rangeKm,
                    altKm: altKm,
                    azLabel: s.bearing,
                    elLabel: s.satElevation,
                    rangeLabel: s.satRange,
                    altLabel: s.altitude,
                    headingLabel: s.satHeading,
                    phonePitchLabel: s.satPhonePitch,
                    phonePitch: _pitch,
                    hasPitch: _hasPitch,
                  ),
                ),
              ),
            ),
            const Spacer(),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: C.surfaceFill,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: C.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _readout(s.satPointTarget,
                          '${look.azimuthDeg.toStringAsFixed(0)}°'),
                      _readout(s.satElevation,
                          '${look.elevationDeg.toStringAsFixed(0)}°'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (!above)
                    Text(
                      pass == null
                          ? s.satPointBelow
                          : '${s.satPointBelow} '
                              '${s.satPass(_hm(pass.aos), pass.maxElevation.toStringAsFixed(0))}',
                      textAlign: TextAlign.center,
                      style: ts(12, c: C.orange, h: 1.4),
                    )
                  else if (!_hasCompass)
                    Text(s.satPointNoCompass,
                        textAlign: TextAlign.center,
                        style: ts(12, c: C.orange, h: 1.4))
                  else
                    Text(
                      _turnHint(s, rel, look.elevationDeg),
                      textAlign: TextAlign.center,
                      style: ts(13, c: C.ink, w: FontWeight.w700, h: 1.4),
                    ),
                  const SizedBox(height: 6),
                  Text(s.satPointHint,
                      textAlign: TextAlign.center,
                      style: ts(10.5, c: C.grey, h: 1.4)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _readout(String label, String value) => Column(
        children: [
          Text(label, style: ts(10.5, c: C.grey)),
          const SizedBox(height: 2),
          Text(value,
              style: ts(22, c: C.ink, w: FontWeight.w800, ls: -0.4)),
        ],
      );

  String _turnHint(S s, double rel, double el) {
    final deg = rel.abs().toStringAsFixed(0);
    final dir = rel.abs() <= 5
        ? s.satPointAligned
        : '${rel > 0 ? s.satPointTurnRight : s.satPointTurnLeft} $deg°';
    return '$dir · ${s.satPointElev} ${el.toStringAsFixed(0)}°';
  }

  double _relative(double az, double heading) {
    var d = az - heading;
    while (d > 180) {
      d -= 360;
    }
    while (d < -180) {
      d += 360;
    }
    return d;
  }

  String _hm(DateTime t) {
    final l = t.toLocal();
    return '${l.hour.toString().padLeft(2, '0')}:'
        '${l.minute.toString().padLeft(2, '0')}';
  }
}
