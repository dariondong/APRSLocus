import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../../model/custom_map_source.dart';
import '../../utils/map_math.dart';
import '../../domain/repositories/map_settings_repository.dart';
import '../../domain/contracts/persistable_section.dart';
import '../../domain/contracts/pref_reader.dart';
import '../../domain/contracts/pref_writer.dart';

class MapSettingsRepositoryImpl extends ChangeNotifier
    implements MapSettingsRepository, PersistableSection {
  MapSettingsRepositoryImpl({
    VoidCallback? onFilterChanged,
    VoidCallback? onBigRadiusUnlocked,
    List<String> Function()? groupCalls,
    bool Function()? igateTwoWay,
  })  : _onFilterChanged = onFilterChanged,
        _onBigRadiusUnlocked = onBigRadiusUnlocked,
        _groupCalls = groupCalls,
        _igateTwoWay = igateTwoWay;

  final VoidCallback? _onFilterChanged;
  final VoidCallback? _onBigRadiusUnlocked;
  final List<String> Function()? _groupCalls;
  final bool Function()? _igateTwoWay;

  void setFilterFollow(bool v) {
    if (filterFollow == v) return;
    filterFollow = v;
    notifyListeners();
  }

  void setFilter(double lat, double lng, int radiusKm) {
    filterLat = lat;
    filterLng = lng;
    final r = radiusKm < 10 ? 10 : radiusKm;
    filterRadius = r;
    if (r >= 5000) _onBigRadiusUnlocked?.call();
    notifyListeners();
    _onFilterChanged?.call();
  }

  String get filterString {
    var f =
        'r/${filterLat.toStringAsFixed(2)}/${filterLng.toStringAsFixed(2)}/$filterRadius';
    final calls = _groupCalls?.call() ?? const <String>[];
    for (var i = 0; i < calls.length; i += 5) {
      final end = i + 5 < calls.length ? i + 5 : calls.length;
      f += ' b/${calls.sublist(i, end).join('/')}';
    }
    if (_igateTwoWay?.call() ?? false) f += ' t/m';
    return f;
  }

  String _mapType = 'gaode';
  CustomMapSource? _customMap;
  bool _tileCacheOn = true;
  bool _offlineOnly = false;
  bool _trackLogOn = false;
  double filterLat = 39.9042;
  double filterLng = 116.4074;
  int filterRadius = 300;
  bool filterFollow = true;

  @override
  String get mapType {
    final type = mapTypeByName(_mapType);
    return _validMapType(type) ? _mapType : 'gaode';
  }

  bool _validMapType(MapType type) => !type.isCustom || type == _customMap?.mapType;

  @override
  void setMapType(String t) {
    if (!_validMapType(mapTypeByName(t))) return;
    _mapType = t;
    notifyListeners();
  }

  @override
  CustomMapSource? get customMap => _customMap;

  @override
  void setCustomMap(CustomMapSource? source) {
    _customMap = source;
    _mapType = source?.mapType.name ?? mapType;
    notifyListeners();
  }

  @override
  bool get tileCacheOn => _tileCacheOn;

  @override
  void setTileCacheOn(bool v) {
    _tileCacheOn = v;
    notifyListeners();
  }

  @override
  bool get offlineOnly => _offlineOnly;

  @override
  void setOfflineOnly(bool v) {
    _offlineOnly = v;
    notifyListeners();
  }

  @override
  bool get trackLogOn => _trackLogOn;

  @override
  void setTrackLogOn(bool v) {
    if (_trackLogOn == v) return;
    _trackLogOn = v;
    notifyListeners();
  }

  void loadTrackLogOn(bool v) {
    _trackLogOn = v;
  }

  void loadMapType(String v) {
    _mapType = v;
  }

  void loadTileCacheOn(bool v) {
    _tileCacheOn = v;
  }

  void loadOfflineOnly(bool v) {
    _offlineOnly = v;
  }

  @override
  Set<String> get prefKeys => const {
        'trackLogOn',
        'mapType',
        'customMapJson',
        'tileCacheOn',
        'offlineOnly',
        'filterLat',
        'filterLng',
        'filterRadius',
        'filterFollow',
      };

  @override
  Future<void> load(PrefReader prefs) async {
    _trackLogOn = prefs.getBool('trackLogOn') ?? _trackLogOn;
    _mapType = prefs.getString('mapType') ?? _mapType;
    final savedSource = prefs.getString('customMapJson');
    try {
      _customMap = savedSource == null
          ? null
          : CustomMapSource.fromJson(jsonDecode(savedSource));
    } on FormatException {
      _customMap = null;
    }
    _tileCacheOn = prefs.getBool('tileCacheOn') ?? _tileCacheOn;
    _offlineOnly = prefs.getBool('offlineOnly') ?? _offlineOnly;
    filterLat = prefs.getDouble('filterLat') ?? filterLat;
    filterLng = prefs.getDouble('filterLng') ?? filterLng;
    filterRadius = prefs.getInt('filterRadius') ?? filterRadius;
    filterFollow = prefs.getBool('filterFollow') ?? filterFollow;
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setBool('trackLogOn', _trackLogOn);
    final custom = _customMap;
    if (custom == null) {
      await writer.remove('customMapJson');
    } else {
      await writer.setString('customMapJson', jsonEncode(custom.toJson()));
    }
    await writer.setString('mapType', mapType);
    await writer.setBool('tileCacheOn', _tileCacheOn);
    await writer.setBool('offlineOnly', _offlineOnly);
    await writer.setDouble('filterLat', filterLat);
    await writer.setDouble('filterLng', filterLng);
    await writer.setInt('filterRadius', filterRadius);
    await writer.setBool('filterFollow', filterFollow);
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  void reset() {
    _mapType = 'gaode';
    _customMap = null;
    _tileCacheOn = true;
    _offlineOnly = false;
    _trackLogOn = false;
    filterLat = 39.9042;
    filterLng = 116.4074;
    filterRadius = 300;
    filterFollow = true;
  }
}
