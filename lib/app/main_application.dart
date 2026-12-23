import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/cache/tile_cache.dart';
import '../domain/contracts/device_directory.dart';
import '../domain/contracts/key_value_store.dart';
import '../data/contracts/packet_dao.dart';
import '../data/contracts/station_dao.dart';
import '../domain/contracts/packet_repository.dart';
import '../domain/contracts/station_storage_repository.dart';
import '../data/contracts/message_dao.dart';
import '../domain/contracts/message_storage_repository.dart';
import '../domain/contracts/theme_asset_store.dart';
import '../data/platform/theme_asset_store.dart';
import '../data/repositories/packet_repository_impl.dart';
import '../data/repositories/message_storage_repository_impl.dart';
import '../data/repositories/satellite_settings_repository.dart';
import '../data/repositories/station_storage_repository_impl.dart';
import '../data/sources/device_registry.dart';
import '../data/sources/packet_dao_factory.dart';
import '../data/sources/message_dao_factory.dart';
import '../data/sources/preferences_dao.dart';
import '../data/sources/shared_preferences_store.dart';
import '../data/sources/station_dao_factory.dart';
import '../data/sources/track_log_store.dart';
import 'app_container.dart';

class MainApplication {
  MainApplication._();

  static final MainApplication instance = MainApplication._();

  KeyValueStore? _keyValueStore;
  PreferencesDao? _preferencesDao;
  SatelliteSettingsRepository? _satelliteSettings;
  PacketDao? _packetDao;
  PacketRepository? _packetRepository;
  StationDao? _stationDao;
  StationStorageRepository? _stationStorageRepository;
  MessageDao? _messageDao;
  MessageStorageRepository? _messageStorageRepository;
  DeviceDirectory? _deviceDirectory;
  AppContainer? _state;

  Future<void>? _bootstrapFuture;
  Future<void>? _shutdownFuture;
  bool _bootstrapped = false;
  bool _shutDown = false;

  bool get isBootstrapped => _bootstrapped;

  KeyValueStore get keyValueStore =>
      _keyValueStore ??= SharedPreferencesStore();

  PreferencesDao get preferencesDao =>
      _preferencesDao ??= PreferencesDao(keyValueStore);

  SatelliteSettingsRepository get satelliteSettings =>
      _satelliteSettings ??= SatelliteSettingsRepository(preferencesDao);

  PacketDao get packetDao => _packetDao ??= createPacketDao();

  PacketRepository get packetRepository =>
      _packetRepository ??= PacketRepositoryImpl(packetDao);

  StationDao get stationDao => _stationDao ??= createStationDao();

  StationStorageRepository get stationStorageRepository =>
      _stationStorageRepository ??= StationStorageRepositoryImpl(stationDao);
  MessageDao get messageDao => _messageDao ??= createMessageDao();

  MessageStorageRepository get messageStorageRepository =>
      _messageStorageRepository ??= MessageStorageRepositoryImpl(messageDao);

  DeviceDirectory get deviceDirectory => _deviceDirectory ??= AprsDevice.instance;

  AppContainer get state =>
      _state ??= AppContainer(
        packetRepository: packetRepository,
        stationStorageRepository: stationStorageRepository,
        messageStorageRepository: messageStorageRepository,
        preferencesDao: preferencesDao,
        satelliteSettings: satelliteSettings,
      );

  List<SingleChildWidget> get providers => <SingleChildWidget>[
        Provider<KeyValueStore>.value(value: keyValueStore),
        Provider<PreferencesDao>.value(value: preferencesDao),
        Provider<PacketDao>.value(value: packetDao),
        Provider<PacketRepository>.value(value: packetRepository),
        Provider<StationDao>.value(value: stationDao),
        Provider<StationStorageRepository>.value(
          value: stationStorageRepository,
        ),
        Provider<MessageDao>.value(value: messageDao),
        Provider<MessageStorageRepository>.value(
          value: messageStorageRepository,
        ),
        InheritedProvider<DeviceDirectory>.value(value: deviceDirectory),
      ];

  Future<void> bootstrap() {
    if (_bootstrapped) return Future<void>.value();
    return _bootstrapFuture ??= _bootstrap();
  }

  Future<void> _bootstrap() async {
    if (_bootstrapped) return;
    WidgetsFlutterBinding.ensureInitialized();
    await TileCache.ensureInit();
    await TrackLogStore.instance.ensureInit();
    DeviceDirectoryRegistry.current = deviceDirectory;
    ThemeAssetStoreRegistry.current = const PlatformThemeAssetStore();
    _bootstrapped = true;
  }

  Future<void> shutdown() {
    final existing = _shutdownFuture;
    if (existing != null) return existing;
    final future = _shutdown();
    _shutdownFuture = future;
    return future;
  }

  Future<void> _shutdown() async {
    if (_shutDown) return;
    _shutDown = true;
    try {
      final state = _state;
      if (state != null) {
        await state.appLifecycleService.shutdownForExit();
      }
      await packetRepository.close();
      await stationStorageRepository.close();
      await TrackLogStore.instance.close();
      await messageStorageRepository.close();
      state?.dispose();
      _state = null;
    } finally {
      _bootstrapped = false;
      _bootstrapFuture = null;
      _shutdownFuture = null;
      _shutDown = false;
    }
  }
}
