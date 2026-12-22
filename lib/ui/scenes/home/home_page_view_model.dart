import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/audio_device_repository.dart';
import '../../../domain/repositories/device_links_repository.dart';
import '../../../domain/repositories/feature_settings_repository.dart';
import '../../../domain/repositories/group_repository.dart';
import '../../../domain/repositories/health_repository.dart';
import '../../../domain/repositories/link_source_repository.dart';
import '../../../domain/repositories/map_intent_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../../domain/repositories/notice_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../view_models/view_model.dart';

sealed class HomePageEvent {
  const HomePageEvent();
}

final class HomePageIncomingMessageEvent extends HomePageEvent {
  const HomePageIncomingMessageEvent({
    required this.src,
    required this.text,
    this.groupName,
  });

  final String src;
  final String text;
  final String? groupName;
}

final class HomePageInviteReceivedEvent extends HomePageEvent {
  const HomePageInviteReceivedEvent({
    required this.from,
    required this.groupCall,
    required this.groupName,
  });

  final String from;
  final String groupCall;
  final String groupName;
}

final class HomePageGroupEvent extends HomePageEvent {
  const HomePageGroupEvent({
    required this.groupCall,
    required this.event,
  });

  final String groupCall;
  final String event;
}

final class HomePageGarminSharedEvent extends HomePageEvent {
  const HomePageGarminSharedEvent(this.url);

  final String url;
}

final class HomePageGarminShareNoLinkEvent extends HomePageEvent {
  const HomePageGarminShareNoLinkEvent();
}

class HomePageState {
  final int mapFocusSeq;
  final int pickSeq;
  final int strategyJumpSeq;
  final int tabJumpSeq;
  final int tabJumpIndex;
  final int unreadMessages;
  final bool noticeBanner;
  final bool weatherEnabled;
  final int online;
  final int moving;
  final int packetsRx;
  final bool connected;
  final bool passcodeInvalid;
  final bool connecting;
  final bool usingTnc;
  final bool usingAudio;
  final bool txSourceUp;
  final bool rxActive;
  final bool hasSources;
  final bool isIcomLanTx;
  final String rxSourceLabel;
  final bool pkwdwplOn;
  final bool pkwdwplConnected;
  final bool icomLanOn;
  final bool audioDeviceOn;
  final String icomLanHost;
  final int icomLanControlPort;
  final String icomLanModelId;
  final int afskSampleRate;
  final String? tncDeviceLabel;
  final String aprsServer;
  final int aprsPort;

  const HomePageState({
    this.mapFocusSeq = 0,
    this.pickSeq = 0,
    this.strategyJumpSeq = 0,
    this.tabJumpSeq = 0,
    this.tabJumpIndex = 0,
    this.unreadMessages = 0,
    this.noticeBanner = false,
    this.weatherEnabled = false,
    this.online = 0,
    this.moving = 0,
    this.packetsRx = 0,
    this.connected = false,
    this.passcodeInvalid = false,
    this.connecting = false,
    this.usingTnc = false,
    this.usingAudio = false,
    this.txSourceUp = false,
    this.rxActive = false,
    this.hasSources = true,
    this.isIcomLanTx = false,
    this.rxSourceLabel = '',
    this.pkwdwplOn = false,
    this.pkwdwplConnected = false,
    this.icomLanOn = false,
    this.audioDeviceOn = false,
    this.icomLanHost = '',
    this.icomLanControlPort = 50001,
    this.icomLanModelId = '',
    this.afskSampleRate = 48000,
    this.tncDeviceLabel,
    this.aprsServer = '',
    this.aprsPort = 14580,
  });

  bool get connBannerOn => !connected || (connected && passcodeInvalid);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HomePageState &&
          other.mapFocusSeq == mapFocusSeq &&
          other.pickSeq == pickSeq &&
          other.strategyJumpSeq == strategyJumpSeq &&
          other.tabJumpSeq == tabJumpSeq &&
          other.tabJumpIndex == tabJumpIndex &&
          other.unreadMessages == unreadMessages &&
          other.noticeBanner == noticeBanner &&
          other.weatherEnabled == weatherEnabled &&
          other.online == online &&
          other.moving == moving &&
          other.packetsRx == packetsRx &&
          other.connected == connected &&
          other.passcodeInvalid == passcodeInvalid &&
          other.connecting == connecting &&
          other.usingTnc == usingTnc &&
          other.usingAudio == usingAudio &&
          other.txSourceUp == txSourceUp &&
          other.rxActive == rxActive &&
          other.hasSources == hasSources &&
          other.isIcomLanTx == isIcomLanTx &&
          other.rxSourceLabel == rxSourceLabel &&
          other.pkwdwplOn == pkwdwplOn &&
          other.pkwdwplConnected == pkwdwplConnected &&
          other.icomLanOn == icomLanOn &&
          other.audioDeviceOn == audioDeviceOn &&
          other.icomLanHost == icomLanHost &&
          other.icomLanControlPort == icomLanControlPort &&
          other.icomLanModelId == icomLanModelId &&
          other.afskSampleRate == afskSampleRate &&
          other.tncDeviceLabel == tncDeviceLabel &&
          other.aprsServer == aprsServer &&
          other.aprsPort == aprsPort;

