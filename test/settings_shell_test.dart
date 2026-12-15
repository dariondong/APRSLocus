
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/widgets/settings_widgets.dart';
import 'package:aprslocus/ui/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('按标题跳转 + initialSection 自动滚动', (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsPageShell(
        title: '设置',
        icon: Icons.settings_rounded,
        color: C.blue,
        sections: const ['区块甲', '区块乙'],
        initialSection: '区块乙',
        body: Column(children: const [
          KeyedSubtree(key: ValueKey('body-a'), child: Text('区块甲')),
          SizedBox(height: 1200),
          KeyedSubtree(key: ValueKey('body-b'), child: Text('区块乙')),
          SizedBox(height: 1200),
        ]),
      ),
    ));
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.byKey(const ValueKey('body-b'))).dy,
      lessThan(220),
    );

    await tester.tap(find.byKey(const ValueKey('settings-toc')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-jump-区块甲')));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('body-a'))).dy,
      lessThan(220),
    );
  });
}
