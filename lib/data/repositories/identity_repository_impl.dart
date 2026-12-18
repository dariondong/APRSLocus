import 'package:flutter/foundation.dart';

import '../../domain/repositories/identity_repository.dart';
import '../../utils/ssid.dart' as ssid_util;
import '../contracts/persistable_section.dart';
import '../sources/pref_write_cache.dart';
import '../sources/preferences_dao.dart';

/// 本机呼号身份与状态文本仓库实现，接管呼号/SSID/图标/注释/状态文本持久化。
class IdentityRepositoryImpl
    with ChangeNotifier
    implements IdentityRepository, PersistableSection {
  IdentityRepositoryImpl({
    VoidCallback? onPersist,
    VoidCallback? onChanged,
    String Function()? beaconSymbolNow,
  })  : _onPersist = onPersist,
        _onChanged = onChanged,
        _beaconSymbolNow = beaconSymbolNow;

  final VoidCallback? _onPersist;
  final VoidCallback? _onChanged;
  final String Function()? _beaconSymbolNow;

  static const _legacyDefaultComment = 'APRSlocus 移动台';

  @override
  String myCall = 'BV2AAA';

  @override
  String mySsid = '';

  @override
  String mySymbol = '>';

  @override
  String myComment = '';

  String aprsStatusText = '';
  bool installMarkSent = false;

  @override
  String get myFullCall => mySsid.isEmpty ? myCall : '$myCall-$mySsid';

  @override
  String get beaconSymbolNow => _beaconSymbolNow?.call() ?? mySymbol;

  void _emitChanged({bool persist = true}) {
    if (persist) _onPersist?.call();
    notifyListeners();
    _onChanged?.call();
  }

  @override
  bool setSsid(String raw) {
    final v = ssid_util.normalizeSsid(raw);
    if (v == null) return false;
    if (v == mySsid) return true;
    mySsid = v;
    _emitChanged();
    return true;
  }

  @override
  void setCall(String call) {
    myCall = call;
    _emitChanged();
  }

  @override
  void setComment(String comment) {
    myComment = comment;
    _emitChanged();
  }

  @override
  void applyCallsign(String call, String ssid) {
    myCall = call;
    setSsid(ssid);
    _onPersist?.call();
  }

  @override
  void applySymbol(String symbol) {
    mySymbol = symbol;
    _emitChanged();
  }

  void setAprsStatusText(String text) {
    aprsStatusText = text;
    _emitChanged();
  }

  void markInstallSent() {
    if (installMarkSent) return;
    installMarkSent = true;
    _emitChanged();
  }

  @override
  Set<String> get prefKeys => const {
        'myCall',
        'mySsid',
        'mySymbol',
        'myComment',
        'aprsStatusText',
        'installMarkSent',
      };

  @override
  Future<void> load(PreferencesDao prefs) async {
    myCall = prefs.getString('myCall') ?? myCall;
    final rawSsid = prefs.get('mySsid');
    if (rawSsid is int) {
      mySsid = rawSsid == 0 ? '' : '$rawSsid';
    } else if (rawSsid is String) {
      mySsid = ssid_util.normalizeSsid(rawSsid) ?? mySsid;
    }
    mySymbol = prefs.getString('mySymbol') ?? mySymbol;
    myComment = prefs.getString('myComment') ?? myComment;
    if (myComment == _legacyDefaultComment) myComment = '';
    aprsStatusText = prefs.getString('aprsStatusText') ?? aprsStatusText;
    installMarkSent = prefs.getBool('installMarkSent') ?? installMarkSent;
  }

  @override
  Future<void> save(PrefWriteCache writer) async {
    await writer.setString('myCall', myCall);
    await writer.setString('mySsid', mySsid);
    await writer.setString('mySymbol', mySymbol);
    await writer.setString('myComment', myComment);
    await writer.setString('aprsStatusText', aprsStatusText);
    await writer.setBool('installMarkSent', installMarkSent);
  }

  @override
  Future<void> resetToDefaults() async {
    myCall = 'BV2AAA';
    mySsid = '';
    mySymbol = '>';
    myComment = '';
    aprsStatusText = '';
    installMarkSent = false;
    notifyListeners();
  }
}
