import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:aprslocus/domain/result.dart';
import 'package:aprslocus/ui/view_models/command.dart';

void main() {
  test('Command0 completes successfully and tracks running state', () async {
    final completer = Completer<Result<int>>();
    final command = Command0<int>(() => completer.future);
    var notifications = 0;
    command.addListener(() {
      notifications++;
    });

    final future = command.execute();
    expect(command.running, isTrue);
    expect(command.completed, isFalse);
    expect(command.error, isFalse);
    expect(command.result, isNull);
    expect(notifications, 1);

    completer.complete(const Ok(7));
    await future;

    expect(command.running, isFalse);
    expect(command.completed, isTrue);
    expect(command.error, isFalse);
    expect(command.errorObject, isNull);
    expect(command.result, isA<Ok<int>>());
    expect((command.result! as Ok<int>).value, 7);
    expect(notifications, 2);
  });

  test('Command1 records error result', () async {
    final command = Command1<int, String>(
      (input) async => Error<int>(StateError('failed:$input')),
    );
    var notifications = 0;
    command.addListener(() {
      notifications++;
    });

    await command.execute('x');

    expect(command.running, isFalse);
    expect(command.error, isTrue);
    expect(command.completed, isFalse);
    expect(command.result, isA<Error<int>>());
    expect(command.errorObject, isA<StateError>());
    expect(notifications, 2);
  });

  test('reentrant execute ignores call while running', () async {
    final completer = Completer<Result<String>>();
    var calls = 0;
    final command = Command0<String>(() {
      calls++;
      return completer.future;
    });

    final first = command.execute();
    final second = command.execute();
    await second;

    expect(calls, 1);
    expect(command.running, isTrue);

    completer.complete(const Ok('done'));
    await first;

    expect(command.running, isFalse);
    expect(command.completed, isTrue);
    expect(calls, 1);
  });

  test('each execute notifies start and end', () async {
    var value = 0;
    final command = Command0<int>(() async => Ok(++value));
    var notifications = 0;
    command.addListener(() {
      notifications++;
    });

    await command.execute();
    expect(notifications, 2);

    await command.execute();
    expect(notifications, 4);
    expect(command.completed, isTrue);
    expect((command.result! as Ok<int>).value, 2);
  });

  test('Command2 forwards both arguments', () async {
    final command = Command2<String, int, int>(
      (a, b) async => Ok('$a:${a + b}'),
    );

    await command.execute(3, 4);

    expect(command.completed, isTrue);
    expect((command.result! as Ok<String>).value, '3:7');
  });

  test('action exception is converted to Error result', () async {
    final command = Command0<int>(() async => throw StateError('boom'));
    var notifications = 0;
    command.addListener(() {
      notifications++;
    });

    await command.execute();

    expect(command.running, isFalse);
    expect(command.error, isTrue);
    expect(command.completed, isFalse);
    expect(command.errorObject, isA<StateError>());
    expect(notifications, 2);
  });

  test('dispose during execution suppresses trailing notification', () async {
    final completer = Completer<Result<int>>();
    final command = Command0<int>(() => completer.future);
    var notifications = 0;
    command.addListener(() {
      notifications++;
    });

    final future = command.execute();
    command.dispose();
    completer.complete(const Ok(1));
    await future;

    expect(notifications, 1);
    expect(command.running, isFalse);
    expect(command.completed, isTrue);
  });

  test('execute after dispose does not run action', () async {
    var calls = 0;
    final command = Command0<int>(() async {
      calls++;
      return const Ok(1);
    });
    command.dispose();

    await command.execute();

    expect(calls, 0);
    expect(command.result, isNull);
  });
}
