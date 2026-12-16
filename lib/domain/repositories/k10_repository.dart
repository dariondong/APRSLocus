import 'package:flutter/foundation.dart';
import '../../data/devices/k10/k10_link.dart';

abstract class K10Repository implements Listenable {
  K10Link get k10;
}
