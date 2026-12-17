import 'package:aprslocus/data/repositories/guide_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('GuideRepositoryImpl 管理引导已读集合并通知', () {
    final repo = GuideRepositoryImpl();
    var notified = 0;
    repo.addListener(() => notified++);
    expect(repo.isSeen('home'), isFalse);
    repo.markSeen('home');
    expect(repo.isSeen('home'), isTrue);
    expect(notified, 1);
    repo.markSeen('home');
    expect(notified, 1);
    repo.loadSeen(['a', 'b']);
    expect(repo.seenIds, ['a', 'b']);
    repo.resetSeen();
    expect(repo.seenIds, isEmpty);
    expect(notified, 2);
    repo.dispose();
  });
}
