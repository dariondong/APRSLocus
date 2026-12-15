import 'dart:async';

import 'package:flutter/widgets.dart';

import '../packet_store.dart';
import '../state.dart';
import '../tile_cache.dart';
import '../track_log.dart';
import 'service_container.dart';

class MainApplication {
  MainApplication._();

  static final MainApplication instance = MainApplication._();

  final ServiceContainer container = ServiceContainer();
  Future<void>? _bootstrapFuture;
  bool _bootstrapped = false;
  bool _shutDown = false;

  bool get isBootstrapped => _bootstrapped;

  Future<void> bootstrap() {
    return _bootstrapFuture ??= _bootstrap();
  }

  Future<void> _bootstrap() async {
    if (_bootstrapped) return;
    WidgetsFlutterBinding.ensureInitialized();
    await TileCache.ensureInit();
    await TrackLogStore.instance.ensureInit();
    container.registerSingleton<PacketStore>(createPacketStore());
    _bootstrapped = true;
  }

  AppState get state {
    if (!container.isRegistered<AppState>()) {
      if (!container.isRegistered<PacketStore>()) {
        container.registerSingleton<PacketStore>(createPacketStore());
      }
      final packetStore = container.resolve<PacketStore>();
      container.registerSingleton<AppState>(
        AppState(packetStore: packetStore),
        onDispose: (value) => value.dispose(),
      );
    }
    return container.resolve<AppState>();
  }

  Future<void> shutdown() async {
    if (_shutDown) return;
    _shutDown = true;
    if (container.isRegistered<AppState>()) {
      final appState = container.resolve<AppState>();
      try {
        await appState.shutdownForExit();
      } catch (_) {}
    }
    await container.dispose();
  }
}
