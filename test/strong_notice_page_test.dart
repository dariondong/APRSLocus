import 'package:aprslocus/domain/system/update_service.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/model/strong_notice.dart';
import 'package:aprslocus/ui/scenes/system/strong_notice_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('StrongNoticePage dismisses through UpdateService provider', (
    tester,
  ) async {
    var changed = 0;
    var persisted = 0;
    final service = UpdateService(
      onChanged: () => changed++,
      onPersist: () => persisted++,
    );
    const notice = StrongNotice(
      id: 'n1',
      level: 'warn',
      title: 'Maintenance',
      body: 'Tonight',
    );

    await tester.pumpWidget(
      Provider<UpdateService>.value(
        value: service,
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const StrongNoticePage(notice: notice),
        ),
      ),
    );

    expect(find.text('Maintenance'), findsOneWidget);
    expect(find.text('Tonight'), findsOneWidget);

    await tester.tap(find.byType(OutlinedButton));
    await tester.pump();

    expect(service.strongNoticeSeen, contains(notice.key));
    expect(service.strongNoticeNow, isNull);
    expect(persisted, 1);
    expect(changed, 1);
  });
}
