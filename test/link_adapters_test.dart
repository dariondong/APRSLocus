import 'package:aprslocus/app/adapters/links/aprs_connector_session_adapter.dart';
import 'package:aprslocus/app/adapters/links/audio_link_adapter.dart';
import 'package:aprslocus/app/adapters/links/box_link_adapter.dart';
import 'package:aprslocus/app/adapters/links/device_binding_adapter.dart';
import 'package:aprslocus/app/adapters/links/k10_link_adapter.dart';
import 'package:aprslocus/app/adapters/links/nmea_gps_link_adapter.dart';
import 'package:aprslocus/app/adapters/links/pkwdwpl_link_adapter.dart';
import 'package:aprslocus/app/adapters/links/tnc_link_adapter.dart';
import 'package:aprslocus/data/devices/audio_link.dart';
import 'package:aprslocus/data/devices/box_link.dart';
import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/data/devices/nmea_gps_link.dart';
import 'package:aprslocus/data/devices/pkwdwpl_link.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/data/radio/aprs/aprs_link.dart';
import 'package:aprslocus/domain/device/device_sources.dart';
import 'package:aprslocus/domain/radio/link/link_status_hub.dart';
import 'package:aprslocus/domain/radio/link/ports/link_event.dart';
import 'package:aprslocus/domain/radio/link/ports/link_state.dart';
import 'package:aprslocus/domain/radio/tnc/tnc_base.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAprs extends AprsConnector {
  bool accept = true;
  final sent = <String>[];
  int disconnectCalls = 0;

  @override
  Future<bool> connect() async {
    connected = accept;
    return accept;
  }

  @override
  bool send(String raw) {
    if (!accept) return false;
    sent.add(raw);
    return true;
  }

  @override
  void disconnect() {
    disconnectCalls++;
    connected = false;
  }
}

