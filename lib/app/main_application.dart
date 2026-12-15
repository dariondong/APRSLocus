import 'dart:async';

import 'package:flutter/widgets.dart';

import '../impl/dao/packet_dao_factory.dart';
import '../interface/dao/packet_dao.dart';
import '../interface/repository/packet_repository.dart';
import '../repository/packet_repository_impl.dart';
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
    _ensurePacketHistoryRegistered();
    _bootstrapped = true;
  }

  void _ensurePacketHistoryRegistered() {
    if (!container.isRegistered<PacketDao>()) {
      container.registerSingleton<PacketDao>(
        createPacketDao(),
        onDispose: (value) => unawaited(value.close()),
      );
    }
    if (!container.isRegistered<PacketRepository>()) {
      final dao = container.resolve<PacketDao>();
      container.registerSingleton<PacketRepository>(PacketRepositoryImpl(dao));
    }
  }

  AppState get state {
    if (!container.isRegistered<AppState>()) {
      _ensurePacketHistoryRegistered();
      final packetRepository = container.resolve<PacketRepository>();
      container.registerSingleton<AppState>(
        AppState(packetRepository: packetRepository),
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
    if (container.isRegistered<PacketRepository>()) {
      try {
        await container.resolve<PacketRepository>().close();
      } catch (_) {}
    }
    await container.dispose();
  }
}
