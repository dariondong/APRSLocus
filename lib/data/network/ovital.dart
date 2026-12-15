library;

import 'ovital_stub.dart' if (dart.library.io) 'ovital_io.dart' as impl;

Future<bool> openInOvital(
  double lat,
  double lng, {
  int port = 57699,
}) =>
    impl.openInOvital(lat, lng, port: port);
