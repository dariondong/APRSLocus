import 'package:flutter/widgets.dart';

import '../state.dart';
import 'main_application.dart';
import 'service_container.dart';

class AppScope extends InheritedNotifier<AppState> {
  AppScope({
    super.key,
    required AppState state,
    this.application,
    required super.child,
  }) : super(notifier: state);

  final MainApplication? application;

  AppState get state => notifier!;

  ServiceContainer? get container => application?.container;

  T? maybeResolve<T extends Object>() {
    final scopeContainer = container;
    if (scopeContainer == null || !scopeContainer.isRegistered<T>()) {
      return null;
    }
    return scopeContainer.resolve<T>();
  }

  T resolve<T extends Object>() {
    final value = maybeResolve<T>();
    if (value == null) {
      throw StateError('Service not available: $T');
    }
    return value;
  }

  static AppScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>();

  static AppScope of(BuildContext context) {
    final scope = maybeOf(context);
    if (scope == null) {
      throw FlutterError('No AppScope found in context');
    }
    return scope;
  }

  static AppState? maybeStateOf(BuildContext context) => maybeOf(context)?.state;

  @override
  bool updateShouldNotify(covariant AppScope oldWidget) =>
      super.updateShouldNotify(oldWidget) ||
      oldWidget.application != application;
}
