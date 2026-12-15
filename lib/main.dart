import 'package:flutter/material.dart';

import 'ui/scenes/home/app.dart';
import 'app/main_application.dart';

void main() async {
  final application = MainApplication.instance;
  await application.bootstrap();
  runApp(App(application: application));
}
