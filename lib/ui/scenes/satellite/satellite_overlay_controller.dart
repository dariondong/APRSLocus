import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


import '../../../state.dart';
import '../../widgets/common_widgets.dart';
import '../../../model/satellite.dart';
import '../../../domain/satellite/orbit.dart';

class SatOverlayController extends ChangeNotifier with WidgetsBindingObserver {
  SatOverlayController._();
  static final SatOverlayController instance = SatOverlayController._();

  static const MethodChannel _ch = MethodChannel('com.aprslocus/sat_overlay');

  bool _enabled = false;

  bool get enabled => _enabled;

  AppState? _state;
  S? _s;
  bool _handlerReady = false;
  bool _pendingEnable = false;
  bool _observing = false;
  int _epoch = 0;

  bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> toggle(BuildContext context, AppState st) async {
    final s = S.of(context);
    if (!_android) {
      _toast(context, s.satMiniUnsupported);
      return;
    }
    if (_enabled) {
      await hide();
      if (context.mounted) _toast(context, s.satMiniOff);
      return;
    }
    final epoch = ++_epoch;
    _state = st;
    _s = s;
    final can = await _canDraw();
    if (epoch != _epoch) return;
    if (!can) {
      _pendingEnable = true;
      _observe();
      try {
        await _ch.invokeMethod('openPermissionSettings');
      } catch (_) {
      }
      if (epoch != _epoch) return;
      if (context.mounted) _toast(context, s.satMiniPermission);
      return;
    }
    await _enable(epoch);
    if (epoch != _epoch) return;
    if (context.mounted) {
      _toast(context, _enabled ? s.satMiniOn : s.satMiniPermission);
    }
  }

  Future<void> hide() async {
    _epoch++;
    _pendingEnable = false;
    _removeObserver();
    final had = _enabled;
    _enabled = false;
    _detach();
    if (!had) return;
    try {
      await _ch.invokeMethod('hide');
    } catch (_) {
    }
    notifyListeners();
  }

  void detach(AppState st) {
    if (!identical(_state, st)) return;
    _epoch++;
    _pendingEnable = false;
    _removeObserver();
    final had = _enabled;
    _enabled = false;
    _detach();
    if (had) unawaited(_ch.invokeMethod<void>('hide').catchError((_) {}));
    notifyListeners();
  }

  void _detach() {
    _state?.tick.removeListener(_push);
    _state = null;
    _s = null;
  }

  void _removeObserver() {
    if (!_observing) return;
    _observing = false;
    WidgetsBinding.instance.removeObserver(this);
  }

