library;

import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'net/http_send.dart';


class TransLang {
  final String code;
  final String label;

  const TransLang(this.code, this.label);

  static const List<TransLang> all = [
    TransLang('auto', 'Auto'),
    TransLang('zh', '简体中文'),
    TransLang('zh-TW', '繁體中文'),
    TransLang('en', 'English'),
    TransLang('ja', '日本語'),
    TransLang('ko', '한국어'),
    TransLang('es', 'Español'),
    TransLang('fr', 'Français'),
    TransLang('de', 'Deutsch'),
    TransLang('ru', 'Русский'),
    TransLang('pt', 'Português'),
    TransLang('it', 'Italiano'),
    TransLang('id', 'Bahasa Indonesia'),
    TransLang('th', 'ไทย'),
    TransLang('vi', 'Tiếng Việt'),
    TransLang('ar', 'العربية'),
  ];

  static TransLang? byCode(String code) =>
      all.where((l) => l.code == code).firstOrNull;

  static bool isRtl(String code) => code == 'ar';

  static String labelOf(String code) => byCode(code)?.label ?? code;

  static String englishName(String code) => switch (code) {
        'zh' => 'Simplified Chinese',
        'zh-TW' => 'Traditional Chinese',
        'en' => 'English',
        'ja' => 'Japanese',
        'ko' => 'Korean',
        'es' => 'Spanish',
        'fr' => 'French',
        'de' => 'German',
        'ru' => 'Russian',
        'pt' => 'Portuguese',
        'it' => 'Italian',
        'id' => 'Indonesian',
        'th' => 'Thai',
        'vi' => 'Vietnamese',
        'ar' => 'Arabic',
        _ => code,
      };

  static String toGoogle(String code) => switch (code) {
        'zh' => 'zh-CN',
        'zh-TW' => 'zh-TW',
        _ => code,
      };

  static String toMyMemory(String code) => switch (code) {
        'zh' => 'zh-CN',
        'zh-TW' => 'zh-TW',
        _ => toGoogle(code),
      };

  static String toLibre(String code) => switch (code) {
        'zh' => 'zh',
        'zh-TW' => 'zt',
        _ => code,
      };

  static String toBaidu(String code) => switch (code) {
        'zh' => 'zh',
        'zh-TW' => 'cht',
        'en' => 'en',
        'ja' => 'jp',
        'ko' => 'kor',
        'es' => 'spa',
        'fr' => 'fra',
        'de' => 'de',
        'ru' => 'ru',
        'pt' => 'pt',
        'it' => 'it',
        'id' => 'id',
        'th' => 'th',
        'vi' => 'vie',
        'ar' => 'ara',
        _ => 'auto',
      };

  static const String peer = '@peer';

  static String fromUiLocale(String uiLocale) => switch (uiLocale) {
        'zh' => 'zh',
        'zh_TW' => 'zh-TW',
        'en' => 'en',
        'ja' => 'ja',
        'id' => 'id',
        'es' => 'es',
        _ => 'en',
      };

  static String defaultTargetFor(String uiLocale) => switch (uiLocale) {
        'zh' => 'en',
        'zh_TW' => 'en',
        'en' => 'zh',
        'ja' => 'zh',
        'id' => 'zh',
        'es' => 'zh',
        _ => 'en',
      };
}


class TransProvider {
  TransProvider._();

  static const String auto = 'auto';

  static const String googlePublic = 'googlePublic';

  static const String mymemory = 'mymemory';

  static const String libre = 'libre';

  static const String google = 'google';

  static const String indexTranslate = 'indexTranslate';

  static const String baidu = 'baidu';

  static const String custom = 'custom';

  static const List<String> autoChain = [
    indexTranslate,
    googlePublic,
    mymemory,
    libre,
  ];

  static const String defaultBiliUrl =
      'https://index-translate.bilibili.com/v1/chat/completions';
  static const String defaultBiliModel = 'Index-Translate-35B-A3B';
}

class TranslateConfig {
  String provider;

  String targetLang;

  String googleApiKey;
  String baiduAppId;
  String baiduKey;

  String libreUrl;

  String libreApiKey;

  String biliUrl;

  String biliModel;

  String customUrl;
  String customMethod;
  String customHeaders;
  String customBody;
  String customResultPath;
  String customDetectPath;
  bool customPlainText;

