import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../contracts/packet_dao.dart';
import '../../model/packet.dart';

class SqlitePacketDao implements PacketDao {
  SqlitePacketDao({
    String? path,
    this.keepDays = 30,
    this.maxRows = 50000,
    this.flushDelay = const Duration(seconds: 3),
  }) : _pathOverride = path;

  final String? _pathOverride;
  final int keepDays;
  final int maxRows;
  final Duration flushDelay;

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
        path = p.join(dir.path, 'packets.db');
      }
      final db = await _open(path);
      _db = db;
      lastError = null;
      await _runSerialized(() async {
        await _pruneLocked(keepDays: keepDays, maxRows: maxRows);
        await _flushLocked();
      });
    } catch (e) {
      lastError = '$e';
      final db = _db;
      _db = null;
      if (db != null) {
        try {
          await db.close();
        } catch (_) {}
      }
      _flushTimer?.cancel();
      _flushTimer = null;
      rethrow;
    }
  }

  Future<Database> _open(String path) async {
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.rawQuery('PRAGMA journal_mode = WAL');
        await db.rawQuery('PRAGMA synchronous = NORMAL');
      },
      onCreate: (db, _) async {
        await db.execute('''
CREATE TABLE packets(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  at INTEGER NOT NULL,
  raw TEXT NOT NULL,
  src TEXT NOT NULL,
  dest TEXT NOT NULL,
  type TEXT NOT NULL,
  source TEXT NOT NULL,
  info TEXT
)''');
        await db.execute('CREATE INDEX idx_packets_at ON packets(at)');
        await db.execute('CREATE INDEX idx_packets_source ON packets(source)');
      },
    );
  }

  void _scheduleFlushTimer() {
    if (_db == null || _flushTimer != null) return;
    _flushTimer = Timer(flushDelay, () {
      _flushTimer = null;
      unawaited(_flush().catchError((_) {}));
    });
  }

  @override
  Future<void> insert(Packet packet) async {
    if (_db == null || _closing != null) return;
    _pending.add({
      'at': packet.time.millisecondsSinceEpoch,
      'raw': packet.raw,
      'src': packet.src,
      'dest': packet.dest,
      'type': packet.type,
      'source': packet.source,
      'info': packet.info,
    });
    _scheduleFlushTimer();
    if (_pending.length >= 200) {
      try {
        await _flush();
      } catch (_) {}
    }
  }

  Future<void> _flush() {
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
    if (db == null || _pending.isEmpty) return;
    final rows = List<Map<String, Object?>>.of(_pending);
    _pending.clear();
    final batch = db.batch();
    for (final row in rows) {
      batch.insert('packets', row, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    try {
      await batch.commit(noResult: true);
    } catch (_) {
      if (_db != null) {
        _pending.insertAll(0, rows);
        _scheduleFlushTimer();
      }
      rethrow;
    }
  }

  @override
  Future<List<Packet>> recent({int limit = 300}) {
    return _runSerialized(() async {
      await _flushLocked();
      final db = _db;
      if (db == null) return const <Packet>[];
      final rows = await db.query('packets',
          orderBy: 'at DESC', limit: limit <= 0 ? 300 : limit);
      return rows.map(_packet).toList();
    });
  }

  @override
  Future<List<Packet>> between(DateTime from, DateTime to,
      {int limit = 5000}) {
    return _runSerialized(() async {
      await _flushLocked();
      final db = _db;
      if (db == null) return const <Packet>[];
      final rows = await db.query(
        'packets',
        where: 'at >= ? AND at <= ?',
        whereArgs: [from.millisecondsSinceEpoch, to.millisecondsSinceEpoch],
        orderBy: 'at ASC',
        limit: limit,
      );
      return rows.map(_packet).toList();
    });
  }

  Packet _packet(Map<String, Object?> row) => Packet(
        row['raw'] as String? ?? '',
        row['src'] as String? ?? '',
        row['dest'] as String? ?? '',
        row['type'] as String? ?? '',
        DateTime.fromMillisecondsSinceEpoch((row['at'] as int?) ?? 0),
        source: row['source'] as String? ?? 'local',
        info: row['info'] as String?,
      );

  @override
  Future<int> count() {
    return _runSerialized(() async {
      await _flushLocked();
      final db = _db;
      if (db == null) return 0;
      final rows = await db.rawQuery('SELECT COUNT(*) AS n FROM packets');
      return (rows.first['n'] as int?) ?? 0;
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
      await db.delete('packets');
    });
  }

  @override
  Future<void> prune({int keepDays = 30, int maxRows = 50000}) {
    return _runSerialized(
      () => _pruneLocked(keepDays: keepDays, maxRows: maxRows),
    );
  }

  Future<void> _pruneLocked({int keepDays = 30, int maxRows = 50000}) async {
    final db = _db;
    if (db == null) return;
    final cutoff = DateTime.now()
        .subtract(Duration(days: keepDays))
        .millisecondsSinceEpoch;
    await db.delete('packets', where: 'at < ?', whereArgs: [cutoff]);
    await db.rawDelete('''
DELETE FROM packets WHERE id NOT IN (
  SELECT id FROM packets ORDER BY at DESC LIMIT ?
)''', [maxRows]);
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
      } catch (_) {}
    }
    await _runSerialized(() async {
      _flushTimer?.cancel();
      _flushTimer = null;
      final db = _db;
      if (db == null) return;
      try {
        await _flushLocked();
      } catch (_) {
        _flushTimer?.cancel();
        _flushTimer = null;
      }
      _db = null;
      try {
        await db.close();
      } catch (_) {}
    });
  }
}

PacketDao createPacketDao() => SqlitePacketDao();
