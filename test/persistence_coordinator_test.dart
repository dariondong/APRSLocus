import 'dart:io';

import 'package:aprslocus/domain/contracts/persistable_section.dart';
import 'package:aprslocus/data/repositories/clock_mode_repository_impl.dart';
import 'package:aprslocus/data/repositories/map_settings_repository_impl.dart';
import 'package:aprslocus/data/repositories/preferences_coordinator.dart';
import 'package:aprslocus/data/sources/preferences_dao.dart';
import 'package:aprslocus/data/sources/pref_write_cache.dart';
import 'package:aprslocus/model/log_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes/fake_key_value_store.dart';
import 'package:aprslocus/domain/contracts/pref_reader.dart';
import 'package:aprslocus/domain/contracts/pref_writer.dart';

class _Section implements PersistableSection {
  _Section(this.name, this.keys, {this.writeKey});

  final String name;
  final Set<String> keys;
  final String? writeKey;
  String value = '';
  int loads = 0;
  int saves = 0;
  int resets = 0;
  bool failLoad = false;
  bool failSave = false;

  @override
  Set<String> get prefKeys => keys;

  @override
  Future<void> load(PrefReader prefs) async {
    loads++;
    if (failLoad) throw Exception('load $name');
  }

  @override
  Future<void> save(PrefWriter writer) async {
    saves++;
    if (failSave) throw Exception('save $name');
    final key = writeKey;
    if (key != null) await writer.setString(key, value);
  }

  @override
  Future<void> resetToDefaults() async {
    resets++;
    value = '';
  }
}

