// SPDX-License-Identifier: GPL-2.0-or-later
// 设置子页的「跳到区块」：不依赖每个 section 手挂 GlobalKey，
// 而是按区块标题文本定位。搜索直接打开子页时也走这条路径。

import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/widgets/settings_widgets.dart';
import 'package:aprslocus/theme.dart';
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
          // 末尾留出可滚动余量，否则「区块乙」在文档最底部，
          // ensureVisible 只能滚到最大偏移，永远到不了视口顶部。
          SizedBox(height: 1200),
        ]),
      ),
    ));
    await tester.pumpAndSettle();

    // 打开时就该滚到「区块乙」，而不是停在顶部。
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('body-b'))).dy,
      lessThan(220),
    );

    // 打开「目录」弹层，再点「区块甲」跳回去。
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
