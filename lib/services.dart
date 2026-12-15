import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';

class LocService {
  bool _running = false;
  static const _channel = MethodChannel('com.aprslocus/location');
  static const _eventChannel = EventChannel('com.aprslocus/location_events');
  StreamSubscription? _sub;
  Duration interval = const Duration(seconds: 10);
  String mode = 'gps_network';
  int samplingMs = 1000;
  void Function(double lat, double lng, double alt, double speed, double bearing,
      bool lastKnown, double accuracyM, String source, int? satellites)? onFix;
  void Function(String status)? onStatus;
  void Function()? onToggleConnect;

  bool get running => _running;

  bool _keepAliveMode = false;

  String _lastNotifText = '';

  bool _notifDirty = true;

  Future<bool> startKeepAlive() async {
    if (_keepAliveMode) return true;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      _listenEvents();
      await _channel.invokeMethod('startService', {'mode': 'keepalive'});
      _keepAliveMode = true;
      _notifDirty = true;
      onStatus?.call('模拟位置 · 后台保活已启动');
      return true;
    } catch (e) {
      _sub?.cancel();
      _sub = null;
      onStatus?.call('后台保活启动失败: $e');
      return false;
    }
  }

  bool _pausedForExternal = false;
  bool get pausedForExternal => _pausedForExternal;

  Future<bool> pauseForExternal() async {
    if (!_running) return false;
    try {
      await _channel.invokeMethod('setLocationMode', {'mode': 'keepalive'});
      _pausedForExternal = true;
      return true;
    } catch (e) {
      onStatus?.call('手机定位待机失败: $e');
      return false;
    }
  }

  Future<bool> resumeFromExternal() async {
    if (!_pausedForExternal) return false;
    _pausedForExternal = false;
    if (!_running) return false;
    try {
      await _channel.invokeMethod('setLocationMode', {'mode': mode});
      return true;
    } catch (e) {
      onStatus?.call('恢复手机定位失败: $e');
      return false;
    }
  }

  void debugMarkRunning() {
    _running = true;
  }

  void _listenEvents() {
    _sub ??= _eventChannel.receiveBroadcastStream().listen((event) {
      if (event is Map) {
        final type = event['type'] as String?;
        if (type == 'toggleConnect') {
          onToggleConnect?.call();
          return;
        }
        final status = event['status'] as String?;
        if (status != null) onStatus?.call(status);
        final lat = event['lat'];
        if (lat is num && event['lng'] is num) {
          onFix?.call(
            lat.toDouble(),
            (event['lng'] as num).toDouble(),
            (event['alt'] as num?)?.toDouble() ?? 0,
            (event['speed'] as num?)?.toDouble() ?? 0,
            (event['bearing'] as num?)?.toDouble() ?? -1,
            event['lastKnown'] == true,
            (event['accuracy'] as num?)?.toDouble() ?? 0,
            (event['provider'] as String?) ?? '',
            (event['satellites'] as num?)?.toInt(),
          );
        }
      }
    }, onError: (e) {
      onStatus?.call('定位流异常: $e');
    });
  }

  Future<bool> start() async {
    if (_keepAliveMode) stop();
    if (_running) return true;
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux)) {
      return _startIpLocate();
    }
    try {
      if (kIsWeb) {
        onStatus?.call('Web 平台暂不支持自动定位，请手动输入坐标');
        return false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS) {
        if (!await _channelAvailable()) {
          onStatus?.call('系统定位不可用，改用网络定位…');
          return _startIpLocate();
        }
      }
      var hasPerm = await _checkPerm();
      if (!hasPerm) {
        onStatus?.call('请授予定位权限…');
        await _channel.invokeMethod('requestPermissions').catchError((_) {});
        return false;
      }
      _listenEvents();
      await _channel.invokeMethod('startService',
          {'mode': mode, 'intervalMs': samplingMs});
      _running = true;
      _notifDirty = true;
      onStatus?.call('GPS 定位中…');
      return true;
    } catch (e) {
      _sub?.cancel();
      _sub = null;
      onStatus?.call('定位初始化失败: $e');
      return false;
    }
  }

  Future<void> setMode(String m) async {
    if (m != 'gps' && m != 'gps_network' && m != 'network') return;
    mode = m;
    try {
      await _channel.invokeMethod('setLocationMode', {'mode': m});
    } catch (_) {}
  }

  Future<void> setSampling(int ms) async {
    if (ms <= 0) return;
    samplingMs = ms;
    if (!_running || _keepAliveMode) return;
    try {
      await _channel.invokeMethod('setSampling', {'intervalMs': ms});
    } catch (_) {}
  }

  Future<bool> _startIpLocate() async {
    _running = true;
    onStatus?.call('网络定位中…');
    const apis = [
      'https://ipwho.is/',
      'https://ipapi.co/json/',
      'http://ip-api.com/json/',
    ];
    for (final url in apis) {
      try {
        final client = HttpClient()
          ..connectionTimeout = const Duration(seconds: 6);
        try {
          final req = await client
              .getUrl(Uri.parse(url))
              .timeout(const Duration(seconds: 6));
          req.headers.set(HttpHeaders.userAgentHeader, 'APRSlocus');
          final resp = await req.close().timeout(const Duration(seconds: 8));
          if (resp.statusCode != 200) continue;
          final body = await resp
              .transform(utf8.decoder)
              .join()
              .timeout(const Duration(seconds: 8));
          final d = jsonDecode(body);
          if (d is! Map) continue;
          final lat = (d['latitude'] as num?)?.toDouble();
          final lng = (d['longitude'] as num?)?.toDouble();
          if (lat == null || lng == null) continue;
          final city = (d['city'] as String?) ?? '';
          final region = (d['region'] as String?) ?? '';
          final place =
              [region, city].where((s) => s.isNotEmpty).join(' · ');
          onStatus?.call(place.isEmpty ? '已定位' : '已定位 · $place');
          onFix?.call(lat, lng, 0, 0, -1, true, 50000, 'network', null);
          return true;
        } finally {
          client.close(force: true);
        }
      } catch (e) {
      }
    }
    _running = false;
    onStatus?.call('网络定位失败，请在地图上选点');
    return false;
  }

  Future<bool> _checkPerm() async {
    try {
      return await _channel.invokeMethod<bool>('checkPermissions') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _channelAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('isAvailable') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return true;
    } catch (_) {
      return true;
    }
  }

  void stop() {
    _running = false;
    _keepAliveMode = false;
    _pausedForExternal = false;
    _notifDirty = true;
    _sub?.cancel();
    _sub = null;
    _channel.invokeMethod('stopService').catchError((_) {});
  }

  Future<void> updateNotification(String text,
      {bool live = false, String short = '', int countdown = 0}) async {
    final key = '$live|$short|$countdown|$text';
    if (!_notifDirty && key == _lastNotifText) return;
    _lastNotifText = key;
    _notifDirty = false;
    try {
      await _channel.invokeMethod('updateNotification', {
        'text': text,
        'short': short,
        'live': live,
        'countdown': countdown
      });
    } catch (_) {}
  }

  void setLiveUpdates(bool on) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      _channel.invokeMethod('setLiveUpdates', {'on': on}).catchError((_) {});
    } catch (_) {}
  }

  Future<String> notifDiag(
      {String liveText = '', bool dartRunning = false, String dartStatus = ''}) async {
    try {
      final v = await _channel.invokeMethod<String>('notifDiag', {
        'liveText': liveText,
        'dartRunning': dartRunning,
        'dartStatus': dartStatus,
      });
      return v ?? '';
    } catch (_) {
      return '';
    }
  }

  Future<bool> serviceAlive() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final v = await _channel.invokeMethod<bool>('serviceAlive');
      return v ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> showMessageNotification(String from, String text) async {
    try {
      await _channel.invokeMethod('showMessage', {'from': from, 'text': text});
    } catch (_) {}
  }

  Future<void> showAlarmNotification(String title, String text) async {
    try {
      await _channel.invokeMethod('showAlarm', {'title': title, 'text': text});
    } catch (_) {}
  }

  Future<void> showSubscriptionNotification(
      String title, String text, String id) async {
    try {
      await _channel
          .invokeMethod('showSubs', {'title': title, 'text': text, 'id': id});
    } catch (_) {}
  }

  Future<void> showGroupNotification(String title, String text) async {
    try {
      await _channel.invokeMethod('showMessage', {'from': title, 'text': text});
    } catch (_) {}
  }

  Future<int> getBatteryLevel() async {
    try {
      return await _channel.invokeMethod<int>('getBattery') ?? -1;
    } catch (_) {
      return -1;
    }
  }

  Future<bool?> chargingNow() async {
    try {
      final m = await _channel.invokeMapMethod<String, dynamic>('getPower');
      final v = m?['charging'];
      return v is bool ? v : null;
    } catch (_) {
      return null;
    }
  }
}

