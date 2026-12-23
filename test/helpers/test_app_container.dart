import 'package:aprslocus/app/app_container.dart';
import 'package:aprslocus/data/devices/tnc_link.dart';
import 'package:aprslocus/domain/contracts/key_value_store.dart';
import 'package:aprslocus/domain/contracts/packet_repository.dart';
import 'package:aprslocus/data/repositories/satellite_settings_repository.dart';
import 'package:aprslocus/data/sources/credential_store.dart';
import 'package:aprslocus/data/sources/preferences_dao.dart';
import 'package:aprslocus/model/packet.dart';

import '../support/fakes/fake_key_value_store.dart';
import '../support/fakes/fake_secure_key_value_store.dart';

class AcceptingTestTncLink extends TncLink {
  final sent = <String>[];

  @override
  String? sendTnc2(String tnc2) {
    sent.add(tnc2);
    return null;
  }
}

class InMemoryPacketRepository implements PacketRepository {
  final List<Packet> _items = <Packet>[];
  bool _closed = false;

  @override
  bool get available => !_closed;

  @override
  Future<void> init() async {}

  @override
  Future<void> insert(Packet packet) async {
    _items.add(packet);
  }

  @override
  Future<List<Packet>> recent({int limit = 300}) async {
    if (_items.length <= limit) return List<Packet>.from(_items);
    return _items.sublist(_items.length - limit);
  }

  @override
  Future<List<Packet>> between(
    DateTime from,
    DateTime to, {
    int limit = 5000,
  }) async {
    final out = _items
        .where((p) => !p.time.isBefore(from) && !p.time.isAfter(to))
        .take(limit)
        .toList();
    return out;
  }

  @override
  Future<int> count() async => _items.length;

  @override
  Future<void> clear() async => _items.clear();

  @override
  Future<void> prune({int keepDays = 30, int maxRows = 50000}) async {}

  @override
  Future<void> close() async {
    _closed = true;
  }
}

class TestAppContainer {
  TestAppContainer._({
    required this.store,
    required this.secureStore,
    required this.preferencesDao,
    required this.packetRepository,
    required this.satelliteSettings,
    required this.container,
  });

  factory TestAppContainer({
    KeyValueStore? store,
    FakeSecureKeyValueStore? secureStore,
    PacketRepository? packetRepository,
    TncLink? tncLink,
    bool skipTimers = true,
  }) {
    final kv = store ?? FakeKeyValueStore();
    final prefs = PreferencesDao(kv);
    final secure = secureStore ?? FakeSecureKeyValueStore();
    final packets = packetRepository ?? InMemoryPacketRepository();
    final satSettings = SatelliteSettingsRepository(prefs);
    final container = AppContainer(
      packetRepository: packets,
      preferencesDao: prefs,
      secureKeyValueStore: secure,
      satelliteSettings: satSettings,
      skipTimers: skipTimers,
      tncLink: tncLink,
    );
    return TestAppContainer._(
      store: kv,
      secureStore: secure,
      preferencesDao: prefs,
      packetRepository: packets,
      satelliteSettings: satSettings,
      container: container,
    );
  }

  final KeyValueStore store;
  final FakeSecureKeyValueStore secureStore;
  final PreferencesDao preferencesDao;
  final PacketRepository packetRepository;
  final SatelliteSettingsRepository satelliteSettings;
  final AppContainer container;

  CredentialStore get credentialStore => container.credentialStore;

  void dispose() {
    container.dispose();
  }
}
