import 'package:flutter/foundation.dart';

import '../../model/chat_group.dart';
import '../../model/station.dart';

abstract class TrackGroupRepository implements Listenable {
  List<ChatGroup> get chatGroups;
  List<Station> get stations;
  bool stationAllowedFor(Station s);
  String get myFullCall;
  String get myCall;
}
