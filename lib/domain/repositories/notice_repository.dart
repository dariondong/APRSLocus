import 'package:flutter/foundation.dart';

abstract class NoticeRepository implements Listenable {
  bool get noticeBanner;
  void onNoticeLoaded(String body);
  void setNoticeBanner(bool v);
}
