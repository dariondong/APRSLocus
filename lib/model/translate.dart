import 'dart:convert';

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
