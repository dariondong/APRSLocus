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
  List<CustomMapSource> _customMaps = const [];
  String? _selectedCustomId;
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
    return type.isCustom ? customMap?.mapType.name ?? 'gaode' : _mapType;
  }

  bool _validMapType(MapType type) => !type.isCustom || type == customMap?.mapType;

  @override
  void setMapType(String t) {
    if (!_validMapType(mapTypeByName(t))) return;
    _mapType = t;
    notifyListeners();
  }

  @override
  CustomMapSource? get customMap =>
      _customMaps.where((source) => source.cacheId == _selectedCustomId).firstOrNull;

  @override
  List<CustomMapSource> get customMaps => _customMaps;

  @override
  void saveCustomMaps(List<CustomMapSource> sources, {String? replaceId}) {
    final next = List<CustomMapSource>.of(_customMaps);
    if (replaceId != null) {
      final index = next.indexWhere((source) => source.cacheId == replaceId);
      if (index < 0 || sources.length != 1) return;
      final incoming = sources.single;
      if (next[index].sameDefinition(incoming)) return;
      next[index] = incoming;
      if (_selectedCustomId == replaceId) {
        _selectedCustomId = incoming.cacheId;
        if (mapTypeByName(_mapType).isCustom) _mapType = incoming.mapType.name;
      }
    } else {
      for (final incoming in sources) {
        if (next.any((existing) => existing.sameDefinition(incoming))) continue;
        next.add(incoming);
      }
      if (next.length == _customMaps.length) return;
      if (_customMaps.isEmpty) {
        _selectedCustomId = next.first.cacheId;
        _mapType = next.first.mapType.name;
      }
    }
    _customMaps = List.unmodifiable(next);
    notifyListeners();
  }

  @override
  void selectCustomMap(String id) {
    final source = _customMaps.where((entry) => entry.cacheId == id).firstOrNull;
    if (source == null) return;
    _selectedCustomId = source.cacheId;
    _mapType = source.mapType.name;
    notifyListeners();
  }

  @override
  void removeCustomMap(String id) {
    final next = _customMaps.where((source) => source.cacheId != id).toList();
    if (next.length == _customMaps.length) return;
    _customMaps = List.unmodifiable(next);
    if (_selectedCustomId == id) {
      _selectedCustomId = null;
      _mapType = mapType;
    }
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
    _customMaps = const [];
    _selectedCustomId = null;
    try {
      final saved = savedSource == null ? null : jsonDecode(savedSource);
      if (saved is Map<String, dynamic> && saved['sources'] is List) {
        final decoded = (saved['sources'] as List)
            .map(CustomMapSource.fromJson)
            .whereType<CustomMapSource>();
        _customMaps = List.unmodifiable({
          for (final source in decoded) source.cacheId: source,
        }.values);
        final selection = saved['selected'];
        if (selection is String) _selectedCustomId = selection;
      } else if (CustomMapSource.fromJson(saved) case final source?) {
        _customMaps = List.unmodifiable([source]);
        _selectedCustomId = source.cacheId;
      }
    } on FormatException {
      _customMaps = const [];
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
    if (_customMaps.isEmpty) {
      await writer.remove('customMapJson');
    } else {
      await writer.setString('customMapJson', jsonEncode({
        'sources': _customMaps.map((source) => source.toJson()).toList(),
        'selected': _selectedCustomId,
      }));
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
    _customMaps = const [];
    _selectedCustomId = null;
    _tileCacheOn = true;
    _offlineOnly = false;
    _trackLogOn = false;
    filterLat = 39.9042;
    filterLng = 116.4074;
    filterRadius = 300;
    filterFollow = true;
  }
}
