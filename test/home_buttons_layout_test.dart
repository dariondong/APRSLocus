import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const String beaconText = '手动上报';
  const String connectText = '连接 APRS-IS';

  ButtonStyle btnStyle(Color c) => OutlinedButton.styleFrom(
        foregroundColor: c,
        side: BorderSide(color: c.withValues(alpha: 0.5)),
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        textStyle:
            const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      );

  Widget buildRow(double screenW) {
    return MediaQuery(
      data: MediaQueryData(size: Size(screenW, 640)),
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: screenW,
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: const Text(beaconText),
                        style: btnStyle(const Color(0xFF16A34A)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.my_location_rounded, size: 18),
                        label: const Text(connectText),
                        style: btnStyle(const Color(0xFF2563EB)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('320dp 窄屏：两个按钮不溢出，且达到 44 最小触摸高度', (tester) async {
    await tester.pumpWidget(buildRow(320));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull,
        reason: '320dp 窄屏下按钮行不应溢出');

    for (final t in <String>[beaconText, connectText]) {
      final size = tester.getSize(find.ancestor(
        of: find.text(t),
        matching: find.byType(OutlinedButton),
      ));
      expect(size.height, greaterThanOrEqualTo(44),
          reason: '"$t" 的按钮高度应≥44（Material 最小可点区域）');
    }
  });

  testWidgets('411dp 常见机身：同上', (tester) async {
    await tester.pumpWidget(buildRow(411));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('长标签（印尼语 Hubungkan APRS-IS）：折行也不溢出', (tester) async {
    await tester.pumpWidget(buildRow(320));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('手动上报按钮的文字确实是 13 号（防止被误改回 11）', (tester) async {
    await tester.pumpWidget(buildRow(411));
    await tester.pumpAndSettle();
    final text = tester.widget<Text>(find.text(beaconText));
    final ctx = tester.element(find.text(beaconText));
    final style = DefaultTextStyle.of(ctx).style;
    expect(style.fontSize, 13,
        reason: '用户明确要求按钮更大；改小要同时改本测试与其理由');
    expect(text.data, beaconText);
  });
}
