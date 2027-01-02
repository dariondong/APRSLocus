import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../contracts/key_value_store.dart';
import '../contracts/persistable_section.dart';
import '../contracts/packet_repository.dart';
import '../contracts/station_storage_repository.dart';
import '../device/device_sources.dart';
import '../../model/acn.dart';
import '../../model/aprs_message.dart';
import '../../model/aprs_telemetry.dart';
import '../../model/chat_group.dart';
import '../../model/device/k10_history.dart';
import '../../model/log_entry.dart';
import '../../model/onair.dart';
import '../../model/packet.dart';
import '../../model/parsed_position.dart';
import '../../model/station.dart';
import '../../model/station_filter.dart';
import '../../model/telemetry_point.dart';
import '../../model/track_point.dart';
import '../../utils/coord_format.dart';
import '../../utils/geo.dart';
import '../radio/aprs/aprs_line_parser.dart';
import '../radio/aprs_position_parser.dart';
import '../repositories/group_repository.dart';
import '../repositories/identity_repository.dart';
import '../repositories/message_repository.dart';
import '../repositories/position_repository.dart';
import '../repositories/station_detail_repository.dart';
import '../repositories/station_stats_repository.dart';
import '../repositories/subscription_repository.dart';
import '../repositories/ui_intent_repository.dart';
import 'indexed_station_list.dart';
import 'packet_ring_list.dart';
import 'station_filter_matcher.dart';
import '../services/acn_port.dart';
import '../services/station_event_sink.dart';
import '../services/clock.dart';
import '../services/station_gate_port.dart';
import '../contracts/pref_reader.dart';
import '../contracts/pref_writer.dart';

