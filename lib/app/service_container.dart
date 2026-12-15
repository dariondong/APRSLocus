import 'dart:async';

class ServiceContainer {
  final Map<Type, Object> _instances = {};
  final Map<Type, Object Function()> _factories = {};
  final Map<Type, FutureOr<void> Function(Object)> _disposers = {};
  final List<Type> _order = [];

  void registerSingleton<T extends Object>(
    T instance, {
    FutureOr<void> Function(T)? onDispose,
  }) {
    final type = T;
    if (_instances.containsKey(type) || _factories.containsKey(type)) {
      throw StateError('Service already registered: $type');
    }
    _instances[type] = instance;
    _order.add(type);
    if (onDispose != null) _disposers[type] = (value) => onDispose(value as T);
  }

  void registerFactory<T extends Object>(
    T Function() factory, {
    FutureOr<void> Function(T)? onDispose,
  }) {
    final type = T;
    if (_instances.containsKey(type) || _factories.containsKey(type)) {
      throw StateError('Service already registered: $type');
    }
    _factories[type] = factory;
    _order.add(type);
    if (onDispose != null) _disposers[type] = (value) => onDispose(value as T);
  }

  bool isRegistered<T extends Object>() =>
      _instances.containsKey(T) || _factories.containsKey(T);

  T resolve<T extends Object>() {
    final type = T;
    final existing = _instances[type];
    if (existing != null) return existing as T;
    final factory = _factories[type];
    if (factory == null) {
      throw StateError('Service not registered: $type');
    }
    final instance = factory();
    _instances[type] = instance;
    return instance as T;
  }

  Future<void> dispose() async {
    final errors = <Object>[];
    for (final type in _order.reversed) {
      final instance = _instances[type];
      if (instance == null) continue;
      final disposer = _disposers[type];
      if (disposer == null) continue;
      try {
        await disposer(instance);
      } catch (error) {
        errors.add(error);
      }
    }
    _instances.clear();
    _factories.clear();
    _disposers.clear();
    _order.clear();
    if (errors.isNotEmpty) {
      throw StateError('Service disposal failed: ${errors.first}');
    }
  }
}
