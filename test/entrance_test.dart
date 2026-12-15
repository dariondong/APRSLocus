import 'package:aprslocus/ui/widgets/entrance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host({required bool play, List<Widget>? children}) => MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: StaggerColumn(
              play: play,
              children: children ??
                  [
                    for (var i = 0; i < 3; i++)
                      Container(height: 40, child: Text('row$i')),
                  ],
            ),
          ),
        ),
      );

  int animating(WidgetTester tester) => tester
      .widgetList(find.descendant(
        of: find.byType(StaggerColumn),
        matching: find.byType(AnimatedBuilder),
      ))
      .length;

  testWidgets('play 打开时逐条进场，播完卸掉动画层', (tester) async {
    await tester.pumpWidget(host(play: true));
    expect(animating(tester), 3, reason: '三条卡片应各有一层进场动画');
    final ops = tester
        .widgetList<Opacity>(find.descendant(
          of: find.byType(StaggerColumn),
          matching: find.byType(Opacity),
        ))
        .toList();
    expect(ops.any((o) => o.opacity < 1), isTrue);

    await tester.pump(const Duration(milliseconds: 1000));
    expect(animating(tester), 0, reason: '播完要卸掉 Opacity + Transform，别每帧多合成一层');
    expect(find.text('row0'), findsOneWidget);
  });

  testWidgets('play 关闭时内容直接可见（外壳漏传也不能白屏）', (tester) async {
    await tester.pumpWidget(host(play: false));
    expect(animating(tester), 0);
    expect(find.text('row0'), findsOneWidget);
    for (final o in tester.widgetList<Opacity>(find.descendant(
      of: find.byType(StaggerColumn),
      matching: find.byType(Opacity),
    ))) {
      expect(o.opacity, 1, reason: '没播动画就不该压透明度');
    }
  });

  testWidgets('页签切到本页时重新起跑', (tester) async {
    await tester.pumpWidget(host(play: false));
    expect(animating(tester), 0);

    await tester.pumpWidget(host(play: true));
    expect(animating(tester), 3, reason: '常驻子页的动画要跟着页签重新起跑');

    await tester.pump(const Duration(milliseconds: 1000));
    expect(animating(tester), 0);
  });
}
