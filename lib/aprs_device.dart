import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

class AprsDeviceInfo {
  final String toCall;
  final String vendor;
  final String model;

  final String cls;

  const AprsDeviceInfo({
    required this.toCall,
    required this.vendor,
    required this.model,
    required this.cls,
  });

  bool get isKnown {
    final v = vendor.toLowerCase();
    final m = model.toLowerCase();
    if (m.isEmpty) return false;
    if (m == 'unknown') return false;
    if (v == 'unknown' && m == 'experimental') return false;
    return true;
  }

  String get displayName {
    final v = vendor.trim();
    final m = model.trim();
    if (v.isEmpty) return m;
    if (m.isEmpty || v.toLowerCase() == m.toLowerCase()) return v;
    return '$v $m';
  }

  String get classKey => cls.isEmpty ? 'other' : cls;
}

class DeviceClassNames {
  static String labelOf(String cls, bool zh) {
    const zhMap = <String, String>{
      'wx': '气象站',
      'tracker': '跟踪器',
      'gadget': '小型设备',
      'rig': '车载电台',
      'ht': '手持电台',
      'app': '手机 App',
      'software': '桌面软件',
      'multiplatform': '多平台软件',
      'daemon': '后台软件',
      'service': '网络服务',
      'network': '网络硬件',
      'digi': '数字中继',
      'igate': '网关',
      'dstar': 'D-Star 电台',
      'satellite': '卫星台站',
      'other': '其它设备',
      'unknown': '未知设备',
    };
    const enMap = <String, String>{
      'wx': 'Weather',
      'tracker': 'Tracker',
      'gadget': 'Gadget',
      'rig': 'Rig',
      'ht': 'HT',
      'app': 'App',
      'software': 'Software',
      'multiplatform': 'Multi-platform',
      'daemon': 'Daemon',
      'service': 'Service',
      'network': 'Network',
      'digi': 'Digipeater',
      'igate': 'iGate',
      'dstar': 'D-Star',
      'satellite': 'Satellite',
      'other': 'Other',
      'unknown': 'Unknown',
    };
    final map = zh ? zhMap : enMap;
    return map[cls] ?? (zh ? '其它设备' : 'Other');
  }
}

class _DeviceEntry {
  final String pattern;
  final String vendor;
  final String model;
  final String cls;
  final RegExp regex;
  final int literalLen;

  _DeviceEntry({
    required this.pattern,
    required this.vendor,
    required this.model,
    required this.cls,
  }) : regex = _compile(pattern),
       literalLen = pattern.replaceAll(RegExp(r'[?*]'), '').length;

  static RegExp _compile(String pat) {
    final up = pat.trim().toUpperCase();
    final sb = StringBuffer('^');
    for (var i = 0; i < up.length; i++) {
      final ch = up[i];
      if (ch == '?') {
        sb.write('.');
      } else if (ch == '*') {
        sb.write('.*');
      } else if (RegExp(r'^[a-zA-Z0-9]$').hasMatch(ch)) {
        sb.write(ch);
      } else {
        sb.write(RegExp.escape(ch));
      }
    }
    sb.write(r'$');
    return RegExp(sb.toString(), caseSensitive: false);
  }
}

class AprsDevice {
  AprsDevice._();

  static final AprsDevice instance = AprsDevice._();

  static const String _assetPath = 'assets/aprs_device/tocalls.json';
  static const String _prefsKey = 'deviceDbJsonV1';
  static const String _prefsUpdatedAt = 'deviceDbUpdatedAtV1';

  static const List<String> _sources = [
    'https://raw.githubusercontent.com/aprsorg/aprs-deviceid/main/tocalls.yaml',
    'https://cdn.jsdelivr.net/gh/aprsorg/aprs-deviceid@main/tocalls.yaml',
  ];

  bool _ready = false;
  bool _loading = false;
  bool get ready => _ready;

  final List<_DeviceEntry> _devices = [];
  final Map<String, AprsDeviceInfo?> _cache = {};
  final List<String> _classKeys = [];

