import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../../domain/repositories/notice_repository.dart';

class NoticeRepositoryImpl extends ChangeNotifier implements NoticeRepository {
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
