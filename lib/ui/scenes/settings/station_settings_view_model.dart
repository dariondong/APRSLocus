import 'package:flutter/foundation.dart';

import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../view_models/view_model.dart';

class StationSettingsState {
  final String mySymbol;
  final String myGrid;
  final String myPosStr;

  const StationSettingsState({
    this.mySymbol = '>',
    this.myGrid = '--',
    this.myPosStr = '--',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StationSettingsState &&
          other.mySymbol == mySymbol &&
          other.myGrid == myGrid &&
          other.myPosStr == myPosStr;

  @override
  int get hashCode => Object.hash(mySymbol, myGrid, myPosStr);
}

class StationSettingsViewModel extends ViewModel<StationSettingsState> {
  StationSettingsViewModel({
    required IdentityRepository identity,
    required LocationRepository location,
  })  : _identity = identity,
        _location = location,
        super(const StationSettingsState()) {
    _sources = <Listenable>[identity, location];
    for (final source in _sources) {
      source.addListener(_sync);
    }
    _sync();
  }

  final IdentityRepository _identity;
  final LocationRepository _location;
  late final List<Listenable> _sources;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = StationSettingsState(
      mySymbol: _identity.mySymbol,
      myGrid: _location.myGrid,
      myPosStr: _location.myPosStr,
    );
    if (next == state) return;
    state = next;
  }

  void applySymbol(String symbol) {
    _identity.applySymbol(symbol);
    _sync();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final source in _sources) {
      source.removeListener(_sync);
    }
    super.dispose();
  }
}
