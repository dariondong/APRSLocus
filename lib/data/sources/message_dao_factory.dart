import '../contracts/message_dao.dart';
import 'noop_message_dao.dart'
    if (dart.library.io) 'sqlite_message_dao.dart' as impl;

MessageDao createMessageDao() => impl.createMessageDao();
