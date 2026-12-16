import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

import '../../data/contracts/key_value_store.dart';
import '../../model/aprs_message.dart';
import '../../model/app_info.dart';
import '../../data/network/http_send.dart';
import '../../model/acn.dart';
import '../../data/sources/blacklist_store.dart';
import '../../model/cloud_sync.dart';
import '../../data/network/cloud_sync_api.dart';
import '../../data/sources/track_log_store.dart';

class CloudSyncService {
  CloudSyncService({
    bool Function()? cloudSyncOn,
    String Function()? server,
    int Function()? httpPort,
    List<AprsMsg> Function()? messages,
    String Function()? myBaseCall,
    String Function()? myFullCall,
    Future<void> Function()? saveMessages,
    void Function()? onPersist,
    void Function()? onNotify,
    this.appVersion = AppInfo.version,
  }) : _cloudSyncOn = cloudSyncOn ?? _defaultCloudSyncOn,
       _server = server ?? _defaultString,
       _httpPort = httpPort ?? _defaultHttpPort,
       _messages = messages ?? _defaultMessages,
       _myBaseCall = myBaseCall ?? _defaultString,
       _myFullCall = myFullCall ?? _defaultString,
       _saveMessages = saveMessages ?? _noopAsync,
       _onPersist = onPersist ?? _noop,
       _onNotify = onNotify ?? _noop;

  static bool _defaultCloudSyncOn() => true;

  static String _defaultString() => '';

  static int _defaultHttpPort() => kAcnHttpPort;

  static List<AprsMsg> _defaultMessages() => <AprsMsg>[];

  static Future<void> _noopAsync() async {}

  static void _noop() {}

  final bool Function() _cloudSyncOn;
  final String Function() _server;
  final int Function() _httpPort;
  final List<AprsMsg> Function() _messages;
  final String Function() _myBaseCall;
  final String Function() _myFullCall;
  final Future<void> Function() _saveMessages;
  final void Function() _onPersist;
  final void Function() _onNotify;
  final String appVersion;

  static const syncModes = ['off', 'manual', 'auto'];

  static const syncAutoChoices = [5, 15, 60];

  int syncAutoMinutes = 5;

  String syncMode = 'off';
  String syncAccount = '';
  String syncPassword = '';

  String syncToken = '';
  String syncDeviceId = '';
  String syncCall = '';

  bool syncMessagesOn = true;
  bool syncTracksOn = true;

  int syncMsgAt = 0;
  int syncPullAt = 0;
  int syncTrackAt = 0;

  bool syncMsgAllDone = false;

  String syncTrackSig = '{}';

  String syncServerSig = '{}';

  bool _syncBusy = false;
  DateTime _syncNextAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _detached = false;

  void detach() {
    _detached = true;
  }

  void _notify() {
    if (!_detached) _onNotify();
  }

  void _persist() {
    if (!_detached) _onPersist();
  }

  bool get syncBusy => _syncBusy;

  String get syncBase => SyncApi.baseFor(_server(), _httpPort());

  SyncApi get syncApi => SyncApi(base: syncBase, token: syncToken);

  bool get syncReady => syncMode != 'off' && syncToken.isNotEmpty;

  void dropSyncSessionIfMoved(String oldServer, [int? oldPort]) {
    if (syncToken.isEmpty && syncCall.isEmpty) return;
    if (SyncApi.baseFor(oldServer, oldPort ?? _httpPort()) == syncBase) return;
    syncToken = '';
    syncCall = '';
    syncMsgAt = 0;
    syncPullAt = 0;
    syncTrackAt = 0;
    syncMsgAllDone = false;
    syncTrackSig = '{}';
    syncServerSig = '{}';
    _notify();
    _persist();
  }

  void setSyncMode(String v) {
    if (!syncModes.contains(v)) return;
    syncMode = v;
    _persist();
    _notify();
  }

  void setSyncAutoMinutes(int v) {
    if (!syncAutoChoices.contains(v)) return;
    syncAutoMinutes = v;
    _syncNextAt = DateTime.fromMillisecondsSinceEpoch(0);
    _persist();
    _notify();
  }

  void setSyncMessagesOn(bool v) {
    if (syncMessagesOn == v) return;
    syncMessagesOn = v;
    _persist();
    _notify();
  }

