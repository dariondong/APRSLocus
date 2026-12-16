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