  List<String> get classKeys => List.unmodifiable(_classKeys);

  int _loadedCount = 0;
  int get loadedCount => _loadedCount;

  Future<void> ensureLoaded() async {
    if (_ready || _loading) return;
    _loading = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_prefsKey);
      if (cached != null && cached.isNotEmpty && _parseDbJson(cached)) {
        _ready = true;
      }
    } catch (_) {}
    if (!_ready) {
      try {
        final asset = await rootBundle.loadString(_assetPath);
        _parseDbJson(asset);
        _ready = true;
      } catch (_) {}
    }
    _loading = false;
    if (_ready) _notifyReady();
    unawaited(refreshFromNetwork());
  }

  Future<void> refreshFromNetwork() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final last = prefs.getInt(_prefsUpdatedAt) ?? 0;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      if (nowMs - last < 12 * 3600 * 1000) return;
      for (final url in _sources) {
        final yaml = await _httpGet(url);
        if (yaml == null || yaml.isEmpty) continue;
        final json = _convertYamlToJson(yaml);
        if (json == null) continue;
        if (_parseDbJson(json)) {
          _ready = true;
          await prefs.setString(_prefsKey, json);
          await prefs.setInt(_prefsUpdatedAt, nowMs);
          _notifyReady();
          return;
        }
      }
    } catch (_) {}
  }

  bool _parseDbJson(String json) {
    try {
      final map = jsonDecode(json);
      if (map is! Map) return false;
      if ((map['schema'] as num?)?.toInt() != 1) return false;
      final list = map['devices'];
      if (list is! List) return false;
      final devices = <_DeviceEntry>[];
      final classSet = <String>{};
      final seen = <String>{};
      for (final d in list) {
        if (d is! Map) continue;
        final pat = (d['p'] as String? ?? '').trim().toUpperCase();
        if (pat.isEmpty) continue;
        final vendor = (d['v'] as String? ?? '').trim();
        final model = (d['m'] as String? ?? '').trim();
        final cls = (d['c'] as String? ?? '').trim();
        if (model.isEmpty) continue;
        if (model.toLowerCase() == 'unknown' && cls.isEmpty) continue;
        final key = '$pat|$model';
        if (seen.contains(key)) continue;
        seen.add(key);
        final entry = _DeviceEntry(
          pattern: pat,
          vendor: vendor,
          model: model,
          cls: cls,
        );
        devices.add(entry);
        if (cls.isNotEmpty) classSet.add(cls);
      }
      _devices
        ..clear()
        ..addAll(devices);
      _classKeys
        ..clear()
        ..addAll(classSet)
        ..add('other');
      _cache.clear();
      _appendBuiltins();
      _loadedCount = _devices.length;
      return devices.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static const List<(String, String, String, String)> _builtinEntries = [
    ('APALOC', 'APRSlocus', 'APRSlocus', 'multiplatform'),
    ('APRSLOCUS', 'APRSlocus', 'APRSlocus', 'multiplatform'),
    ('APOLOCUS', 'APRSlocus', 'APRSlocus', 'multiplatform'),
  ];

  void _appendBuiltins() {
    final seen = _devices.map((e) => '${e.pattern}|${e.model}').toSet();
    for (final (pat, vendor, model, cls) in _builtinEntries) {
      if (!seen.add('$pat|$model')) continue;
      _devices.add(
        _DeviceEntry(pattern: pat, vendor: vendor, model: model, cls: cls),
      );
      if (cls.isNotEmpty && !_classKeys.contains(cls)) {
        _classKeys.remove('other');
        _classKeys.add(cls);
        _classKeys.add('other');
      }
    }
  }

  AprsDeviceInfo? lookup(String? toCall) {
    if (toCall == null) return null;
    final key = toCall.trim().toUpperCase();
    if (key.isEmpty || key == 'APRS' || key == 'BEACON') return null;
    if (_cache.containsKey(key)) return _cache[key];
    AprsDeviceInfo? best;
    var bestScore = -1;
    for (final e in _devices) {
      if (!e.regex.hasMatch(key)) continue;
      var score = e.literalLen;
      if (e.pattern.indexOf('?') < 0 && e.pattern.indexOf('*') < 0) {
        score += 1000;
      }
      if (score > bestScore) {
        bestScore = score;
        best = AprsDeviceInfo(
          toCall: key,
          vendor: e.vendor,
          model: e.model,
          cls: e.cls,
        );
      }
    }
    _cache[key] = best;
    return best;
  }

  void Function()? onReady;

  void _notifyReady() {
    onReady?.call();
  }

  static Future<String?> _httpGet(String url) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
      try {
        final req = await client.getUrl(Uri.parse(url));
        req.headers.set(HttpHeaders.userAgentHeader, 'APRSlocus');
        final resp = await req.close();
        if (resp.statusCode == 200) {
          final body = await resp.transform(utf8.decoder).join();
          return body;
        }
      } finally {
        client.close(force: true);
      }
    } catch (_) {}
    return null;
  }

  static String? _convertYamlToJson(String yaml) {
    final lines = yaml.split('\n');
    final classes = <String, String>{};
    final devices = <Map<String, String>>[];
    var section = '';
    Map<String, String>? cur;
    const itemRe = r'^\s*-\s+([a-zA-Z0-9_]+):\s*(.*)$';
    const kvRe = r'^(\s*)([a-zA-Z0-9_]+):\s*(.*)$';

    String unq(String s) {
      var v = s.trim();
      if (v.length >= 2 &&
          ((v.startsWith('"') && v.endsWith('"')) ||
              (v.startsWith("'") && v.endsWith("'")))) {
        v = v.substring(1, v.length - 1).trim();
      }
      final hash = v.indexOf(' #');
      if (hash >= 0) v = v.substring(0, hash).trim();
      return v;
    }

    for (final rawLine in lines) {
      final line = rawLine;
      final t = line.trim();
      if (t.isEmpty || t.startsWith('#')) continue;
      if (!line.startsWith(' ') && t.endsWith(':') && !t.startsWith('-')) {
        section = t.substring(0, t.length - 1).trim();
        cur = null;
        continue;
      }
      if (section == 'mice' || section == 'micelegacy') continue;
      final im = RegExp(itemRe).firstMatch(line);
      if (im != null) {
        final key = im.group(1)!;
        final val = unq(im.group(2) ?? '');
        if (section == 'tocalls' && key == 'tocall') {
          cur = <String, String>{'tocall': val};
          devices.add(cur);
        } else if (section == 'classes' && key == 'class') {
          cur = <String, String>{'class': val};
        }
        continue;
      }
      final km = RegExp(kvRe).firstMatch(line);
      if (km != null) {
        final indent = km.group(1)!.length;
        final key = km.group(2)!;
        final val = unq(km.group(3) ?? '');
        if (indent <= 0) {
          section = '';
          cur = null;
          continue;
        }
        if (cur == null) continue;
        if (section == 'tocalls') {
          if ((key == 'vendor' || key == 'model' || key == 'class') &&
              val.isNotEmpty) {
            cur[key] = val;
          }
        } else if (section == 'classes' && cur.containsKey('class')) {
          if (key == 'shown' && val.isNotEmpty) {
            final c = cur['class']!;
            if (!classes.containsKey(c)) classes[c] = val;
          }
        }
      }
    }

    final out = <Map<String, String>>[];
    for (final d in devices) {
      final pat = (d['tocall'] ?? '').trim();
      if (pat.isEmpty) continue;
      final vendor = (d['vendor'] ?? '').trim();
      final model = (d['model'] ?? '').trim();
      final cls = (d['class'] ?? '').trim();
      if (model.isEmpty) continue;
      out.add({'p': pat, 'v': vendor, 'm': model, 'c': cls});
    }

    if (out.isEmpty) return null;
    final result = {
      'schema': 1,
      'classes': classes,
      'devices': out,
    };
    return jsonEncode(result);
  }
}
