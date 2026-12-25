import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../model/track_log.dart';
import '../contracts/track_log_dao.dart';

class SqliteTrackLogDao implements TrackLogDao {
  SqliteTrackLogDao({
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
  final List<Map<String, Object?>> _pending = [];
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
        path = p.join(dir.path, 'tracks.db');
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
      },
      onCreate: (db, _) async {
        await db.execute('''
CREATE TABLE track_points(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day TEXT NOT NULL,
  t INTEGER NOT NULL,
  lat REAL NOT NULL,
  lng REAL NOT NULL,
  v REAL NOT NULL,
  c REAL,
  a REAL,
  acc REAL NOT NULL,
  hr INTEGER
)''');
        await db.execute(
          'CREATE INDEX idx_track_points_day_t ON track_points(day, t)',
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

  Map<String, Object?> _rowOf(String day, TrackLogPoint point) => {
        'day': day,
        't': point.time.millisecondsSinceEpoch,
        'lat': point.lat,
        'lng': point.lng,
        'v': point.speedKmh,
        'c': point.course,
        'a': point.alt,
        'acc': point.accuracyM,
        'hr': point.hr,
      };

  TrackLogPoint _pointFromRow(Map<String, Object?> row) => TrackLogPoint(
        lat: (row['lat'] as num).toDouble(),
        lng: (row['lng'] as num).toDouble(),
        time: DateTime.fromMillisecondsSinceEpoch(row['t'] as int),
        speedKmh: (row['v'] as num?)?.toDouble() ?? 0,
        course: (row['c'] as num?)?.toDouble(),
        alt: (row['a'] as num?)?.toDouble(),
        accuracyM: (row['acc'] as num?)?.toDouble() ?? 0,
        hr: row['hr'] as int?,
      );

  @override
  void enqueuePoint(String day, TrackLogPoint point) {
    if (_db == null || _closing != null) return;
    _pending.add(_rowOf(day, point));
    _scheduleFlushTimer();
    if (_pending.length >= flushBatchSize) {
      unawaited(flush().catchError((Object e) {
        lastError = '$e';
      }));
    }
  }

  @override
  Future<void> flush() {
    final closing = _closing;
    if (closing != null) return closing;
    if (_db == null) {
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
    if (db == null || _pending.isEmpty) return;
    final rows = List<Map<String, Object?>>.of(_pending);
    _pending.clear();
    final batch = db.batch();
    for (final row in rows) {
      batch.insert('track_points', row);
    }
    try {
      await batch.commit(noResult: true);
    } catch (e) {
      lastError = '$e';
      if (_db != null) {
        _pending.insertAll(0, rows);
        _scheduleFlushTimer();
      }
      rethrow;
    }
  }

  @override
  Future<void> replaceDay(String day, List<TrackLogPoint> points) {
    final rows = [for (final pt in points) _rowOf(day, pt)];
    return _runSerialized(() async {
      final removed = <Map<String, Object?>>[];
      _pending.removeWhere((row) {
        if (row['day'] == day) {
          removed.add(row);
          return true;
        }
        return false;
      });
      try {
        await _flushLocked();
        final db = _db;
        if (db == null) {
          if (removed.isNotEmpty) _pending.insertAll(0, removed);
          return;
        }
        await db.transaction((txn) async {
          await txn.delete('track_points', where: 'day = ?', whereArgs: [day]);
          final batch = txn.batch();
          for (final row in rows) {
            batch.insert('track_points', row);
          }
          await batch.commit(noResult: true);
        });
      } catch (e) {
        lastError = '$e';
        if (_db != null && removed.isNotEmpty) {
          _pending.insertAll(0, removed);
          _scheduleFlushTimer();
        }
        rethrow;
      }
    });
  }

  @override
  Future<DayTrack?> loadDay(String day) {
    return _runSerialized(() async {
      await _flushLocked();
      final db = _db;
      if (db == null) return null;
      final rows = await db.query(
        'track_points',
        where: 'day = ?',
        whereArgs: [day],
        orderBy: 't ASC, id ASC',
      );
      if (rows.isEmpty) return null;
      return DayTrack(day, rows.map(_pointFromRow).toList());
    });
  }

  @override
  Future<List<DayTrack>> loadAll() {
    return _runSerialized(() async {
      await _flushLocked();
      final db = _db;
      if (db == null) return const <DayTrack>[];
      final rows = await db.query(
        'track_points',
        orderBy: 'day DESC, t ASC, id ASC',
      );
      if (rows.isEmpty) return const <DayTrack>[];
      final out = <DayTrack>[];
      String? currentDay;
      var currentPoints = <TrackLogPoint>[];
      for (final row in rows) {
        final day = row['day'] as String;
        if (day != currentDay) {
          if (currentDay != null) {
            out.add(DayTrack(currentDay, currentPoints));
          }
          currentDay = day;
          currentPoints = <TrackLogPoint>[];
        }
        currentPoints.add(_pointFromRow(row));
      }
      if (currentDay != null) {
        out.add(DayTrack(currentDay, currentPoints));
      }
      return out;
    });
  }

  @override
  Future<Set<String>> dayKeys() {
    return _runSerialized(() async {
      await _flushLocked();
      final db = _db;
      if (db == null) return const <String>{};
      final rows = await db.rawQuery('SELECT DISTINCT day FROM track_points');
      return {for (final row in rows) row['day'] as String};
    });
  }

  @override
  Future<void> deleteDay(String day) {
    return _runSerialized(() async {
      _pending.removeWhere((row) => row['day'] == day);
      final db = _db;
      if (db == null) return;
      await db.delete('track_points', where: 'day = ?', whereArgs: [day]);
    });
  }

  @override
  Future<void> clear() {
    return _runSerialized(() async {
      _flushTimer?.cancel();
      _flushTimer = null;
      _pending.clear();
      final db = _db;
      if (db == null) return;
      await db.delete('track_points');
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

TrackLogDao createTrackLogDao({String? path}) => SqliteTrackLogDao(path: path);
