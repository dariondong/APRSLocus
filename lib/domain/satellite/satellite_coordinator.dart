import '../../data/contracts/key_value_store.dart';
import '../../model/satellite.dart';
import 'orbit.dart';

class SatelliteCoordinator {
  SatelliteCoordinator({
    void Function()? onChanged,
    void Function()? onPersist,
    void Function()? onPublishOnAir,
    void Function()? onApplySavedTheme,
    void Function()? onUpdateNotification,
    void Function()? onEnterSatelliteMode,
    ({double? lat, double? lng}) Function()? position,
    Future<String> Function(Uri uri, Duration timeout)? fetchTle,
  })  : _onChanged = onChanged ?? _noop,
        _onPersist = onPersist ?? _noop,
        _onPublishOnAir = onPublishOnAir ?? _noop,
        _onApplySavedTheme = onApplySavedTheme ?? _noop,
        _onUpdateNotification = onUpdateNotification ?? _noop,
        _onEnterSatelliteMode = onEnterSatelliteMode ?? _noop,
        _position = position ?? _defaultPosition,
        _fetchTle = fetchTle ?? _defaultFetchTle;

  static void _noop() {}

  static ({double? lat, double? lng}) _defaultPosition() =>
      (lat: null, lng: null);

  static Future<String> _defaultFetchTle(Uri uri, Duration timeout) async =>
      '';

  final void Function() _onChanged;
  final void Function() _onPersist;
  final void Function() _onPublishOnAir;
  final void Function() _onApplySavedTheme;
  final void Function() _onUpdateNotification;
  final void Function() _onEnterSatelliteMode;
  final ({double? lat, double? lng}) Function() _position;
  final Future<String> Function(Uri uri, Duration timeout) _fetchTle;

  static const Duration satPassWindow = Duration(days: 3);

  static const List<String> satFavoriteDefaults = [
    'ISS',
    'NO-84',
    'PSAT',
    'PCSAT',
    'SO-50',
    'AO-91',
    'AO-92',
    'PO-101',
    'DIWATA',
    'AO-27',
    'FOX-1',
  ];

  bool satQsoOn = false;
  String satName = '';
  int satPassIndex = 0;
  String satTleText = '';
  List<String> satCustomTles = [];
  String satSyncedAt = '';
  bool satSyncing = false;
  String satError = '';
  bool satelliteMode = false;
  String satPath = 'ARISS';
  String satTone = '';
  double satUpMhz = 145.825;
  double satDownMhz = 145.825;
  List<String> satFavorites = [];
  bool satAutoDoppler = false;

  List<Tle> _satTles = const [];
  String _satTlesOf = '';
  List<SatPass> _satPasses = const [];
  String _satPassesKey = '';
  bool _detached = false;

  void detach() {
    _detached = true;
  }

  void _changed() {
    if (!_detached) _onChanged();
  }

  void _persist() {
    if (!_detached) _onPersist();
  }

  void _publishOnAir() {
    if (!_detached) _onPublishOnAir();
  }

  void _applySavedTheme() {
    if (!_detached) _onApplySavedTheme();
  }

  void _updateNotification() {
    if (!_detached) _onUpdateNotification();
  }

  void _enterSatelliteMode() {
    if (!_detached) _onEnterSatelliteMode();
  }

  void load(KeyValueStore p) {
    satQsoOn = p.getBool('satQsoOn') ?? satQsoOn;
    satName = p.getString('satName') ?? satName;
    satPassIndex = p.getInt('satPassIndex') ?? satPassIndex;
    satTleText = p.getString('satTleText') ?? satTleText;
    satCustomTles = p.getStringList('satCustomTles') ?? satCustomTles;
    satSyncedAt = p.getString('satSyncedAt') ?? satSyncedAt;
    satelliteMode = p.getBool('satelliteMode') ?? satelliteMode;
    satPath = p.getString('satPath') ?? satPath;
    satTone = p.getString('satTone') ?? satTone;
    satUpMhz = p.getDouble('satUpMhz') ?? satUpMhz;
    satDownMhz = p.getDouble('satDownMhz') ?? satDownMhz;
    satFavorites = p.getStringList('satFavorites') ?? satFavorites;
    satAutoDoppler = p.getBool('satAutoDoppler') ?? satAutoDoppler;
  }

