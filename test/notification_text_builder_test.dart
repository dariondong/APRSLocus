import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/data/radio/audio/audio_stub.dart';
import 'package:aprslocus/domain/beacon/beacon_phase.dart';
import 'package:aprslocus/domain/services/clock.dart';
import 'package:aprslocus/domain/services/notification_sink.dart';
import 'package:aprslocus/domain/system/foreground_notification_coordinator.dart';
import 'package:aprslocus/domain/system/notification_snapshot.dart';
import 'package:aprslocus/domain/system/notification_text_builder.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/station.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_timers.dart';

class _FakeSink implements NotificationSink {
  final List<({String text, bool live, String short, int countdown})> updates =
      [];
  final List<({String call, String line, String short, DateTime? endsAt})>
      liveActivities = [];
  int endCount = 0;

  @override
  void update(
    String text, {
    required bool live,
    required String short,
    required int countdown,
  }) {
    updates.add((text: text, live: live, short: short, countdown: countdown));
  }

  @override
  void updateLiveActivity({
    required String call,
    required String line,
    required String short,
    DateTime? endsAt,
  }) {
    liveActivities.add(
      (call: call, line: line, short: short, endsAt: endsAt),
    );
  }

  @override
  void endLiveActivity() {
    endCount++;
  }
}

NotificationSnapshot _snap({
  int? hrAlarmBpm,
  bool crashAlarm = false,
  String extra = '',
  NotificationLinkKind linkKind = NotificationLinkKind.tnc,
  NotificationLinkState linkState = NotificationLinkState.connected,
  String radioName = 'IC-705',
  bool readOnlyMode = false,
  bool aprsIsOn = false,
  bool pkwdwplOn = false,
  int online = 0,
  int packetsRx = 0,
  int packetsTx = 0,
  int tncRxFrames = 0,
  int tncTxFrames = 0,
  int audioRxFrames = 0,
  int audioTxFrames = 0,
  int pkwdwplRxFrames = 0,
  int unreadMessages = 0,
  bool beaconEnabled = false,
  bool rfBeaconEnabled = true,
  BeaconPhase beaconPhase = BeaconPhase.off,
  int beaconSecondsLeft = 0,
  bool liveUpdates = false,
  NotificationLiveText liveText = NotificationLiveText.defaultMode,
  bool hasFix = false,
  String grid = 'PM01',
  int? nearbyCount,
  double? speedKmh,
  double? altM,
  double? courseDeg,
  int? hr,
  DateTime? hrAt,
  int battery = -1,
  double tripMileageKm = 0,
  String myFullCall = 'BG1ABC-9',
}) {
  return NotificationSnapshot(
    hrAlarmBpm: hrAlarmBpm,
    crashAlarm: crashAlarm,
    extra: extra,
    linkKind: linkKind,
    linkState: linkState,
    radioName: radioName,
    readOnlyMode: readOnlyMode,
    aprsIsOn: aprsIsOn,
    pkwdwplOn: pkwdwplOn,
    online: online,
    packetsRx: packetsRx,
    packetsTx: packetsTx,
    tncRxFrames: tncRxFrames,
    tncTxFrames: tncTxFrames,
    audioRxFrames: audioRxFrames,
    audioTxFrames: audioTxFrames,
    pkwdwplRxFrames: pkwdwplRxFrames,
    unreadMessages: unreadMessages,
    beaconEnabled: beaconEnabled,
    rfBeaconEnabled: rfBeaconEnabled,
    beaconPhase: beaconPhase,
    beaconSecondsLeft: beaconSecondsLeft,
    liveUpdates: liveUpdates,
    liveText: liveText,
    hasFix: hasFix,
    grid: grid,
    nearbyCount: nearbyCount,
    speedKmh: speedKmh,
    altM: altM,
    courseDeg: courseDeg,
    hr: hr,
    hrAt: hrAt,
    battery: battery,
    tripMileageKm: tripMileageKm,
    myFullCall: myFullCall,
  );
}

