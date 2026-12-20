import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:aprslocus/app/app_root.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(const App());
    expect(find.byType(App), findsOneWidget);
  });
}
