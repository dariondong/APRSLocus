import 'package:flutter/foundation.dart';

import '../../model/adif.dart';
import '../../model/aprs_message.dart';
import '../../model/chat_group.dart';
import '../../model/station.dart';

abstract class AdifExportRepository implements Listenable {
  AdifOptions get adifOptions;
  void setAdifOptions(AdifOptions o);
  List<AprsMsg> get messages;
  List<ChatGroup> get chatGroups;
  List<Station> get stations;
}