class StationCoordinator
    with ChangeNotifier
    implements
        StationStatsRepository,
        StationDetailRepository,
        TimerService,
        PersistableSection {
  factory StationCoordinator({
    required IdentityRepository identity,
    required PositionRepository position,
    required StationEventSink events,
    required StationGatePort gate,
    required AcnPort acn,
    PacketRepository? packetRepository,
    StationStorageRepository? stationStorage,
    SubscriptionRepository? subscriptions,
    Clock? clock,
    TimerFactory? timers,
  }) =>
      StationCoordinator._(
        identity,
        position,
        events,
        gate,
        acn,
        packetRepository,
        stationStorage,
        subscriptions,
        clock ?? const SystemClock(),
        timers ?? const SystemTimerFactory(),
      );

  StationCoordinator._(
    this._identity,
    this._position,
    this._events,
    this._gate,
    this._acn,
    this._packetRepository,
    this._stationStorage,
    this._subscriptions,
    this._clock,
    this._timers,
  );

  final IdentityRepository _identity;
  final PositionRepository _position;
  final StationEventSink _events;
  final StationGatePort _gate;
  final AcnPort _acn;
  final PacketRepository? _packetRepository;
  final StationStorageRepository? _stationStorage;
  final SubscriptionRepository? _subscriptions;
  final Clock _clock;
  final TimerFactory _timers;
  TimerHandle? _statusTimer;
  bool _timersActive = false;

  void _cancelStatusTimer() {
    _statusTimer?.cancel();
    _statusTimer = null;
  }

  void _armStatusTimer() {
    _cancelStatusTimer();
    if (!_timersActive || _detached || _closed) return;
    _statusTimer = _timers.once(const Duration(seconds: 1), _onStatusTimer);
  }

  void _onStatusTimer() {
    _statusTimer = null;
    if (!_timersActive || _detached || _closed) return;
    if (bumpStatusVersionIfChanged()) _changed();
    _armStatusTimer();
  }

  @override
  void startTimers() {
    _timersActive = true;
    _armStatusTimer();
  }

  @override
  void pauseTimers() {
    _timersActive = false;
    _cancelStatusTimer();
  }

  @override
  void resumeTimers() {
    _timersActive = true;
    _armStatusTimer();
  }

  @override
  void disposeTimers() {
    _timersActive = false;
    _cancelStatusTimer();
  }

  @override
  void dispose() {
    disposeTimers();
    super.dispose();
  }
  MessageRepository? _messagesRepo;
  GroupRepository? _groupsRepo;
  UiIntentRepository? _uiIntent;
  bool Function()? _isConnected;
  CoordFormat Function()? _coordFmt;
  void Function(String call)? _removeContact;
  int Function()? _onlineWindowMin;
  void Function(int v)? _setOnlineWindowMin;
  int _onlineWindowMinValue = 5;
  double Function()? _filterLat;
  double Function()? _filterLng;
  int Function()? _filterRadius;
  bool Function()? _filterFollow;
  String Function()? _filterString;
  void Function(double lat, double lng, int radiusKm)? _setFilter;
  void Function(bool v)? _setFilterFollow;

  void bindDetailPorts({
    required MessageRepository messages,
    required GroupRepository groups,
    required UiIntentRepository uiIntent,
    required bool Function() isConnected,
    required CoordFormat Function() coordFmt,
    required void Function(String call) removeContact,
    int Function()? onlineWindowMin,
    void Function(int v)? setOnlineWindowMin,
    required double Function() filterLat,
    required double Function() filterLng,
    required int Function() filterRadius,
    required bool Function() filterFollow,
    required String Function() filterString,
    required void Function(double lat, double lng, int radiusKm) setFilter,
    required void Function(bool v) setFilterFollow,
  }) {
    _messagesRepo = messages;
    _groupsRepo = groups;
    _uiIntent = uiIntent;
    _isConnected = isConnected;
    _coordFmt = coordFmt;
    _removeContact = removeContact;
    _onlineWindowMin = onlineWindowMin;
    _setOnlineWindowMin = setOnlineWindowMin;
    _filterLat = filterLat;
    _filterLng = filterLng;
    _filterRadius = filterRadius;
    _filterFollow = filterFollow;
    _filterString = filterString;
    _setFilter = setFilter;
    _setFilterFollow = setFilterFollow;
  }

  static const String _srcAprsIs = 'aprsis';
  static const String _srcAcn = 'acn';

  static const List<String> stationSorts = [
    'call',
    'recent',
    'distance',
    'status',
  ];

  static const Map<String, List<String>> countryCallPrefixes = {
    'CN': ['B'],
    'KR': ['HL', 'DS', 'D7', '6K', '6L', '6M'],
    'JP': [
      'JA',
      'JB',
      'JC',
      'JD',
      'JE',
      'JF',
      'JG',
      'JH',
      'JI',
      'JJ',
      'JK',
      'JL',
      'JM',
      'JN',
      'JO',
      'JP',
      'JQ',
      'JR',
      'JS',
      'JT',
    ],
    'US': ['K', 'W', 'N', 'A'],
    'CA': ['VE', 'VA', 'VY'],
    'GB': ['G', 'M', '2', 'M6', '2E'],
    'DE': ['D', 'DL'],
    'FR': ['F'],
    'IT': ['I'],
    'ES': ['EA', 'EB', 'EC'],
    'RU': ['R', 'UA', 'UB', 'UC'],
    'AU': ['VK'],
    'NZ': ['ZL', 'ZM'],
    'BR': ['PY'],
    'AR': ['LU'],
    'MX': ['XE'],
    'ZA': ['ZS'],
    'IN': ['VU'],
    'TH': ['HS', 'E2'],
    'SG': ['9V'],
    'MY': ['9M', '9W'],
    'ID': ['YB', 'YC', 'YE'],
    'PH': ['DU', 'DV', '4F', '4G'],
    'TW': ['BV', 'BM', 'BN', 'BO'],
    'HK': ['VR'],
    'MO': ['XX'],
    'CN-UNKNOWN': [],
  };

  static const Map<String, String> countryNames = {
    'CN': '中国',
    'KR': '韩国',
    'JP': '日本',
    'US': '美国',
    'CA': '加拿大',
    'GB': '英国',
    'DE': '德国',
    'FR': '法国',
    'IT': '意大利',
    'ES': '西班牙',
    'RU': '俄罗斯',
    'AU': '澳大利亚',
    'NZ': '新西兰',
    'BR': '巴西',
    'AR': '阿根廷',
    'MX': '墨西哥',
    'ZA': '南非',
    'IN': '印度',
    'TH': '泰国',
    'SG': '新加坡',
    'MY': '马来西亚',
    'ID': '印度尼西亚',
    'PH': '菲律宾',
    'TW': '台湾',
    'HK': '香港',
    'MO': '澳门',
  };

  static final RegExp _callRe = RegExp(
    r'^(?:\d{1}[A-Z]{1,2}|[A-Z]{1,2}\d{1,2})[A-Z]{1,3}$',
  );
  static final RegExp _hasLetter = RegExp(r'[A-Z]');
  static final RegExp _hasDigit = RegExp(r'\d');
  static const int _callCacheCap = 4096;
  static const int _matchCacheCap = 4096;
  static const int _statusCacheCap = 2048;
  static final Map<String, bool> _callCache = {};

  static void _putBounded<K, V>(Map<K, V> map, K key, V value, int cap) {
    assert(cap > 0);
    if (!map.containsKey(key) && map.length >= cap) {
      map.remove(map.keys.first);
    }
    map[key] = value;
  }

  void _removeStationCaches(String call) {
    _pendingFmo.remove(call);
    _apStatusCache.remove(call);
  }

  static bool isValidCallsign(String raw) {
    final key = raw.toUpperCase();
    final cached = _callCache[key];
    if (cached != null) return cached;
    final base = key.split('-').first.trim();
    if (base.isEmpty || base.length < 3 || base.length > 7) {
      _putBounded(_callCache, key, false, _callCacheCap);
      return false;
    }
    const bad = {
      'WIDE',
      'TCPIP',
      'APRS',
      'TRACE',
      'RELAY',
      'BEACON',
      'SAT',
      'CQ',
      'QST',
      'NOCALL',
      'UNKNOWN',
    };
    for (final b in bad) {
      if (base.startsWith(b)) {
        _putBounded(_callCache, key, false, _callCacheCap);
        return false;
      }
    }
    if (!_callRe.hasMatch(base)) {
      _putBounded(_callCache, key, false, _callCacheCap);
      return false;
    }
    final ok = _hasLetter.hasMatch(base) && _hasDigit.hasMatch(base);
    _putBounded(_callCache, key, ok, _callCacheCap);
    return ok;
  }

  final IndexedStationList stations = IndexedStationList();
  final PacketRingList packets = PacketRingList();
  final Map<String, AprsTelemetry> _telemetry = {};
  int packetsRx = 0;
  int packetsTx = 0;
  final ListQueue<DateTime> _rxTimes = ListQueue<DateTime>();
  final List<String> receiveCountries = [];
  bool receiveOthers = false;
  final Map<String, bool> _matchCache = {};
  StationFilter stationFilter = const StationFilter();
  bool applyFilterToMap = false;
  final Set<TypeGroup> mapHiddenTypes = <TypeGroup>{};
  bool mapOnlyOnAir = false;
  String stationSort = 'call';
  int maxStations = 100000;
  int maxPackets = 2000;
  int maxTrackPts = 300;
  int stationRetentionDays = 0;
  final Set<String> ignoredStations = {};
  AcnSyncResult? acnLast;
  bool _acnSyncing = false;
  final Map<String, Map<String, String>> _pendingFmo = {};
  final Map<String, Map<String, String>> _apStatusCache = {};
  Set<String> _heardCache = {};
  DateTime _heardCacheAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _stationsDirty = false;
  String? packetHistoryError;
  String? stationStorageError;
  int packetHistoryLoaded = 0;
  int stationsVersion = 0;
  final StreamController<int> _stationsCtrl =
      StreamController<int>.broadcast();
  int _statusSig = 0;
  bool _statusSigInit = false;
  int _statusSigCache = 0;
  bool _statusSigCacheValid = false;
  int _statusSigVersion = -1;
  int _statusSigWindowSec = -1;
  DateTime? _statusSigExpiry;
  int _statVersion = -1;
  int _onlineCount = 0;
  int _movingCount = 0;
  int _stoppedCount = 0;
  final Map<String, DateTime> _mainLines = {};
  DateTime? _lastStationsSave;
  bool _saveQueued = false;
  String _rxSource = 'local';
  bool _detached = false;

  bool get acnSyncing => _acnSyncing;

  bool get stationsDirty => _stationsDirty;

  Stream<int> get stationsStream => _stationsCtrl.stream;

  void detach() {
    _detached = true;
    _cancelStatusTimer();
  }

  bool _closed = false;

  void close() {
    if (_closed) return;
    _closed = true;
    _cancelStatusTimer();
    _rxNotifyTimer?.cancel();
    if (!_stationsCtrl.isClosed) {
      _stationsCtrl.close();
    }
    dispose();
  }

  void _changed() {
    if (_detached) return;
    notifyListeners();
    _events.onChanged();
  }

  void _persist() {
    if (!_detached) _events.onPersist();
  }

  void _log(LogLevel level, String source, String message) {
    if (!_detached) _events.onLog(level, source, message);
  }

  Timer? _rxNotifyTimer;
  bool _rxNotifyPending = false;

  void _notifyRx() {
    if (_detached) return;
    _events.onNotifyRx();
    if (_rxNotifyPending) return;
    _rxNotifyPending = true;
    _rxNotifyTimer?.cancel();
    final desktop = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS);
    _rxNotifyTimer = Timer(
      Duration(milliseconds: desktop ? 800 : 250),
      () {
        _rxNotifyPending = false;
        if (!_detached) notifyListeners();
      },
    );
  }

  @override
  bool get myHasFix => _position.myHasFix;

  @override
  double? get myLat => _position.myLat;

  @override
  double? get myLng => _position.myLng;

  @override
  bool get connected => _isConnected?.call() ?? false;

  @override
  CoordFormat get coordFmt => _coordFmt?.call() ?? CoordFormat.dec;

  @override
  bool isRfHeard(Station s) => s.heardVia == 'tnc' || s.heardVia == 'audio';

  @override
  int get onlineWindowMin => _onlineWindowMin?.call() ?? _onlineWindowMinValue;

  set onlineWindowMin(int v) => setOnlineWindowMin(v);

  int nearbyStationCount(double radiusKm) {
    if (!myHasFix || myLat == null || myLng == null) return 0;
    final lat = myLat!, lng = myLng!;
    var n = 0;
    for (final s in stations) {
      if (s.call == _identity.myFullCall) continue;
      if (s.distKm(lat, lng) <= radiusKm) n++;
    }
    return n;
  }

  @override
  void setOnlineWindowMin(int v) {
    final n = v.clamp(1, 240);
    _onlineWindowMinValue = n;
    Station.onlineWindowSec = n * 60;
    _setOnlineWindowMin?.call(n);
    _persist();
    _changed();
  }

  @override
  double get filterLat => _filterLat?.call() ?? 39.9042;

  @override
  double get filterLng => _filterLng?.call() ?? 116.4074;

  @override
  int get filterRadius => _filterRadius?.call() ?? 100;

  @override
  bool get filterFollow => _filterFollow?.call() ?? true;

  @override
  String get filterString => _filterString?.call() ?? '';

  @override
  void setFilter(double lat, double lng, int radiusKm) {
    _setFilter?.call(lat, lng, radiusKm);
    _changed();
  }

  @override
  void setFilterFollow(bool v) {
    _setFilterFollow?.call(v);
    _changed();
  }

  @override
  List<AprsMsg> get messages => _messagesRepo?.messages ?? const [];

  @override
  List<ChatGroup> get chatGroups => _groupsRepo?.chatGroups ?? const [];

  @override
  void focusOnMap(Station s) => _uiIntent?.focusOnMap(s);

  @override
  bool isSubscribedStation(String call) =>
      _subscriptions?.isSubscribedStation(call) ?? false;

  @override
  bool toggleStationSubscription(String call) {
    final res = _subscriptions?.toggleStationSubscription(call) ?? false;
    _changed();
    return res;
  }

  @override
  void removeContact(String call) => _removeContact?.call(call);

  @override
  bool sendLocation(String to, double lat, double lng, {String? asStation}) =>
      _messagesRepo?.sendLocation(to, lat, lng, asStation: asStation) ?? false;

  @override
  String? sendMessage(String to, String text,
          {String? sentAs, String? fromCall}) =>
      _messagesRepo?.sendMessage(to, text, sentAs: sentAs, fromCall: fromCall);

  @override
  void setReceiveCountries(List<String> countries) {
    receiveCountries
      ..clear()
      ..addAll(countries);
  }

  void bumpStationsVersion() {
    stationsVersion++;
    if (!_stationsCtrl.isClosed && _stationsCtrl.hasListener) {
      _stationsCtrl.add(stationsVersion);
    }
  }

  Station? get myStation => _position.myHasFix
      ? Station(
          call: _identity.myCall,
          symbol: _identity.beaconSymbolNow,
          alias: '我的位置',
          lat: _position.myLat!,
          lng: _position.myLng!,
          alt: _position.myAlt,
          speed: _position.mySpeed,
          course: _position.myCourse,
          comment: _identity.myComment,
          lastHeard: DateTime.now(),
          status: St.moving,
        )
      : null;

  AprsTelemetry? telemetryFor(String call) =>
      _telemetry[call.trim().toUpperCase()];

  void clearTelemetry() => _telemetry.clear();

  void _trimTelemetry() {
    if (_telemetry.length <= 500) return;
    String? oldestKey;
    DateTime? oldest;
    for (final e in _telemetry.entries) {
      final t = e.value.at;
      if (oldest == null || (t != null && t.isBefore(oldest))) {
        oldest = t;
        oldestKey = e.key;
      }
    }
    if (oldestKey != null) _telemetry.remove(oldestKey);
  }

  void _pruneRxTimes(DateTime now) {
    while (_rxTimes.isNotEmpty &&
        now.difference(_rxTimes.first).inSeconds > 60) {
      _rxTimes.removeFirst();
    }
  }

  int get rxPerMin => _rxTimes.length;

  int get packetsPerMin {
    _pruneRxTimes(DateTime.now());
    return _rxTimes.length;
  }

  @override
  Set<String> get prefKeys => const {
        'stationFilterJson',
        'applyFilterToMap',
        'mapOnlyOnAir',
        'mapHiddenTypes',
        'stationSort',
        'maxStations',
        'maxPackets',
        'maxTrackPts',
        'stationRetentionDays',
        'receiveCountries',
        'receiveOthers',
        'onlineWindowMin',
        'stations',
      };

  @override
  Future<void> load(PrefReader p) async {
    try {
      final sf = p.getString('stationFilterJson');
      if (sf != null && sf.isNotEmpty) {
        stationFilter = StationFilter.fromJson(jsonDecode(sf));
      }
    } catch (_) {}
    applyFilterToMap = p.getBool('applyFilterToMap') ?? applyFilterToMap;
    mapOnlyOnAir = p.getBool('mapOnlyOnAir') ?? mapOnlyOnAir;
    try {
      final hid = p.getStringList('mapHiddenTypes');
      if (hid != null) {
        mapHiddenTypes
          ..clear()
          ..addAll(hid.map(typeGroupByName).whereType<TypeGroup>());
      }
    } catch (_) {}
    final savedSort = p.getString('stationSort');
    if (savedSort != null && stationSorts.contains(savedSort)) {
      stationSort = savedSort;
    }
    maxStations = p.getInt('maxStations') ?? maxStations;
    maxPackets = p.getInt('maxPackets') ?? maxPackets;
    maxTrackPts = p.getInt('maxTrackPts') ?? maxTrackPts;
    stationRetentionDays =
        p.getInt('stationRetentionDays') ?? stationRetentionDays;
    try {
      final ctr = p.getStringList('receiveCountries');
      if (ctr != null) {
        receiveCountries
          ..clear()
          ..addAll(ctr);
      }
    } catch (_) {}
    receiveOthers = p.getBool('receiveOthers') ?? receiveOthers;
    ignoredStations
      ..clear()
      ..addAll(p.getStringList('ignoredStations') ?? const []);
    _onlineWindowMinValue = p.getInt('onlineWindowMin') ?? _onlineWindowMinValue;
    Station.onlineWindowSec = _onlineWindowMinValue * 60;
  }

  @override
  Future<void> save(PrefWriter p) async {
    await p.setString('stationFilterJson', jsonEncode(stationFilter.toJson()));
    await p.setBool('applyFilterToMap', applyFilterToMap);
    await p.setBool('mapOnlyOnAir', mapOnlyOnAir);
    await p.setStringList(
        'mapHiddenTypes', mapHiddenTypes.map((g) => g.name).toList());
    await p.setString('stationSort', stationSort);
    await p.setInt('maxStations', maxStations);
    await p.setInt('maxPackets', maxPackets);
    await p.setInt('maxTrackPts', maxTrackPts);
    await p.setInt('stationRetentionDays', stationRetentionDays);
    await p.setStringList('receiveCountries', receiveCountries);
    await p.setBool('receiveOthers', receiveOthers);
    await p.setInt('onlineWindowMin', _onlineWindowMinValue);
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  void reset() {
    stations.clear();
    packets.clear();
    _telemetry.clear();
    packetsRx = 0;
    packetsTx = 0;
    _rxTimes.clear();
    stationFilter = const StationFilter();
    applyFilterToMap = false;
    mapOnlyOnAir = false;
    mapHiddenTypes.clear();
    stationSort = 'call';
    maxStations = 100000;
    maxPackets = 2000;
    maxTrackPts = 300;
    stationRetentionDays = 0;
    receiveCountries.clear();
    receiveOthers = false;
    ignoredStations.clear();
    _onlineWindowMinValue = 5;
    Station.onlineWindowSec = 300;
    _matchCache.clear();
    _pendingFmo.clear();
    _apStatusCache.clear();
    _heardCache = {};
    _heardCacheAt = DateTime.fromMillisecondsSinceEpoch(0);
    _mainLines.clear();
    acnLast = null;
    _acnSyncing = false;
    _stationsDirty = false;
    _lastStationsSave = null;
    _saveQueued = false;
    packetHistoryError = null;
    packetHistoryLoaded = 0;
    _statusSigInit = false;
    _statusSigCacheValid = false;
    _statVersion = -1;
  }

  void addReceiveCountry(String code) {
    if (receiveCountries.contains(code)) return;
    receiveCountries.add(code);
    _matchCache.clear();
    _persist();
    _events.onRefreshFilter();
    bumpStationsVersion();
    _changed();
  }

  void removeReceiveCountry(String code) {
    receiveCountries.remove(code);
    _matchCache.clear();
    _persist();
    _events.onRefreshFilter();
    bumpStationsVersion();
    _changed();
  }

  void setReceiveOthers(bool v) {
    receiveOthers = v;
    _matchCache.clear();
    _persist();
    _events.onRefreshFilter();
    bumpStationsVersion();
    _changed();
  }

  bool _matchReceiveFilter(String call) {
    if (receiveCountries.isEmpty) return true;
    final up = call.toUpperCase();
    final cached = _matchCache[up];
    if (cached != null) return cached;
    var ok = false;
    for (final code in receiveCountries) {
      final prefixes = countryCallPrefixes[code];
      if (prefixes == null) continue;
      for (final p in prefixes) {
        if (up.startsWith(p)) {
          ok = true;
          break;
        }
      }
      if (ok) break;
    }
    _putBounded(_matchCache, up, ok, _matchCacheCap);
    return ok;
  }

  void clearMatchCache() => _matchCache.clear();

  bool stationAllowed(String call) {
    final idx = stations.indexOfCall(call);
    if (idx < 0) return _matchReceiveFilter(call) || receiveOthers;
    return stationAllowedFor(stations[idx]);
  }

  bool stationAllowedFor(Station s) {
    if (s.favorite || s.manual) return true;
    if (_matchReceiveFilter(s.call)) return true;
    if (receiveOthers) {
      final tg = s.typeGroup;
      return tg == TypeGroup.infra ||
          tg == TypeGroup.wx ||
          tg == TypeGroup.fmo ||
          s.isAprslocusStation;
    }
    return false;
  }

  @override
  List<StationPoint> queryStationPoints({
    required GeoRect bounds,
    int recentHours = 0,
    bool Function(Station s)? where,
  }) {
    final out = <StationPoint>[];
    final recent = recentHours > 0;
    final cutoff = recent
        ? DateTime.now().subtract(Duration(hours: recentHours))
        : null;
    final me = _identity.myFullCall.toUpperCase();
    final hidden = mapHiddenTypes;
    final filter = stationFilter;
    final useFilter = applyFilterToMap && !filter.isEmpty;
    final wrap = bounds.west > bounds.east;
    for (final s in stations) {
      final lat = s.lat;
      final lng = s.lng;
      if (!lat.isFinite || !lng.isFinite) continue;
      if (lat == 0 && lng == 0) continue;
      if (lat < bounds.south || lat > bounds.north) continue;
      if (wrap
          ? (lng < bounds.west && lng > bounds.east)
          : (lng < bounds.west || lng > bounds.east)) {
        continue;
      }
      if (!stationAllowedFor(s)) continue;
      if (recent) {
        final keep = s.favorite ||
            s.manual ||
            s.call.toUpperCase() == me ||
            !s.lastHeard.isBefore(cutoff!);
        if (!keep) continue;
      }
      if (hidden.isNotEmpty && hidden.contains(s.typeGroup)) continue;
      if (mapOnlyOnAir && OnAirInfo.decode(s.comment) == null) continue;
      if (useFilter && !filter.matches(s)) continue;
      if (where != null && !where(s)) continue;
      out.add(StationPoint(lat, lng));
    }
    return out;
  }

  void toggleMapHiddenType(TypeGroup g) {
    if (!mapHiddenTypes.remove(g)) mapHiddenTypes.add(g);
    _persist();
  }

  void clearMapHiddenTypes() {
    if (mapHiddenTypes.isEmpty) return;
    mapHiddenTypes.clear();
    _persist();
  }

  void setStationFilter(StationFilter f) {
    if (f.key == stationFilter.key) return;
    stationFilter = f;
    bumpStationsVersion();
    _persist();
  }

  void setApplyFilterToMap(bool v) {
    if (v == applyFilterToMap) return;
    applyFilterToMap = v;
    bumpStationsVersion();
    _persist();
  }

  void setMapOnlyOnAir(bool v) {
    if (v == mapOnlyOnAir) return;
    mapOnlyOnAir = v;
    bumpStationsVersion();
    _persist();
  }

  void setStationSort(String v) {
    if (!stationSorts.contains(v) || v == stationSort) return;
    stationSort = v;
    _persist();
    _changed();
  }

  void setMaxPackets(int n) {
    maxPackets = n < 100 ? 100 : n;
    if (packets.length > maxPackets) {
      packets.removeRange(maxPackets, packets.length);
    }
    _persist();
    _changed();
  }

  void setMaxTrackPts(int n) {
    maxTrackPts = n < 20 ? 20 : n;
    for (final s in stations) {
      s.trimTrack(maxTrackPts);
    }
    _events.trimMyTrack(maxTrackPts);
    bumpStationsVersion();
    _persist();
    _changed();
  }

  void setMaxStations(int n) {
    maxStations = n < 50 ? 50 : n;
    if (stations.length > maxStations) {
      stations.sort((a, b) {
        final aKeep = a.favorite || a.manual;
        final bKeep = b.favorite || b.manual;
        if (aKeep != bKeep) return aKeep ? -1 : 1;
        return b.lastHeard.compareTo(a.lastHeard);
      });
      final keepers = stations.where((s) => s.favorite || s.manual).length;
      final needRemove = stations.length - maxStations;
      final canRemove = stations.length - keepers;
      if (needRemove > 0 && canRemove > 0) {
        final doRemove = needRemove < canRemove ? needRemove : canRemove;
        final start = stations.length - doRemove;
        final removed = [
          for (var i = start; i < stations.length; i++) stations[i].call,
        ];
        stations.removeRange(start, stations.length);
        for (final call in removed) {
          _removeStationCaches(call);
        }
        _persistDeleteNow(removed);
      } else if (!_useStationDb) {
        saveStations();
      }
      bumpStationsVersion();
    }
    _persist();
    _changed();
  }

  void setStationRetentionDays(int n) {
    stationRetentionDays = n.clamp(0, 3650);
    _persist();
    _changed();
  }

  int get prunableStationCount {
    if (stationRetentionDays <= 0) return 0;
    return _prunableStations(
      maxAge: Duration(days: stationRetentionDays),
      now: DateTime.now(),
    ).length;
  }

  int prunableStationCountFor(int days) {
    if (days <= 0) return 0;
    return _prunableStations(
      maxAge: Duration(days: days),
      now: DateTime.now(),
    ).length;
  }

  List<Station> _prunableStations({
    required Duration maxAge,
    required DateTime now,
  }) {
    final cutoff = now.subtract(maxAge);
    final self = _identity.myFullCall.toUpperCase();
    return stations
        .where((s) => !s.favorite && !s.manual)
        .where((s) => s.call.toUpperCase() != self)
        .where((s) => s.lastHeard.isBefore(cutoff))
        .toList();
  }

  int pruneOldStations([int? days]) {
    final d = days ?? stationRetentionDays;
    if (d <= 0) return 0;
    final doomed = _prunableStations(
      maxAge: Duration(days: d),
      now: DateTime.now(),
    );
    if (doomed.isEmpty) return 0;
    final calls = doomed.map((s) => s.call).toSet();
    stations.removeWhere((s) => calls.contains(s.call));
    for (final call in calls) {
      _removeStationCaches(call);
    }
    bumpStationsVersion();
    _persistDeleteNow(calls);
    _changed();
    return calls.length;
  }

  void autoPruneStations() {
    if (stationRetentionDays <= 0) return;
    final n = pruneOldStations(stationRetentionDays);
    if (n > 0) {
      _log(LogLevel.info, '数据维护',
          '自动清理 $stationRetentionDays 天前的台站：$n 个');
    }
  }

  void checkStationAchievement() {
    if (stations.length >= 500) {
      _events.onStationAchievement(stations.length);
    }
  }

  void toggleFavorite(String call) {
    final idx = stations.indexOfCall(call);
    if (idx >= 0) {
      stations[idx].favorite = !stations[idx].favorite;
      bumpStationsVersion();
      _changed();
      _persistUpsertNow(stations[idx]);
    }
  }

  void setFavorite(String call, bool on) {
    final c = call.trim().toUpperCase();
    if (c.isEmpty) return;
    final idx = stations.indexOfCall(c);
    if (idx >= 0) {
      if (stations[idx].favorite == on) return;
      stations[idx].favorite = on;
      bumpStationsVersion();
      _changed();
      _persistUpsertNow(stations[idx]);
      return;
    }
    if (on) addManualStation(c);
  }

  bool addManualStation(String call) {
    final c = call.trim().toUpperCase();
    if (c.isEmpty) return false;
    final idx = stations.indexOfCall(c);
    if (idx >= 0) {
      stations[idx].favorite = true;
      bumpStationsVersion();
      _changed();
      _persistUpsertNow(stations[idx]);
      return true;
    }
    final created = Station(
      call: c,
      symbol: '/',
      lat: 0,
      lng: 0,
      lastHeard: DateTime.now(),
      status: St.offline,
      comment: '手动添加',
      manual: true,
      favorite: true,
    );
    stations.add(created);
    checkStationAchievement();
    bumpStationsVersion();
    _changed();
    _persistUpsertNow(created);
    return true;
  }

  bool isStationIgnored(String call) =>
      ignoredStations.contains(call.toUpperCase());

  void setStationIgnored(String call, bool ignored) {
    final c = call.trim().toUpperCase();
    if (c.isEmpty) return;
    if (ignored) {
      ignoredStations.add(c);
    } else {
      ignoredStations.remove(c);
    }
    bumpStationsVersion();
    _changed();
    _saveIgnored();
  }

  void _saveIgnored() {
    if (!_detached) _events.saveIgnoredStations(ignoredStations.toList());
  }

  int mergeAcnStations(List<AcnStation> rows) {
    final mine = _identity.myFullCall.toUpperCase();
    var added = 0;
    for (final r in rows) {
      if (isStationIgnored(r.call)) continue;
      if (!_matchReceiveFilter(r.call)) continue;
      if (mine.isNotEmpty && r.call == mine) continue;
      final idx = stations.indexOfCall(r.call);
      if (idx >= 0) {
        final s = stations[idx];
        if (!r.lastSeen.isAfter(s.lastHeard)) continue;
        final moved =
            (s.lat - r.lat).abs() > 1e-6 || (s.lng - r.lng).abs() > 1e-6;
        s.lat = r.lat;
        s.lng = r.lng;
        s.alt = r.alt ?? s.alt;
        s.speed = r.speed ?? s.speed;
        s.course = r.course ?? s.course;
        if (r.comment.isNotEmpty) s.comment = r.comment;
        final wasOffline = DateTime.now().difference(s.lastHeard).inSeconds >=
            Station.onlineWindowSec;
        s.lastHeard = r.lastSeen;
        s.remote = true;
        if (moved &&
            (s.track.isEmpty ||
                haversine(s.track.last.lat, s.track.last.lng, r.lat, r.lng) >
                    0.02)) {
          s.appendTrack(TrackPt(r.lat, r.lng, r.lastSeen), maxTrackPts);
        }
        if (moved || wasOffline) bumpStationsVersion();
        if (_useStationDb) _stationStorage!.enqueueUpsert(s);
        continue;
      }
      if (stations.length >= maxStations) break;
      final speed = r.speed;
      final created = Station(
        call: r.call,
        symbol: r.symbol.isEmpty ? '/' : r.symbol,
        symbolTable: r.symbolTable.isEmpty ? '/' : r.symbolTable,
        lat: r.lat,
        lng: r.lng,
        alt: r.alt,
        speed: speed,
        course: r.course,
        comment: r.comment.isEmpty ? null : r.comment,
        lastHeard: r.lastSeen,
        status: speed == null
            ? St.online
            : (speed > 1.0 ? St.moving : St.stopped),
        track: [TrackPt(r.lat, r.lng, r.lastSeen)],
        remote: true,
      );
      stations.add(created);
      if (_useStationDb) _stationStorage!.enqueueUpsert(created);
      added++;
    }
    if (added > 0) {
      checkStationAchievement();
      bumpStationsVersion();
      _changed();
      if (!_useStationDb) saveStations();
    }
    return added;
  }

  Future<AcnSyncResult> syncAcnStations() async {
    if (_acnSyncing) return acnLast ?? const AcnSyncResult(added: 0, total: 0);
    if (_acn.acnServer.trim().isEmpty) {
      final r = const AcnSyncResult(added: 0, total: 0, error: 'no-server');
      acnLast = r;
      _changed();
      return r;
    }
    final account = _acn.acnAccount.trim();
    final password = _acn.acnPassword;
    if (account.isEmpty || password.isEmpty) {
      final r = const AcnSyncResult(added: 0, total: 0, error: 'no-account');
      acnLast = r;
      _changed();
      return r;
    }
    _acnSyncing = true;
    _changed();
    AcnSyncResult result;
    try {
      final rows = await _acn.fetchAcnStations(account: account, password: password);
      if (_detached) return const AcnSyncResult(added: 0, total: 0);
      final added = mergeAcnStations(rows);
      result = AcnSyncResult(added: added, total: rows.length);
      _log(LogLevel.info, 'APRSNETCN', '台站同步：${rows.length} 台，新增 $added');
    } catch (e) {
      if (_detached) return const AcnSyncResult(added: 0, total: 0);
      result = AcnSyncResult(added: 0, total: 0, error: _acn.acnErrorText(e));
      _log(LogLevel.error, 'APRSNETCN', '台站同步失败：${result.error}');
    } finally {
      _acnSyncing = false;
    }
    acnLast = result;
    _changed();
    return result;
  }

  bool get _useStationDb =>
      _stationStorage != null && _stationStorage.available;

  void _persistUpsert(Station s) {
    if (_useStationDb) {
      _stationStorage!.enqueueUpsert(s);
    } else {
      _scheduleStationsSave();
    }
  }

  void _persistUpsertNow(Station s) {
    if (_useStationDb) {
      _stationStorage!.enqueueUpsert(s);
    } else {
      saveStations();
    }
  }

  void _persistDeleteNow(Iterable<String> calls) {
    if (_useStationDb) {
      _stationStorage!.enqueueDeletes(calls);
    } else {
      saveStations();
    }
  }

  void saveStations() {
    if (_detached) return;
    if (_useStationDb) {
      if (stations.isEmpty) {
        unawaited(_stationStorage!.clear());
      } else {
        unawaited(_stationStorage!.replaceAll(List<Station>.of(stations)));
      }
      return;
    }
    unawaited(saveStationsNow());
  }

  Future<void> saveStationsNow() async {
    try {
      if (_useStationDb) {
        await _stationStorage!.flush();
        _stationsDirty = false;
        return;
      }
      final p = await _events.openStore();
      if (p == null) return;
      final rows = stations.map(stationToMap).toList(growable: false);
      final encoded = await _events.encodeStations(rows);
      await p.setString('stations', encoded);
      _stationsDirty = false;
    } catch (e) {
      stationStorageError = '$e';
    }
  }

  Future<String?> encodeBackupStations() async {
    if (!_useStationDb || stations.isEmpty) return null;
    final rows = stations.map(stationToMap).toList(growable: false);
    return _events.encodeStations(rows);
  }

  void _mergeLoadedStations(List<Station> parsed) {
    for (final saved in parsed) {
      final idx = stations.indexOfCall(saved.call);
      if (idx >= 0) {
        final s = stations[idx];
        s.favorite = saved.favorite;
        s.manual = saved.manual;
        s.remote = saved.remote;
        s.heardVia = saved.heardVia;
        s.path = saved.path;
        if (saved.toCall != null) s.toCall = saved.toCall;
        s.aprslocus = saved.aprslocus;
        if (saved.fmo != null) s.fmo = saved.fmo;
      } else {
        final sym = saved.symbol;
        final special = receiveOthers &&
            (sym == 'R' ||
                sym == '#' ||
                sym == 'W' ||
                sym == 'w' ||
                sym == 'i');
        if (!saved.favorite &&
            !saved.manual &&
            !_matchReceiveFilter(saved.call) &&
            !special) {
          continue;
        }
        stations.add(saved);
      }
    }
    checkStationAchievement();
  }

  Future<void> clearStationStorage() async {
    final storage = _stationStorage;
    if (storage != null && storage.available) {
      await storage.clear();
    }
  }

  Future<void> restoreStationsFromStore(KeyValueStore p) async {
    final json = p.getString('stations');
    await loadStations(p, preferPrefs: json != null && json.isNotEmpty);
  }

  Future<void> loadStations(
    KeyValueStore p, {
    bool preferPrefs = false,
  }) async {
    final storage = _stationStorage;
    if (storage != null && !storage.available) {
      try {
        await storage.init();
      } catch (e) {
        stationStorageError = '$e';
        _log(LogLevel.warn, '台站存储', '打开失败：$e');
      }
    }
    if (_useStationDb) {
      if (preferPrefs) {
        final json = p.getString('stations');
        if (json == null || json.isEmpty) return;
        List<Station> parsed;
        try {
          parsed = await _events.decodeStations(json);
        } catch (e) {
          stationStorageError = '$e';
          return;
        }
        _mergeLoadedStations(parsed);
        await storage!.replaceAll(List<Station>.of(stations));
        await p.remove('stations');
        return;
      }
      final stored = await storage!.loadAll();
      if (stored.isNotEmpty) {
        _mergeLoadedStations(stored);
        if (p.containsKey('stations')) {
          await p.remove('stations');
        }
        return;
      }
      final json = p.getString('stations');
      if (json == null || json.isEmpty) return;
      List<Station> parsed;
      try {
        parsed = await _events.decodeStations(json);
      } catch (e) {
        stationStorageError = '$e';
        return;
      }
      _mergeLoadedStations(parsed);
      await storage.replaceAll(List<Station>.of(stations));
      await p.remove('stations');
      return;
    }
    final json = p.getString('stations');
    if (json == null || json.isEmpty) return;
    List<Station> parsed;
    try {
      parsed = await _events.decodeStations(json);
    } catch (e) {
      stationStorageError = '$e';
      return;
    }
    _mergeLoadedStations(parsed);
  }

  Future<void> loadStationsSoon(KeyValueStore p) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (_events.isDisposed) return;
    await loadStations(p);
    autoPruneStations();
    bumpStationsVersion();
    _changed();
  }

  void _scheduleStationsSave() {
    if (_useStationDb) return;
    final now = DateTime.now();
    if (_lastStationsSave == null ||
        now.difference(_lastStationsSave!).inSeconds >= 10) {
      _lastStationsSave = now;
      saveStations();
    } else if (!_saveQueued) {
      _saveQueued = true;
      Future.delayed(const Duration(seconds: 10), () {
        _saveQueued = false;
        if (!_events.isDisposed && !_detached) saveStations();
      });
    }
  }

  Future<void> initPacketHistory() async {
    final repo = _packetRepository;
    if (repo == null) return;
    try {
      await repo.init();
      final rows = await repo.recent(
          limit: maxPackets > 300 ? 300 : maxPackets);
      if (_detached || _events.isDisposed || rows.isEmpty) return;
      final seen = packets
          .map((p) => '${p.time.millisecondsSinceEpoch}|${p.raw}')
          .toSet();
      final add = rows
          .where((p) => !seen.contains('${p.time.millisecondsSinceEpoch}|${p.raw}'))
          .toList();
      packets
        ..addAll(add)
        ..sort((a, b) => b.time.compareTo(a.time));
      packetHistoryLoaded = add.length;
      if (packets.length > maxPackets) {
        packets.removeRange(maxPackets, packets.length);
      }
      _notifyRx();
    } catch (e) {
      packetHistoryError = '$e';
      _log(LogLevel.warn, '数据包历史', '打开失败：$e');
    }
  }

  void pushPacket(
    Packet p, {
    bool deferNotify = false,
    bool deferAchievement = false,
  }) {
    if (_detached) return;
    final recovered = p.source == DeviceSources.k10History;
    final oldestMatch = p.time.subtract(_k10PacketMatchWindow);
    final duplicate = packets
        .takeWhile((other) => !other.time.isBefore(oldestMatch))
        .any((other) => _matchesRecoveredPacket(p, other));
    if (!duplicate) {
      if (packets.isEmpty || !packets.first.time.isAfter(p.time)) {
        packets.insert(0, p);
      } else {
        var lo = 1;
        var hi = packets.length;
        while (lo < hi) {
          final mid = (lo + hi) >> 1;
          if (packets[mid].time.isAfter(p.time)) {
            lo = mid + 1;
          } else {
            hi = mid;
          }
        }
        packets.insert(lo, p);
      }
      final repo = _packetRepository;
      if (repo != null) unawaited(repo.insert(p));
      if (packets.length > maxPackets) packets.removeLast();
    }
    if (!recovered) {
      packetsRx++;
      _events.noteSubscriptions(p);
      if (!deferAchievement) {
        _events.bumpAchievement('worldListener');
      }
      final now = DateTime.now();
      _rxTimes.add(now);
      _pruneRxTimes(now);
    } else if (duplicate) {
      return;
    }
    if (!deferNotify) _notifyRx();
  }

  static const _k10PacketMatchWindow = Duration(seconds: 2);

  static bool _matchesRecoveredPacket(Packet packet, Packet other) {
    final recovered = packet.source == DeviceSources.k10History;
    final otherRecovered = other.source == DeviceSources.k10History;
    if ((!recovered && !otherRecovered) ||
        packet.raw.trim() != other.raw.trim()) {
      return false;
    }
    final difference = packet.time.difference(other.time).abs();
    return recovered && otherRecovered
        ? difference == Duration.zero
        : difference <= _k10PacketMatchWindow;
  }

  Future<bool> _hasStoredRecoveredPacket(Packet packet) async {
    final repo = _packetRepository;
    if (repo == null || !repo.available) return false;
    try {
      final stored = await repo.between(
        packet.time.subtract(_k10PacketMatchWindow),
        packet.time.add(_k10PacketMatchWindow),
      );
      return stored.any((other) => _matchesRecoveredPacket(packet, other));
    } catch (e) {
      _log(LogLevel.warn, '数据包历史', '查重失败：$e');
      return false;
    }
  }

  void clearPackets() {
    packets.clear();
    packetsRx = 0;
    _acn.resetAcnRx();
    _changed();
  }

  void clearStations() {
    stations.clear();
    _pendingFmo.clear();
    _apStatusCache.clear();
    bumpStationsVersion();
    if (_useStationDb) {
      unawaited(_stationStorage!.clear());
    } else {
      saveStations();
    }
    _changed();
  }

  void _noteHeard(String line, String? source) {
    final gt = line.indexOf('>');
    if (gt <= 0) return;
    final call = line.substring(0, gt).trim();
    _events.onHeardObserved(line, call, source);
    _heardCache.add(call.toUpperCase());
    _heardCacheAt = DateTime.now();
  }

  Set<String> _heardActive() {
    final now = DateTime.now();
    if (now.difference(_heardCacheAt).inMilliseconds > 1000) {
      _heardCache = _events.activeHeard();
      _heardCacheAt = now;
    }
    return _heardCache;
  }

  int get igateHeardCount => _heardActive().length;

  bool _isMainMirror(String line) {
    final at = _mainLines[line];
    return at != null && DateTime.now().difference(at).inSeconds < 60;
  }

  void _noteMainLine(String line) {
    final now = DateTime.now();
    _mainLines[line] = now;
    if (_mainLines.length > 400) {
      _mainLines.removeWhere((_, t) => now.difference(t).inSeconds >= 60);
    }
  }

  void onAprsLine(
    String line, {
    required bool rf,
    String source = 'local',
    bool fromAcn = false,
  }) {
    if (_detached) return;
    applyParsedBatch([
      parseAprsLine(
        line,
        rf: rf,
        source: source,
        fromAcn: fromAcn,
      ),
    ]);
  }

  void applyParsedBatch(List<ParsedAprsLine> batch) {
    if (_detached || batch.isEmpty) return;
    var versionDirty = false;
    var rxDirty = false;
    var changedDirty = false;
    var saveDirty = false;
    var worldPackets = 0;

    for (final item in batch) {
      if (_detached) break;
      final line = item.raw;
      final rf = item.rf;
      final source = item.source;
      final fromAcn = item.fromAcn;
      _rxSource = source;
      if (fromAcn && _isMainMirror(line)) continue;
      if (fromAcn && !item.isServerLine) _acn.bumpAcnRx();
      if (!fromAcn) _noteMainLine(line);
      if (!fromAcn) {
        if (rf) {
          _gate.gateRfToIs(line, source: source);
        } else if (source == _srcAprsIs) {
          _gate.observeInternetForGate(line);
          _gate.gateIsToRf(line);
        }
      }
      try {
        if (item.isServerLine) {
          if (fromAcn) {
            _acn.noteAcnServerLine(line);
            continue;
          }
          _gate.handleServerLine(line, rf: rf, source: source);
          continue;
        }
        if (item.src.isEmpty) continue;
        final src = item.src;
        final body = item.body;
        final path = item.path;
        final toCall = item.toCall;
        final relay = item.relay;
        if (!fromAcn) {
          _gate.observeRf(line, '$src>${item.outerToCall}:$body',
              rf: rf, source: source);
        }
        if (rf) _noteHeard(line, source);
        final type = item.type;
        var info = body;
        if (path.isNotEmpty &&
            path.toUpperCase() != 'APRS' &&
            path.toUpperCase() != 'TCPIP*') {
          info = '$info  ·  [via $path]';
        }

        if (body.startsWith('>')) {
          int? si;
          final stText = item.statusText;
          if (stText != null) {
            si = stations.indexOfCall(src);
            if (si >= 0) {
              stations[si].statusText = stText;
              _stationsDirty = true;
              _persistUpsert(stations[si]);
            }
          }
          final apInfo = item.apStatus;
          if (apInfo != null) {
            _applyApStatus(src, apInfo, stationIndex: si);
          }
        }

        final fmo = item.fmoStatus;
        if (fmo != null) {
          if (_applyFmoStatus(src, fmo)) {
            versionDirty = true;
            rxDirty = true;
          }
          info = fmo.entries.map((e) => '${e.key}:${e.value}').join(' · ');
        }

        final t = item.telemetry;
        if (t != null) {
          final cur = _telemetry.putIfAbsent(src.toUpperCase(), () => t);
          if (!identical(cur, t)) cur.copyReport(t);
          _trimTelemetry();
          info = '遥测 T#${t.sequence}';
          changedDirty = true;
        }

        final meta = item.telemetryMeta;
        final telemetryMeta = meta != null && _applyParsedTelemetryMeta(meta);
        if (telemetryMeta) {
          info = '遥测定义';
          changedDirty = true;
        }

        if (!telemetryMeta && body.startsWith(':')) {
          final replaced = _gate.handleIncomingMessage(src, body,
              rf: rf, source: source);
          if (replaced != null) info = replaced;
        }

        if (item.isPositionBody) {
          final p = item.position;
          if (p != null) {
            final res = _applyUpsertStation(
              src,
              p,
              raw: line,
              path: path.isEmpty ? null : path,
              toCall: toCall,
              fromServer: fromAcn,
              via: fromAcn ? _srcAcn : source,
              preParsedFmo: item.isFmo,
              preParsedAprsLocus: item.isAprslocus,
              preCleanedComment: item.cleanedComment,
              preParsedFmoInfo: item.fmoPosInfo,
              preParsedApInfo: item.apPosInfo,
            );
            if (res.bumpedVersion) versionDirty = true;
            if (res.notifyRx) rxDirty = true;
            if (res.saveNeeded) saveDirty = true;
            info = _positionPacketInfo(p, path);
          } else {
            info = '位置包(未解析: 压缩格式或异常)';
            _log(LogLevel.debug, '解析', '位置包解析失败: $src ${_trunc(body)}');
          }
        }

        if (relay.isNotEmpty) info = '$info  ·  [转递 $relay]';

        pushPacket(
          Packet(
            line.trim(),
            src,
            'APRS',
            type,
            DateTime.fromMillisecondsSinceEpoch(item.receivedAtMs),
            source: _rxSource,
            info: info.length > 80 ? info.substring(0, 80) : info,
          ),
          deferNotify: true,
          deferAchievement: true,
        );
        worldPackets++;
        rxDirty = true;
      } catch (e) {
        _log(LogLevel.debug, '解析', '数据包处理异常: $e');
      }
    }

    if (worldPackets > 0) {
      _events.bumpAchievement('worldListener', by: worldPackets);
    }

    if (versionDirty) bumpStationsVersion();
    if (changedDirty) _changed();
    if (rxDirty) _notifyRx();
    if (saveDirty || _stationsDirty) {
      _stationsDirty = false;
      _scheduleStationsSave();
    }
  }

  bool _applyParsedTelemetryMeta(({String to, String text}) meta) {
    final t = _telemetry.putIfAbsent(meta.to, () => AprsTelemetry(meta.to));
    t.applyMetadata(meta.text);
    _trimTelemetry();
    _log(LogLevel.info, '遥测', '收到 ${meta.to} 的遥测定义：${meta.text.split(',').first}');
    return true;
  }

  static bool _isPositionBody(String body) => isAprsPositionBody(body);

  static String _positionPacketInfo(ParsedPos position, String path) =>
      '${position.lat.toStringAsFixed(4)}, ${position.lng.toStringAsFixed(4)}'
      '${position.speed != null ? ' · ${position.speed!.toStringAsFixed(0)}km/h' : ''}'
      '${path.isNotEmpty ? ' · [via $path]' : ''}';

  Future<void> mergeK10HistoryReports(List<K10HistoryEntry> entries) async {
    if (_detached) return;
    final reports = entries
        .where((entry) =>
            entry.ring == K10HistoryRing.reports && entry.time != null)
        .toList()
      ..sort((a, b) => a.seconds.compareTo(b.seconds));
    final candidates = <Packet>[];
    for (final entry in reports) {
      final header = unwrapThirdParty(splitTnc2Header(entry.line));
      if (header.src.isEmpty) continue;
      final heardAt = entry.time!;
      final position = _isPositionBody(header.body)
          ? parseAprsPosition(header.body, dest: header.toCall)
          : null;
      var info = header.body;
      if (position != null &&
          position.lat.isFinite &&
          position.lng.isFinite &&
          position.lat.abs() <= 90 &&
          position.lng.abs() <= 180) {
        upsertStation(
          header.src,
          position,
          raw: entry.line,
          path: header.path.isEmpty ? null : header.path,
          toCall: header.toCall,
          via: DeviceSources.k10,
          heardAt: heardAt,
        );
        info = _positionPacketInfo(position, header.path);
      }
      final packet = Packet(
        entry.line,
        header.src,
        'APRS',
        packetType(header.body),
        heardAt,
        info: info.length > 80 ? info.substring(0, 80) : info,
        source: DeviceSources.k10History,
      );
      if (!packets.any((other) => _matchesRecoveredPacket(packet, other))) {
        candidates.add(packet);
      }
    }
    if (candidates.isEmpty) return;
    final repo = _packetRepository;
    if (repo != null && !repo.available) {
      try {
        await repo.init();
      } catch (e) {
        _log(LogLevel.warn, '数据包历史', '打开失败：$e');
      }
    }
    final stored = await Future.wait(candidates.map(_hasStoredRecoveredPacket));
    for (var i = 0; i < candidates.length; i++) {
      if (!stored[i]) pushPacket(candidates[i]);
    }
  }

  static String packetType(String body) => aprsPacketType(body);

  static ({String src, String body, String path, String toCall})
      splitTnc2Header(String line) => splitAprsTnc2Header(line);

  static ({String src, String body, String path, String toCall, String relay})
      unwrapThirdParty(
    ({String src, String body, String path, String toCall}) outer,
  ) =>
          unwrapAprsThirdParty(outer);

  void _applyApStatus(String call, Map<String, String> info,
      {int? stationIndex}) {
    _putBounded(_apStatusCache, call, info, _statusCacheCap);
    final idx = stationIndex ?? stations.indexOfCall(call);
    if (idx >= 0) {
      stations[idx].aprslocus = {...?stations[idx].aprslocus, ...info};
      _persistUpsert(stations[idx]);
    }
  }

  bool _applyFmoStatus(String call, Map<String, String> info) {
    final idx = stations.indexOfCall(call);
    if (idx < 0) {
      _putBounded(_pendingFmo, call, info, _statusCacheCap);
      return false;
    }
    final s = stations[idx];
    s.lastHeard = DateTime.now();
    s.fmo = {...?s.fmo, ...info};
    if (info['地区'] != null) s.comment = info['地区'];
    stations[idx] = s;
    _persistUpsert(s);
    return true;
  }

  void upsertStation(
    String call,
    ParsedPos p, {
    String? raw,
    String? path,
    String? toCall,
    bool fromServer = false,
    String? via,
    DateTime? heardAt,
  }) {
    final res = _applyUpsertStation(
      call,
      p,
      raw: raw,
      path: path,
      toCall: toCall,
      fromServer: fromServer,
      via: via,
      heardAt: heardAt,
    );
    if (res.bumpedVersion) bumpStationsVersion();
    if (res.notifyRx) _notifyRx();
    if (res.saveNeeded) {
      _stationsDirty = false;
      _scheduleStationsSave();
    }
  }

  ({bool bumpedVersion, bool notifyRx, bool saveNeeded}) _applyUpsertStation(
    String call,
    ParsedPos p, {
    String? raw,
    String? path,
    String? toCall,
    bool fromServer = false,
    String? via,
    DateTime? heardAt,
    bool? preParsedFmo,
    bool? preParsedAprsLocus,
    String? preCleanedComment,
    Map<String, String>? preParsedFmoInfo,
    Map<String, String>? preParsedApInfo,
  }) {
    if (_detached || isStationIgnored(call)) {
      return (bumpedVersion: false, notifyRx: false, saveNeeded: false);
    }
    final idx = stations.indexOfCall(call);
    final rawUp = raw?.toUpperCase() ?? '';
    if (receiveCountries.isNotEmpty) {
      final matched = _matchReceiveFilter(call);
      final special =
          receiveOthers &&
          (rawUp.contains('APFMO') ||
              rawUp.contains('APRSLOCUS') ||
              rawUp.contains('APALOC') ||
              p.symbol == 'i' ||
              p.symbol == 'R' ||
              p.symbol == '#' ||
              p.symbol == 'W' ||
              p.symbol == 'w');
      if (!matched && !special) {
        if (idx >= 0 &&
            (stations[idx].favorite || stations[idx].manual)) {
        } else {
          return (bumpedVersion: false, notifyRx: false, saveNeeded: false);
        }
      }
    }
    if (heardAt != null &&
        idx >= 0 &&
        !heardAt.isAfter(stations[idx].lastHeard)) {
      if (_insertHistoricalTrackPoint(stations[idx], p, heardAt)) {
        return (bumpedVersion: true, notifyRx: true, saveNeeded: false);
      }
      return (bumpedVersion: false, notifyRx: false, saveNeeded: false);
    }
    final isFmo = preParsedFmo ?? detectFmoPosition(raw: raw, p: p);
    final isAprslocus =
        preParsedAprsLocus ?? detectAprsLocusPosition(rawUp: rawUp, p: p);
    final symbol = p.symbol;
    final symbolTable = p.symbolTable;
    final comment = preCleanedComment ??
        (isFmo ? cleanFmoComment(p.comment) : p.comment);
    Map<String, String>? apInfo;
    if (preParsedApInfo != null) {
      apInfo = Map<String, String>.of(preParsedApInfo);
    } else if (isAprslocus && p.comment != null) {
      apInfo = parseAprsLocusPosInfo(p.comment!, p);
    }
    Map<String, String>? fmoInfo;
    if (isFmo && p.comment != null) {
      fmoInfo = preParsedFmoInfo != null
          ? Map<String, String>.of(preParsedFmoInfo)
          : parseFmoPosInfo(p.comment!);
      final pending = _pendingFmo.remove(call);
      if (pending != null) fmoInfo.addAll(pending);
      if (fmoInfo.isEmpty) fmoInfo['类型'] = 'FMO';
    } else if (_pendingFmo.containsKey(call)) {
      fmoInfo = _pendingFmo.remove(call);
    } else if (isFmo) {
      fmoInfo = <String, String>{'类型': 'FMO'};
    }
    final cachedAp = _apStatusCache[call];
    if (cachedAp != null) apInfo = {...?apInfo, ...cachedAp};
    final now = DateTime.now();
    final positionTime = heardAt ?? now;
    var bumped = false;
    if (idx >= 0) {
      final s = stations[idx];
      final moved =
          (s.lat - p.lat).abs() > 1e-6 || (s.lng - p.lng).abs() > 1e-6;
      s.remote = fromServer;
      if (via != null) s.heardVia = via;
      final oldStatus = s.status;
      final oldSym = s.symbol;
      final oldSymT = s.symbolTable;
      final wasOffline = oldStatus == St.offline ||
          now.difference(s.lastHeard).inSeconds >= Station.onlineWindowSec;
      s.lat = p.lat;
      s.lng = p.lng;
      s.lastHeard = positionTime;
      s.symbolTable = symbolTable;
      s.symbol = symbol;
      if (path != null) s.path = path;
      if (toCall != null && toCall.isNotEmpty) s.toCall = toCall;
      if (fmoInfo != null) s.fmo = {...?s.fmo, ...fmoInfo};
      if (apInfo != null) s.aprslocus = {...?s.aprslocus, ...apInfo};
      if (comment != null) s.comment = comment;
      if (p.speed != null) s.speed = p.speed;
      if (p.course != null) s.course = p.course;
      if (p.alt != null) s.alt = p.alt;
      if (s.status == St.offline) s.status = St.online;
      if (p.speed != null) {
        s.status = p.speed! > 1.0 ? St.moving : St.stopped;
      }
      if (s.track.isEmpty ||
          haversine(s.track.last.lat, s.track.last.lng, p.lat, p.lng) > 0.02) {
        s.appendTrack(TrackPt(p.lat, p.lng, positionTime), maxTrackPts);
      }
      if (p.speed != null || p.alt != null) {
        s.appendTelemetry(
          TelemetryPt(positionTime, speed: p.speed, alt: p.alt),
          200,
        );
      }
      stations[idx] = s;
      if (moved ||
          heardAt != null ||
          wasOffline ||
          s.status != oldStatus ||
          s.symbol != oldSym ||
          s.symbolTable != oldSymT) {
        bumped = true;
      }
      _stationsDirty = true;
      _persistUpsert(s);
    } else {
      if (stations.length >= maxStations) {
        final evictable = <Station>[];
        Station? oldest;
        for (final s in stations) {
          if (s.favorite || s.manual) continue;
          evictable.add(s);
          if (oldest == null || s.lastHeard.isBefore(oldest.lastHeard)) {
            oldest = s;
          }
        }
        if (heardAt != null &&
            (oldest == null || !heardAt.isAfter(oldest.lastHeard))) {
          return (bumpedVersion: false, notifyRx: false, saveNeeded: false);
        }
        if (evictable.isNotEmpty) {
          final maxEvict =
              (maxStations * 0.05).floor().clamp(1, evictable.length);
          evictable.sort((a, b) => a.lastHeard.compareTo(b.lastHeard));
          final doomed = <String>{};
          for (var i = 0; i < maxEvict; i++) {
            if (heardAt != null && !evictable[i].lastHeard.isBefore(heardAt)) {
              break;
            }
            doomed.add(evictable[i].call);
          }
          stations.removeWhere((s) => doomed.contains(s.call));
          for (final evictedCall in doomed) {
            _removeStationCaches(evictedCall);
          }
          if (_useStationDb) _stationStorage!.enqueueDeletes(doomed);
        }
      }
      bumped = true;
      final created = Station(
        call: call,
        symbol: symbol,
        symbolTable: symbolTable,
        lat: p.lat,
        lng: p.lng,
        alt: p.alt,
        speed: p.speed,
        course: p.course,
        comment: comment ?? '在线',
        lastHeard: positionTime,
        status: St.online,
        track: [TrackPt(p.lat, p.lng, positionTime)],
        telemetry: (p.speed != null || p.alt != null)
            ? <TelemetryPt>[
                TelemetryPt(positionTime, speed: p.speed, alt: p.alt),
              ]
            : const [],
        fmo: fmoInfo,
        aprslocus: apInfo,
        path: path,
        toCall: toCall,
        remote: fromServer,
        heardVia: via,
      );
      stations.add(created);
      checkStationAchievement();
      _stationsDirty = true;
      _persistUpsert(created);
    }
    return (bumpedVersion: bumped, notifyRx: true, saveNeeded: _stationsDirty);
  }

  bool _insertHistoricalTrackPoint(Station station, ParsedPos p, DateTime time) {
    final track = station.track;
    final next = track.indexWhere((point) => !point.time.isBefore(time));
    final index = next < 0 ? track.length : next;
    if (index == 0 && track.length >= maxTrackPts) return false;
    if (index > 0 &&
        haversine(track[index - 1].lat, track[index - 1].lng, p.lat, p.lng) <=
            0.02) {
      return false;
    }
    final nearbyInTime = track.skip(index).takeWhile(
      (point) => point.time.difference(time) <= const Duration(seconds: 2),
    );
    if (nearbyInTime.any((point) =>
        (point.lat - p.lat).abs() < 1e-6 &&
        (point.lng - p.lng).abs() < 1e-6)) {
      return false;
    }
    station.insertTrackAt(index, TrackPt(p.lat, p.lng, time), maxTrackPts);
    return true;
  }

  String? _trunc(String? c) {
    if (c == null) return null;
    return c.length > 60 ? '${c.substring(0, 57)}…' : c;
  }

  int _computeStatusSig() {
    final now = _clock.now();
    final window = Station.onlineWindowSec;
    final expiry = _statusSigExpiry;
    if (_statusSigCacheValid &&
        _statusSigVersion == stationsVersion &&
        _statusSigWindowSec == window &&
        (expiry == null || now.isBefore(expiry))) {
      return _statusSigCache;
    }
    final windowDur = Duration(seconds: window);
    var h = 0;
    DateTime? nextExpiry;
    for (final s in stations) {
      final st = s.effectiveStatusAt(now);
      h = h * 31 + st.index;
      if (st != St.offline) {
        final exp = s.lastHeard.add(windowDur);
        if (nextExpiry == null || exp.isBefore(nextExpiry)) nextExpiry = exp;
      }
    }
    _statusSigCache = h;
    _statusSigCacheValid = true;
    _statusSigVersion = stationsVersion;
    _statusSigWindowSec = window;
    _statusSigExpiry = nextExpiry;
    return h;
  }

  bool bumpStatusVersionIfChanged() {
    final sig = _computeStatusSig();
    if (!_statusSigInit) {
      _statusSigInit = true;
      _statusSig = sig;
      return false;
    }
    if (sig != _statusSig) {
      _statusSig = sig;
      bumpStationsVersion();
      return true;
    }
    return false;
  }

  void _refreshStats() {
    if (_statVersion == stationsVersion) return;
    _statVersion = stationsVersion;
    final now = _clock.now();
    var o = 0, m = 0, s = 0;
    for (final x in stations) {
      switch (x.effectiveStatusAt(now)) {
        case St.moving:
          m++;
          o++;
          break;
        case St.stopped:
          s++;
          o++;
          break;
        case St.online:
          o++;
          break;
        default:
          break;
      }
    }
    _onlineCount = o;
    _movingCount = m;
    _stoppedCount = s;
  }

  int get online {
    _refreshStats();
    return _onlineCount;
  }

  int get moving {
    _refreshStats();
    return _movingCount;
  }

  int get stoppedCount {
    _refreshStats();
    return _stoppedCount;
  }

  static Map<String, Object?> stationToMap(Station s) => {
        'call': s.call,
        'symbol': s.symbol,
        if (s.symbolTable != '/') 'symbolTable': s.symbolTable,
        'lat': s.lat,
        'lng': s.lng,
        'lastHeard': s.lastHeard.millisecondsSinceEpoch,
        'status': s.status.index,
        'comment': s.comment,
        'favorite': s.favorite,
        'manual': s.manual,
        if (s.remote) 'remote': true,
        if (s.heardVia != null) 'via': s.heardVia,
        if (s.path != null) 'path': s.path,
        if (s.toCall != null && s.toCall!.isNotEmpty) 'toCall': s.toCall,
        if (s.fmo != null) 'fmo': s.fmo,
        if (s.aprslocus != null) 'aprslocus': s.aprslocus,
      };

  static String encodeSavedStations(List<Map<String, Object?>> rows) =>
      jsonEncode(rows);

  static List<Station> parseSavedStations(String json) {
    final out = <Station>[];
    final list = jsonDecode(json) as List;
    for (final j in list) {
      final m = j as Map<String, dynamic>;
      final apMap = m['aprslocus'];
      final fmoMap = m['fmo'];
      final toCall = m['toCall'] as String?;
      out.add(Station(
        call: m['call'] as String,
        symbol: m['symbol'] as String? ?? '/',
        symbolTable: m['symbolTable'] as String? ?? '/',
        lat: (m['lat'] as num?)?.toDouble() ?? 0,
        lng: (m['lng'] as num?)?.toDouble() ?? 0,
        lastHeard: DateTime.fromMillisecondsSinceEpoch(
          m['lastHeard'] as int? ?? 0,
        ),
        status: St.values[m['status'] as int? ?? 0],
        comment: m['comment'] as String?,
        favorite: m['favorite'] as bool? ?? false,
        manual: m['manual'] as bool? ?? false,
        remote: m['remote'] as bool? ?? false,
        heardVia: m['via'] as String?,
        path: m['path'] as String?,
        toCall: (toCall != null && toCall.isNotEmpty) ? toCall : null,
        fmo: fmoMap is Map
            ? fmoMap.map((k, v) => MapEntry(k.toString(), v.toString()))
            : null,
        aprslocus: apMap is Map
            ? apMap.map((k, v) => MapEntry(k.toString(), v.toString()))
            : null,
      ));
    }
    return out;
  }
}