  Future<bool> _canDraw() async {
    try {
      return await _ch.invokeMethod<bool>('canDraw') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _enable(int epoch) async {
    if (epoch != _epoch || _enabled) return;
    final st = _state;
    final s = _s;
    if (st == null || s == null) return;
    _ensureHandler();
    bool ok;
    try {
      ok = await _ch.invokeMethod<bool>('show', _data(st, s)) ?? false;
    } catch (_) {
      ok = false;
    }
    if (epoch != _epoch || !identical(_state, st)) return;
    if (!ok) {
      _pendingEnable = false;
      _removeObserver();
      _enabled = false;
      _detach();
      notifyListeners();
      return;
    }
    if (_enabled) return;
    _enabled = true;
    st.tick.addListener(_push);
    _push();
    notifyListeners();
  }

  void _observe() {
    if (_observing) return;
    _observing = true;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !_pendingEnable) return;
    _pendingEnable = false;
    _removeObserver();
    final epoch = ++_epoch;
    _canDraw().then((ok) async {
      if (epoch != _epoch) return;
      if (ok) {
        await _enable(epoch);
      } else {
        _enabled = false;
        _removeObserver();
        _detach();
        notifyListeners();
      }
    });
  }

  void _ensureHandler() {
    if (_handlerReady) return;
    _handlerReady = true;
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'closed') {
        if (_enabled || _state != null) {
          _epoch++;
          _enabled = false;
          _pendingEnable = false;
          _removeObserver();
          _detach();
          notifyListeners();
        }
        return null;
      }
      if (call.method != 'beacon') return null;
      final st = _state;
      final s = _s;
      if (st == null || s == null) return null;
      if (st.isDisposed) {
        detach(st);
        return null;
      }
      final hasSat = st.satelliteMode;
      if (hasSat && !st.usingRf) return s.satLinkNeeded;
      if (!st.connected) return s.beaconNotConnected;
      if (!st.myPositionReportable) return s.beaconWaitingFix;
      st.sendBeacon();
      return s.satSent;
    });
  }

  void refresh() {
    _push();
  }

  void _push() {
    final st = _state;
    final s = _s;
    if (!_enabled || st == null || s == null) return;
    _ch.invokeMethod('update', _data(st, s)).catchError((_) {});
  }

  Map<String, Object?> _data(AppState st, S s) {
    final now = DateTime.now().toUtc();
    final satMode = st.satelliteMode;
    final satActive = satMode && st.satName.isNotEmpty;
    final pass = satActive ? st.satPickedPass : null;
    final inPass =
        pass != null && !now.isBefore(pass.aos) && now.isBefore(pass.los);
    final before = pass != null && now.isBefore(pass.aos);

    String status;
    if (!satMode) {
      status = st.connected ? s.connected : s.disconnected;
    } else if (!satActive) {
      status = s.satNeedSync;
    } else if (pass == null) {
      status = s.satNoPass;
    } else if (inPass) {
      status = '${s.satInPass} · ${_mmss(pass.los.difference(now))}';
    } else if (before) {
      status = '${s.satWaitAos} · ${_mmss(pass.aos.difference(now))}';
    } else {
      status = s.satPassOver;
    }

    SatLook? look;
    final tle = st.satSelected;
    final lat = st.myLat;
    final lng = st.myLng;
    if (satActive && tle != null && lat != null && lng != null) {
      look = lookAt(tle, lat, lng, now);
    }
    final dUp =
        look == null ? 0.0 : dopplerHz(st.satUpMhz, look.rangeRateKmS);
    final dDown =
        look == null ? 0.0 : dopplerHz(st.satDownMhz, look.rangeRateKmS);
    final up = st.satUpMhz - dUp / 1e6;
    final down = st.satDownMhz + dDown / 1e6;

    return {
      'name': satActive
          ? st.satName
          : (st.myFullCall.isEmpty ? 'APRSlocus' : st.myFullCall),
      'status': status,
      'az': look == null ? '--' : '${look.azimuthDeg.toStringAsFixed(0)}°',
      'el': look == null ? '--' : '${look.elevationDeg.toStringAsFixed(0)}°',
      'up': satActive ? up.toStringAsFixed(3) : '--',
      'down': satActive ? down.toStringAsFixed(3) : '--',
      'tone': satActive ? st.satTone : '',
      'tx': s.featureBeacon,
      'link': satMode ? st.usingRf : st.connected,
      'active': inPass,
      'noLink': satMode ? s.satLinkNeeded : s.beaconNotConnected,
      'satMode': satMode,
      'rows': _rows(st, s),
      'style': st.miniStyle,
    };
  }

  List<Map<String, String>> _rows(AppState st, S s) {
    final out = <Map<String, String>>[];
    final hasFix = st.myHasFix;
    for (final id in st.miniItems) {
      final String label;
      final String value;
      switch (id) {
        case 'speed':
          label = s.speed;
          final v = st.mySpeed;
          value = (!hasFix || v == null) ? '--' : '${v.round()} km/h';
        case 'course':
          label = s.course;
          final v = st.myCourse;
          value = (!hasFix || v == null) ? '--' : '${v.round()}°';
        case 'alt':
          label = s.altitude;
          final v = st.myAlt;
          value = (!hasFix || v == null) ? '--' : '${v.round()} m';
        case 'grid':
          label = s.grid;
          value = hasFix ? st.myGrid : '--';
        case 'batt':
          label = s.phoneBattery;
          final b = st.battery;
          value = b >= 0 ? '$b%' : '--';
        case 'hr':
          label = s.hrCardTitle;
          final hr = st.myHr;
          value = (hr == null || hr <= 0) ? '--' : '$hr bpm';
        case 'beaconIn':
          label = s.miniBeaconCountdown;
          value = st.nextBeaconIn;
        default:
          continue;
      }
      out.add({'label': label, 'value': value});
    }
    return out;
  }

  void _toast(BuildContext context, String m) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(
      SnackBar(content: Text(m), behavior: SnackBarBehavior.floating),
    );
  }

  String _mmss(Duration d) {
    final sec = d.inSeconds.clamp(0, 359999);
    final h = sec ~/ 3600;
    final m = (sec % 3600) ~/ 60;
    final s = sec % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
  }
}
