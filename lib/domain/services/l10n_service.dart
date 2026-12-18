import '../../l10n/app_localizations.dart';
import '../../l10n/app_localizations_en.dart';
import '../../l10n/app_localizations_es.dart';
import '../../l10n/app_localizations_id.dart';
import '../../l10n/app_localizations_ja.dart';
import '../../l10n/app_localizations_zh.dart';

/// 无头后台本地化服务：按语言代码缓存并切换 [AppLocalizations] 实例。
class L10nService {
  L10nService([String initialLocale = '']): _locale = initialLocale, _current = resolve(initialLocale);

  String _locale;
  AppLocalizations _current;

  String get locale => _locale;

  AppLocalizations get current => _current;

  void updateLocale(String locale) {
    if (locale == _locale) return;
    _locale = locale;
    _current = resolve(locale);
  }

  AppLocalizations of(String locale) {
    updateLocale(locale);
    return _current;
  }

  static AppLocalizations resolve(String locale) {
    switch (locale) {
      case 'en':
        return AppLocalizationsEn();
      case 'es':
        return AppLocalizationsEs();
      case 'ja':
        return AppLocalizationsJa();
      case 'id':
        return AppLocalizationsId();
      case 'zh_TW':
      case 'zh-TW':
        return AppLocalizationsZhTw();
      default:
        return AppLocalizationsZh();
    }
  }
}
