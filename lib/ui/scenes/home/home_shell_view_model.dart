import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/group_repository.dart';
import '../../../domain/repositories/health_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/map_intent_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../../domain/repositories/notice_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../view_models/view_model.dart';

sealed class HomeShellEvent {
  const HomeShellEvent();
}

final class HomeShellIncomingMessageEvent extends HomeShellEvent {
  const HomeShellIncomingMessageEvent({
    required this.src,
    required this.text,
    this.groupName,
  });

  final String src;
  final String text;
  final String? groupName;
}

final class HomeShellGarminSharedEvent extends HomeShellEvent {
  const HomeShellGarminSharedEvent(this.url);

  final String url;
}

final class HomeShellGarminShareNoLinkEvent extends HomeShellEvent {
  const HomeShellGarminShareNoLinkEvent();
}

class HomeShellState {
  final int mapFocusSeq;
  final int pickSeq;
  final int strategyJumpSeq;
  final int sheetExpandSeq;
  final int tabJumpSeq;
  final int tabJumpIndex;
  final int unreadMessages;
  final bool noticeBanner;
  final bool weatherEnabled;
  final int online;
  final bool myHasFix;
  final bool connected;
  final bool connecting;
  final bool readOnlyMode;
  final bool hasSources;
  final bool hasInternet;
  final String dataSource;
  final bool isIcomLanTx;
  final String aprsServer;
  final int aprsPort;
  final String aprsPasscode;
  final String? tncDeviceLabel;
  final String? pkwdwplDeviceLabel;
  final String icomLanHost;
  final int icomLanControlPort;
  final String icomLanModelId;
  final int afskSampleRate;

  const HomeShellState({
    this.mapFocusSeq = 0,
    this.pickSeq = 0,
    this.strategyJumpSeq = 0,
    this.sheetExpandSeq = 0,
    this.tabJumpSeq = 0,
    this.tabJumpIndex = 0,
    this.unreadMessages = 0,
    this.noticeBanner = false,
    this.weatherEnabled = false,
    this.online = 0,
    this.myHasFix = false,
    this.connected = false,
    this.connecting = false,
    this.readOnlyMode = false,
    this.hasSources = true,
    this.hasInternet = true,
    this.dataSource = 'aprsis',
    this.isIcomLanTx = false,
    this.aprsServer = '',
    this.aprsPort = 14580,
    this.aprsPasscode = '-1',
    this.tncDeviceLabel,
    this.pkwdwplDeviceLabel,
    this.icomLanHost = '',
    this.icomLanControlPort = 50001,
    this.icomLanModelId = '',
    this.afskSampleRate = 48000,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HomeShellState &&
          other.mapFocusSeq == mapFocusSeq &&
          other.pickSeq == pickSeq &&
          other.strategyJumpSeq == strategyJumpSeq &&
          other.sheetExpandSeq == sheetExpandSeq &&
          other.tabJumpSeq == tabJumpSeq &&
          other.tabJumpIndex == tabJumpIndex &&
          other.unreadMessages == unreadMessages &&
          other.noticeBanner == noticeBanner &&
          other.weatherEnabled == weatherEnabled &&
          other.online == online &&
          other.myHasFix == myHasFix &&
          other.connected == connected &&
          other.connecting == connecting &&
          other.readOnlyMode == readOnlyMode &&
          other.hasSources == hasSources &&
          other.hasInternet == hasInternet &&
          other.dataSource == dataSource &&
          other.isIcomLanTx == isIcomLanTx &&
          other.aprsServer == aprsServer &&
          other.aprsPort == aprsPort &&
          other.aprsPasscode == aprsPasscode &&
          other.tncDeviceLabel == tncDeviceLabel &&
          other.pkwdwplDeviceLabel == pkwdwplDeviceLabel &&
          other.icomLanHost == icomLanHost &&
          other.icomLanControlPort == icomLanControlPort &&
          other.icomLanModelId == icomLanModelId &&
          other.afskSampleRate == afskSampleRate;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        mapFocusSeq,
        pickSeq,
        strategyJumpSeq,
        sheetExpandSeq,
        tabJumpSeq,
        tabJumpIndex,
        unreadMessages,
        noticeBanner,
        weatherEnabled,
        online,
        myHasFix,
        connected,
        connecting,
        readOnlyMode,
        hasSources,
        hasInternet,
        dataSource,
        isIcomLanTx,
        aprsServer,
        aprsPort,
        aprsPasscode,
        tncDeviceLabel,
        pkwdwplDeviceLabel,
        icomLanHost,
        icomLanControlPort,
        icomLanModelId,
        afskSampleRate,
      ]);
}

