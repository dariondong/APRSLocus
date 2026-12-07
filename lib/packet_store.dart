import 'packet_store_base.dart';
import 'packet_store_stub.dart'
    if (dart.library.io) 'packet_store_io.dart' as impl;

export 'packet_store_base.dart';

PacketStore createPacketStore() => impl.createPacketStore();
