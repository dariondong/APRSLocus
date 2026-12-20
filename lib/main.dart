import 'package:flutter/material.dart';

import 'app/app_root.dart';
import 'app/main_application.dart';

void main() async {
  final application = MainApplication.instance;
  await application.bootstrap();
  runApp(AppRoot(application: application));
}