  TranslateConfig({
    this.provider = TransProvider.auto,
    this.targetLang = 'zh',
    this.googleApiKey = '',
    this.baiduAppId = '',
    this.baiduKey = '',
    this.libreUrl = 'https://libretranslate.com',
    this.libreApiKey = '',
    this.biliUrl = TransProvider.defaultBiliUrl,
    this.biliModel = TransProvider.defaultBiliModel,
    this.customUrl = '',
    this.customMethod = 'POST',
    this.customHeaders = '{"Content-Type": "application/json"}',
    this.customBody = '{"q": "{text}", "source": "{from}", "target": "{to}"}',
    this.customResultPath = '',
    this.customDetectPath = '',
    this.customPlainText = false,
  });

  Map<String, dynamic> toJson() => {
        'provider': provider,
        'targetLang': targetLang,
        'googleApiKey': googleApiKey,
        'baiduAppId': baiduAppId,
        'baiduKey': baiduKey,
        'libreUrl': libreUrl,
        'libreApiKey': libreApiKey,
        'biliUrl': biliUrl,
        'biliModel': biliModel,
        'customUrl': customUrl,
        'customMethod': customMethod,
        'customHeaders': customHeaders,
        'customBody': customBody,
        'customResultPath': customResultPath,
        'customDetectPath': customDetectPath,
        'customPlainText': customPlainText,
      };

  static TranslateConfig fromJson(Object? j) {
    final c = TranslateConfig();
    if (j is! Map) return c;
    String s(String k, String fb) => j[k]?.toString() ?? fb;
    return TranslateConfig(
      provider: s('provider', c.provider),
      targetLang: s('targetLang', c.targetLang),
      googleApiKey: s('googleApiKey', c.googleApiKey),
      baiduAppId: s('baiduAppId', c.baiduAppId),
      baiduKey: s('baiduKey', c.baiduKey),
      libreUrl: s('libreUrl', c.libreUrl),
      libreApiKey: s('libreApiKey', c.libreApiKey),
      biliUrl: s('biliUrl', c.biliUrl),
      biliModel: s('biliModel', c.biliModel),
      customUrl: s('customUrl', c.customUrl),
      customMethod: s('customMethod', c.customMethod),
      customHeaders: s('customHeaders', c.customHeaders),
      customBody: s('customBody', c.customBody),
      customResultPath: s('customResultPath', c.customResultPath),
      customDetectPath: s('customDetectPath', c.customDetectPath),
      customPlainText: j['customPlainText'] == true,
    );
  }

  bool get ready => switch (provider) {
        TransProvider.auto => true,
        TransProvider.googlePublic => true,
        TransProvider.mymemory => true,
        TransProvider.libre => libreUrl.trim().isNotEmpty,
        TransProvider.indexTranslate => biliUrl.trim().isNotEmpty,
        TransProvider.google => googleApiKey.trim().isNotEmpty,
        TransProvider.baidu =>
          baiduAppId.trim().isNotEmpty && baiduKey.trim().isNotEmpty,
        TransProvider.custom => customUrl.trim().isNotEmpty,
        _ => false,
      };

  String get missingField => switch (provider) {
        TransProvider.auto => '',
        TransProvider.googlePublic => '',
        TransProvider.mymemory => '',
        TransProvider.libre => 'libreUrl',
        TransProvider.indexTranslate => 'biliUrl',
        TransProvider.google => 'googleApiKey',
        TransProvider.baidu =>
          baiduAppId.trim().isEmpty ? 'baiduAppId' : 'baiduKey',
        TransProvider.custom => 'customUrl',
        _ => 'provider',
      };
}


class ConvTranslatePref {
  String targetLang;

  String peerLang;

  bool auto;

  bool contrast;

  bool translateOutgoing;

  ConvTranslatePref({
    required this.targetLang,
    this.peerLang = '',
    this.auto = false,
    this.contrast = true,
    this.translateOutgoing = false,
  });

  Map<String, dynamic> toJson() => {
        'targetLang': targetLang,
        'peerLang': peerLang,
        'auto': auto,
        'contrast': contrast,
        'translateOutgoing': translateOutgoing,
      };

