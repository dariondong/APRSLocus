import 'package:flutter/foundation.dart';

import 'link_event.dart';
import 'link_state.dart';

abstract interface class LinkSession {
  String get id;

  ValueListenable<LinkState> get state;

  Stream<LinkEvent> get events;

  Future<bool> connect();

  Future<void> disconnect({bool manual = true});

  void dispose();
}
