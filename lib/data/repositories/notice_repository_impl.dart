import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../../domain/repositories/notice_repository.dart';
import '../contracts/persistable_section.dart';
import '../sources/pref_write_cache.dart';
import '../sources/preferences_dao.dart';

class NoticeRepositoryImpl extends ChangeNotifier
    implements NoticeRepository, PersistableSection {
  NoticeRepositoryImpl({void Function(String message)? onLog}) : _onLog = onLog;

  final void Function(String message)? _onLog;
  bool _banner = true;
  String _identity = '';
  String _dismissedIdentity = '';

  @override
  bool get noticeBanner => _banner;

  @override
  void setNoticeBanner(bool v) {
    _banner = v;
    if (!v) _dismissedIdentity = _identity;
    notifyListeners();
  }

  @override
  void onNoticeLoaded(String body) {
    if (body.trim().isEmpty) return;
    _identity = _identityOf(body);
    if (_identity == _dismissedIdentity) return;
    if (!_banner) {
      _banner = true;
      _onLog?.call('公告已更新，横幅重新显示');
    }
    notifyListeners();
  }

  @override
  Set<String> get prefKeys => const {'noticeBanner'};

  @override
  Future<void> load(PreferencesDao prefs) async {
    loadBanner(prefs.getBool('noticeBanner') ?? _banner);
  }

  @override
  Future<void> save(PrefWriteCache writer) async {
    await writer.setBool('noticeBanner', _banner);
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  void loadBanner(bool v) {
    _banner = v;
  }

  void reset() {
    _banner = true;
    _identity = '';
    _dismissedIdentity = '';
  }

  static String _identityOf(String body) {
    var h = 0x811c9dc5;
    final t = body.trim();
    for (final b in utf8.encode(t)) {
      h = ((h ^ b) * 0x01000193) & 0xffffffff;
    }
    return '${t.length}-${h.toRadixString(16)}';
  }
}
