import '../domain/position/position_source.dart';
import '../domain/repositories/position_repository.dart';

class AppPositionSource implements PositionSource {
  const AppPositionSource(this._position);

  final PositionRepository _position;

  @override
  double? get latitude => _position.myLat;

  @override
  double? get longitude => _position.myLng;
}

class AppPositionRepository implements PositionRepository {
  const AppPositionRepository(this._position);

  final PositionRepository _position;

  @override
  bool get myHasFix => _position.myHasFix;

  @override
  double? get myLat => _position.myLat;

  @override
  double? get myLng => _position.myLng;

  @override
  double? get myAlt => _position.myAlt;

  @override
  double? get mySpeed => _position.mySpeed;

  @override
  double? get myCourse => _position.myCourse;
}
