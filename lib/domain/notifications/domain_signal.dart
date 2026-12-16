import 'package:flutter/foundation.dart';

class DomainSignal extends ChangeNotifier {
  void emit() {
    notifyListeners();
  }
}
