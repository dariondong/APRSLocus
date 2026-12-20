import '../../../domain/radio/aprs/aprs_base.dart';
export '../../../domain/radio/aprs/aprs_base.dart';
import 'aprs_stub.dart'
    if (dart.library.io) 'aprs_io.dart'
    if (dart.library.html) 'aprs_web.dart' as impl;

AprsConnector createAprs() => impl.createAprs();
