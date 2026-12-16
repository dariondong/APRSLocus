import 'package:flutter/widgets.dart';

import 'main_application.dart';

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.application,
    required super.child,
  });

  final MainApplication? application;

  static AppScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>();

  static AppScope of(BuildContext context) {
    final scope = maybeOf(context);
    if (scope == null) {
      throw FlutterError('No AppScope found in context');
    }
    return scope;
  }

  @override
  bool updateShouldNotify(covariant AppScope oldWidget) =>
      oldWidget.application != application;
}
