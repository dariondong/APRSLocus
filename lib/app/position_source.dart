import '../domain/position/position_source.dart';
import '../state.dart';

class AppPositionSource implements PositionSource {
  const AppPositionSource(this._state);

  final AppState _state;

  @override
  double? get latitude => _state.myLat;

  @override
  double? get longitude => _state.myLng;
}