  @override
  int get hashCode => Object.hashAll(<Object?>[
        mapFocusSeq,
        pickSeq,
        strategyJumpSeq,
        tabJumpSeq,
        tabJumpIndex,
        unreadMessages,
        noticeBanner,
        weatherEnabled,
        online,
        moving,
        packetsRx,
        connected,
        passcodeInvalid,
        connecting,
        usingTnc,
        usingAudio,
        txSourceUp,
        rxActive,
        hasSources,
        isIcomLanTx,
        rxSourceLabel,
        pkwdwplOn,
        pkwdwplConnected,
        icomLanOn,
        audioDeviceOn,
        icomLanHost,
        icomLanControlPort,
        icomLanModelId,
        afskSampleRate,
        tncDeviceLabel,
        aprsServer,
        aprsPort,
      ]);
}

class HomePageViewModel extends ViewModel<HomePageState> {
  HomePageViewModel({
    required MapIntentRepository mapIntent,
    required MessageRepository messages,
    required GroupRepository groups,
    required HealthRepository health,
    required NoticeRepository notice,
    required FeatureSettingsRepository features,
    required StationStatsRepository stats,
    required AprsIsRepository aprsIs,
    required LinkSourceRepository linkSource,
    required DeviceLinksRepository deviceLinks,
    required AudioDeviceRepository audioDevice,
  })  : _mapIntent = mapIntent,
        _messages = messages,
        _groups = groups,
        _health = health,
        _notice = notice,
        _features = features,
        _stats = stats,
        _aprsIs = aprsIs,
        _linkSource = linkSource,
        _deviceLinks = deviceLinks,
        _audioDevice = audioDevice,
        super(const HomePageState()) {
    _sources = <Listenable>{
      mapIntent,
      messages,
      groups,
      health,
      notice,
      features,
      stats,
      aprsIs,
      linkSource,
      deviceLinks,
      audioDevice,
    };
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _messages.addNewMessageListener(_onIncomingMessage);
    _groups.onInviteReceived = _onInviteReceived;
    _groups.onGroupEvent = _onGroupEvent;
    _health.onGarminShareNoLink = () {
      if (_disposed) return;
      _emitEvent(const HomePageGarminShareNoLinkEvent());
    };
    _garminShareNoLinkHandler = _health.onGarminShareNoLink;
    _health.onGarminShared = (url) {
      if (_disposed) return;
      _emitEvent(HomePageGarminSharedEvent(url));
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
  final AprsIsRepository _aprsIs;
  final LinkSourceRepository _linkSource;
  final DeviceLinksRepository _deviceLinks;
  final AudioDeviceRepository _audioDevice;
  late final Set<Listenable> _sources;
  final StreamController<HomePageEvent> _events =
      StreamController<HomePageEvent>.broadcast();
  void Function(String url)? _garminSharedHandler;
  void Function()? _garminShareNoLinkHandler;
  bool _disposed = false;

  Stream<HomePageEvent> get events => _events.stream;

  void _emitEvent(HomePageEvent event) {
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
      HomePageIncomingMessageEvent(
        src: src,
        text: text,
        groupName: groupName,
      ),
    );
  }

  void _onInviteReceived(String from, String groupCall, String groupName) {
    if (_disposed) return;
    _emitEvent(
      HomePageInviteReceivedEvent(
        from: from,
        groupCall: groupCall,
        groupName: groupName,
      ),
    );
  }

  void _onGroupEvent(String groupCall, String event) {
    if (_disposed) return;
    _emitEvent(HomePageGroupEvent(groupCall: groupCall, event: event));
  }

  void _sync() {
    if (_disposed) return;
    final audioCfg = _deviceLinks.audio.config;
    final next = HomePageState(
      mapFocusSeq: _mapIntent.mapFocusSeq,
      pickSeq: _mapIntent.pickSeq,
      strategyJumpSeq: _mapIntent.strategyJumpSeq,
      tabJumpSeq: _mapIntent.tabJumpSeq,
      tabJumpIndex: _mapIntent.tabJumpIndex,
      unreadMessages: _messages.unreadMessages,
      noticeBanner: _notice.noticeBanner,
      weatherEnabled: _features.weatherEnabled,
      online: _stats.online,
      moving: _stats.moving,
      packetsRx: _stats.packetsRx,
      connected: _linkSource.connected || _aprsIs.connected,
      passcodeInvalid: _linkSource.passcodeInvalid,
      connecting: _linkSource.connecting,
      usingTnc: _linkSource.usingTnc,
      usingAudio: _linkSource.usingAudio,
      txSourceUp: _linkSource.txSourceUp,
      rxActive: _linkSource.rxActive,
      hasSources: _linkSource.enabledSources.isNotEmpty,
      isIcomLanTx: _linkSource.isIcomLanTx,
      rxSourceLabel: _linkSource.rxSourceLabel,
      pkwdwplOn: _deviceLinks.pkwdwplOn,
      pkwdwplConnected: _deviceLinks.pkwdwpl.connected,
      icomLanOn: _deviceLinks.icomLanOn,
      audioDeviceOn: _audioDevice.audioDeviceOn,
      icomLanHost: audioCfg.icomLan.host,
      icomLanControlPort: audioCfg.icomLan.controlPort,
      icomLanModelId: audioCfg.icomLan.model.id,
      afskSampleRate: audioCfg.afsk.sampleRate,
      tncDeviceLabel: _deviceLinks.tnc.device?.label,
      aprsServer: _aprsIs.aprs.server,
      aprsPort: _aprsIs.aprs.port,
    );
    if (next == state) return;
    state = next;
  }

  void clearUnread() => _messages.clearUnread();

  void sendJoinConfirm(String ownerCall, String groupCall) =>
      _groups.sendJoinConfirm(ownerCall, groupCall);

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
    if (_groups.onInviteReceived == _onInviteReceived) {
      _groups.onInviteReceived = null;
    }
    if (_groups.onGroupEvent == _onGroupEvent) {
      _groups.onGroupEvent = null;
    }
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
