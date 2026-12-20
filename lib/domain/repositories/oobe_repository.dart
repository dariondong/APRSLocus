import 'package:flutter/foundation.dart';

abstract class OobeRepository implements Listenable {
  bool get oobeDone;

  void completeOobe();
}
