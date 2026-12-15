import '../../interface/dao/packet_dao.dart';
import 'noop_packet_dao.dart'
    if (dart.library.io) 'sqlite_packet_dao.dart' as impl;

PacketDao createPacketDao() => impl.createPacketDao();
