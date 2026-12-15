import 'dart:async';

import 'package:flutter/widgets.dart';

import '../data/contracts/device_directory.dart';
import '../data/contracts/theme_asset_store.dart';
import '../data/platform/theme_asset_store.dart';
import '../data/sources/device_registry.dart';
import '../data/sources/preferences_dao.dart';
import '../data/sources/packet_dao_factory.dart';
import '../data/sources/shared_preferences_store.dart';
import '../data/contracts/key_value_store.dart';
import '../data/contracts/packet_dao.dart';
import '../data/contracts/packet_repository.dart';
import '../data/repositories/packet_repository_impl.dart';
import '../state.dart';


import 'service_container.dart';
import '../data/cache/tile_cache.dart';
import '../data/sources/track_log_store.dart';

class MainApplication {
  MainApplication._();

  static final MainApplication instance = MainApplication._();

  final ServiceContainer container = ServiceContainer();
  Future<void>? _bootstrapFuture;
  Future<void>? _shutdownFuture;
  bool _bootstrapped = false;
  bool _shutDown = false;

  bool get isBootstrapped => _bootstrapped;

  Future<void> bootstrap() {
    if (_bootstrapped) return Future<void>.value();
    return _bootstrapFuture ??= _bootstrap();
  }

  Future<void> _bootstrap() async {
    if (_bootstrapped) return;
    WidgetsFlutterBinding.ensureInitialized();
    await TileCache.ensureInit();
    await TrackLogStore.instance.ensureInit();
    _ensurePreferencesRegistered();
    _ensurePacketHistoryRegistered();
    if (!container.isRegistered<DeviceDirectory>()) {
      container.registerSingleton<DeviceDirectory>(AprsDevice.instance);
    }
    DeviceDirectoryRegistry.current = container.resolve<DeviceDirectory>();
    ThemeAssetStoreRegistry.current = const PlatformThemeAssetStore();
    _bootstrapped = true;
  }

  void _ensurePreferencesRegistered() {
    if (!container.isRegistered<KeyValueStore>()) {
      container.registerSingleton<KeyValueStore>(SharedPreferencesStore());
    }
    if (!container.isRegistered<PreferencesDao>()) {
      container.registerSingleton<PreferencesDao>(
        PreferencesDao(container.resolve<KeyValueStore>()),
      );
    }
  }

  void _ensurePacketHistoryRegistered() {
    if (!container.isRegistered<PacketDao>()) {
      container.registerSingleton<PacketDao>(createPacketDao());
    }
    if (!container.isRegistered<PacketRepository>()) {
      final dao = container.resolve<PacketDao>();
      container.registerSingleton<PacketRepository>(
        PacketRepositoryImpl(dao),
        onDispose: (value) => value.close(),
      );
    }
  }

  AppState get state {
    if (!container.isRegistered<AppState>()) {
      _ensurePreferencesRegistered();
      _ensurePacketHistoryRegistered();
      final preferencesDao = container.resolve<PreferencesDao>();
      final packetRepository = container.resolve<PacketRepository>();
      container.registerSingleton<AppState>(
        AppState(
          packetRepository: packetRepository,
          preferencesDao: preferencesDao,
        ),
        onDispose: (value) async {
          await value.shutdownForExit();
          value.dispose();
        },
      );
    }
    return container.resolve<AppState>();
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
      if (container.isRegistered<AppState>()) {
        try {
          await container.resolve<AppState>().shutdownForExit();
        } catch (_) {}
      }
      await container.dispose();
    } finally {
      _bootstrapped = false;
      _bootstrapFuture = null;
      _shutdownFuture = null;
      _shutDown = false;
    }
  }
}