  static ConvTranslatePref fromJson(Object? j, String fallbackLang) {
    if (j is! Map) return ConvTranslatePref(targetLang: fallbackLang);
    return ConvTranslatePref(
      targetLang: j['targetLang']?.toString() ?? fallbackLang,
      peerLang: j['peerLang']?.toString() ?? '',
      auto: j['auto'] == true,
      contrast: j['contrast'] != false,
      translateOutgoing: j['translateOutgoing'] == true,
    );
  }
}

class TransDirection {
  static String targetForIncoming(ConvTranslatePref p, String fallback) =>
      p.targetLang.isNotEmpty ? p.targetLang : fallback;

  static String targetForOutgoing(ConvTranslatePref p, String fallback) =>
      p.peerLang.isNotEmpty ? p.peerLang : fallback;

  static bool worthAuto(ConvTranslatePref p) =>
      p.targetLang.isNotEmpty && p.targetLang != 'auto';

  static bool canTranslateOutgoing(ConvTranslatePref p) =>
      p.peerLang.isNotEmpty && p.peerLang != p.targetLang;

  static bool exceedsLimit(String text, int limit) =>
      limit > 0 && text.trim().length > limit;
}


class TransSanity {
  TransSanity._();

  static String _norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[\s\p{P}\p{S}]', unicode: true), '');

  static bool isEcho(String src, String out) {
    final a = _norm(src);
    final b = _norm(out);
    if (a.isEmpty || b.isEmpty) return false;
    return a == b;
  }

  static final RegExp _callsign =
      RegExp(r'^[A-Za-z]{1,2}[0-9][A-Za-z]{1,4}(-[0-9]{1,2})?$');

  static bool looksLikeCallsign(String s) =>
      _callsign.hasMatch(s.trim());

  static bool needsTranslation(String text) {
    final t = text.trim();
    if (t.isEmpty) return false;
    if (looksLikeCallsign(t)) return false;
    return RegExp(r'[\p{L}]', unicode: true).hasMatch(t);
  }

  static bool needsNonLatin(String lang) =>
      const {'zh', 'zh-TW', 'ja', 'ko', 'th', 'ar', 'ru'}.contains(lang);

  static bool looksUntranslated(String src, String out, String target) {
    if (out.trim().isEmpty) return true;
    if (isEcho(src, out)) return true;
    if (needsNonLatin(target) &&
        !RegExp(r'[^\x00-\x7F]').hasMatch(out) &&
        RegExp(r'[A-Za-z]').hasMatch(out) &&
        !looksLikeCallsign(src)) {
      return true;
    }
    return false;
  }
}

class TranslateResult {
  final String text;

  final String? detected;

  final bool skipped;

  final bool sameAsSource;

  const TranslateResult(
    this.text, {
    this.detected,
    this.skipped = false,
    this.sameAsSource = false,
  });
}

class TranslateException implements Exception {
  final String message;
  TranslateException(this.message);
  @override
  String toString() => message;
}

class TranslateService {
  TranslateService._();
  static final TranslateService instance = TranslateService._();

  static const _kConfig = 'translateConfigJson';
  static const kCachePrefKey = 'translateCacheJson';
  static const _kCache = kCachePrefKey;
  static const _kPrefPrefix = 'transPref_';

  final TranslateConfig config = TranslateConfig();

  final Map<String, String> _cache = {};
  static const int _maxCache = 800;

  final Map<String, ConvTranslatePref> _prefs = {};

  bool loaded = false;

  String uiLocale = 'zh';

  void setUiLocale(String locale) {
    if (locale.isEmpty || locale == uiLocale) return;
    uiLocale = locale;
  }

  String get defaultTarget => TransLang.fromUiLocale(uiLocale);

  int requestCount = 0;
  int failureCount = 0;

  Future<void> load() async {
    if (loaded) return;
    loaded = true;
    try {
      final p = await SharedPreferences.getInstance();
      final c = p.getString(_kConfig);
      if (c != null && c.isNotEmpty) {
        _copy(TranslateConfig.fromJson(jsonDecode(c)), config);
      }
      final cache = p.getString(_kCache);
      if (cache != null && cache.isNotEmpty) {
        final m = jsonDecode(cache);
        if (m is Map) {
          m.forEach((k, v) => _cache['$k'] = '$v');
        }
      }
      for (final key in p.getKeys()) {
        if (!key.startsWith(_kPrefPrefix)) continue;
        final raw = p.getString(key);
        if (raw == null || raw.isEmpty) continue;
        try {
          _prefs[key.substring(_kPrefPrefix.length)] = ConvTranslatePref.fromJson(
            jsonDecode(raw),
            defaultTarget,
          );
        } catch (_) {}
      }
    } catch (_) {}
  }

