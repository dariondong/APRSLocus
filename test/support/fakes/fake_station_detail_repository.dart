import 'package:aprslocus/domain/repositories/station_detail_repository.dart';
import 'package:aprslocus/model/aprs_message.dart';
import 'package:aprslocus/model/aprs_telemetry.dart';
import 'package:aprslocus/model/chat_group.dart';
import 'package:aprslocus/model/packet.dart';
import 'package:aprslocus/model/station.dart';
import 'package:aprslocus/utils/coord_format.dart';
import 'package:flutter/foundation.dart';

class FakeStationDetailRepository extends ChangeNotifier
    implements StationDetailRepository {
  final List<String> toggledFavorites = [];
  final List<Station> focusedStations = [];

  @override
  List<Packet> packets = [];

  @override
  AprsTelemetry? telemetryFor(String call) => null;

  @override
  List<Station> stations = [];

  @override
  List<AprsMsg> messages = [];

  @override
  List<ChatGroup> chatGroups = [];

  @override
  CoordFormat coordFmt = CoordFormat.dec;

  @override
  bool connected = false;

  @override
  Station? myStation;

  @override
  double? myLat;

  @override
  double? myLng;

  @override
  void focusOnMap(Station s) {
    focusedStations.add(s);
  }

  @override
  bool isSubscribedStation(String call) => false;

  @override
  bool toggleStationSubscription(String call) => false;

  @override
  void toggleFavorite(String call) {
    toggledFavorites.add(call);
  }

  @override
  void removeContact(String call) {}

  @override
  bool sendLocation(String to, double lat, double lng, {String? asStation}) =>
      false;

  final List<({String to, String text})> sentMessages = [];

  @override
  String? sendMessage(String to, String text,
      {String? sentAs, String? fromCall}) {
    sentMessages.add((to: to, text: text));
    return null;
  }
}