void main() {
  test('persistNow saves only dirty sections after initial save', () async {
    final store = FakeKeyValueStore();
    final prefs = PreferencesDao(store);
    final a = _Section('a', const {'a'}, writeKey: 'a');
    final b = _Section('b', const {'b'}, writeKey: 'b');
    final coordinator = PreferencesCoordinator(prefs: prefs, sections: [a, b]);

    await coordinator.persistNow();
    expect(a.saves, 1);
    expect(b.saves, 1);

    a.saves = 0;
    b.saves = 0;
    a.value = 'x';
    coordinator.markDirty(a);
    await coordinator.persistNow();
    expect(a.saves, 1);
    expect(b.saves, 0);
    expect(store.getString('a'), 'x');
    coordinator.dispose();
  });

  test('save failure logs and retries pending sections', () async {
    final store = FakeKeyValueStore();
    final prefs = PreferencesDao(store);
    final a = _Section('a', const {'a'}, writeKey: 'a')..failSave = true;
    final b = _Section('b', const {'b'}, writeKey: 'b');
    final logs = <String>[];
    final coordinator = PreferencesCoordinator(
      prefs: prefs,
      sections: [a, b],
      retryDelay: const Duration(milliseconds: 5),
      maxRetryDelay: const Duration(milliseconds: 20),
      onLog: (level, source, message) {
        logs.add('${level.name}:$source:$message');
      },
    );

    a.value = 'v1';
    b.value = 'v2';
    await coordinator.persistNow();
    expect(a.saves, 1);
    expect(b.saves, 1);
    expect(store.getString('b'), 'v2');
    expect(logs, isNotEmpty);

    a.failSave = false;
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(store.getString('a'), 'v1');
    expect(a.saves, greaterThanOrEqualTo(2));
    expect(b.saves, 1);
    coordinator.dispose();
  });

  test('loadAll logs section load failure and continues', () async {
    final store = FakeKeyValueStore();
    final a = _Section('a', const {'a'})..failLoad = true;
    final b = _Section('b', const {'b'});
    final logs = <String>[];
    final coordinator = PreferencesCoordinator(
      prefs: PreferencesDao(store),
      sections: [a, b],
      onLog: (level, source, message) => logs.add(message),
    );

    await coordinator.loadAll();
    expect(a.loads, 1);
    expect(b.loads, 1);
    expect(logs.any((m) => m.contains('加载偏好段失败')), isTrue);
    coordinator.dispose();
  });

  test('loadAll runs migrations in order and is idempotent', () async {
    final store = FakeKeyValueStore({'prefsVersion': 0});
    final order = <int>[];
    final coordinator = PreferencesCoordinator(
      prefs: PreferencesDao(store),
      sections: [_Section('a', const {'a'})],
      currentVersion: 3,
      migrations: [
        (p) async {
          order.add(1);
          await p.setInt('m1', 1);
        },
        (p) async {
          order.add(2);
          await p.setInt('m2', 2);
        },
      ],
    );

    await coordinator.loadAll();
    expect(order, [1, 2]);
    expect(store.getInt('prefsVersion'), 3);
    expect(store.getInt('m1'), 1);
    expect(store.getInt('m2'), 2);

    await coordinator.loadAll();
    expect(order, [1, 2]);
    coordinator.dispose();
  });

  test('missing or invalid prefsVersion starts from zero', () async {
    final store = FakeKeyValueStore({'prefsVersion': -4});
    final order = <String>[];
    final coordinator = PreferencesCoordinator(
      prefs: PreferencesDao(store),
      sections: const [],
      migrations: [
        (p) async {
          order.add('m1');
        },
      ],
    );

    await coordinator.loadAll();
    expect(order, ['m1']);
    expect(store.getInt('prefsVersion'), 1);
    coordinator.dispose();
  });

  test('future prefsVersion skips migrations', () async {
    final store = FakeKeyValueStore({'prefsVersion': 9});
    var ran = false;
    final coordinator = PreferencesCoordinator(
      prefs: PreferencesDao(store),
      sections: const [],
      migrations: [
        (p) async {
          ran = true;
        },
      ],
    );

    await coordinator.loadAll();
    expect(ran, isFalse);
    expect(store.getInt('prefsVersion'), 9);
    coordinator.dispose();
  });

  test('dispose flushes pending debounced section save', () async {
    final store = FakeKeyValueStore();
    final prefs = PreferencesDao(store);
    final a = _Section('a', const {'a'}, writeKey: 'a');
    final coordinator = PreferencesCoordinator(
      prefs: prefs,
      sections: [a],
      canPersist: () => true,
    );

    await coordinator.loadAll();
    a.saves = 0;
    a.value = 'late';
    coordinator.scheduleSection(a);
    coordinator.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(store.getString('a'), 'late');
    expect(a.saves, 1);
  });

  test('map settings load and save legacy keys', () async {
    final store = FakeKeyValueStore({
      'mapType': 'osm',
      'tileCacheOn': false,
      'offlineOnly': true,
      'trackLogOn': true,
      'filterLat': 12.5,
      'filterLng': 34.5,
      'filterRadius': 77,
      'filterFollow': false,
    });
    final prefs = PreferencesDao(store);
    final repo = MapSettingsRepositoryImpl();
    await repo.load(prefs);
    expect(repo.mapType, 'osm');
    expect(repo.tileCacheOn, isFalse);
    expect(repo.offlineOnly, isTrue);
    expect(repo.trackLogOn, isTrue);
    expect(repo.filterLat, 12.5);
    expect(repo.filterLng, 34.5);
    expect(repo.filterRadius, 77);
    expect(repo.filterFollow, isFalse);
    await repo.save(PrefWriteCache(prefs));
    expect(store.getInt('filterRadius'), 77);
    expect(store.getString('mapType'), 'osm');
  });

  test('clock mode malformed json falls back to defaults', () async {
    final store = FakeKeyValueStore({'clockModeJson': '{broken'});
    final repo = ClockModeRepositoryImpl(
      packetsRx: () => 0,
      stations: () => const [],
      myFullCall: () => '',
      myGrid: () => '',
      igateActive: () => false,
      onPersist: () {},
    );
    await expectLater(
      repo.load(PreferencesDao(store)),
      completes,
    );
  });

  test('log level warning is used for errors', () async {
    final store = FakeKeyValueStore();
    final logs = <LogLevel>[];
    final coordinator = PreferencesCoordinator(
      prefs: PreferencesDao(store),
      sections: [_Section('a', const {'a'})..failSave = true],
      onLog: (level, source, message) => logs.add(level),
    );
    await coordinator.persistNow();
    expect(logs, contains(LogLevel.warn));
    coordinator.dispose();
  });

  test('container no longer defines legacy prefs methods', () {
    final source =
        File('lib/app/app_container.dart').readAsStringSync();
    expect(source.contains('_writePrefs'), isFalse);
    expect(source.contains('_loadPrefs'), isFalse);
  });
}