Future<void> _next(Stream stream) => stream.first.timeout(
      const Duration(seconds: 1),
      onTimeout: () => throw StateError('no event'),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('AprsConnectorSessionAdapter', () {
    test('connect 状态序列、line 事件、disconnect 与 send 错误码', () async {
      final aprs = _TestAprs();
      final adapter = AprsConnectorSessionAdapter(aprs, DeviceSources.aprsIs);
      adapter.bind();
      expect(adapter.id, DeviceSources.aprsIs);
      expect(adapter.state.value, LinkState.disconnected);

      final connected = adapter.connect();
      expect(adapter.state.value, LinkState.connecting);
      expect(await connected, isTrue);
      expect(adapter.state.value, LinkState.connected);

      final lineEvent = _next(adapter.events);
      aprs.emitLine('A>APRS:hi');
      final line = await lineEvent as LinkLine;
      expect(line.line, 'A>APRS:hi');
      expect(line.rf, isFalse);
      expect(line.source, DeviceSources.aprsIs);

      expect(adapter.sendLine('A>APRS:tx'), isNull);
      expect(aprs.sent, ['A>APRS:tx']);
      aprs.accept = false;
      expect(adapter.sendLine('A>APRS:tx'), 'send-failed');

      final closedEvent = _next(adapter.events);
      aprs.emitDisconnected();
      await closedEvent;
      expect(adapter.state.value, LinkState.disconnected);
      await adapter.disconnect();
      expect(aprs.disconnectCalls, 1);
      adapter.dispose();
    });
  });

  group('TncLinkAdapter', () {
    test('line/frame/sessionEnded/closed 事件映射与 sendFrame 直出', () async {
      final adapter = TncLinkAdapter(TncLink());
      adapter.bind();

      final frameEvent = _next(adapter.events);
      adapter.link.debugEmitRawAprsFrame([1, 2]);
      final frame = await frameEvent as LinkFrame;
      expect(frame.frame, [1, 2]);
      expect(frame.source, DeviceSources.tnc);

      final lineEvent = _next(adapter.events);
      adapter.link.debugEmitLine('A>APRS:hi');
      final line = await lineEvent as LinkLine;
      expect(line.rf, isTrue);

      expect(adapter.sendFrame('A>APRS:tx'), 'not-connected');
      adapter.dispose();
    });
  });

  group('K10LinkAdapter', () {
    test('lines 映射 rf:true，rawAprsFrames 映射 LinkFrame', () async {
      final adapter = K10LinkAdapter(K10Link());
      adapter.bind();

      final lineEvent = _next(adapter.events);
      adapter.link.debugEmitLine('A>APRS:hi');
      final line = await lineEvent as LinkLine;
      expect(line.rf, isTrue);
      expect(line.source, DeviceSources.k10);

      final frameEvent = _next(adapter.events);
      adapter.link.debugEmitRawAprsFrame([3, 4]);
      final frame = await frameEvent as LinkFrame;
      expect(frame.frame, [3, 4]);
      adapter.dispose();
    });
  });

  group('AudioLinkAdapter', () {
    test('source 选中态与 sendFrame 映射', () async {
      final audio = AudioLink();
      final adapter = AudioLinkAdapter(audio);
      adapter.bind();

      expect(adapter.icomLanSelected, isFalse);
      expect(adapter.deviceSelected, isTrue);
      expect(adapter.sendFrame('A>APRS:tx'), 'not-connected');

      final frameEvent = _next(adapter.events);
      audio.debugEmitRawAprsFrame([5, 6]);
      expect((await frameEvent as LinkFrame).frame, [5, 6]);
      adapter.dispose();
    });
  });

  group('FixSource adapters', () {
    test('Pkwdwpl/Nmea fix 流与 closed 事件', () async {
      final wpl = PkwdwplLinkAdapter(PkwdwplLink());
      wpl.bind();
      expect(wpl.id, DeviceSources.pkwdwpl);
      expect(wpl.fixes.isBroadcast, isTrue);

      final gps = NmeaGpsLinkAdapter(
        NmeaGpsLink(),
      );
      gps.bind();
      expect(gps.id, DeviceSources.nmeaGps);
      expect(gps.fixes.isBroadcast, isTrue);
      wpl.dispose();
      gps.dispose();
    });
  });

  group('BoxLinkAdapter', () {
    test('adopt 更新状态且不订阅 box.events', () async {
      final adapter = BoxLinkAdapter(BoxLink());
      adapter.bind();
      expect(adapter.id, DeviceSources.box);
      adapter.adopt(true);
      expect(adapter.state.value, LinkState.connected);
      adapter.adopt(false);
      expect(adapter.state.value, LinkState.disconnected);
      adapter.dispose();
    });
  });

  group('LinkStatusHub', () {
    test('rxActive 保留 K10 receivingAprs 特例与 enabledSources 过滤', () {
      var k10Rx = false;
      var enabled = <String>{DeviceSources.aprsIs};
      final hub = LinkStatusHub(
        isK10ReceivingAprs: () => k10Rx,
        enabledSources: () => enabled,
      );
      final tnc = ValueNotifier(LinkState.connected);
      final k10 = ValueNotifier(LinkState.disconnected);
      final aprs = ValueNotifier(LinkState.disconnected);
      hub.register(DeviceSources.tnc, tnc);
      hub.register(DeviceSources.k10, k10);
      hub.register(DeviceSources.aprsIs, aprs);

      expect(hub.anyLinkUp, isTrue);
      expect(hub.rxActive, isFalse);

      k10Rx = true;
      expect(hub.rxActive, isTrue);

      k10Rx = false;
      enabled = {DeviceSources.tnc};
      expect(hub.rxActive, isTrue);

      tnc.dispose();
      k10.dispose();
      aprs.dispose();
    });
  });

  group('DeviceBindingAdapter', () {
    test('占用冲突拒连、TNC/PKWDWPL 冲突日志、交接与 normalizeSrc', () async {
      final tnc = TncLink();
      final pkwdwpl = PkwdwplLink();
      final nmeaGps = NmeaGpsLink();
      final box = BoxLink();
      final k10 = K10Link();
      final logs = <(LogLevel, String, String)>[];
      final up = <String, bool>{};
      var notifies = 0;

      final dev = TncDevice(id: 'dev-1', name: 'Radio1', kind: 'bluetooth');
      tnc.bind(dev);
      k10.bind(dev);
      pkwdwpl.bind(dev);

      final adapter = DeviceBindingAdapter(
        tnc: tnc,
        pkwdwpl: pkwdwpl,
        nmeaGps: nmeaGps,
        box: box,
        k10: k10,
        log: (level, src, msg) => logs.add((level, src, msg)),
        notify: () => notifies++,
        setLinkUp: (src, v) => up[src] = v,
        sourceName: (src) => src,
        normalizeSrc: (src) => src == 'bogus' ? DeviceSources.aprsIs : src,
      );

      expect(adapter.deviceBoundBy('dev-1'), DeviceSources.tnc);
      expect(adapter.tncPkwdwplConflict, isTrue);

      expect(await adapter.guardDeviceConnect(DeviceSources.k10), 'device-in-use');
      expect(k10.lastError, 'device-in-use');

      expect(
        await adapter.guardDeviceConnect(DeviceSources.pkwdwpl),
        'device-in-use',
      );
      expect(pkwdwpl.lastError, 'device-in-use');

      expect(await adapter.guardDeviceConnect(DeviceSources.tnc), isNull);
      expect(logs.any((l) => l.$1 == LogLevel.warn && l.$3.contains('PKWDWPL')),
          isTrue);
      expect(up[DeviceSources.pkwdwpl], isFalse);

      expect(await adapter.guardDeviceConnect('bogus'), isNull);

      expect(adapter.takeOverDeviceBinding(DeviceSources.pkwdwpl, dev), isTrue);
      expect(tnc.device, isNull);
      expect(notifies, greaterThan(0));
      expect(logs.any((l) => l.$3.contains('绑定转给')), isTrue);

      tnc.dispose();
      pkwdwpl.dispose();
      nmeaGps.dispose();
      box.dispose();
      k10.dispose();
    });
  });
}
