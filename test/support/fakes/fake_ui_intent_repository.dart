import 'package:aprslocus/domain/repositories/ui_intent_repository.dart';
import 'package:aprslocus/model/station.dart';

class FakeUiIntentRepository implements UiIntentRepository {
  final List<Station> focused = <Station>[];

  @override
  void focusOnMap(Station s) {
    focused.add(s);
  }
}
