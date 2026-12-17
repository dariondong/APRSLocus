import 'package:aprslocus/data/repositories/notice_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('NoticeRepositoryImpl 管理横幅、公告身份与关闭状态', () {
    final logs = <String>[];
    final repo = NoticeRepositoryImpl(onLog: logs.add);
    var notified = 0;
    repo.addListener(() => notified++);
    expect(repo.noticeBanner, isTrue);
    repo.onNoticeLoaded('same body');
    repo.setNoticeBanner(false);
    expect(repo.noticeBanner, isFalse);
    expect(notified, 2);
    repo.onNoticeLoaded('same body');
    expect(repo.noticeBanner, isFalse);
    expect(logs, isEmpty);
    repo.onNoticeLoaded('new body');
    expect(repo.noticeBanner, isTrue);
    expect(logs, hasLength(1));
    repo.reset();
    expect(repo.noticeBanner, isTrue);
    repo.dispose();
  });
}
