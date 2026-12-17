import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../domain/position/position_source.dart';
import '../../../domain/repositories/app_lifecycle_repository.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/device_status_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/health_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/ticker_repository.dart';
import '../../../domain/satellite/orbit.dart';
import '../../../domain/satellite/satellite_coordinator.dart';
import '../../../model/satellite.dart';
import '../../widgets/common_widgets.dart';
import 'sat_overlay_view_model.dart';

class SatOverlayController extends ChangeNotifier with WidgetsBindingObserver {
  SatOverlayController._();
  static final SatOverlayController instance = SatOverlayController._();

  static const MethodChannel _ch = MethodChannel('com.aprslocus/sat_overlay');

  bool _enabled = false;

  bool get enabled => _enabled;

  SatOverlayViewModel? _vm;
  bool _ownsVm = false;
  S? _s;
  bool _handlerReady = false;
  bool _pendingEnable = false;
  bool _observing = false;
  int _epoch = 0;

  bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> toggle(
    BuildContext context, {
    SatOverlayViewModel? viewModel,
  }) async {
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
    _detach();
    final ownsVm = viewModel == null;
    final vm = viewModel ??
        SatOverlayViewModel(
          coordinator: context.read<SatelliteCoordinator>(),
          position: context.read<PositionSource>(),
          ticker: context.read<TickerRepository>(),
          lifecycle: context.read<AppLifecycleRepository>(),
          identity: context.read<IdentityRepository>(),
          location: context.read<LocationRepository>(),
          beacon: context.read<BeaconRepository>(),
          health: context.read<HealthRepository>(),
          features: context.read<FeatureSettingsRepository>(),
          link: context.read<LinkSourceRepository>(),
          deviceStatus: context.read<DeviceStatusRepository>(),
          onShutdown: detach,
        );
    if (!ownsVm) {
      vm.setShutdownHandler(detach);
    }
    _vm = vm;
    _ownsVm = ownsVm;
    _s = s;
    final can = await _canDraw();
    if (epoch != _epoch) return;
    if (!can) {
      _pendingEnable = true;
      _observe();
      await _ch.invokeMethod<void>('openPermissionSettings').catchError((_) {});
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
    await _ch.invokeMethod<void>('hide').catchError((_) {});
    notifyListeners();
  }

  void detach() {
    if (_vm == null && !_enabled && !_pendingEnable) return;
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
    final vm = _vm;
    final owns = _ownsVm;
    _vm = null;
    _ownsVm = false;
    _s = null;
    if (vm == null) return;
    vm.tick.removeListener(_push);
    vm.setShutdownHandler(null);
    vm.detachShutdownHook();
    if (owns) {
      vm.dispose();
    }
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
    final vm = _vm;
    final s = _s;
    if (vm == null || s == null) return;
    _ensureHandler();
    bool ok;
    try {
      ok = await _ch.invokeMethod<bool>('show', _data(vm.state, s)) ?? false;
    } catch (_) {
      ok = false;
    }
    if (epoch != _epoch || !identical(_vm, vm)) return;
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
    vm.tick.addListener(_push);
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
        if (_enabled || _vm != null) {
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
      final vm = _vm;
      final s = _s;
      if (vm == null || s == null) return null;
      final st = vm.state;
      if (st.isDisposed) {
        detach();
        return null;
      }
      final hasSat = st.satelliteMode;
      if (hasSat && !st.usingRf) return s.satLinkNeeded;
      if (!st.connected) return s.beaconNotConnected;
      if (!st.myPositionReportable) return s.beaconWaitingFix;
      vm.sendBeacon();
      return s.satSent;
    });
  }

  void refresh() {
    _push();
  }

  void _push() {
    final vm = _vm;
    final s = _s;
    if (!_enabled || vm == null || s == null) return;
    _ch.invokeMethod('update', _data(vm.state, s)).catchError((_) {});
  }

  Map<String, Object?> _data(SatOverlayState st, S s) {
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

  List<Map<String, String>> _rows(SatOverlayState st, S s) {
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
