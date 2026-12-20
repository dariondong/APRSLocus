import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';
import '../../domain/repositories/location_repository.dart'
    show LocationServicePort;

class LocService implements LocationServicePort {
  bool _running = false;
  static const _channel = MethodChannel('com.aprslocus/location');
  static const _eventChannel = EventChannel('com.aprslocus/location_events');
  StreamSubscription? _sub;
  Duration interval = const Duration(seconds: 10);
  String mode = 'gps_network';
  int samplingMs = 1000;
  void Function(
    double lat,
    double lng,
    double? alt,
    double speed,
    double bearing,
    bool lastKnown,
    double accuracyM,
    String source,
    int? satellites,
  )?
  onFix;
  void Function(String status)? onStatus;
  void Function()? onToggleConnect;

  @override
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
    _sub ??= _eventChannel.receiveBroadcastStream().listen(
      (event) {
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
            final altitude = (event['alt'] as num?)?.toDouble();
            onFix?.call(
              lat.toDouble(),
              (event['lng'] as num).toDouble(),
              altitude?.isFinite == true ? altitude : null,
              (event['speed'] as num?)?.toDouble() ?? 0,
              (event['bearing'] as num?)?.toDouble() ?? -1,
              event['lastKnown'] == true,
              (event['accuracy'] as num?)?.toDouble() ?? 0,
              (event['provider'] as String?) ?? '',
              (event['satellites'] as num?)?.toInt(),
            );
          }
        }
      },
      onError: (e) {
        onStatus?.call('定位流异常: $e');
      },
    );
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
      await _channel.invokeMethod('startService', {
        'mode': mode,
        'intervalMs': samplingMs,
      });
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
          final place = [region, city].where((s) => s.isNotEmpty).join(' · ');
          onStatus?.call(place.isEmpty ? '已定位' : '已定位 · $place');
          onFix?.call(lat, lng, null, 0, -1, true, 50000, 'network', null);
          return true;
        } finally {
          client.close(force: true);
        }
      } catch (e) {}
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

  Future<void> updateNotification(
    String text, {
    bool live = false,
    String short = '',
    int countdown = 0,
  }) async {
    final key = '$live|$short|$countdown|$text';
    if (!_notifDirty && key == _lastNotifText) return;
    _lastNotifText = key;
    _notifDirty = false;
    try {
      await _channel.invokeMethod('updateNotification', {
        'text': text,
        'short': short,
        'live': live,
        'countdown': countdown,
      });
    } catch (_) {}
  }

  void setLiveUpdates(bool on) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      _channel.invokeMethod('setLiveUpdates', {'on': on}).catchError((_) {});
    } catch (_) {}
  }

  Future<String> notifDiag({
    String liveText = '',
    bool dartRunning = false,
    String dartStatus = '',
  }) async {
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

  @override
  Future<void> showAlarmNotification(String title, String text) async {
    try {
      await _channel.invokeMethod('showAlarm', {'title': title, 'text': text});
    } catch (_) {}
  }

  Future<void> showSubscriptionNotification(
    String title,
    String text,
    String id,
  ) async {
    try {
      await _channel.invokeMethod('showSubs', {
        'title': title,
        'text': text,
        'id': id,
      });
    } catch (_) {}
  }

  Future<void> showGroupNotification(String title, String text) async {
    try {
      await _channel.invokeMethod('showMessage', {'from': title, 'text': text});
    } catch (_) {}
  }

  @override
  Future<int> getBatteryLevel() async {
    try {
      return await _channel.invokeMethod<int>('getBattery') ?? -1;
    } catch (_) {
      return -1;
    }
  }

  @override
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
