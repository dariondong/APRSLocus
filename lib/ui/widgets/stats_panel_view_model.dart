import '../../domain/repositories/station_stats_repository.dart';
import '../../model/station.dart';
import '../../utils/geo.dart';
import '../view_models/view_model.dart';

class StationStatsDist {
  final String name;
  final int count;

  const StationStatsDist(this.name, this.count);
}

class StationStatsState {
  final int totalRx;
  final int totalTx;
  final int perMin;
  final int total;
  final int online;
  final int moving;
  final int stopped;
  final int offline;
  final List<StationStatsDist> types;
  final List<StationStatsDist> grids;
  final List<StationStatsDist> devs;
  final int aprslocus;
  final String? farCall;
  final double? farKm;
  final DateTime? lastHeard;
  final String? lastCall;
  final bool connected;
  final int maxStations;
  final String? myGrid;
  final int packetsCount;

  StationStatsState({
    this.totalRx = 0,
    this.totalTx = 0,
    this.perMin = 0,
    this.total = 0,
    this.online = 0,
    this.moving = 0,
    this.stopped = 0,
    this.offline = 0,
    List<StationStatsDist> types = const [],
    List<StationStatsDist> grids = const [],
    List<StationStatsDist> devs = const [],
    this.aprslocus = 0,
    this.farCall,
    this.farKm,
    this.lastHeard,
    this.lastCall,
    this.connected = false,
    this.maxStations = 0,
    this.myGrid,
    this.packetsCount = 0,
  })  : types = List<StationStatsDist>.unmodifiable(types),
        grids = List<StationStatsDist>.unmodifiable(grids),
        devs = List<StationStatsDist>.unmodifiable(devs);

  const StationStatsState.initial()
      : totalRx = 0,
        totalTx = 0,
        perMin = 0,
        total = 0,
        online = 0,
        moving = 0,
        stopped = 0,
        offline = 0,
        types = const [],
        grids = const [],
        devs = const [],
        aprslocus = 0,
        farCall = null,
        farKm = null,
        lastHeard = null,
        lastCall = null,
        connected = false,
        maxStations = 0,
        myGrid = null,
        packetsCount = 0;

  int get onlineRatePct => total <= 0 ? 0 : (online * 100 / total).round();
}

typedef DeviceClassKeyResolver = String? Function(Station station);

class _CachedStationAggregate {
  final int total;
  final int online;
  final int moving;
  final int stopped;
  final int offline;
  final List<StationStatsDist> types;
  final List<StationStatsDist> grids;
  final List<StationStatsDist> devs;
  final int aprslocus;
  final String? farCall;
  final double? farKm;
  final DateTime? lastHeard;
  final String? lastCall;

  const _CachedStationAggregate({
    required this.total,
    required this.online,
    required this.moving,
    required this.stopped,
    required this.offline,
    required this.types,
    required this.grids,
    required this.devs,
    required this.aprslocus,
    required this.farCall,
    required this.farKm,
    required this.lastHeard,
    required this.lastCall,
  });
}

class StationStatsViewModel extends ViewModel<StationStatsState> {
  final StationStatsRepository _repo;
  final DeviceClassKeyResolver? _resolveDeviceClassKey;

  int _cacheSig = -1;
  _CachedStationAggregate? _cachedAgg;
  bool _disposed = false;

  StationStatsViewModel({
    required this._repo,
    this._resolveDeviceClassKey,
  }) : super(const StationStatsState.initial()) {
    _repo.addListener(_onRepoChanged);
    _sync();
  }

  void _onRepoChanged() {
    if (_disposed) return;
    _sync();
  }

  static bool _validCoord(double lat, double lng) {
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return false;
    if (lat.abs() < 0.01 && lng.abs() < 0.01) return false;
    return true;
  }

  static String typeName(TypeGroup t) {
    switch (t) {
      case TypeGroup.mobile:
        return 'mobile';
      case TypeGroup.fixed:
        return 'fixed';
      case TypeGroup.infra:
        return 'infra';
      case TypeGroup.wx:
        return 'wx';
      case TypeGroup.fmo:
        return 'fmo';
      case TypeGroup.other:
        return 'other';
    }
  }

