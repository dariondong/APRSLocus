import '../contracts/track_log_dao.dart';
import 'noop_track_log_dao.dart'
    if (dart.library.io) 'sqlite_track_log_dao.dart' as impl;

TrackLogDao createTrackLogDao({String? path}) =>
    impl.createTrackLogDao(path: path);