class AprsFmt {
  static String lat(double v) {
    final a = v.abs();
    final deg = a.floor();
    final min = (a - deg) * 60;
    final d = deg.toString().padLeft(2, '0');
    final mStr = min.toStringAsFixed(2);
    final m = mStr.padLeft(5, '0');
    return '$d$m${v >= 0 ? 'N' : 'S'}';
  }

  static String lng(double v) {
    final a = v.abs();
    final deg = a.floor();
    final min = (a - deg) * 60;
    final d = deg.toString().padLeft(3, '0');
    final mStr = min.toStringAsFixed(2);
    final m = mStr.padLeft(5, '0');
    return '$d$m${v >= 0 ? 'E' : 'W'}';
  }

  static String blur(String field, int digits) {
    if (digits <= 0) return field;
    final dir = field.substring(field.length - 1);
    final chars = field.substring(0, field.length - 1).split('');
    var left = digits;
    for (var i = chars.length - 1; i >= 0 && left > 0; i--) {
      if (chars[i] == '.') continue;
      chars[i] = ' ';
      left--;
    }
    return '${chars.join()}$dir';
  }

  static String position(
      String call, double latitude, double longitude, String symbol,
      {String? comment, String path = 'APALOC,TCPIP*', int ambiguity = 0}) {
    final body = '!${blur(lat(latitude), ambiguity)}'
        '/${blur(lng(longitude), ambiguity)}$symbol';
    final c = comment?.trim() ?? '';
    return '$call>$path:$body$c';
  }