  _CachedStationAggregate _aggregateStations() {
    final sig = Object.hash(
      _repo.stationsVersion,
      _repo.packetsRx,
      _repo.receiveOthers,
      Object.hashAll(_repo.receiveCountries),
      _repo.myHasFix,
      _repo.myLat,
      _repo.myLng,
    );
    if (sig == _cacheSig && _cachedAgg != null) {
      return _cachedAgg!;
    }

    var online = 0;
    var moving = 0;
    var stopped = 0;
    var offline = 0;
    final gridCount = <String, int>{};
    final typeCount = <TypeGroup, int>{};
    final devCount = <String, int>{};
    var aprslocus = 0;
    String? farCall;
    double? farKm;
    DateTime? lastHeard;
    String? lastCall;

    final hasMe =
        _repo.myHasFix && _repo.myLat != null && _repo.myLng != null;

    for (final s in _repo.stations) {
      if (!_repo.stationAllowedFor(s)) continue;

      switch (s.effectiveStatus) {
        case St.moving:
          moving++;
          online++;
          break;
        case St.stopped:
          stopped++;
          online++;
          break;
        case St.online:
          online++;
          break;
        case St.offline:
        case St.emergency:
          offline++;
          break;
      }

      typeCount[s.typeGroup] = (typeCount[s.typeGroup] ?? 0) + 1;

      final k = _resolveDeviceClassKey?.call(s);
      if (k != null && k.isNotEmpty) {
        devCount[k] = (devCount[k] ?? 0) + 1;
      }

      if (s.isAprslocusStation) aprslocus++;

      final g = maidenhead(s.lat, s.lng, 4);
      gridCount[g] = (gridCount[g] ?? 0) + 1;

      if (lastHeard == null || s.lastHeard.isAfter(lastHeard)) {
        lastHeard = s.lastHeard;
        lastCall = s.call;
      }
      if (hasMe &&
          s.effectiveStatus != St.offline &&
          _validCoord(s.lat, s.lng)) {
        final d = haversine(_repo.myLat!, _repo.myLng!, s.lat, s.lng);
        if (farKm == null || d > farKm) {
          farKm = d;
          farCall = s.call;
        }
      }
    }

    List<StationStatsDist> dist(Map<String, int> m) {
      final l = m.entries.map((e) => StationStatsDist(e.key, e.value)).toList()
        ..sort((a, b) {
          final c = b.count.compareTo(a.count);
          return c != 0 ? c : a.name.compareTo(b.name);
        });
      return l;
    }

    const typeOrder = <TypeGroup>[
      TypeGroup.mobile,
      TypeGroup.fixed,
      TypeGroup.infra,
      TypeGroup.wx,
      TypeGroup.fmo,
      TypeGroup.other,
    ];
    final types = <StationStatsDist>[
      for (final t in typeOrder)
        if ((typeCount[t] ?? 0) > 0)
          StationStatsDist(typeName(t), typeCount[t]!),
    ];

    final agg = _CachedStationAggregate(
      total: _repo.stations.length,
      online: online,
      moving: moving,
      stopped: stopped,
      offline: offline,
      types: types,
      grids: dist(gridCount),
      devs: dist(devCount),
      aprslocus: aprslocus,
      farCall: farCall,
      farKm: farKm,
      lastHeard: lastHeard,
      lastCall: lastCall,
    );
    _cacheSig = sig;
    _cachedAgg = agg;
    return agg;
  }

  void _sync() {
    if (_disposed) return;
    final agg = _aggregateStations();
    final hasMe =
        _repo.myHasFix && _repo.myLat != null && _repo.myLng != null;
    state = StationStatsState(
      totalRx: _repo.packetsRx,
      totalTx: _repo.packetsTx,
      perMin: _repo.rxPerMin,
      total: agg.total,
      online: agg.online,
      moving: agg.moving,
      stopped: agg.stopped,
      offline: agg.offline,
      types: agg.types,
      grids: agg.grids,
      devs: agg.devs,
      aprslocus: agg.aprslocus,
      farCall: agg.farCall,
      farKm: agg.farKm,
      lastHeard: agg.lastHeard,
      lastCall: agg.lastCall,
      connected: _repo.connected,
      maxStations: _repo.maxStations,
      myGrid: hasMe ? maidenhead(_repo.myLat!, _repo.myLng!, 4) : null,
      packetsCount: _repo.packets.length,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_onRepoChanged);
    super.dispose();
  }
}
