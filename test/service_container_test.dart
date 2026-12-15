import 'package:aprslocus/app/service_container.dart';
import 'package:flutter_test/flutter_test.dart';

class _First {}

class _Second {}

class _Third {}

class _Fourth {}

void main() {
  test('registerSingleton resolve returns same instance', () {
    final container = ServiceContainer();
    final instance = _First();
    container.registerSingleton<_First>(instance);
    expect(container.isRegistered<_First>(), isTrue);
    expect(container.resolve<_First>(), same(instance));
    expect(container.resolve<_First>(), same(instance));
  });

  test('factory is lazy and creates only once', () {
    final container = ServiceContainer();
    var calls = 0;
    container.registerFactory<_First>(() {
      calls++;
      return _First();
    });
    expect(container.isRegistered<_First>(), isTrue);
    expect(calls, 0);
    final first = container.resolve<_First>();
    expect(calls, 1);
    final second = container.resolve<_First>();
    expect(calls, 1);
    expect(second, same(first));
  });

  test('isRegistered distinguishes missing services', () {
    final container = ServiceContainer();
    expect(container.isRegistered<_First>(), isFalse);
    container.registerSingleton<_First>(_First());
    expect(container.isRegistered<_First>(), isTrue);
    expect(container.isRegistered<_Second>(), isFalse);
  });

  test('duplicate singleton registration throws StateError', () {
    final container = ServiceContainer();
    container.registerSingleton<_First>(_First());
    expect(
      () => container.registerSingleton<_First>(_First()),
      throwsA(isA<StateError>()),
    );
  });

  test('duplicate factory registration throws StateError', () {
    final container = ServiceContainer();
    container.registerFactory<_First>(_First.new);
    expect(
      () => container.registerFactory<_First>(_First.new),
      throwsA(isA<StateError>()),
    );
  });

  test('registrations across singleton and factory conflict', () {
    final container = ServiceContainer();
    container.registerFactory<_First>(_First.new);
    expect(
      () => container.registerSingleton<_First>(_First()),
      throwsA(isA<StateError>()),
    );
    final other = ServiceContainer();
    other.registerSingleton<_First>(_First());
    expect(
      () => other.registerFactory<_First>(_First.new),
      throwsA(isA<StateError>()),
    );
  });

  test('factory remains registered after first resolve', () {
    final container = ServiceContainer();
    container.registerFactory<_First>(_First.new);
    final resolved = container.resolve<_First>();
    expect(container.resolve<_First>(), same(resolved));
    expect(
      () => container.registerSingleton<_First>(_First()),
      throwsA(isA<StateError>()),
    );
  });

  test('resolve missing service throws StateError', () {
    final container = ServiceContainer();
    expect(
      () => container.resolve<_First>(),
      throwsA(isA<StateError>()),
    );
  });

  test('dispose runs disposers in reverse order and clears registry', () async {
    final container = ServiceContainer();
    final events = [];
    container.registerSingleton<_First>(
      _First(),
      onDispose: (_) => events.add('first'),
    );
    container.registerFactory<_Second>(
      _Second.new,
      onDispose: (_) => events.add('second'),
    );
    container.resolve<_Second>();
    container.registerSingleton<_Third>(
      _Third(),
      onDispose: (_) => events.add('third'),
    );
    container.registerFactory<_Fourth>(
      _Fourth.new,
      onDispose: (_) => events.add('fourth'),
    );
    await container.dispose();
    expect(events, ['third', 'second', 'first']);
    expect(container.isRegistered<_First>(), isFalse);
    expect(container.isRegistered<_Second>(), isFalse);
    expect(container.isRegistered<_Third>(), isFalse);
    expect(container.isRegistered<_Fourth>(), isFalse);
    expect(
      () => container.resolve<_First>(),
      throwsA(isA<StateError>()),
    );
  });

  test('dispose skips services without disposers and keeps going on error', () async {
    final container = ServiceContainer();
    final events = [];
    container.registerSingleton<_First>(_First());
    container.registerSingleton<_Second>(
      _Second(),
      onDispose: (_) => throw StateError('boom'),
    );
    container.registerSingleton<_Third>(
      _Third(),
      onDispose: (_) => events.add('third'),
    );
    await expectLater(
      container.dispose(),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('boom'),
        ),
      ),
    );
    expect(events, ['third']);
    expect(container.isRegistered<_First>(), isFalse);
    expect(container.isRegistered<_Second>(), isFalse);
    expect(container.isRegistered<_Third>(), isFalse);
  });

  test('dispose reports the first error and still attempts remaining disposers', () async {
    final container = ServiceContainer();
    final events = [];
    container.registerSingleton<_First>(
      _First(),
      onDispose: (_) => events.add('first'),
    );
    container.registerSingleton<_Second>(
      _Second(),
      onDispose: (_) => throw StateError('second-error'),
    );
    container.registerSingleton<_Third>(
      _Third(),
      onDispose: (_) => throw StateError('third-error'),
    );
    await expectLater(
      container.dispose(),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('third-error'),
        ),
      ),
    );
    expect(events, ['first']);
  });

  test('dispose awaits async disposers in reverse order', () async {
    final container = ServiceContainer();
    final events = [];
    container.registerSingleton<_First>(
      _First(),
      onDispose: (_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        events.add('first');
      },
    );
    container.registerSingleton<_Second>(
      _Second(),
      onDispose: (_) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        events.add('second');
      },
    );
    await container.dispose();
    expect(events, ['second', 'first']);
    expect(container.isRegistered<_First>(), isFalse);
    expect(container.isRegistered<_Second>(), isFalse);
  });

  test('dispose collects errors from async disposers', () async {
    final container = ServiceContainer();
    final events = [];
    container.registerSingleton<_First>(
      _First(),
      onDispose: (_) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        events.add('first');
      },
    );
    container.registerSingleton<_Second>(
      _Second(),
      onDispose: (_) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        throw StateError('async-boom');
      },
    );
    await expectLater(
      container.dispose(),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          contains('async-boom'),
        ),
      ),
    );
    expect(events, ['first']);
  });
}
