import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../model/station.dart';
import '../contracts/station_dao.dart';

class SqliteStationDao implements StationDao {
  SqliteStationDao({
    String? path,
    this.flushDelay = const Duration(seconds: 2),
    this.flushBatchSize = 200,
  }) : _pathOverride = path;

  final String? _pathOverride;
  final Duration flushDelay;
  final int flushBatchSize;

  Database? _db;
  Future<void>? _opening;
  Future<void>? _closing;
  Future<void> _serial = Future<void>.value();
  String? lastError;
  final Map<String, Map<String, Object?>> _pendingUpserts = {};
  final Set<String> _pendingDeletes = {};
  Timer? _flushTimer;

  @override
  bool get available => _db != null;

  Future<T> _runSerialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _serial = _serial.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stack) {
        completer.completeError(error, stack);
      }
    });
    return completer.future;
  }

  @override
  Future<void> init() {
    if (_db != null) return Future<void>.value();
    final opening = _opening;
    if (opening != null) return opening;
    late final Future<void> future;
    final closing = _closing;
    if (closing != null) {
      future = closing
          .then((_) => _init(), onError: (_) => _init())
          .whenComplete(() {
        if (identical(_opening, future)) _opening = null;
      });
    } else {
      future = _init().whenComplete(() {
        if (identical(_opening, future)) _opening = null;
      });
    }
    _opening = future;
    return future;
  }

  Future<void> _init() async {
    try {
      if (!Platform.isAndroid && !Platform.isIOS) {
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
      }
      final String path;
      if (_pathOverride != null) {
        path = _pathOverride;
      } else {
        final dir = await getApplicationSupportDirectory();
        await dir.create(recursive: true);
        path = p.join(dir.path, 'stations.db');
      }
      final db = await _open(path);
      _db = db;
      lastError = null;
      await _runSerialized(_flushLocked);
    } catch (e) {
      lastError = '$e';
      final db = _db;
      _db = null;
      if (db != null) {
        try {
          await db.close();
        } catch (closeErr) {
          lastError = '$closeErr';
        }
      }
      _flushTimer?.cancel();
      _flushTimer = null;
      rethrow;
    }
  }

  Future<Database> _open(String path) {
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.rawQuery('PRAGMA journal_mode = WAL');
        await db.rawQuery('PRAGMA synchronous = NORMAL');
        await db.rawQuery('PRAGMA cache_size = -16384');
        await db.rawQuery('PRAGMA wal_autocheckpoint = 4000');
      },
      onCreate: (db, _) async {
        await db.execute('''
CREATE TABLE stations(
  call TEXT PRIMARY KEY,
  symbol TEXT NOT NULL,
  symbol_table TEXT NOT NULL,
  lat REAL NOT NULL,
  lng REAL NOT NULL,
  last_heard INTEGER NOT NULL,
  status INTEGER NOT NULL,
  comment TEXT,
  favorite INTEGER NOT NULL,
  manual INTEGER NOT NULL,
  remote INTEGER NOT NULL,
  via TEXT,
  path TEXT,
  to_call TEXT,
  fmo_json TEXT,
  aprslocus_json TEXT
)''');
        await db.execute(
          'CREATE INDEX idx_stations_last_heard ON stations(last_heard)',
        );
      },
    );
  }

  void _scheduleFlushTimer() {
    if (_db == null || _flushTimer != null) return;
    _flushTimer = Timer(flushDelay, () {
      _flushTimer = null;
      unawaited(flush().catchError((Object e) {
        lastError = '$e';
      }));
    });
  }

  Map<String, Object?> _rowOf(Station s) => {
        'call': s.call,
        'symbol': s.symbol,
        'symbol_table': s.symbolTable,
        'lat': s.lat,
        'lng': s.lng,
        'last_heard': s.lastHeard.millisecondsSinceEpoch,
        'status': s.status.index,
        'comment': s.comment,
        'favorite': s.favorite ? 1 : 0,
        'manual': s.manual ? 1 : 0,
        'remote': s.remote ? 1 : 0,
        'via': s.heardVia,
        'path': s.path,
        'to_call': s.toCall,
        'fmo_json': s.fmo == null ? null : jsonEncode(s.fmo),
        'aprslocus_json': s.aprslocus == null ? null : jsonEncode(s.aprslocus),
      };

  Map<String, String>? _decodeStringMap(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry('$k', '$v'));
      }
      return null;
    } catch (e) {
      lastError = '$e';
      return null;
    }
  }

  Station _stationFromRow(Map<String, Object?> row) {
    final statusIdx = row['status'] as int? ?? 0;
    final status = statusIdx >= 0 && statusIdx < St.values.length
        ? St.values[statusIdx]
        : St.offline;
    final toCall = row['to_call'] as String?;
    return Station(
      call: row['call'] as String,
      symbol: row['symbol'] as String? ?? '/',
      symbolTable: row['symbol_table'] as String? ?? '/',
      lat: (row['lat'] as num?)?.toDouble() ?? 0,
      lng: (row['lng'] as num?)?.toDouble() ?? 0,
      lastHeard: DateTime.fromMillisecondsSinceEpoch(
        row['last_heard'] as int? ?? 0,
      ),
      status: status,
      comment: row['comment'] as String?,
      favorite: (row['favorite'] as int? ?? 0) != 0,
      manual: (row['manual'] as int? ?? 0) != 0,
      remote: (row['remote'] as int? ?? 0) != 0,
      heardVia: row['via'] as String?,
      path: row['path'] as String?,
      toCall: (toCall != null && toCall.isNotEmpty) ? toCall : null,
      fmo: _decodeStringMap(row['fmo_json'] as String?),
      aprslocus: _decodeStringMap(row['aprslocus_json'] as String?),
    );
  }

  @override
  void enqueueUpsert(Station station) {
    if (_db == null || _closing != null) return;
    _pendingDeletes.remove(station.call);
    _pendingUpserts[station.call] = _rowOf(station);
    _scheduleFlushTimer();
    if (_pendingUpserts.length + _pendingDeletes.length >= flushBatchSize) {
      unawaited(flush().catchError((Object e) {
        lastError = '$e';
      }));
    }
  }

  @override
  void enqueueDelete(String call) {
    if (_db == null || _closing != null) return;
    _pendingUpserts.remove(call);
    _pendingDeletes.add(call);
    _scheduleFlushTimer();
    if (_pendingUpserts.length + _pendingDeletes.length >= flushBatchSize) {
      unawaited(flush().catchError((Object e) {
        lastError = '$e';
      }));
    }
  }

  @override
  void enqueueDeletes(Iterable<String> calls) {
    if (_db == null || _closing != null) return;
    var added = false;
    for (final call in calls) {
      _pendingUpserts.remove(call);
      _pendingDeletes.add(call);
      added = true;
    }
    if (!added) return;
    _scheduleFlushTimer();
    if (_pendingUpserts.length + _pendingDeletes.length >= flushBatchSize) {
      unawaited(flush().catchError((Object e) {
        lastError = '$e';
      }));
    }
  }

  @override
  Future<void> flush() {
    if (_db == null || _closing != null) {
      _flushTimer?.cancel();
      _flushTimer = null;
      return Future<void>.value();
    }
    return _runSerialized(_flushLocked);
  }

  Future<void> _flushLocked() async {
    _flushTimer?.cancel();
    _flushTimer = null;
    final db = _db;
    if (db == null || (_pendingUpserts.isEmpty && _pendingDeletes.isEmpty)) {
      return;
    }
    final upserts = Map<String, Map<String, Object?>>.of(_pendingUpserts);
    final deletes = Set<String>.of(_pendingDeletes);
    _pendingUpserts.clear();
    _pendingDeletes.clear();
    final batch = db.batch();
    if (deletes.isNotEmpty) {
      final deleteList = deletes.toList(growable: false);
      const chunkSize = 500;
      for (var i = 0; i < deleteList.length; i += chunkSize) {
        final end = i + chunkSize < deleteList.length
            ? i + chunkSize
            : deleteList.length;
        final chunk = deleteList.sublist(i, end);
        final placeholders = List<String>.filled(chunk.length, '?').join(',');
        batch.delete(
          'stations',
          where: 'call IN ($placeholders)',
          whereArgs: chunk,
        );
      }
    }
    for (final row in upserts.values) {
      batch.insert('stations', row, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    try {
      await batch.commit(noResult: true);
    } catch (e) {
      lastError = '$e';
      if (_db != null) {
        for (final entry in upserts.entries) {
          if (!_pendingDeletes.contains(entry.key)) {
            _pendingUpserts.putIfAbsent(entry.key, () => entry.value);
          }
        }
        for (final call in deletes) {
          if (!_pendingUpserts.containsKey(call)) {
            _pendingDeletes.add(call);
          }
        }
        _scheduleFlushTimer();
      }
      rethrow;
    }
  }

  @override
  Future<List<Station>> loadAll() {
    return _runSerialized(() async {
      await _flushLocked();
      final db = _db;
      if (db == null) return const <Station>[];
      final rows = await db.query('stations', orderBy: 'last_heard DESC');
      return rows.map(_stationFromRow).toList();
    });
  }

  @override
  Future<void> replaceAll(List<Station> stations) {
    final rows = stations.map(_rowOf).toList(growable: false);
    return _runSerialized(() async {
      _flushTimer?.cancel();
      _flushTimer = null;
      _pendingUpserts.clear();
      _pendingDeletes.clear();
      final db = _db;
      if (db == null) return;
      await db.transaction((txn) async {
        await txn.delete('stations');
        final batch = txn.batch();
        for (final row in rows) {
          batch.insert(
            'stations',
            row,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        await batch.commit(noResult: true);
      });
    });
  }

  @override
  Future<void> clear() {
    return _runSerialized(() async {
      _flushTimer?.cancel();
      _flushTimer = null;
      _pendingUpserts.clear();
      _pendingDeletes.clear();
      final db = _db;
      if (db == null) return;
      await db.delete('stations');
    });
  }

  @override
  Future<void> close() {
    final closing = _closing;
    if (closing != null) return closing;
    late final Future<void> future;
    future = _close().whenComplete(() {
      if (identical(_closing, future)) _closing = null;
    });
    _closing = future;
    return future;
  }

  Future<void> _close() async {
    final opening = _opening;
    if (opening != null) {
      try {
        await opening;
      } catch (e) {
        lastError = '$e';
      }
    }
    await _runSerialized(() async {
      _flushTimer?.cancel();
      _flushTimer = null;
      final db = _db;
      if (db == null) return;
      try {
        await _flushLocked();
      } catch (e) {
        lastError = '$e';
        _flushTimer?.cancel();
        _flushTimer = null;
      }
      _db = null;
      try {
        await db.close();
      } catch (e) {
        lastError = '$e';
      }
    });
  }
}

StationDao createStationDao() => SqliteStationDao();