  Future<void> save(KeyValueStore p) async {
    await p.setBool('satQsoOn', satQsoOn);
    await p.setString('satName', satName);
    await p.setInt('satPassIndex', satPassIndex);
    await p.setString('satTleText', satTleText);
    await p.setStringList('satCustomTles', satCustomTles);
    await p.setString('satSyncedAt', satSyncedAt);
    await p.setBool('satelliteMode', satelliteMode);
    await p.setString('satPath', satPath);
    await p.setString('satTone', satTone);
    await p.setDouble('satUpMhz', satUpMhz);
    await p.setDouble('satDownMhz', satDownMhz);
    await p.setStringList('satFavorites', satFavorites);
    await p.setBool('satAutoDoppler', satAutoDoppler);
  }

  void reset() {
    satQsoOn = false;
    satName = '';
    satPassIndex = 0;
    satTleText = '';
    satCustomTles = [];
    satSyncedAt = '';
    satSyncing = false;
    satError = '';
    satelliteMode = false;
    satPath = 'ARISS';
    satTone = '';
    satUpMhz = 145.825;
    satDownMhz = 145.825;
    satFavorites = [];
    satAutoDoppler = false;
    _satTles = const [];
    _satTlesOf = '';
    _satPassesKey = '';
    _satPasses = const [];
  }

  List<Tle> get satTles {
    final all = <String>[for (final c in satCustomTles) c, satTleText].join('\n');
    if (_satTlesOf != all) {
      _satTlesOf = all;
      _satTles = all.trim().isEmpty ? const [] : Tle.parseList(all);
    }
    return _satTles;
  }