  void setSyncTracksOn(bool v) {
    if (syncTracksOn == v) return;
    syncTracksOn = v;
    _persist();
    _notify();
  }

  void setSyncAccount(String v) {
    syncAccount = v.trim();
    _persist();
  }

  void setSyncPassword(String v) {
    syncPassword = v;
    _persist();
  }

  Future<String> syncLogin() async {
    if (!_cloudSyncOn()) return 'disabled';
    if (syncBase.isEmpty) return 'no-server';
    if (syncAccount.isEmpty || syncPassword.isEmpty) return 'missing-account';
    if (!await isHttpAvailable()) return 'no-http';
    final device = syncDeviceId.isNotEmpty
        ? syncDeviceId
        : await Blacklist.deviceId();
    syncDeviceId = device;
    try {
      final result = await SyncApi(base: syncBase).login(
        account: syncAccount.toLowerCase(),
        password: syncPassword,
        device: device,
        ver: appVersion,
        platform: _platformName(),
      );
      if (_detached) return '';
      syncToken = result.token;
      syncCall = result.call;
      syncPassword = '';
      _persist();
      _notify();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<void> syncLogout() async {
    if (syncToken.isNotEmpty) {
      try {
        await syncApi.logout();
      } catch (_) {}
    }
    syncToken = '';
    syncCall = '';
    syncMsgAt = 0;
    syncPullAt = 0;
    syncMsgAllDone = false;
    _persist();
    _notify();
  }

  Future<Map<String, dynamic>> syncState() async {
    if (!_cloudSyncOn()) throw const SyncException('disabled');
    if (syncToken.isEmpty) throw const SyncException('need-login');
    return syncApi.state();
  }

  Future<String> syncPushMessages({bool all = false}) async {
    if (!syncMessagesOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    final since = all ? 0 : syncMsgAt;
    final pending = <Map<String, dynamic>>[];
    for (final m in _messages()) {
      if (m.system) continue;
      if (!all && m.time.millisecondsSinceEpoch <= since) continue;
      pending.add(syncMessagePayload(m));
    }
    if (pending.isEmpty) return '';
    pending.sort((a, b) => (a['ts'] as int).compareTo(b['ts'] as int));
    try {
      final api = syncApi;
      for (var i = 0; i < pending.length; i += 400) {
        final end = math.min(i + 400, pending.length);
        final batch = pending.sublist(i, end);
        await api.pushMessages(batch);
        if (_detached) return '';
        syncMsgAt = batch.last['ts'] as int;
        _persist();
      }
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<String> syncPullMessages({bool all = false}) async {
    if (!syncMessagesOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    try {
      final rows = await syncApi.pullMessages(all ? 0 : syncPullAt);
      if (_detached) return '';
      final list = _messages();
      if (rows.isEmpty) {
        if (all && !syncMsgAllDone) {
          syncMsgAllDone = true;
          _persist();
        }
        return '';
      }
      final seen = {for (final m in list) syncMessageId(m)};
      var newest = syncPullAt;
      var touched = false;
      for (final row in rows) {
        final stamp = (row['ts'] as num?)?.toInt() ?? 0;
        if (stamp > newest) newest = stamp;
        final mid = (row['mid'] as String?) ?? '';
        if (mid.isEmpty) continue;
        if (seen.contains(mid)) {
          final at = list.indexWhere((m) => syncMessageId(m) == mid);
          if (at >= 0 && row['acked'] == true && !list[at].acked) {
            list[at].acked = true;
            touched = true;
          }
          continue;
        }
        seen.add(mid);
        final sent = (row['dir'] as String?) == 'out';
        final peer = (row['peer'] as String?) ?? '';
        list.add(
          AprsMsg(
            sent ? _myBaseCall() : peer,
            sent ? peer : _myFullCall(),
            (row['text'] as String?) ?? '',
            DateTime.fromMillisecondsSinceEpoch(stamp),
            sent: sent,
            acked: row['acked'] == true,
            groupId: ((row['grp'] as String?) ?? '').isEmpty
                ? null
                : row['grp'] as String,
          ),
        );
        touched = true;
      }
      syncPullAt = newest;
      if (all) syncMsgAllDone = true;
      _persist();
      if (touched) {
        list.sort((a, b) => b.time.compareTo(a.time));
        if (list.length > 500) {
          list.removeRange(500, list.length);
        }
        if (!_detached) await _saveMessages();
        _notify();
      }
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<String> syncPushTracks({bool all = false}) async {
    if (!syncTracksOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    final store = TrackLogStore.instance;
    if (!store.available) return 'no-tracks';
    final days = await store.loadAll();
    if (_detached || days.isEmpty) return '';
    final sig = _jsonMap(syncTrackSig);
    final today = TrackLogStore.dayKey(DateTime.now());
    final api = syncApi;
    try {
      final remote = <String, int>{};
      final remoteRows = await api.trackDays();
      if (_detached) return '';
      for (final row in remoteRows) {
        final day = (row['day'] as String?) ?? '';
        if (day.isNotEmpty) {
          remote[day] = (row['points'] as num?)?.toInt() ?? 0;
        }
      }
      for (final day in days) {
        final count = day.points.length;
        if (count == 0) continue;
        if (!all &&
            day.day != today &&
            sig[day.day] == count &&
            (remote[day.day] ?? 0) >= count) {
          continue;
        }
        await api.pushTrack(day.day, [
          for (final point in day.points) point.toJson(),
        ]);
        if (_detached) return '';
        sig[day.day] = count;
      }
      syncTrackSig = jsonEncode(sig);
      syncTrackAt = DateTime.now().millisecondsSinceEpoch;
      _persist();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<String> syncPullTracks() async {
    if (!syncTracksOn) return '';
    if (syncToken.isEmpty) return 'need-login';
    final store = TrackLogStore.instance;
    if (!store.available) return 'no-tracks';
    try {
      final remote = await syncApi.trackDays();
      if (_detached) return '';
      final sig = _jsonMap(syncServerSig);
      final mine = await store.dayKeys();
      final api = syncApi;
      for (final row in remote) {
        final day = (row['day'] as String?) ?? '';
        if (day.isEmpty) continue;
        final count = (row['points'] as num?)?.toInt() ?? 0;
        if (count == 0) continue;
        if (sig[day] == count && mine.contains(day)) continue;
        final local = await store.loadDay(day);
        if (_detached) return '';
        if ((local?.points.length ?? 0) >= count) {
          sig[day] = count;
          continue;
        }
        final points = await api.pullTrack(day);
        if (_detached) return '';
        if (points.isEmpty) continue;
        await store.mergeDayPoints(day, points);
        sig[day] = count;
      }
      syncServerSig = jsonEncode(sig);
      _persist();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<String> syncNow() async {
    if (_detached) return 'disabled';
    if (!_cloudSyncOn()) return 'disabled';
    if (syncBase.isEmpty) return 'no-server';
    if (_syncBusy) return 'busy';
    _syncBusy = true;
    _notify();
    try {
      final steps = <Future<String> Function()>[
        syncPushMessages,
        () => syncPullMessages(all: !syncMsgAllDone),
        syncPushTracks,
        syncPullTracks,
      ];
      for (final step in steps) {
        final code = await step();
        if (code.isNotEmpty) return code;
      }
      return '';
    } finally {
      _syncBusy = false;
      _notify();
    }
  }

  void autoTick() {
    if (_detached || !_cloudSyncOn()) return;
    if (syncMode != 'auto' || syncToken.isEmpty || _syncBusy) return;
    final now = DateTime.now();
    if (now.isBefore(_syncNextAt)) return;
    _syncNextAt = now.add(Duration(minutes: syncAutoMinutes));
    unawaited(syncNow());
  }

  Future<String> syncUploadBackup(String text, String label) async {
    if (syncToken.isEmpty) return 'need-login';
    try {
      final id = await syncApi.pushBackup(text, label);
      return id.isEmpty ? 'bad-response' : '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Future<String> syncDownloadBackup(String id) async {
    if (syncToken.isEmpty) return 'need-login';
    try {
      final doc = await syncApi.pullBackup(id);
      return jsonEncode(doc);
    } on SyncException catch (error) {
      return 'error:${error.code}';
    } catch (_) {
      return 'error:network';
    }
  }

  Future<String> syncClearCloud() async {
    if (syncToken.isEmpty) return 'need-login';
    try {
      await syncApi.clearAll();
      if (_detached) return '';
      syncMsgAt = 0;
      syncPullAt = 0;
      syncMsgAllDone = false;
      syncTrackSig = '{}';
      syncServerSig = '{}';
      _persist();
      _notify();
      return '';
    } on SyncException catch (error) {
      return error.code;
    } catch (_) {
      return 'network';
    }
  }

  Map<String, int> _jsonMap(String raw) {
    try {
      final data = jsonDecode(raw);
      if (data is Map) {
        return {
          for (final entry in data.entries)
            if (entry.value is num)
              '${entry.key}': (entry.value as num).toInt(),
        };
      }
    } catch (_) {}
    return <String, int>{};
  }

  String _platformName() {
    const names = <TargetPlatform, String>{
      TargetPlatform.android: 'android',
      TargetPlatform.iOS: 'ios',
      TargetPlatform.windows: 'windows',
      TargetPlatform.macOS: 'macos',
      TargetPlatform.linux: 'linux',
      TargetPlatform.fuchsia: 'fuchsia',
    };
    return names[defaultTargetPlatform] ?? 'other';
  }

  void load(KeyValueStore p) {
    syncMode = p.getString('syncMode') ?? syncMode;
    if (!syncModes.contains(syncMode)) syncMode = 'off';
    syncAccount = p.getString('syncAccount') ?? syncAccount;
    syncPassword = p.getString('syncPassword') ?? syncPassword;
    syncToken = p.getString('syncToken') ?? syncToken;
    syncDeviceId = p.getString('syncDeviceId') ?? syncDeviceId;
    syncCall = p.getString('syncCall') ?? syncCall;
    syncMsgAt = p.getInt('syncMsgAt') ?? syncMsgAt;
    syncPullAt = p.getInt('syncPullAt') ?? syncPullAt;
    syncTrackAt = p.getInt('syncTrackAt') ?? syncTrackAt;
    syncMsgAllDone = p.getBool('syncMsgAllDone') ?? syncMsgAllDone;
    syncTrackSig = p.getString('syncTrackSig') ?? syncTrackSig;
    syncServerSig = p.getString('syncServerSig') ?? syncServerSig;
    syncAutoMinutes = p.getInt('syncAutoMinutes') ?? syncAutoMinutes;
    if (!syncAutoChoices.contains(syncAutoMinutes)) syncAutoMinutes = 5;
    syncMessagesOn = p.getBool('syncMessagesOn') ?? syncMessagesOn;
    syncTracksOn = p.getBool('syncTracksOn') ?? syncTracksOn;
  }

  Future<void> save(KeyValueStore p) async {
    await p.setString('syncMode', syncMode);
    await p.setString('syncAccount', syncAccount);
    await p.setString('syncPassword', syncPassword);
    await p.setString('syncToken', syncToken);
    await p.setString('syncDeviceId', syncDeviceId);
    await p.setString('syncCall', syncCall);
    await p.setInt('syncMsgAt', syncMsgAt);
    await p.setInt('syncPullAt', syncPullAt);
    await p.setInt('syncTrackAt', syncTrackAt);
    await p.setBool('syncMsgAllDone', syncMsgAllDone);
    await p.setString('syncTrackSig', syncTrackSig);
    await p.setString('syncServerSig', syncServerSig);
    await p.setInt('syncAutoMinutes', syncAutoMinutes);
    await p.setBool('syncMessagesOn', syncMessagesOn);
    await p.setBool('syncTracksOn', syncTracksOn);
  }

  void reset() {
    syncMode = 'off';
    syncAccount = '';
    syncPassword = '';
    syncAutoMinutes = 5;
    syncMessagesOn = true;
    syncTracksOn = true;
    syncToken = '';
    syncCall = '';
    syncMsgAt = 0;
    syncPullAt = 0;
    syncTrackAt = 0;
    syncMsgAllDone = false;
    syncTrackSig = '{}';
    syncServerSig = '{}';
    _syncBusy = false;
    _syncNextAt = DateTime.fromMillisecondsSinceEpoch(0);
  }
}
