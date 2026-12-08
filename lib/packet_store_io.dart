import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'models.dart';
import 'packet_store_base.dart';

/// 数据包历史：SQLite。
///
/// 移动端走 sqflite 插件，桌面走 sqflite_common_ffi；Web 没有文件系统，
/// 由 conditional import 换成 [NoopPacketStore]。
class SqlitePacketStore implements PacketStore {
  SqlitePacketStore({
    String? path,
    this.keepDays = 30,
    this.maxRows = 50000,
  }) : _pathOverride = path;

  final String? _pathOverride;
  final int keepDays;
  final int maxRows;

  Database? _db;
  Future<void>? _opening;
  String? lastError;
  final List<Map<String, Object?>> _pending = [];
  Timer? _flushTimer;

  @override
  bool get available => true;

  @override
  Future<void> init() async {
    try {
      await _init();
    } catch (e) {
      lastError = '$e';
      rethrow;
    }
  }

  Future<void> _init() async {
    if (_db != null) return;
    final opening = _opening;
    if (opening != null) return opening;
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
    _opening = _open(path);
    await _opening;
    _opening = null;
    await prune(keepDays: keepDays, maxRows: maxRows);
    await _flush();
  }

  Future<void> _open(String path) async {
    _db = await openDatabase(
      path,
      version: 1,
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

  @override
  Future<void> insert(Packet packet) async {
    // DB 还没开好也先入队：启动最初几秒的包不能丢。
    _pending.add({
      'at': packet.time.millisecondsSinceEpoch,
      'raw': packet.raw,
      'src': packet.src,
      'dest': packet.dest,
      'type': packet.type,
      'source': packet.source,
      'info': packet.info,
    });
    // 只入队，不在这里主动 init：init 失败时 unawaited 的 future 会变成
    // 未处理异步错误（测试会报 "failed after completion"）。等正常启动流程来开。
    if (_db == null) return;
    // 收包洪峰时一包一次写盘太贵：攒 1 秒批量提交。
    _flushTimer ??= Timer(const Duration(seconds: 1), _flush);
    if (_pending.length >= 200) await _flush();
  }

  Future<void> _flush() async {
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
    await batch.commit(noResult: true);
  }

  @override
  Future<List<Packet>> recent({int limit = 300}) async {
    await _flush();
    final db = _db;
    if (db == null) return const [];
    final rows = await db.query('packets',
        orderBy: 'at DESC', limit: limit <= 0 ? 300 : limit);
    return rows.map(_packet).toList();
  }

  @override
  Future<List<Packet>> between(DateTime from, DateTime to,
      {int limit = 5000}) async {
    await _flush();
    final db = _db;
    if (db == null) return const [];
    final rows = await db.query(
      'packets',
      where: 'at >= ? AND at <= ?',
      whereArgs: [from.millisecondsSinceEpoch, to.millisecondsSinceEpoch],
      orderBy: 'at ASC',
      limit: limit,
    );
    return rows.map(_packet).toList();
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
  Future<int> count() async {
    await _flush();
    final db = _db;
    if (db == null) return 0;
    final rows = await db.rawQuery('SELECT COUNT(*) AS n FROM packets');
    return (rows.first['n'] as int?) ?? 0;
  }

  @override
  Future<void> clear() async {
    _pending.clear();
    final db = _db;
    if (db == null) return;
    await db.delete('packets');
  }

  @override
  Future<void> prune({int keepDays = 30, int maxRows = 50000}) async {
    final db = _db;
    if (db == null) return;
    final cutoff = DateTime.now()
        .subtract(Duration(days: keepDays))
        .millisecondsSinceEpoch;
    await db.delete('packets', where: 'at < ?', whereArgs: [cutoff]);
    // 总量上限：只保留最新的 maxRows 条（按 at 倒序）。
    await db.rawDelete('''
DELETE FROM packets WHERE id NOT IN (
  SELECT id FROM packets ORDER BY at DESC LIMIT ?
)''', [maxRows]);
  }

  @override
  Future<void> close() async {
    await _flush();
    await _db?.close();
    _db = null;
  }
}

PacketStore createPacketStore() => SqlitePacketStore();