  bool addSatCustomTle(String blob) {
    final lines = blob
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trimRight())
        .where((e) => e.trim().isNotEmpty)
        .toList();
    if (lines.length < 3) return false;
    final t = Tle.parse(lines[0], lines[1], lines[2]);
    if (t == null) return false;
    final name = normalizeSatName(t.name);
    if (name.isEmpty) return false;
    satCustomTles = [
      for (final c in satCustomTles)
        if (normalizeSatName(c.split('\n').first) != name) c,
      '${t.name}\n${t.line1}\n${t.line2}',
    ];
    _satTlesOf = '';
    _persist();
    _changed();
    return true;
  }

  void removeSatCustomTle(String name) {
    final n = normalizeSatName(name);
    final before = satCustomTles.length;
    satCustomTles = [
      for (final c in satCustomTles)
        if (normalizeSatName(c.split('\n').first) != n) c,
    ];
    if (satCustomTles.length == before) return;
    if (normalizeSatName(satName) == n) {
      satName = '';
      satPassIndex = 0;
    }
    _satTlesOf = '';
    _persist();
    _changed();
  }

  bool satIsCustom(String name) {
    final n = normalizeSatName(name);
    for (final c in satCustomTles) {
      if (normalizeSatName(c.split('\n').first) == n) return true;
    }
    return false;
  }

  Tle? get satSelected {
    if (satName.isEmpty) return null;
    for (final t in satTles) {
      if (normalizeSatName(t.name) == satName) return t;
    }
    return null;
  }

  List<SatPass> satPasses() {
    final t = satSelected;
    if (t == null) return const [];
    final pos = _position();
    final lat = pos.lat;
    final lng = pos.lng;
    if (lat == null || lng == null) return const [];
    final now = DateTime.now().toUtc();
    final key = '$satName|${lat.toStringAsFixed(2)}|${lng.toStringAsFixed(2)}'
        '|${now.millisecondsSinceEpoch ~/ 60000}';
    if (key == _satPassesKey) return _satPasses;
    _satPassesKey = key;
    const lookback = Duration(minutes: 20);
    final all = passesWithin(
      t,
      lat,
      lng,
      from: now.subtract(lookback),
      within: satPassWindow + lookback,
      minElevationDeg: 10,
    );
    _satPasses = [
      for (final p in all)
        if (!p.los.isBefore(now)) p,
    ];
    return _satPasses;
  }

  SatPass? get satPickedPass {
    final list = satPasses();
    if (list.isEmpty) return null;
    final i = satPassIndex.clamp(0, list.length - 1);
    return list[i];
  }

  SatPass? satNextPass() => satPickedPass;

  void setSatPassIndex(int i) {
    if (i == satPassIndex) return;
    satPassIndex = i < 0 ? 0 : i;
    _persist();
    _changed();
    if (satQsoOn) _publishOnAir();
  }

  SatQso? get satQso {
    if (!satQsoOn) return null;
    final p = satPickedPass;
    if (p == null) return null;
    return SatQso.of(satName, p.tca);
  }

  void setSatQsoOn(bool v) {
    if (satQsoOn == v) return;
    satQsoOn = v;
    _persist();
    _changed();
    if (v) _publishOnAir();
  }

  void setSatelliteMode(bool v) {
    if (satelliteMode == v) return;
    satelliteMode = v;
    if (v) {
      _enterSatelliteMode();
    }
    _applySavedTheme();
    _persist();
    _changed();
    _updateNotification();
  }

  void setSatPath(String v) {
    final t = v.trim().toUpperCase();
    if (satPath == t) return;
    satPath = t;
    _persist();
    _changed();
  }

  void setSatTone(String v) {
    final t = v.trim();
    if (satTone == t) return;
    satTone = t;
    _persist();
    _changed();
  }

  void setSatFreqs({double? up, double? down}) {
    bool ok(double? x) => x != null && x > 0 && x <= 6000;
    var changed = false;
    if (ok(up) && satUpMhz != up) {
      satUpMhz = up!;
      changed = true;
    }
    if (ok(down) && satDownMhz != down) {
      satDownMhz = down!;
      changed = true;
    }
    if (!changed) return;
    _persist();
    _changed();
  }

  void setSatName(String name) {
    final n = normalizeSatName(name);
    if (n == satName) return;
    satName = n;
    satPassIndex = 0;
    _persist();
    _changed();
    if (satQsoOn) _publishOnAir();
  }

  bool isSatFavorite(String name) =>
      satFavorites.contains(normalizeSatName(name));

  void toggleSatFavorite(String name) {
    final n = normalizeSatName(name);
    if (n.isEmpty) return;
    if (satFavorites.contains(n)) {
      satFavorites = [
        for (final f in satFavorites)
          if (f != n) f,
      ];
    } else {
      satFavorites = [...satFavorites, n];
    }
    _persist();
    _changed();
  }

  void setSatAutoDoppler(bool v) {
    if (satAutoDoppler == v) return;
    satAutoDoppler = v;
    _persist();
    _changed();
  }

  void selectSatPass(String name, DateTime aos) {
    setSatName(name);
    final list = satPasses();
    final i = list.indexWhere((p) => p.aos.isAtSameMomentAs(aos));
    if (i >= 0) setSatPassIndex(i);
  }

  Future<bool> syncSatEphemeris() async {
    if (satSyncing) return false;
    satSyncing = true;
    satError = '';
    _changed();
    try {
      final text = await _fetchTle(
        Uri.parse(
          'https://celestrak.org/NORAD/elements/gp.php?GROUP=amateur&FORMAT=tle',
        ),
        const Duration(seconds: 25),
      );
      if (_detached) return false;
      final list = Tle.parseList(text);
      if (list.isEmpty) {
        satError = 'empty';
        return false;
      }
      satTleText = text;
      satSyncedAt = DateTime.now().toUtc().toIso8601String();
      if (satFavorites.isEmpty) {
        final fav = <String>[];
        for (final t in list) {
          final n = normalizeSatName(t.name);
          if (n.isEmpty || fav.contains(n)) continue;
          if (satFavoriteDefaults.any((k) => n.contains(k))) fav.add(n);
        }
        satFavorites = fav;
        if (satName.isEmpty && fav.isNotEmpty) satName = fav.first;
      }
      if (satName.isNotEmpty && satSelected == null) satName = '';
      _persist();
      return true;
    } catch (e) {
      if (_detached) return false;
      satError = '$e';
      return false;
    } finally {
      satSyncing = false;
      _changed();
    }
  }
}
