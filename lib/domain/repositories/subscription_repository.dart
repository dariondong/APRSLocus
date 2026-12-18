import 'package:flutter/foundation.dart';

import '../../data/contracts/key_value_store.dart';
import '../../model/packet.dart';
import '../../model/subscriptions.dart';

abstract class SubscriptionRepository extends ChangeNotifier {
  List<SubRule> get subscriptions;
  List<SubHit> get subHits;
  int get subUnread;
  bool get subsNotify;
  int get subHitCount;
  void setSubsNotify(bool v);
  bool isSubscribedStation(String call);
  bool addSubscription(
    SubKind kind,
    String value, {
    bool? asSource,
    bool? asPath,
    SubPacket? packet,
  });
  bool updateSubscription(
    String id, {
    SubKind? kind,
    String? value,
    bool? asSource,
    bool? asPath,
    SubPacket? packet,
  });
  void removeSubscription(String id);
  void setSubscriptionEnabled(String id, bool on);
  bool toggleStationSubscription(String call);
  void clearSubHits();
  void markSubscriptionsRead();
  void notePacket(Packet p);
  Future<void> load(KeyValueStore p);
  Future<void> save(KeyValueStore w);
  void reset();
  void debugAgeSubNotify(String ruleId, Duration ago);
  void detach();
}
