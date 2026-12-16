import 'package:aprslocus/domain/repositories/position_repository.dart';

class FakePositionRepository implements PositionRepository {
  FakePositionRepository({
    this.myHasFix = true,
    this.myLat = 39.9,
    this.myLng = 116.4,
    this.myAlt = 50,
    this.mySpeed = 0,
    this.myCourse = 0,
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
