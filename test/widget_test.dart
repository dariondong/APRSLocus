import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/app/app_root.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    expect(find.byType(App), findsOneWidget);
  });
}