  static String message(String call, String dest, String text, String id,
      {String path = 'APALOC,TCPIP*'}) {
    return '$call>$path::${dest.padRight(9)}:$text{$id';
  }

  static String messageNoAck(String call, String dest, String text, String id,
      {String path = 'APALOC,TCPIP*'}) {
    return '$call>$path::${dest.padRight(9)}:$text{${id}_';
  }
  static String randId() {
    final r = DateTime.now().millisecondsSinceEpoch;
    return '${r % 10000}'.padLeft(4, '0');
  }
}

class AprsPhg {
  AprsPhg._();

  static const List<int> powerSteps = [0, 1, 4, 9, 16, 25, 36, 49, 64, 81];

  static int heightStepFeet(int code) => 10 * (1 << code);

  static int powerCode(num watts) {
    final w = watts.toDouble();
    if (!w.isFinite || w <= 0) return 0;
    var best = 0;
    for (var i = 0; i < powerSteps.length; i++) {
      if (powerSteps[i] <= w) best = i;
    }
    return best;
  }

  static int heightCode(num feet) {
    final f = feet.toDouble();
    if (!f.isFinite || f <= 0) return 0;
    var best = 0;
    for (var i = 0; i < 10; i++) {
      if (heightStepFeet(i) <= f) best = i;
    }
    return best;
  }

  static int gainCode(num db) {
    final d = db.toDouble();
    if (!d.isFinite || d <= 0) return 0;
    final r = d.round();
    return r > 9 ? 9 : r;
  }

  static int directivityCode(int deg, {bool isOmni = true}) {
    if (isOmni) return 0;
    const table = [0, 45, 90, 135, 180, 225, 270, 315, 360];
    var best = 0;
    var bestDiff = 1 << 30;
    for (var i = 1; i < table.length; i++) {
      final diff = (table[i] - deg).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        best = i;
      }
    }
    return best;
  }

  static String encode({
    required num watts,
    required num heightFeet,
    required num gainDb,
    int directivityDeg = 0,
    bool isOmni = true,
  }) {
    return 'PHG'
        '${powerCode(watts)}'
        '${heightCode(heightFeet)}'
        '${gainCode(gainDb)}'
        '${directivityCode(directivityDeg, isOmni: isOmni)}';
  }

  static int heightStepMeters(int code) =>
      (heightStepFeet(code) * 0.3048).round();

  static ({int watts, int heightM, int gainDb, String dir})? decode(String text) {
    final m = RegExp(r'PHG([0-9])([0-9])([0-9])([0-9])').firstMatch(text);
    if (m == null) return null;
    const dirs = ['360°', 'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final d = int.parse(m.group(4)!);
    return (
      watts: powerStepWatts(int.parse(m.group(1)!)),
      heightM: heightStepMeters(int.parse(m.group(2)!)),
      gainDb: int.parse(m.group(3)!),
      dir: d < dirs.length ? dirs[d] : '?',
    );
  }


  static int powerStepWatts(int code) => powerSteps[code.clamp(0, 9)];
}