class HomeShellViewModel extends ViewModel<HomeShellState> {
  HomeShellViewModel({
    required MapIntentRepository mapIntent,
    required MessageRepository messages,
    required GroupRepository groups,
    required HealthRepository health,
    required NoticeRepository notice,
    required FeatureSettingsRepository features,
    required StationStatsRepository stats,
    required LocationRepository location,
    required AprsIsRepository aprsIs,
    required LinkSourceRepository linkSource,
    required DeviceLinksRepository deviceLinks,
  })  : _mapIntent = mapIntent,
        _messages = messages,
        _groups = groups,
        _health = health,
        _notice = notice,
        _features = features,
        _stats = stats,
        _location = location,
        _aprsIs = aprsIs,
        _linkSource = linkSource,
        _deviceLinks = deviceLinks,
        super(const HomeShellState()) {
    _sources = <Listenable>{
      mapIntent,
      messages,
      groups,
      health,
      notice,
      features,
      stats,
      location,
      aprsIs,
      linkSource,
      deviceLinks,
    };
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _messages.addNewMessageListener(_onIncomingMessage);
    _health.onGarminShareNoLink = () {
      if (_disposed) return;
      _emitEvent(const HomeShellGarminShareNoLinkEvent());
    };
    _garminShareNoLinkHandler = _health.onGarminShareNoLink;
    _health.onGarminShared = (url) {
      if (_disposed) return;
      _emitEvent(HomeShellGarminSharedEvent(url));
    };
    _garminSharedHandler = _health.onGarminShared;
    _sync();
  }

  final MapIntentRepository _mapIntent;
  final MessageRepository _messages;
  final GroupRepository _groups;
  final HealthRepository _health;
  final NoticeRepository _notice;
  final FeatureSettingsRepository _features;
  final StationStatsRepository _stats;
  final LocationRepository _location;
  final AprsIsRepository _aprsIs;
  final LinkSourceRepository _linkSource;
  final DeviceLinksRepository _deviceLinks;
  late final Set<Listenable> _sources;
  final StreamController<HomeShellEvent> _events =
      StreamController<HomeShellEvent>.broadcast();
  void Function(String url)? _garminSharedHandler;
  void Function()? _garminShareNoLinkHandler;
  bool _disposed = false;

  Stream<HomeShellEvent> get events => _events.stream;

  void _emitEvent(HomeShellEvent event) {
    if (_disposed || _events.isClosed) return;
    _events.add(event);
  }

  void _onIncomingMessage(String src, String text, String? groupId) {
    if (_disposed) return;
    String? groupName;
    if (groupId != null) {
      for (final g in _groups.chatGroups) {
        if (g.id == groupId) {
          groupName = g.name;
          break;
        }
      }
    }
    _emitEvent(
      HomeShellIncomingMessageEvent(
        src: src,
        text: text,
        groupName: groupName,
      ),
    );
  }

  void _sync() {
    if (_disposed) return;
    final audioCfg = _deviceLinks.audio.config;
    final next = HomeShellState(
      mapFocusSeq: _mapIntent.mapFocusSeq,
      pickSeq: _mapIntent.pickSeq,
      strategyJumpSeq: _mapIntent.strategyJumpSeq,
      sheetExpandSeq: _mapIntent.sheetExpandSeq,
      tabJumpSeq: _mapIntent.tabJumpSeq,
      tabJumpIndex: _mapIntent.tabJumpIndex,
      unreadMessages: _messages.unreadMessages,
      noticeBanner: _notice.noticeBanner,
      weatherEnabled: _features.weatherEnabled,
      online: _stats.online,
      myHasFix: _location.myHasFix,
      connected: _linkSource.connected || _aprsIs.connected,
      connecting: _linkSource.connecting,
      readOnlyMode: _linkSource.readOnlyMode,
      hasSources: _linkSource.enabledSources.isNotEmpty,
      hasInternet:
          _linkSource.enabledSources.contains('aprsis') ||
          _linkSource.enabledSources.contains('acn'),
      dataSource: _linkSource.dataSource,
      isIcomLanTx: _linkSource.isIcomLanTx,
      aprsServer: _aprsIs.aprs.server,
      aprsPort: _aprsIs.aprs.port,
      aprsPasscode: _aprsIs.aprs.passcode,
      tncDeviceLabel: _deviceLinks.tnc.device?.label,
      pkwdwplDeviceLabel: _deviceLinks.pkwdwpl.device?.label,
      icomLanHost: audioCfg.icomLan.host,
      icomLanControlPort: audioCfg.icomLan.controlPort,
      icomLanModelId: audioCfg.icomLan.model.id,
      afskSampleRate: audioCfg.afsk.sampleRate,
    );
    if (next == state) return;
    state = next;
  }

  void clearUnread() => _messages.clearUnread();

  ({String? url, bool noLink})? consumeShareNotice() =>
      _health.consumeShareNotice();

  Future<void> toggleConnect() => _linkSource.toggleConnect();

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    _messages.removeNewMessageListener(_onIncomingMessage);
    if (identical(_health.onGarminShared, _garminSharedHandler)) {
      _health.onGarminShared = null;
    }
    if (identical(_health.onGarminShareNoLink, _garminShareNoLinkHandler)) {
      _health.onGarminShareNoLink = null;
    }
    _events.close();
    super.dispose();
  }
}
