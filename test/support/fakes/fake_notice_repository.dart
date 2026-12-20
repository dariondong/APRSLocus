import 'package:aprslocus/domain/repositories/notice_repository.dart';
import 'package:flutter/foundation.dart';

class FakeNoticeRepository extends ChangeNotifier implements NoticeRepository {
  @override
  bool noticeBanner = true;

  final List<String> loaded = <String>[];
  final List<bool> setNoticeBannerCalls = <bool>[];

  @override
  void onNoticeLoaded(String body) {
    loaded.add(body);
  }

  @override
  void setNoticeBanner(bool v) {
    noticeBanner = v;
    setNoticeBannerCalls.add(v);
    notifyListeners();
  }
}
