import 'package:aprslocus/data/devices/k10/k10_link.dart';
import 'package:aprslocus/domain/repositories/k10_repository.dart';
import 'package:aprslocus/domain/repositories/notice_repository.dart';
import 'package:aprslocus/ui/scenes/devices/k10_history_page.dart';
import 'package:aprslocus/ui/widgets/common_widgets.dart';
import 'package:aprslocus/ui/widgets/notice_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/k10_transport.dart';

class FakeNoticeRepository extends ChangeNotifier implements NoticeRepository {
  @override
  bool noticeBanner = false;

  final List<String> loadedBodies = [];
  final List<bool> bannerChanges = [];

  @override
  void onNoticeLoaded(String body) => loadedBodies.add(body);

  @override
  void setNoticeBanner(bool v) {
    bannerChanges.add(v);
    noticeBanner = v;
    notifyListeners();
  }
}

class FakeK10Repository extends ChangeNotifier implements K10Repository {
  FakeK10Repository(this.k10);

  @override
  final K10Link k10;
}

Widget _noticeApp(NoticeRepository repo) {
  return ListenableProvider<NoticeRepository>.value(
    value: repo,
    child: const MaterialApp(
      home: Scaffold(
        body: NoticeBanner(),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('NoticeBanner 通过 provider 注入公告仓库后正常构建', (tester) async {
    final repo = FakeNoticeRepository();
    await tester.pumpWidget(_noticeApp(repo));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(NoticeBanner), findsOneWidget);
    expect(find.byIcon(Icons.campaign_rounded), findsNothing);
    expect(repo.loadedBodies, isEmpty);
    expect(repo.bannerChanges, isEmpty);
  });

  testWidgets('K10HistoryPage 通过 provider 注入 K10 仓库后正常构建', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final link = K10Link(transport: K10TestTransport());
    addTearDown(link.dispose);
    final repo = FakeK10Repository(link);
    await tester.pumpWidget(
      ListenableProvider<K10Repository>.value(
        value: repo,
        child: MaterialApp(
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          locale: const Locale('en'),
          home: const K10HistoryPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(K10HistoryPage), findsOneWidget);
    expect(repo.k10, same(link));
  });
}
