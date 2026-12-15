library;

import 'package:aprslocus/ui/scenes/system/blacklist_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const id = '0123456789abcdef0123456789abcdef';

  Future<void> pumpRow(
    WidgetTester tester, {
    required VoidCallback onCopy,
    required VoidCallback onLongPress,
  }) {
    return tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: DeviceIdRow(
            deviceId: id,
            onCopy: onCopy,
            onLongPress: onLongPress,
          ),
        ),
      ),
    ));
  }

  testWidgets('长按标识行 → 本机豁免（不是复制、不是选区）', (tester) async {
    var copied = 0, exempted = 0;
    await pumpRow(tester, onCopy: () => copied++, onLongPress: () => exempted++);

    await tester.longPress(find.byType(DeviceIdRow));

    expect(exempted, 1, reason: '长按必须触发隐藏豁免手势');
    expect(copied, 0, reason: '长按不应误触发复制');
  });

  testWidgets('点一下标识行 → 复制（不是豁免）', (tester) async {
    var copied = 0, exempted = 0;
    await pumpRow(tester, onCopy: () => copied++, onLongPress: () => exempted++);

    await tester.tap(find.byType(DeviceIdRow));

    expect(copied, 1, reason: '点按应复制安装标识');
    expect(exempted, 0, reason: '点按不应触发豁免');
  });

  testWidgets('子树内不得有 SelectableText / Tooltip（它们会抢走长按）',
      (tester) async {
    await pumpRow(tester, onCopy: () {}, onLongPress: () {});

    final row = find.byType(DeviceIdRow);
    expect(
      find.descendant(of: row, matching: find.byType(SelectableText)),
      findsNothing,
      reason: 'SelectableText 会把长按变成系统选区工具栏',
    );
    expect(
      find.descendant(of: row, matching: find.byType(Tooltip)),
      findsNothing,
      reason: 'Tooltip 默认 longPress 触发，会抢走豁免手势',
    );
  });
}
