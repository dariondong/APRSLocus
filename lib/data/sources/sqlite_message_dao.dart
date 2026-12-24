import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../contracts/message_dao.dart';

class _MsgOp {
  const _MsgOp.insert(this.row, this.maxMessages) : isInsert = true;
  const _MsgOp.update(this.row)
      : isInsert = false,
        maxMessages = 0;

  final bool isInsert;
  final Map<String, Object?> row;
  final int maxMessages;
}

class SqliteMessageDao implements MessageDao {
  SqliteMessageDao({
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

  final List<_MsgOp> _pendingMsgOps = [];
  final Map<String, Map<String, Object?>> _pendingGroupUpserts = {};
  final Set<String> _pendingGroupDeletes = {};
  Timer? _flushTimer;

  @override
  bool get available => _db != null;

  int get _pendingCount =>
      _pendingMsgOps.length +
      _pendingGroupUpserts.length +
      _pendingGroupDeletes.length;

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
        path = p.join(dir.path, 'messages.db');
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
CREATE TABLE messages(
  seq INTEGER PRIMARY KEY AUTOINCREMENT,
  from_call TEXT NOT NULL,
  to_call TEXT NOT NULL,
  text TEXT NOT NULL,
  time INTEGER NOT NULL,
  sent INTEGER NOT NULL,
  msg_id TEXT,
  acked INTEGER NOT NULL,
  k10_tx TEXT,
  tries INTEGER NOT NULL,
  group_id TEXT,
  system_msg INTEGER NOT NULL,
  sent_as TEXT,
  type TEXT,
  lat REAL,
  lng REAL,
  station_call TEXT
)''');
        await db.execute(
          'CREATE INDEX idx_messages_time ON messages(time DESC, seq DESC)',
        );
        await db.execute(
          'CREATE INDEX idx_messages_group ON messages(group_id)',
        );
        await db.execute('''
CREATE TABLE chat_groups(
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  group_call TEXT NOT NULL,
  owner TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  member_status_json TEXT NOT NULL,
  active_members_json TEXT NOT NULL,
  blocked_members_json TEXT NOT NULL
)''');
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

  Map<String, Object?> _msgRow(AprsMsg m) => {
        'from_call': m.from,
        'to_call': m.to,
        'text': m.text,
        'time': m.time.millisecondsSinceEpoch,
        'sent': m.sent ? 1 : 0,
        'msg_id': m.id,
        'acked': m.acked ? 1 : 0,
        'k10_tx': m.k10Tx?.name,
        'tries': m.tries,
        'group_id': m.groupId,
        'system_msg': m.system ? 1 : 0,
        'sent_as': m.sentAs,
        'type': m.type,
        'lat': m.lat,
        'lng': m.lng,
        'station_call': m.stationCall,
      };

  AprsMsg _msgFromRow(Map<String, Object?> row) {
    final k10Raw = row['k10_tx'] as String?;
    return AprsMsg(
      row['from_call'] as String,
      row['to_call'] as String,
      row['text'] as String,
      DateTime.fromMillisecondsSinceEpoch(row['time'] as int),
      sent: (row['sent'] as int? ?? 0) != 0,
      id: row['msg_id'] as String?,
      acked: (row['acked'] as int? ?? 0) != 0,
      k10Tx: switch (k10Raw) {
        'queued' || 'unconfirmed' => K10MessageTx.unconfirmed,
        'accepted' => K10MessageTx.accepted,
        _ => null,
      },
      tries: (row['tries'] as num?)?.toInt() ?? 0,
      groupId: row['group_id'] as String?,
      system: (row['system_msg'] as int? ?? 0) != 0,
      sentAs: row['sent_as'] as String?,
      type: row['type'] as String?,
      lat: (row['lat'] as num?)?.toDouble(),
      lng: (row['lng'] as num?)?.toDouble(),
      stationCall: row['station_call'] as String?,
    );
  }

  Map<String, Object?> _groupRow(ChatGroup g) => {
        'id': g.id,
        'name': g.name,
        'group_call': g.groupCall,
        'owner': g.owner,
        'created_at': g.createdAt.millisecondsSinceEpoch,
        'member_status_json': jsonEncode(
          g.memberStatus.map((k, v) => MapEntry(k, v.index)),
        ),
        'active_members_json': jsonEncode(g.activeMembers.toList()),
        'blocked_members_json': jsonEncode(g.blockedMembers.toList()),
      };

  ChatGroup _groupFromRow(Map<String, Object?> row) {
    final statusMap = <String, GroupMemberStatus>{};
    final statusRaw = row['member_status_json'] as String? ?? '{}';
    final decodedStatus = jsonDecode(statusRaw);
    if (decodedStatus is Map) {
      decodedStatus.forEach((k, v) {
        final idx = (v as num).toInt();
        if (idx >= 0 && idx < GroupMemberStatus.values.length) {
          statusMap['$k'] = GroupMemberStatus.values[idx];
        }
      });
    }
    Set<String> decodeSet(String key) {
      final raw = row[key] as String? ?? '[]';
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return {for (final e in decoded) '$e'};
      }
      return <String>{};
    }

    return ChatGroup(
      id: row['id'] as String,
      name: row['name'] as String,
      groupCall: row['group_call'] as String,
      owner: row['owner'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
      memberStatus: statusMap,
      activeMembers: decodeSet('active_members_json'),
      blockedMembers: decodeSet('blocked_members_json'),
    );
  }

  @override
  void enqueueInsertMessage(AprsMsg message, {int maxMessages = 1000}) {
    if (_db == null || _closing != null) return;
    _pendingMsgOps.add(_MsgOp.insert(_msgRow(message), maxMessages));
    _scheduleFlushTimer();
    if (_pendingCount >= flushBatchSize) {
      unawaited(flush().catchError((Object e) {
        lastError = '$e';
      }));
    }
  }

  @override
  void enqueueUpdateMessage(AprsMsg message) {
    if (_db == null || _closing != null) return;
    _pendingMsgOps.add(_MsgOp.update(_msgRow(message)));
    _scheduleFlushTimer();
    if (_pendingCount >= flushBatchSize) {
      unawaited(flush().catchError((Object e) {
        lastError = '$e';
      }));
    }
  }

  @override
  void enqueueUpsertGroup(ChatGroup group) {
    if (_db == null || _closing != null) return;
    _pendingGroupDeletes.remove(group.id);
    _pendingGroupUpserts[group.id] = _groupRow(group);
    _scheduleFlushTimer();
    if (_pendingCount >= flushBatchSize) {
      unawaited(flush().catchError((Object e) {
        lastError = '$e';
      }));
    }
  }

  @override
  void enqueueDeleteGroup(String groupId) {
    if (_db == null || _closing != null) return;
    _pendingGroupUpserts.remove(groupId);
    _pendingGroupDeletes.add(groupId);
    _scheduleFlushTimer();
    if (_pendingCount >= flushBatchSize) {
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
    if (db == null || _pendingCount == 0) return;

    final ops = List<_MsgOp>.of(_pendingMsgOps);
    final groupUpserts = Map<String, Map<String, Object?>>.of(
      _pendingGroupUpserts,
    );
    final groupDeletes = Set<String>.of(_pendingGroupDeletes);
    _pendingMsgOps.clear();
    _pendingGroupUpserts.clear();
    _pendingGroupDeletes.clear();

    var pruneLimit = 0;
    final batch = db.batch();
    for (final op in ops) {
      if (op.isInsert) {
        batch.insert('messages', op.row);
        if (op.maxMessages > 0) {
          pruneLimit = op.maxMessages;
        }
      } else {
        batch.update(
          'messages',
          {
            'acked': op.row['acked'],
            'k10_tx': op.row['k10_tx'],
            'tries': op.row['tries'],
          },
          where: 'from_call = ? AND to_call = ? AND time = ? AND sent = ? AND text = ?',
          whereArgs: [
            op.row['from_call'],
            op.row['to_call'],
            op.row['time'],
            op.row['sent'],
            op.row['text'],
          ],
        );
      }
    }
    if (pruneLimit > 0) {
      batch.rawDelete(
        '''
DELETE FROM messages WHERE seq NOT IN (
  SELECT seq FROM messages ORDER BY time DESC, seq DESC LIMIT ?
)''',
        [pruneLimit],
      );
    }
    for (final id in groupDeletes) {
      batch.delete('chat_groups', where: 'id = ?', whereArgs: [id]);
    }
    for (final row in groupUpserts.values) {
      batch.insert(
        'chat_groups',
        row,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    try {
      await batch.commit(noResult: true);
    } catch (e) {
      lastError = '$e';
      if (_db != null) {
        _pendingMsgOps.insertAll(0, ops);
        for (final entry in groupUpserts.entries) {
          if (!_pendingGroupDeletes.contains(entry.key)) {
            _pendingGroupUpserts.putIfAbsent(entry.key, () => entry.value);
          }
        }
        for (final id in groupDeletes) {
          if (!_pendingGroupUpserts.containsKey(id)) {
            _pendingGroupDeletes.add(id);
          }
        }
        _scheduleFlushTimer();
      }
      rethrow;
    }
  }

  @override
  Future<List<AprsMsg>> loadMessages() {
    return _runSerialized(() async {
      await _flushLocked();
      final db = _db;
      if (db == null) return const <AprsMsg>[];
      final rows = await db.query(
        'messages',
        orderBy: 'time DESC, seq DESC',
      );
      return rows.map(_msgFromRow).toList();
    });
  }

  @override
  Future<void> replaceMessages(List<AprsMsg> messages) {
    final rows = [
      for (var i = messages.length - 1; i >= 0; i--) _msgRow(messages[i]),
    ];
    return _runSerialized(() async {
      final savedOps = List<_MsgOp>.of(_pendingMsgOps);
      _pendingMsgOps.clear();
      try {
        await _flushLocked();
        final db = _db;
        if (db == null) {
          _pendingMsgOps.insertAll(0, savedOps);
          return;
        }
        await db.transaction((txn) async {
          await txn.delete('messages');
          final batch = txn.batch();
          for (final row in rows) {
            batch.insert('messages', row);
          }
          await batch.commit(noResult: true);
        });
      } catch (e) {
        lastError = '$e';
        if (_db != null && savedOps.isNotEmpty) {
          _pendingMsgOps.insertAll(0, savedOps);
          _scheduleFlushTimer();
        }
        rethrow;
      }
    });
  }

  @override
  Future<void> deleteGroupMessages(String groupId) {
    return _runSerialized(() async {
      await _flushLocked();
      final db = _db;
      if (db == null) return;
      await db.delete('messages', where: 'group_id = ?', whereArgs: [groupId]);
    });
  }

  @override
  Future<void> clearMessages() {
    return _runSerialized(() async {
      _pendingMsgOps.clear();
      final db = _db;
      if (db == null) return;
      await db.delete('messages');
    });
  }

  @override
  Future<List<ChatGroup>> loadGroups() {
    return _runSerialized(() async {
      await _flushLocked();
      final db = _db;
      if (db == null) return const <ChatGroup>[];
      final rows = await db.query('chat_groups', orderBy: 'created_at ASC');
      return rows.map(_groupFromRow).toList();
    });
  }

  @override
  Future<void> replaceGroups(List<ChatGroup> groups) {
    final rows = groups.map(_groupRow).toList(growable: false);
    return _runSerialized(() async {
      final savedUpserts =
          Map<String, Map<String, Object?>>.of(_pendingGroupUpserts);
      final savedDeletes = Set<String>.of(_pendingGroupDeletes);
      _pendingGroupUpserts.clear();
      _pendingGroupDeletes.clear();
      try {
        await _flushLocked();
        final db = _db;
        if (db == null) {
          _pendingGroupUpserts.addAll(savedUpserts);
          _pendingGroupDeletes.addAll(savedDeletes);
          return;
        }
        await db.transaction((txn) async {
          await txn.delete('chat_groups');
          final batch = txn.batch();
          for (final row in rows) {
            batch.insert(
              'chat_groups',
              row,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
          await batch.commit(noResult: true);
        });
      } catch (e) {
        lastError = '$e';
        if (_db != null) {
          for (final entry in savedUpserts.entries) {
            if (!_pendingGroupDeletes.contains(entry.key)) {
              _pendingGroupUpserts.putIfAbsent(entry.key, () => entry.value);
            }
          }
          for (final id in savedDeletes) {
            if (!_pendingGroupUpserts.containsKey(id)) {
              _pendingGroupDeletes.add(id);
            }
          }
          _scheduleFlushTimer();
        }
        rethrow;
      }
    });
  }

  @override
  Future<void> clearGroups() {
    return _runSerialized(() async {
      _pendingGroupUpserts.clear();
      _pendingGroupDeletes.clear();
      final db = _db;
      if (db == null) return;
      await db.delete('chat_groups');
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

MessageDao createMessageDao() => SqliteMessageDao();
