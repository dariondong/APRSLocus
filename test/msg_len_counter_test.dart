import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/widgets/msg_len_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(
    TextEditingController c, {
    String? preview,
    String? previewSrc,
  }) =>
      MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Column(children: [
            TextField(controller: c),
            MsgLenCounter(
              controller: c,
              from: 'BG7LZQ-9',
              path: 'APRS,TCPIR*',
              to: 'JA1XYZ',
              preview: preview,
              previewSrc: previewSrc,
            ),
          ]),
        ),
      );

  testWidgets('打字时计数器实时更新（不需要失焦）', (tester) async {
    final c = TextEditingController();
    await tester.pumpWidget(host(c));

    expect(find.textContaining('0/67'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'hello world');
    await tester.pump();

    expect(tester.testTextInput.hasAnyClients, isTrue,
        reason: '前提不成立：这里根本没在编辑状态，测试就测不到「失焦才更新」');
    expect(find.textContaining('11/67'), findsOneWidget,
        reason: '打字后计数器没有实时更新（用户报的「要失去焦点才更新」）');

    await tester.enterText(find.byType(TextField), 'hello world!!');
    await tester.pump();
    expect(find.textContaining('13/67'), findsOneWidget);
  });

  testWidgets('超长时状态与配色跟着变（67 字符 / 512 字节两档）', (tester) async {
    final c = TextEditingController();
    await tester.pumpWidget(host(c));

    await tester.enterText(find.byType(TextField), 'a' * 68);
    await tester.pump();
    expect(find.textContaining('68/67'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'a' * 600);
    await tester.pump();
    expect(find.byIcon(Icons.error_rounded), findsOneWidget);
  });

  testWidgets('译发预览：按译文算；原文一改就回落到原文', (tester) async {
    final c = TextEditingController(text: '你好');
    await tester.pumpWidget(host(c,
        preview: 'Hello world!', previewSrc: '你好'));

    expect(find.textContaining('12/67'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '你好呀');
    await tester.pump();
    expect(find.textContaining('3/67'), findsOneWidget);
  });
}