void main() {
  final zh = lookupAppLocalizations(const Locale('zh'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('NotificationLiveText.fromWire', () {
    test('12 个已知键一一对应', () {
      const keys = [
        'default',
        'counts',
        'msgs',
        'near',
        'grid',
        'course',
        'speed',
        'alt',
        'hr',
        'batt',
        'trip',
        'beacon',
      ];
      for (final value in NotificationLiveText.values) {
        expect(keys, contains(value.wireKey));
        expect(NotificationLiveText.fromWire(value.wireKey), value);
      }
      expect(NotificationLiveText.values.length, 12);
    });

    test('未知或空值回落到 defaultMode', () {
      expect(NotificationLiveText.fromWire(null),
          NotificationLiveText.defaultMode);
      expect(NotificationLiveText.fromWire(''), NotificationLiveText.defaultMode);
      expect(NotificationLiveText.fromWire('bogus'),
          NotificationLiveText.defaultMode);
    });
  });

  group('NotificationSnapshot.beaconCounting', () {
    test('只在 counting / coarseForced 为真', () {
      for (final phase in BeaconPhase.values) {
        final snap = _snap(beaconPhase: phase);
        final expected =
            phase == BeaconPhase.counting || phase == BeaconPhase.coarseForced;
        expect(snap.beaconCounting, expected, reason: '$phase');
      }
    });
  });

  group('NotificationTextBuilder.summary 连接文案', () {
    const kinds = NotificationLinkKind.values;
    const states = NotificationLinkState.values;

    String expected(
      NotificationLinkKind kind,
      NotificationLinkState state,
      AppLocalizations l,
    ) {
      if (state == NotificationLinkState.connecting) return l.notifConnecting;
      if (state == NotificationLinkState.readOnly) return l.pkwdwplReadOnly;
      if (state == NotificationLinkState.connected) {
        switch (kind) {
          case NotificationLinkKind.tnc:
            return l.notifTncConnected;
          case NotificationLinkKind.audio:
            return l.notifAudioConnected;
          case NotificationLinkKind.icomLan:
            return l.notifIcomLanConnected('IC-705');
          case NotificationLinkKind.aprsIs:
            return l.notifConnected;
        }
      }
      switch (kind) {
        case NotificationLinkKind.tnc:
          return l.notifTncDisconnected;
        case NotificationLinkKind.audio:
          return l.notifAudioDisconnected;
        case NotificationLinkKind.icomLan:
          return l.notifIcomLanDisconnected('IC-705');
        case NotificationLinkKind.aprsIs:
          return l.notifDisconnected;
      }
    }

    test('4 传输 × 4 状态的首段与 connection 一致（zh）', () {
      for (final kind in kinds) {
        for (final state in states) {
          final snap = _snap(linkKind: kind, linkState: state);
          final want = expected(kind, state, zh);
          expect(NotificationTextBuilder.connection(snap, zh), want,
              reason: '$kind/$state');
          final summary = NotificationTextBuilder.summary(snap, zh);
          expect(
            summary == want || summary.startsWith('$want · '),
            isTrue,
            reason: '$kind/$state: $summary',
          );
        }
      }
    });

    test('4 传输 × 4 状态的首段与 connection 一致（en）', () {
      for (final kind in kinds) {
        for (final state in states) {
          final snap = _snap(linkKind: kind, linkState: state);
          final want = expected(kind, state, en);
          expect(NotificationTextBuilder.connection(snap, en), want,
              reason: '$kind/$state');
          final summary = NotificationTextBuilder.summary(snap, en);
          expect(
            summary == want || summary.startsWith('$want · '),
            isTrue,
            reason: '$kind/$state: $summary',
          );
        }
      }
    });

    test('新的 Icom LAN 文案走 ARB，不硬编码中文', () {
      expect(zh.notifIcomLanConnected('IC-705'), 'IC-705 已连接');
      expect(zh.notifIcomLanDisconnected('IC-705'), 'IC-705 未连接');
      expect(en.notifIcomLanConnected('IC-705'), 'IC-705 connected');
      expect(en.notifIcomLanDisconnected('IC-705'), 'IC-705 disconnected');
      expect(en.notifIcomLanConnected('IC-705'), isNot(contains('已')));
      expect(NotificationTextBuilder.summary(
        _snap(
          linkKind: NotificationLinkKind.icomLan,
          linkState: NotificationLinkState.connected,
          audioRxFrames: 12,
          audioTxFrames: 3,
        ),
        zh,
      ), 'IC-705 已连接 · IC-705·12/3');
    });
  });

  group('NotificationTextBuilder.summary 片段', () {
    test('告警与附加文案按固定顺序', () {
      final snap = _snap(
        hrAlarmBpm: 150,
        crashAlarm: true,
        extra: 'downloading 50%',
      );
      expect(
        NotificationTextBuilder.summary(snap, zh),
        [
          '⚠ ${zh.hrAlarmNotif('150')}',
          '⚠ ${zh.crashNotif}',
          'downloading 50%',
          zh.notifTncConnected,
          'RF·0/0',
        ].join(' · '),
      );
      expect(
        NotificationTextBuilder.summary(_snap(), zh),
        '${zh.notifTncConnected} · RF·0/0',
      );
    });

    test('GPS 只在有定位时出现', () {
      expect(
        NotificationTextBuilder.summary(_snap(hasFix: true, grid: 'PM01'), zh),
        contains('GPS·PM01'),
      );
      expect(
        NotificationTextBuilder.summary(_snap(hasFix: false), zh),
        isNot(contains('GPS·')),
      );
    });

    test('TNC / 音频 / Icom LAN 计数器', () {
      expect(
        NotificationTextBuilder.summary(
          _snap(
            linkKind: NotificationLinkKind.tnc,
            tncRxFrames: 10,
            tncTxFrames: 2,
            audioRxFrames: 99,
            audioTxFrames: 99,
          ),
          zh,
        ),
        contains('RF·10/2'),
      );
      expect(
        NotificationTextBuilder.summary(
          _snap(
            linkKind: NotificationLinkKind.audio,
            audioRxFrames: 5,
            audioTxFrames: 1,
            radioName: 'IC-705',
          ),
          zh,
        ),
        contains('AFSK·5/1'),
      );
      expect(
        NotificationTextBuilder.summary(
          _snap(
            linkKind: NotificationLinkKind.icomLan,
            audioRxFrames: 7,
            audioTxFrames: 3,
            radioName: 'IC-705',
          ),
          zh,
        ),
        contains('IC-705·7/3'),
      );
      expect(
        NotificationTextBuilder.summary(
          _snap(linkKind: NotificationLinkKind.aprsIs, audioRxFrames: 5),
          zh,
        ),
        isNot(contains('·5/')),
      );
    });

    test('APRS-IS 在线/收包与 PKWDWPL 计数', () {
      final withBoth = NotificationTextBuilder.summary(
        _snap(aprsIsOn: true, online: 12, packetsRx: 34, pkwdwplOn: true, pkwdwplRxFrames: 9),
        zh,
      );
      expect(withBoth, contains(zh.notifOnline('12')));
      expect(withBoth, contains(zh.notifRx('34')));
      expect(withBoth, contains('PKWDWPL·9'));
      final without = NotificationTextBuilder.summary(_snap(), zh);
      expect(without, isNot(contains(zh.notifOnline('0'))));
      expect(without, isNot(contains('PKWDWPL')));
    });

    test('信标片段随 enabled / readOnly / rf 开关出现', () {
      final shown = NotificationTextBuilder.summary(
        _snap(
          beaconEnabled: true,
          rfBeaconEnabled: true,
          beaconPhase: BeaconPhase.imminent,
        ),
        zh,
      );
      expect(shown, contains(zh.notifBeacon(zh.beaconSoon)));
      final disabled = NotificationTextBuilder.summary(
        _snap(
          beaconEnabled: false,
          beaconPhase: BeaconPhase.imminent,
        ),
        zh,
      );
      expect(disabled, isNot(contains(zh.notifBeacon(zh.beaconSoon))));
      final readOnly = NotificationTextBuilder.summary(
        _snap(
          beaconEnabled: true,
          readOnlyMode: true,
          linkState: NotificationLinkState.readOnly,
          beaconPhase: BeaconPhase.imminent,
        ),
        zh,
      );
      expect(readOnly, contains(zh.pkwdwplReadOnly));
      expect(readOnly, isNot(contains(zh.notifBeacon(zh.beaconSoon))));
      final rfOff = NotificationTextBuilder.summary(
        _snap(
          beaconEnabled: true,
          rfBeaconEnabled: false,
          beaconPhase: BeaconPhase.imminent,
        ),
        zh,
      );
      expect(rfOff, isNot(contains(zh.notifBeacon(zh.beaconSoon))));
    });
  });

  group('NotificationTextBuilder.nextBeaconIn', () {
    test('11 个相位各自映射', () {
      final cases = <BeaconPhase, String>{
        BeaconPhase.off: zh.beaconDisabled,
        BeaconPhase.disconnected: zh.beaconNotConnected,
        BeaconPhase.rfDisabled: zh.beaconRfBeaconOff,
        BeaconPhase.needConfirm: zh.beaconNeedConfirm,
        BeaconPhase.coarseFix: zh.beaconCoarseFix,
        BeaconPhase.coarseForced: '42s',
        BeaconPhase.garmin: zh.beaconGarminSource,
        BeaconPhase.spp: zh.beaconSppSource,
        BeaconPhase.waitingFix: zh.beaconWaitingFix,
        BeaconPhase.imminent: zh.beaconSoon,
        BeaconPhase.counting: '42s',
      };
      expect(cases.length, BeaconPhase.values.length);
      for (final phase in BeaconPhase.values) {
        final snap = _snap(beaconPhase: phase, beaconSecondsLeft: 42);
        expect(
          NotificationTextBuilder.nextBeaconIn(snap, zh),
          cases[phase],
          reason: '$phase',
        );
      }
    });
  });

  group('NotificationTextBuilder.live', () {
    final now = DateTime(2026, 12, 18, 12, 0, 0);

    test('defaultMode 为空且倒计时 0', () {
      final r = NotificationTextBuilder.live(
        _snap(liveText: NotificationLiveText.defaultMode),
        zh,
        now,
      );
      expect(r.short, '');
      expect(r.countdown, 0);
    });

    test('counts 按链路类型分派', () {
      final tnc = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.counts,
          linkKind: NotificationLinkKind.tnc,
          tncRxFrames: 10,
          tncTxFrames: 2,
          audioRxFrames: 88,
          audioTxFrames: 88,
          packetsRx: 77,
          packetsTx: 77,
        ),
        zh,
        now,
      );
      expect(tnc.short, '10/2');
      final audio = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.counts,
          linkKind: NotificationLinkKind.audio,
          audioRxFrames: 5,
          audioTxFrames: 1,
        ),
        zh,
        now,
      );
      expect(audio.short, '5/1');
      final icom = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.counts,
          linkKind: NotificationLinkKind.icomLan,
          tncRxFrames: 10,
          audioRxFrames: 5,
          audioTxFrames: 1,
        ),
        zh,
        now,
      );
      expect(icom.short, '5/1');
      final aprsOn = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.counts,
          linkKind: NotificationLinkKind.aprsIs,
          aprsIsOn: true,
          packetsRx: 8,
          packetsTx: 3,
        ),
        zh,
        now,
      );
      expect(aprsOn.short, '8/3');
      final aprsOff = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.counts,
          linkKind: NotificationLinkKind.aprsIs,
          aprsIsOn: false,
          packetsRx: 8,
          packetsTx: 3,
        ),
        zh,
        now,
      );
      expect(aprsOff.short, '');
      expect(aprsOn.countdown, 0);
    });

    test('msgs / batt / trip / grid / course / speed / alt', () {
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.msgs, unreadMessages: 7),
          zh,
          now,
        ).short,
        '✉7',
      );
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.batt, battery: 85),
          zh,
          now,
        ).short,
        '85%',
      );
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.batt, battery: -1),
          zh,
          now,
        ).short,
        '--',
      );
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.trip, tripMileageKm: 12.34),
          zh,
          now,
        ).short,
        '12.3km',
      );
      expect(
        NotificationTextBuilder.live(
          _snap(
            liveText: NotificationLiveText.grid,
            hasFix: true,
            grid: 'PM01',
          ),
          zh,
          now,
        ).short,
        'PM01',
      );
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.grid, hasFix: false),
          zh,
          now,
        ).short,
        '--',
      );
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.course, courseDeg: 87.6),
          zh,
          now,
        ).short,
        '88°',
      );
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.course),
          zh,
          now,
        ).short,
        '--°',
      );
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.speed, speedKmh: 12.6),
          zh,
          now,
        ).short,
        '13km/h',
      );
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.speed),
          zh,
          now,
        ).short,
        '--km/h',
      );
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.alt, altM: 123.4),
          zh,
          now,
        ).short,
        '123m',
      );
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.alt),
          zh,
          now,
        ).short,
        '--m',
      );
    });

    test('near 使用预计算附近台站数，缺失显示占位', () {
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.near, nearbyCount: 5),
          zh,
          now,
        ).short,
        zh.notifLiveNearShort('5'),
      );
      expect(
        NotificationTextBuilder.live(
          _snap(liveText: NotificationLiveText.near),
          zh,
          now,
        ).short,
        zh.notifLiveNearShort('--'),
      );
    });

    test('hr 新鲜度边界 4m59s 新鲜 / 5m 过旧', () {
      final fresh = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.hr,
          hr: 72,
          hrAt: now.subtract(const Duration(minutes: 4, seconds: 59)),
        ),
        zh,
        now,
      );
      expect(fresh.short, '❤72');
      final stale = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.hr,
          hr: 72,
          hrAt: now.subtract(const Duration(minutes: 5)),
        ),
        zh,
        now,
      );
      expect(stale.short, '❤--');
      final zero = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.hr,
          hr: 0,
          hrAt: now,
        ),
        zh,
        now,
      );
      expect(zero.short, '❤--');
      final missing = NotificationTextBuilder.live(
        _snap(liveText: NotificationLiveText.hr, hr: 72),
        zh,
        now,
      );
      expect(missing.short, '❤--');
    });

    test('beacon 倒计时与即将上报', () {
      final counting = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.beacon,
          beaconPhase: BeaconPhase.counting,
          beaconSecondsLeft: 9,
        ),
        zh,
        now,
      );
      expect(counting.short, '9s');
      expect(counting.countdown, 9);
      final coarse = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.beacon,
          beaconPhase: BeaconPhase.coarseForced,
          beaconSecondsLeft: 7,
        ),
        zh,
        now,
      );
      expect(coarse.short, '7s');
      expect(coarse.countdown, 7);
      final imminent = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.beacon,
          beaconPhase: BeaconPhase.imminent,
          beaconSecondsLeft: 0,
        ),
        zh,
        now,
      );
      expect(imminent.short, zh.beaconSoon);
      expect(imminent.countdown, 0);
      final off = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.beacon,
          beaconPhase: BeaconPhase.off,
          beaconSecondsLeft: 9,
        ),
        zh,
        now,
      );
      expect(off.short, '');
      expect(off.countdown, 0);
    });

    test('非 beacon 文案不产生倒计时', () {
      final r = NotificationTextBuilder.live(
        _snap(
          liveText: NotificationLiveText.trip,
          beaconPhase: BeaconPhase.counting,
          beaconSecondsLeft: 9,
        ),
        zh,
        now,
      );
      expect(r.countdown, 0);
    });
  });

  group('ForegroundNotificationCoordinator.render', () {
    final now = DateTime(2026, 12, 18, 12, 0, 0);
    final audio = AudioLink(transport: AudioStub());

    ForegroundNotificationCoordinator build({
      required NotificationSink sink,
      String notifStyle = 'plain',
      String notifLiveText = 'default',
      String notifExtra = '',
      int? hrAlarm,
      String? crashAlarm,
      bool connected = false,
      bool connecting = false,
      bool readOnly = false,
      bool usingTnc = false,
      bool usingAudio = false,
      bool isIcomLanTx = false,
      bool hasFix = false,
      double? lat,
      double? lng,
      double? speed,
      double? alt,
      double? course,
      int? hr,
      DateTime? hrAt,
      int battery = 80,
      double tripKm = 0,
      BeaconPhase beaconPhase = BeaconPhase.off,
      int beaconSecondsLeft = 0,
      bool beaconEnabled = false,
      bool rfBeaconEnabled = true,
      bool aprsIsOn = false,
      bool pkwdwplOn = false,
      int unread = 0,
      int online = 0,
      int packetsRx = 0,
      int packetsTx = 0,
      int tncRx = 0,
      int tncTx = 0,
      int pkwdwplRx = 0,
      int nearby = 0,
      int Function(double radius)? onNearby,
      String myFullCall = 'BG1ABC-9',
      DateTime Function()? nowFn,
      TimerFactory? timerFactory,
      int Function()? secondsLeftFn,
      BeaconPhase Function()? phaseFn,
      Future<void> Function({bool force})? refreshBatteryFn,
    }) {
      final c = ForegroundNotificationCoordinator(
        loc: () => throw StateError('loc not used'),
        sink: sink,
        now: nowFn ?? () => now,
        isDisposed: () => false,
        ensureLocationRunning: () async {},
        refreshStrongNotice: ({bool force = false}) async {},
        toggleConnect: () async {},
        refreshBattery:
            refreshBatteryFn ?? ({bool force = false}) async {},
        timers: timerFactory,
        l10n: () => zh,
        myHasFix: () => hasFix,
        myLat: () => lat,
        myLng: () => lng,
        myGrid: () => 'PM01',
        mySpeed: () => speed,
        myAlt: () => alt,
        myCourse: () => course,
        myHr: () => hr,
        myHrAt: () => hrAt,
        battery: () => battery,
        tripMileageKm: () => tripKm,
        nextBeaconIn: () => '',
        beaconPhase: phaseFn ?? () => beaconPhase,
        beaconSecondsLeft: secondsLeftFn ?? () => beaconSecondsLeft,
        beaconEnabled: () => beaconEnabled,
        rfBeaconEnabled: () => rfBeaconEnabled,
        stations: () => const <Station>[],
        nearbyStationCount: (radius) =>
            onNearby == null ? nearby : onNearby(radius),
        filterRadius: () => 50,
        enabledSources: () => const <String>{},
        isUp: (src) => false,
        connected: () => connected,
        connecting: () => connecting,
        readOnlyMode: () => readOnly,
        usingTnc: () => usingTnc,
        usingAudio: () => usingAudio,
        isIcomLanTx: () => isIcomLanTx,
        aprsIsOn: () => aprsIsOn,
        pkwdwplOn: () => pkwdwplOn,
        icomLanOn: () => false,
        audio: () => audio,
        tncRxFrames: () => tncRx,
        tncTxFrames: () => tncTx,
        pkwdwplRxFrames: () => pkwdwplRx,
        myFullCall: () => myFullCall,
        online: () => online,
        packetsRx: () => packetsRx,
        packetsTx: () => packetsTx,
        unreadMessages: () => unread,
        hrAlarm: () => hrAlarm,
        crashAlarm: () => crashAlarm,
        onPersist: () {},
        onChanged: () {},
      );
      c.notifStyle = notifStyle;
      c.notifLiveText = notifLiveText;
      c.notifExtra = notifExtra;
      return c;
    }

    test('普通样式：写通知并结束 Live Activity', () {
      final sink = _FakeSink();
      final c = build(
        sink: sink,
        connected: true,
        usingTnc: true,
        tncRx: 10,
        tncTx: 2,
      );
      c.render();
      expect(sink.updates, hasLength(1));
      final u = sink.updates.single;
      expect(u.text, '${zh.notifTncConnected} · RF·10/2');
      expect(u.live, isFalse);
      expect(u.short, '');
      expect(u.countdown, 0);
      expect(sink.liveActivities, isEmpty);
      expect(sink.endCount, 1);
    });

    test('实时样式 + 信标倒计时：更新 Live Activity 并带 endsAt', () {
      final sink = _FakeSink();
      final c = build(
        sink: sink,
        notifStyle: 'live',
        notifLiveText: 'beacon',
        connected: true,
        usingTnc: true,
        beaconEnabled: true,
        beaconPhase: BeaconPhase.counting,
        beaconSecondsLeft: 9,
        myFullCall: 'BG1ABC-9',
      );
      c.render();
      final u = sink.updates.single;
      expect(u.live, isTrue);
      expect(u.short, '9s');
      expect(u.countdown, 9);
      expect(u.text, '${zh.notifTncConnected} · RF·0/0 · ${zh.notifBeacon('9s')}');
      final la = sink.liveActivities.single;
      expect(la.call, 'BG1ABC-9');
      expect(la.line, u.text);
      expect(la.short, '9s');
      expect(la.endsAt, now.add(const Duration(seconds: 9)));
      expect(sink.endCount, 0);
    });

    test('实时样式 + 即将上报：endsAt 为空', () {
      final sink = _FakeSink();
      final c = build(
        sink: sink,
        notifStyle: 'live',
        notifLiveText: 'beacon',
        connected: true,
        usingTnc: true,
        beaconEnabled: true,
        beaconPhase: BeaconPhase.imminent,
        beaconSecondsLeft: 0,
      );
      c.render();
      final u = sink.updates.single;
      expect(u.live, isTrue);
      expect(u.short, zh.beaconSoon);
      expect(u.countdown, 0);
      final la = sink.liveActivities.single;
      expect(la.short, zh.beaconSoon);
      expect(la.endsAt, isNull);
    });

    test('setNotifExtra 触发重绘，值未变不重绘', () {
      final sink = _FakeSink();
      final c = build(sink: sink, connected: true, usingTnc: true);
      c.render();
      expect(sink.updates, hasLength(1));
      c.setNotifExtra('downloading 50%');
      expect(sink.updates, hasLength(2));
      expect(
        sink.updates.last.text,
        'downloading 50% · ${zh.notifTncConnected} · RF·0/0',
      );
      c.setNotifExtra('downloading 50%');
      expect(sink.updates, hasLength(2));
      c.setNotifExtra('');
      expect(sink.updates, hasLength(3));
      expect(sink.updates.last.text, '${zh.notifTncConnected} · RF·0/0');
      expect(c.notifExtra, '');
    });

    test('Icom LAN 连接/断开走 ARB 文案', () {
      final sink = _FakeSink();
      final connected = build(
        sink: sink,
        connected: true,
        usingAudio: true,
        isIcomLanTx: true,
      );
      connected.render();
      final name = audio.config.icomLan.model.id;
      expect(
        sink.updates.last.text,
        '${zh.notifIcomLanConnected(name)} · $name·0/0',
      );
      final disconnected = build(
        sink: sink,
        usingAudio: true,
        isIcomLanTx: true,
      );
      disconnected.render();
      expect(
        sink.updates.last.text,
        '${zh.notifIcomLanDisconnected(name)} · $name·0/0',
      );
      final audioOnly = build(
        sink: sink,
        connected: true,
        usingAudio: true,
        isIcomLanTx: false,
      );
      audioOnly.render();
      expect(
        sink.updates.last.text,
        '${zh.notifAudioConnected} · AFSK·0/0',
      );
    });

    test('hr 新鲜度用注入时钟判断', () {
      final sink = _FakeSink();
      final fresh = build(
        sink: sink,
        notifStyle: 'live',
        notifLiveText: 'hr',
        hr: 72,
        hrAt: now.subtract(const Duration(minutes: 4, seconds: 59)),
      );
      fresh.render();
      expect(sink.updates.last.short, '❤72');
      final stale = build(
        sink: sink,
        notifStyle: 'live',
        notifLiveText: 'hr',
        hr: 72,
        hrAt: now.subtract(const Duration(minutes: 5)),
      );
      stale.render();
      expect(sink.updates.last.short, '❤--');
    });

    test('附近台站数只在有定位时计算', () {
      final sink = _FakeSink();
      var calls = 0;
      int count(double radius) {
        calls++;
        return 4;
      }

      final withFix = build(
        sink: sink,
        notifStyle: 'live',
        notifLiveText: 'near',
        hasFix: true,
        lat: 22.5,
        lng: 114.0,
        onNearby: count,
      );
      withFix.render();
      expect(calls, 1);
      expect(zh.notifLiveNearShort('4'), endsWith('4 台'));
      expect(sink.updates.last.short, zh.notifLiveNearShort('4'));
      final noLat = build(
        sink: sink,
        notifStyle: 'live',
        notifLiveText: 'near',
        hasFix: true,
        lng: 114.0,
        onNearby: count,
      );
      noLat.render();
      expect(calls, 1);
      expect(sink.updates.last.short, zh.notifLiveNearShort('--'));
      final noFix = build(
        sink: sink,
        notifStyle: 'live',
        notifLiveText: 'near',
        hasFix: false,
        lat: 22.5,
        lng: 114.0,
        onNearby: count,
      );
      noFix.render();
      expect(calls, 1);
      expect(sink.updates.last.short, zh.notifLiveNearShort('--'));
    });

    test('requestRender 100ms 合并：首拍立即、窗口内合并到尾部、窗口外立即', () {
      final sink = _FakeSink();
      final clock = FakeClock(now);
      final timers = FakeTimerFactory(clock);
      final c = build(
        sink: sink,
        connected: true,
        usingTnc: true,
        nowFn: clock.now,
        timerFactory: timers,
      );
      c.startTimers();
      expect(sink.updates, hasLength(1));
      expect(timers.active, isEmpty);

      c.requestRender();
      c.requestRender();
      expect(sink.updates, hasLength(1));
      expect(timers.active, hasLength(1));
      timers.advance(const Duration(milliseconds: 100));
      expect(sink.updates, hasLength(2));
      expect(timers.active, isEmpty);

      clock.advance(const Duration(milliseconds: 200));
      c.requestRender();
      expect(sink.updates, hasLength(3));
      c.dispose();
    });

    test('倒计时采样器只在 counting 且剩余秒数 > 0 时每秒刷新，暂停取消、恢复重装',
        () {
      final sink = _FakeSink();
      final clock = FakeClock(now);
      final timers = FakeTimerFactory(clock);
      var phase = BeaconPhase.off;
      var secLeft = 0;
      final c = build(
        sink: sink,
        notifStyle: 'live',
        notifLiveText: 'beacon',
        connected: true,
        usingTnc: true,
        nowFn: clock.now,
        timerFactory: timers,
        phaseFn: () => phase,
        secondsLeftFn: () => secLeft,
      );
      c.startTimers();
      expect(sink.updates, hasLength(1));
      expect(timers.active, isEmpty);

      phase = BeaconPhase.counting;
      secLeft = 3;
      clock.advance(const Duration(milliseconds: 200));
      c.requestRender();
      expect(sink.updates, hasLength(2));
      expect(timers.active, hasLength(1));

      timers.advance(const Duration(seconds: 1));
      expect(sink.updates, hasLength(3));
      timers.advance(const Duration(seconds: 1));
      expect(sink.updates, hasLength(4));

      phase = BeaconPhase.imminent;
      secLeft = 0;
      timers.advance(const Duration(seconds: 1));
      expect(sink.updates, hasLength(4));
      expect(timers.active, isEmpty);

      phase = BeaconPhase.counting;
      secLeft = 2;
      clock.advance(const Duration(milliseconds: 200));
      c.requestRender();
      expect(timers.active, hasLength(1));
      c.pauseTimers();
      expect(timers.active, isEmpty);
      final beforePause = sink.updates.length;
      timers.advance(const Duration(seconds: 5));
      expect(sink.updates, hasLength(beforePause));

      c.resumeTimers();
      expect(sink.updates, hasLength(beforePause + 1));
      expect(timers.active, hasLength(1));
      c.dispose();
      expect(timers.active, isEmpty);
    });

    test('5 秒采样器只在 live 且非 default/beacon 时刷新，batt 先刷新电量', () async {
      final sink = _FakeSink();
      final clock = FakeClock(now);
      final timers = FakeTimerFactory(clock);
      var batteryRefreshes = 0;
      final c = build(
        sink: sink,
        notifStyle: 'live',
        notifLiveText: 'hr',
        connected: true,
        usingTnc: true,
        nowFn: clock.now,
        timerFactory: timers,
        refreshBatteryFn: ({bool force = false}) async {
          batteryRefreshes++;
        },
      );
      c.startTimers();
      expect(sink.updates, hasLength(1));
      expect(timers.active, hasLength(1));

      timers.advance(const Duration(seconds: 4));
      expect(sink.updates, hasLength(1));
      timers.advance(const Duration(seconds: 1));
      expect(sink.updates, hasLength(2));
      expect(batteryRefreshes, 0);

      c.setNotifLiveText('batt');
      expect(sink.updates, hasLength(3));
      timers.advance(const Duration(seconds: 5));
      await Future<void>.delayed(Duration.zero);
      expect(batteryRefreshes, 1);
      expect(sink.updates, hasLength(4));

      c.pauseTimers();
      expect(timers.active, isEmpty);
      timers.advance(const Duration(seconds: 10));
      await Future<void>.delayed(Duration.zero);
      expect(batteryRefreshes, 1);
      expect(sink.updates, hasLength(4));

      c.resumeTimers();
      expect(timers.active, hasLength(1));
      expect(sink.updates, hasLength(5));
      c.dispose();
    });
  });
}
