import 'package:aprslocus/domain/repositories/track_group_repository.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/station.dart';
import 'package:flutter/foundation.dart';

class FakeTrackGroupRepository extends ChangeNotifier
    implements TrackGroupRepository {
  void publish() => notifyListeners();

  @override
  List<ChatGroup> chatGroups = [];

  @override
  List<Station> stations = [];

  bool Function(Station)? allowed;

  @override
  bool stationAllowedFor(Station s) => allowed?.call(s) ?? true;

  @override
  String myFullCall = 'BG7LZG-9';

  @override
  String myCall = 'BG7LZG-9';
}
