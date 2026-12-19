import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/result.dart';
import '../../../domain/repositories/cloud_sync_repository.dart';
import '../../../model/cloud_sync.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

class CloudSyncDeviceItem {
  final String device;
  final String ver;
  final String platform;
  final String last;

  const CloudSyncDeviceItem({
    required this.device,
    required this.ver,
    required this.platform,
    required this.last,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CloudSyncDeviceItem &&
          other.device == device &&
          other.ver == ver &&
          other.platform == platform &&
          other.last == last;

  @override
  int get hashCode => Object.hash(device, ver, platform, last);
}

class CloudSyncCardsState {
  final String syncAccount;
  final String syncToken;
  final String syncBase;
  final String syncCall;
  final String syncMode;
  final int syncAutoMinutes;
  final bool syncMessagesOn;
  final bool syncTracksOn;
  final bool syncReady;
  final String syncDeviceId;
  final int syncMsgAt;
  final int syncPullAt;
  final int syncTrackAt;
  final bool busy;
  final String errorCode;
  final int remoteMsgCount;
  final int remoteTrackDays;
  final int remoteTrackPoints;
  final int remoteBackupsCount;
  final List<CloudSyncDeviceItem> remoteDevices;

  const CloudSyncCardsState({
    this.syncAccount = '',
    this.syncToken = '',
    this.syncBase = '',
    this.syncCall = '',
    this.syncMode = 'off',
    this.syncAutoMinutes = 5,
    this.syncMessagesOn = true,
    this.syncTracksOn = true,
    this.syncReady = false,
    this.syncDeviceId = '',
    this.syncMsgAt = 0,
    this.syncPullAt = 0,
    this.syncTrackAt = 0,
    this.busy = false,
    this.errorCode = '',
    this.remoteMsgCount = 0,
    this.remoteTrackDays = 0,
    this.remoteTrackPoints = 0,
    this.remoteBackupsCount = 0,
    this.remoteDevices = const <CloudSyncDeviceItem>[],
  });

  bool get loggedIn => syncToken.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CloudSyncCardsState &&
          other.syncAccount == syncAccount &&
          other.syncToken == syncToken &&
          other.syncBase == syncBase &&
          other.syncCall == syncCall &&
          other.syncMode == syncMode &&
          other.syncAutoMinutes == syncAutoMinutes &&
          other.syncMessagesOn == syncMessagesOn &&
          other.syncTracksOn == syncTracksOn &&
          other.syncReady == syncReady &&
          other.syncDeviceId == syncDeviceId &&
          other.syncMsgAt == syncMsgAt &&
          other.syncPullAt == syncPullAt &&
          other.syncTrackAt == syncTrackAt &&
          other.busy == busy &&
          other.errorCode == errorCode &&
          other.remoteMsgCount == remoteMsgCount &&
          other.remoteTrackDays == remoteTrackDays &&
          other.remoteTrackPoints == remoteTrackPoints &&
          other.remoteBackupsCount == remoteBackupsCount &&
          listEquals(other.remoteDevices, remoteDevices);

  @override
  int get hashCode => Object.hashAll(<Object?>[
        syncAccount,
        syncToken,
        syncBase,
        syncCall,
        syncMode,
        syncAutoMinutes,
        syncMessagesOn,
        syncTracksOn,
        syncReady,
        syncDeviceId,
        syncMsgAt,
        syncPullAt,
        syncTrackAt,
        busy,
        errorCode,
        remoteMsgCount,
        remoteTrackDays,
        remoteTrackPoints,
        remoteBackupsCount,
        Object.hashAll(remoteDevices),
      ]);
}

class CloudSyncCardsViewModel extends ViewModel<CloudSyncCardsState> {
  CloudSyncCardsViewModel({required CloudSyncRepository sync}) : this._(sync);

  CloudSyncCardsViewModel._(this._sync) : super(const CloudSyncCardsState()) {
    loginCommand = Command2<bool, String, String>(_login);
    logoutCommand = Command0<void>(_logout);
    runNowCommand = Command0<bool>(_runNow);
    clearCloudCommand = Command0<bool>(_clearCloud);
    removeDeviceCommand = Command1<bool, String>(_removeDevice);
    _sync.addListener(_syncState);
    loginCommand.addListener(_syncState);
    logoutCommand.addListener(_syncState);
    runNowCommand.addListener(_syncState);
    clearCloudCommand.addListener(_syncState);
    removeDeviceCommand.addListener(_syncState);
    _syncState();
    if (_sync.syncToken.isNotEmpty) {
      unawaited(refreshRemote());
    }
  }

  static const List<int> syncAutoChoices = CloudSyncRepository.syncAutoChoices;

  final CloudSyncRepository _sync;
  late final Command2<bool, String, String> loginCommand;
  late final Command0<void> logoutCommand;
  late final Command0<bool> runNowCommand;
  late final Command0<bool> clearCloudCommand;
  late final Command1<bool, String> removeDeviceCommand;
  Map<String, dynamic>? _remote;
  String _errorCode = '';
  bool _disposed = false;

  void _syncState() {
    if (_disposed) return;
    final remote = _remote;
    final msgs = (remote?['messages'] as Map?) ?? const <Object?, Object?>{};
    final tracks = (remote?['tracks'] as Map?) ?? const <Object?, Object?>{};
    final backups = (remote?['backups'] as List?) ?? const <Object?>[];
    final rawDevices = (remote?['devices'] as List?) ?? const <Object?>[];
    final devices = <CloudSyncDeviceItem>[
      for (final row in rawDevices)
        if (row is Map)
          CloudSyncDeviceItem(
            device: (row['device'] as String?) ?? '',
            ver: (row['ver'] as String?) ?? '',
            platform: (row['platform'] as String?) ?? '',
            last: (row['last'] as String?) ?? '',
          ),
    ];
    final next = CloudSyncCardsState(
      syncAccount: _sync.syncAccount,
      syncToken: _sync.syncToken,
      syncBase: _sync.syncBase,
      syncCall: _sync.syncCall,
      syncMode: _sync.syncMode,
      syncAutoMinutes: _sync.syncAutoMinutes,
      syncMessagesOn: _sync.syncMessagesOn,
      syncTracksOn: _sync.syncTracksOn,
      syncReady: _sync.syncReady,
      syncDeviceId: _sync.syncDeviceId,
      syncMsgAt: _sync.syncMsgAt,
      syncPullAt: _sync.syncPullAt,
      syncTrackAt: _sync.syncTrackAt,
      busy: loginCommand.running ||
          logoutCommand.running ||
          runNowCommand.running ||
          clearCloudCommand.running ||
          removeDeviceCommand.running,
      errorCode: _errorCode,
      remoteMsgCount: (msgs['count'] as num?)?.toInt() ?? 0,
      remoteTrackDays: (tracks['days'] as num?)?.toInt() ?? 0,
      remoteTrackPoints: (tracks['points'] as num?)?.toInt() ?? 0,
      remoteBackupsCount: backups.length,
      remoteDevices: List<CloudSyncDeviceItem>.unmodifiable(devices),
    );
    if (next == state) return;
    state = next;
  }

  void setSyncAccount(String v) {
    _sync.setSyncAccount(v);
    _syncState();
  }

  void setSyncMode(String v) {
    _sync.setSyncMode(v);
    _syncState();
  }

  void setSyncAutoMinutes(int v) {
    _sync.setSyncAutoMinutes(v);
    _syncState();
  }

  void setSyncMessagesOn(bool v) {
    _sync.setSyncMessagesOn(v);
    _syncState();
  }

  void setSyncTracksOn(bool v) {
    _sync.setSyncTracksOn(v);
    _syncState();
  }

  Future<void> refreshRemote() async {
    if (_sync.syncToken.isEmpty) return;
    try {
      final data = await _sync.syncState();
      if (_disposed) return;
      _remote = data;
      _syncState();
    } on SyncException catch (error) {
      if (_disposed) return;
      _errorCode = error.code;
      _syncState();
    } catch (_) {
      if (_disposed) return;
      _errorCode = 'network';
      _syncState();
    }
  }

  Future<Result<bool>> _login(String account, String password) async {
    _errorCode = '';
    _syncState();
    _sync.setSyncAccount(account);
    _sync.setSyncPassword(password);
    final code = await _sync.syncLogin();
    if (_disposed) return const Ok<bool>(false);
    if (code.isNotEmpty) {
      _errorCode = code;
      _syncState();
      return const Ok<bool>(false);
    }
    await refreshRemote();
    if (_disposed) return const Ok<bool>(false);
    _syncState();
    return const Ok<bool>(true);
  }

  Future<Result<void>> _logout() async {
    await _sync.syncLogout();
    if (_disposed) return const Ok<void>(null);
    _remote = null;
    _syncState();
    return const Ok<void>(null);
  }

  Future<Result<bool>> _runNow() async {
    _errorCode = '';
    _syncState();
    final code = await _sync.syncNow();
    if (_disposed) return const Ok<bool>(false);
    if (code.isNotEmpty) {
      _errorCode = code;
      _syncState();
      return const Ok<bool>(false);
    }
    await refreshRemote();
    if (_disposed) return const Ok<bool>(false);
    _syncState();
    return const Ok<bool>(true);
  }

  Future<Result<bool>> _clearCloud() async {
    final code = await _sync.syncClearCloud();
    if (_disposed) return const Ok<bool>(false);
    if (code.isNotEmpty) {
      _errorCode = code;
      _syncState();
      return const Ok<bool>(false);
    }
    await refreshRemote();
    if (_disposed) return const Ok<bool>(false);
    _syncState();
    return const Ok<bool>(true);
  }

  Future<Result<bool>> _removeDevice(String id) async {
    if (id.isEmpty) return const Ok<bool>(false);
    try {
      await _sync.syncApi.dropDevice(id);
      if (_disposed) return const Ok<bool>(false);
      await refreshRemote();
      if (_disposed) return const Ok<bool>(false);
      _syncState();
      return const Ok<bool>(true);
    } catch (_) {
      if (_disposed) return const Ok<bool>(false);
      _errorCode = 'network';
      _syncState();
      return const Ok<bool>(false);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _sync.removeListener(_syncState);
    loginCommand.removeListener(_syncState);
    logoutCommand.removeListener(_syncState);
    runNowCommand.removeListener(_syncState);
    clearCloudCommand.removeListener(_syncState);
    removeDeviceCommand.removeListener(_syncState);
    loginCommand.dispose();
    logoutCommand.dispose();
    runNowCommand.dispose();
    clearCloudCommand.dispose();
    removeDeviceCommand.dispose();
    super.dispose();
  }
}