  void resetToDefaults() {
    _cache.clear();
    _prefs.clear();
    _libreLangs.clear();
    requestCount = 0;
    failureCount = 0;
    lastProviderUsed = '';
    loaded = false;
    uiLocale = 'zh';
    _copy(TranslateConfig(), config);
  }

  static void _copy(TranslateConfig from, TranslateConfig to) {
    to
      ..provider = from.provider
      ..targetLang = from.targetLang
      ..googleApiKey = from.googleApiKey
      ..baiduAppId = from.baiduAppId
      ..baiduKey = from.baiduKey
      ..libreUrl = from.libreUrl
      ..libreApiKey = from.libreApiKey
      ..biliUrl = from.biliUrl
      ..biliModel = from.biliModel
      ..customUrl = from.customUrl
      ..customMethod = from.customMethod
      ..customHeaders = from.customHeaders
      ..customBody = from.customBody
      ..customResultPath = from.customResultPath
      ..customDetectPath = from.customDetectPath
      ..customPlainText = from.customPlainText;
  }

  Future<void> saveConfig() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kConfig, jsonEncode(config.toJson()));
    } catch (_) {}
  }


  ConvTranslatePref prefFor(String convKey) => _prefs.putIfAbsent(
        convKey,
        () => ConvTranslatePref(targetLang: defaultTarget),
      );

  Future<void> savePref(String convKey) async {
    try {
      final p = await SharedPreferences.getInstance();
      final v = _prefs[convKey];
      if (v == null) return;
      await p.setString('$_kPrefPrefix$convKey', jsonEncode(v.toJson()));
    } catch (_) {}
  }


  String _cacheKey(String text, String from, String to) =>
      '${config.provider}|$from|$to|$text';

  String? cached(String text, String from, String to) =>
      _cache[_cacheKey(text, from, to)];

  Future<TranslateResult> translate(
    String text, {
    String from = 'auto',
    String? to,
  }) async {
    final target = to ?? config.targetLang;
    final src = text.trim();
    if (src.isEmpty) return const TranslateResult('');
    if (!TransSanity.needsTranslation(src)) {
      return TranslateResult(src, skipped: true, detected: from == 'auto' ? null : from);
    }
    if (!config.ready) {
      throw TranslateException('not-configured:${config.missingField}');
    }
    final cacheKey = _cacheKey(src, from, target);
    final hit = _cache[cacheKey];
    if (hit != null) {
      return TranslateResult(
        hit,
        sameAsSource: TransSanity.looksUntranslated(src, hit, target),
      );
    }

    requestCount++;
    try {
      final r = config.provider == TransProvider.auto
          ? await _viaAutoChain(src, from, target)
          : await _viaOne(config.provider, src, from, target);
      final out = r.text.trim();
      _cache[cacheKey] = out;
      unawaited(_persistCache());
      return TranslateResult(
        out,
        detected: r.detected,
        sameAsSource:
            TransSanity.looksUntranslated(src, out, target),
      );
    } catch (e) {
      failureCount++;
      rethrow;
    }
  }

  Future<TranslateResult> _viaAutoChain(
      String text, String from, String to) async {
    final tried = <String>[];
    for (final p in TransProvider.autoChain) {
      if (p == TransProvider.libre && config.libreUrl.trim().isEmpty) continue;
      try {
        final r = await _viaOne(p, text, from, to);
        lastProviderUsed = p;
        return r;
      } catch (e) {
        tried.add('$p:${_short(e)}');
      }
    }
    lastProviderUsed = '';
    throw TranslateException('auto-all-failed:${tried.join(', ')}');
  }

  String lastProviderUsed = '';

  static String _short(Object e) {
    final s = '$e'.replaceAll('TranslateException: ', '');
    return s.length > 60 ? '${s.substring(0, 60)}…' : s;
  }

  Future<TranslateResult> _viaOne(
      String provider, String text, String from, String to) async {
    final TranslateResult r;
    try {
      r = switch (provider) {
        TransProvider.googlePublic => await _googlePublic(text, from, to),
        TransProvider.mymemory => await _mymemoryOnly(text, from, to),
        TransProvider.libre => await _libre(text, from, to),
        TransProvider.indexTranslate =>
          await _indexTranslate(text, from, to),
        TransProvider.google => await _google(text, from, to),
        TransProvider.baidu => await _baidu(text, from, to),
        TransProvider.custom => await _custom(text, from, to),
        _ => throw TranslateException('unknown-provider:$provider'),
      };
    } on TranslateException catch (e) {
      final msg = e.message;
      final http4xx = msg.startsWith('400') || msg.startsWith('404');
      final mentionsLang = msg.contains('Invalid Value') ||
          msg.contains('invalid target') ||
          msg.toLowerCase().contains('language') ||
          msg.toLowerCase().contains('unsupported');
      if (http4xx && mentionsLang) {
        throw TranslateException('lang-unsupported:$provider:$to');
      }
      rethrow;
    }
    lastProviderUsed = provider;
    return r;
  }

  Future<String> translateText(String text, {String from = 'auto', String? to}) async =>
      (await translate(text, from: from, to: to)).text;

  Future<void> _persistCache() async {
    try {
      if (_cache.length > _maxCache) {
        final keys = _cache.keys.take(_cache.length - _maxCache).toList();
        for (final k in keys) {
          _cache.remove(k);
        }
      }
      final p = await SharedPreferences.getInstance();
      await p.setString(_kCache, jsonEncode(_cache));
    } catch (_) {}
  }

  void clearCache() {
    _cache.clear();
    unawaited(() async {
      try {
        final p = await SharedPreferences.getInstance();
        await p.remove(_kCache);
      } catch (_) {}
    }());
  }


  Future<TranslateResult> _mymemoryOnly(
      String text, String from, String to) async {
    if (from == 'auto') {
      throw TranslateException('mymemory-needs-source');
    }
    return _myMemory(text, from, to);
  }

  Future<TranslateResult> _googlePublic(
      String text, String from, String to) async {
    final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
      'client': 'gtx',
      'sl': from == 'auto' ? 'auto' : TransLang.toGoogle(from),
      'tl': TransLang.toGoogle(to),
      'dt': 't',
      'q': text,
    });
    final resp = await _send('GET', uri);
    Object? root;
    try {
      root = jsonDecode(resp);
    } catch (e) {
      throw TranslateException('free-bad-json:$e');
    }
    if (root is! List || root.isEmpty) {
      throw TranslateException('free-bad-shape:${_trunc(resp)}');
    }
    final segs = root[0];
    if (segs is! List || segs.isEmpty) {
      throw TranslateException('free-empty:${_trunc(resp)}');
    }
    final sb = StringBuffer();
    for (final seg in segs) {
      if (seg is List && seg.isNotEmpty && seg[0] != null) {
        sb.write('${seg[0]}');
      }
    }
    final out = sb.toString();
    if (out.trim().isEmpty) {
      throw TranslateException('free-empty:${_trunc(resp)}');
    }
    final det = root.length > 2 ? root[2]?.toString() : null;
    return TranslateResult(out, detected: _googleToShort(det));
  }

  Future<TranslateResult> _myMemory(
      String text, String from, String to) async {
    final uri = Uri.https('api.mymemory.translated.net', '/get', {
      'q': text,
      'langpair': '${TransLang.toMyMemory(from)}|${TransLang.toMyMemory(to)}',
    });
    final resp = await _send('GET', uri);
    final map = _decodeJson(resp);
    final data = map['responseData'];
    if (data is Map && data['translatedText'] != null) {
      final t = '${data['translatedText']}';
      if (t.trim().isNotEmpty) {
        return TranslateResult(t, detected: from);
      }
    }
    throw TranslateException('mymemory-empty:${_trunc(resp)}');
  }

  Future<TranslateResult> _libre(String text, String from, String to) async {
    final base = config.libreUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (base.isEmpty) throw TranslateException('libre-url-empty');
    final key = config.libreApiKey.trim();
    final target = TransLang.toLibre(to);

    final langs = await _libreLanguages(base);
    if (langs != null && langs.isNotEmpty && !langs.contains(target)) {
      throw TranslateException('libre-unsupported-lang:$target');
    }

    final body = <String, dynamic>{
      'q': text,
      'source': from == 'auto' ? 'auto' : TransLang.toLibre(from),
      'target': target,
      'format': 'text',
    };
    if (key.isNotEmpty) body['api_key'] = key;

    final resp = await _send(
      'POST',
      Uri.parse('$base/translate'),
      headers: const {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode(body),
    );
    final map = _decodeJson(resp);
    final t = map['translatedText'];
    if (t == null) {
      final err = map['error'] ?? map['message'] ?? _trunc(resp);
      throw TranslateException('libre-error:$err');
    }
    final det = map['detectedLanguage'] ?? map['detected_language'];
    final detected = det is Map ? det['language']?.toString() : det?.toString();
    return TranslateResult('$t',
        detected: detected == null ? null : _libreToShort(detected));
  }

  final Map<String, Set<String>> _libreLangs = {};

  Future<Set<String>?> _libreLanguages(String base) async {
    final cached = _libreLangs[base];
    if (cached != null) return cached;
    try {
      final resp = await _send('GET', Uri.parse('$base/languages'));
      final list = jsonDecode(resp);
      if (list is List) {
        final set = <String>{};
        for (final it in list) {
          if (it is Map && it['code'] != null) set.add('${it['code']}');
        }
        if (set.isNotEmpty) {
          _libreLangs[base] = set;
          return set;
        }
      }
    } catch (_) {
    }
    return null;
  }

  static String? _libreToShort(String code) {
    for (final l in TransLang.all) {
      if (l.code == 'auto') continue;
      if (TransLang.toLibre(l.code) == code) return l.code;
    }
    return TransLang.byCode(code) != null ? code : null;
  }

  Future<TranslateResult> _google(String text, String from, String to) async {
    final uri = Uri.parse(
      'https://translation.googleapis.com/language/translate/v2'
      '?key=${Uri.encodeQueryComponent(config.googleApiKey.trim())}',
    );
    final body = <String, dynamic>{
      'q': text,
      'target': TransLang.toGoogle(to),
      'format': 'text',
    };
    if (from != 'auto') body['source'] = TransLang.toGoogle(from);
    final resp = await _send(
      'POST',
      uri,
      headers: const {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode(body),
    );
    final map = _decodeJson(resp);
    final list = _dig(map, 'data.translations');
    if (list is List && list.isNotEmpty) {
      final first = list.first as Map;
      final t = first['translatedText'];
      if (t != null) {
        final det = first['detectedSourceLanguage']?.toString();
        return TranslateResult(
          _unescapeHtml('$t'),
          detected: _googleToShort(det),
        );
      }
    }
    throw TranslateException(_fail('google', resp));
  }

  Future<TranslateResult> _baidu(String text, String from, String to) async {
    final appid = config.baiduAppId.trim();
    final key = config.baiduKey.trim();
    final salt = DateTime.now().millisecondsSinceEpoch.toString();
    final sign = md5Hex('$appid$text$salt$key');
    final params = {
      'q': text,
      'from': from == 'auto' ? 'auto' : TransLang.toBaidu(from),
      'to': TransLang.toBaidu(to),
      'appid': appid,
      'salt': salt,
      'sign': sign,
    };
    final resp = await _send(
      'POST',
      Uri.parse('https://fanyi-api.baidu.com/api/trans/vip/translate'),
      headers: const {
        'Content-Type': 'application/x-www-form-urlencoded; charset=utf-8',
      },
      body: params.entries
          .map((e) => '${Uri.encodeQueryComponent(e.key)}='
              '${Uri.encodeQueryComponent(e.value)}')
          .join('&'),
    );
    final map = _decodeJson(resp);
    if (map['error_code'] != null) {
      final code = '${map['error_code']}';
      if (code == '58001') {
        throw TranslateException(
          'lang-unsupported:baidu:'
          '${TransLang.toBaidu(from)}->${TransLang.toBaidu(to)}',
        );
      }
      throw TranslateException(
        'baidu $code: ${_baiduErrorText(code)}'
        '${map['error_msg'] == null ? '' : ' (${map['error_msg']})'}',
      );
    }
    final list = _dig(map, 'trans_result');
    if (list is List && list.isNotEmpty) {
      final d = (list.first as Map)['dst'];
      if (d != null) {
        return TranslateResult('$d', detected: _baiduToShort(map['from']?.toString()));
      }
    }
    throw TranslateException(_fail('baidu', resp));
  }

  Future<TranslateResult> _indexTranslate(
      String text, String from, String to) async {
    final url = config.biliUrl.trim();
    if (url.isEmpty) throw TranslateException('bili-url-empty');
    final model = config.biliModel.trim().isEmpty
        ? TransProvider.defaultBiliModel
        : config.biliModel.trim();
    final target = TransLang.englishName(to);
    final src = from == 'auto' ? '' : '${TransLang.englishName(from)} ';
    final prompt = 'Translate the following ${src}text into $target. '
        'Output only the translation, with no notes.\n\n$text';
    final body = <String, dynamic>{
      'model': model,
      'enable_thinking': false,
      'messages': [
        {'role': 'user', 'content': prompt},
      ],
    };
    final resp = await _send(
      'POST',
      Uri.parse(url),
      headers: const {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode(body),
      timeout: config.provider == TransProvider.auto
          ? const Duration(seconds: 12)
          : const Duration(seconds: 40),
    );
    final map = _decodeJson(resp);
    final content = _dig(map, 'choices.0.message.content');
    final out = content is String ? content.trim() : '';
    if (out.isEmpty) {
      final err = map['error'] ?? map['message'];
      throw TranslateException('index-translate-empty:${err ?? _trunc(resp)}');
    }
    return TranslateResult(out);
  }

  Future<TranslateResult> _custom(String text, String from, String to) async {
    final url = config.customUrl.trim();
    if (url.isEmpty) throw TranslateException('custom-url-empty');
    String subst(String tpl) => tpl
        .replaceAll('{text}', text)
        .replaceAll('{from}', from == 'auto' ? TransLang.toBaidu(from) : from)
        .replaceAll('{to}', to);
    final target = Uri.parse(subst(url));
    final method = config.customMethod.trim().toUpperCase();
    Map<String, String> headers = {};
    final rawHeaders = config.customHeaders.trim();
    if (rawHeaders.isNotEmpty) {
      try {
        final m = jsonDecode(rawHeaders);
        if (m is Map) {
          m.forEach((k, v) => headers['$k'] = '$v');
        }
      } catch (e) {
        throw TranslateException('custom-headers-invalid: $e');
      }
    }
    final body = method == 'GET' ? null : subst(config.customBody);
    final resp = await _send(method, target, headers: headers, body: body);
    if (config.customPlainText || config.customResultPath.trim().isEmpty) {
      return TranslateResult(resp);
    }
    final decoded = _decodeJson(resp);
    final v = _dig(decoded, config.customResultPath.trim());
    if (v == null) {
      throw TranslateException(
        'custom-path-miss:${config.customResultPath} in ${_trunc(resp)}',
      );
    }
    String? det;
    final p = config.customDetectPath.trim();
    if (p.isNotEmpty) {
      det = _dig(decoded, p)?.toString();
    }
    return TranslateResult(v is String ? v : jsonEncode(v), detected: det);
  }


  Future<String> _send(
    String method,
    Uri uri, {
    Map<String, String>? headers,
    String? body,
    Duration? timeout,
  }) async {
    try {
      return await httpSend(method, uri,
          headers: headers,
          body: body,
          timeout: timeout ?? const Duration(seconds: 20));
    } on HttpStatusError catch (e) {
      throw TranslateException('${e.status} ${_trunc(e.body)}');
    } on TimeoutException {
      throw TranslateException('timeout');
    } on TranslateException {
      rethrow;
    } catch (e) {
      throw TranslateException('$e');
    }
  }

  static String _trunc(String s) =>
      s.length <= 200 ? s : '${s.substring(0, 200)}…';

  String _fail(String provider, String resp) =>
      '$provider empty response: ${_trunc(resp)}';

  static Map<String, dynamic> _decodeJson(String s) {
    Object? d;
    try {
      d = jsonDecode(s);
    } catch (e) {
      throw TranslateException('invalid-json: $e');
    }
    if (d is Map<String, dynamic>) return d;
    if (d is Map) return d.map((k, v) => MapEntry('$k', v));
    throw TranslateException('invalid-json-shape:${_trunc(s)}');
  }

  static Object? _dig(Object? root, String path) {
    Object? cur = root;
    for (final seg in path.split('.')) {
      if (seg.isEmpty) continue;
      if (cur is Map) {
        cur = cur[seg];
      } else if (cur is List) {
        final i = int.tryParse(seg);
        if (i == null || i < 0 || i >= cur.length) return null;
        cur = cur[i];
      } else {
        return null;
      }
      if (cur == null) return null;
    }
    return cur;
  }

  static String _baiduErrorText(String code) => switch (code) {
        '52001' => 'request timeout',
        '52002' => 'system error',
        '52003' => 'unauthorized: check App ID / key',
        '54000' => 'missing required parameter',
        '54001' => 'invalid signature: check App ID and secret',
        '54003' => 'rate limited: slow down or upgrade quota',
        '54004' => 'insufficient balance',
        '54005' => 'too many long queries at once',
        '58000' => 'client IP not allowed',
        '58001' => 'language direction not supported',
        '58002' => 'service disabled',
        '90107' => 'auth not effective yet',
        _ => 'baidu error',
      };

  static String? _googleToShort(String? code) {
    if (code == null || code.isEmpty) return null;
    final c = code.replaceAll('_', '-');
    if (c == 'zh-CN' || c == 'zh-Hans' || c == 'zh') return 'zh';
    if (c == 'zh-TW' || c == 'zh-Hant' || c == 'zh-HK') return 'zh-TW';
    return TransLang.byCode(c) != null ? c : c.split('-').first;
  }

  static String? _baiduToShort(String? code) {
    if (code == null || code.isEmpty) return null;
    for (final l in TransLang.all) {
      if (l.code == 'auto') continue;
      if (TransLang.toBaidu(l.code) == code) return l.code;
    }
    return TransLang.byCode(code) != null ? code : null;
  }

  static String _unescapeHtml(String s) => s
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&nbsp;', ' ');
}


String md5Hex(String input) {
  final bytes = utf8.encode(input);
  final padded = <int>[...bytes];
  final bitLen = bytes.length * 8;
  padded.add(0x80);
  while (padded.length % 64 != 56) {
    padded.add(0);
  }
  for (var i = 0; i < 8; i++) {
    padded.add((bitLen >> (8 * i)) & 0xFF);
  }

  const s = [
    7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
    5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20,
    4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
    6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21,
  ];
  const kTable = [
    0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee,
    0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501,
    0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be,
    0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821,
    0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa,
    0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8,
    0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed,
    0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a,
    0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c,
    0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70,
    0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05,
    0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665,
    0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039,
    0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1,
    0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1,
    0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391,
  ];

  var a0 = 0x67452301;
  var b0 = 0xefcdab89;
  var c0 = 0x98badcfe;
  var d0 = 0x10325476;

  assert(kTable.length == 64, 'MD5 K 表必须是 64 项');
  assert(s.length == 64, 'MD5 位移表必须是 64 项');

  for (var chunk = 0; chunk < padded.length; chunk += 64) {
    final m = List<int>.generate(16, (i) {
      final o = chunk + i * 4;
      return padded[o] |
          (padded[o + 1] << 8) |
          (padded[o + 2] << 16) |
          (padded[o + 3] << 24);
    });
    var a = a0, b = b0, c = c0, d = d0;
    for (var i = 0; i < 64; i++) {
      int f;
      int g;
      if (i < 16) {
        f = (b & c) | (~b & d);
        g = i;
      } else if (i < 32) {
        f = (d & b) | (~d & c);
        g = (5 * i + 1) % 16;
      } else if (i < 48) {
        f = b ^ c ^ d;
        g = (3 * i + 5) % 16;
      } else {
        f = c ^ (b | ~d);
        g = (7 * i) % 16;
      }
      f = (f + a + kTable[i] + m[g]) & 0xFFFFFFFF;
      a = d;
      d = c;
      c = b;
      b = (b + _rotl(f, s[i])) & 0xFFFFFFFF;
    }
    a0 = (a0 + a) & 0xFFFFFFFF;
    b0 = (b0 + b) & 0xFFFFFFFF;
    c0 = (c0 + c) & 0xFFFFFFFF;
    d0 = (d0 + d) & 0xFFFFFFFF;
  }

  String le(int v) {
    final sb = StringBuffer();
    for (var i = 0; i < 4; i++) {
      sb.write(((v >> (8 * i)) & 0xFF).toRadixString(16).padLeft(2, '0'));
    }
    return sb.toString();
  }

  return '${le(a0)}${le(b0)}${le(c0)}${le(d0)}';
}

int _rotl(int x, int n) => ((x << n) | (x >> (32 - n))) & 0xFFFFFFFF;
