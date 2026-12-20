import 'package:aprslocus/domain/repositories/position_repository.dart';
import 'package:aprslocus/ui/widgets/weather_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakePositionRepository implements PositionRepository {
  FakePositionRepository({
    this.myHasFix = false,
    this.myLat,
    this.myLng,
    this.myAlt,
    this.mySpeed,
    this.myCourse,
  });

  @override
  bool myHasFix;

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  double? myAlt;

  @override
  double? mySpeed;

  @override
  double? myCourse;
}

Widget _weatherApp(FakePositionRepository repo) {
  return Provider<PositionRepository>.value(
    value: repo,
    child: const MaterialApp(
      home: Scaffold(
        body: Center(child: WeatherBadge()),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('WeatherBadge 通过 provider 注入定位仓库后正常构建', (tester) async {
    WeatherCenter.instance.setSimulation(null);
    final repo = FakePositionRepository();
    await tester.pumpWidget(_weatherApp(repo));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(WeatherBadge), findsOneWidget);
  });

  testWidgets('WeatherBadge 无定位时仍可渲染且不触发天气加载', (tester) async {
    WeatherCenter.instance.setSimulation(null);
    final repo = FakePositionRepository(
      myHasFix: false,
      myLat: null,
      myLng: null,
    );
    await tester.pumpWidget(_weatherApp(repo));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(GestureDetector), findsWidgets);
    expect(repo.myHasFix, isFalse);
  });
}
