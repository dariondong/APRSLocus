import 'package:flutter/foundation.dart';
import '../radio/link/contracts/k10_link_contract.dart';

abstract class K10Repository implements Listenable {
  K10LinkContract get k10;
}
