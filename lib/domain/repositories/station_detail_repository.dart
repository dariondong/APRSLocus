import 'package:flutter/foundation.dart';
import '../../model/aprs_message.dart';
import '../../model/aprs_telemetry.dart';
import '../../model/chat_group.dart';
import '../../model/packet.dart';
import '../../model/station.dart';
import '../../utils/coord_format.dart';

abstract class StationDetailRepository implements Listenable {
  List<Packet> get packets;
  AprsTelemetry? telemetryFor(String call);
  List<Station> get stations;
  List<AprsMsg> get messages;
  List<ChatGroup> get chatGroups;
  CoordFormat get coordFmt;
  bool get connected;
  Station? get myStation;
  double? get myLat;
  double? get myLng;
  void focusOnMap(Station s);
  bool isSubscribedStation(String call);
  bool toggleStationSubscription(String call);
  void toggleFavorite(String call);
  void removeContact(String call);
  bool sendLocation(String to, double lat, double lng, {String? asStation});
  String? sendMessage(String to, String text,
      {String? sentAs, String? fromCall});
}
