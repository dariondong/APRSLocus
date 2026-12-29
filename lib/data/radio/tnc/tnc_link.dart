import '../../../domain/radio/tnc/tnc_base.dart';
export '../../../domain/radio/tnc/tnc_base.dart';
import 'tnc_stub.dart'
    if (dart.library.io) 'tnc_io.dart'
    if (dart.library.html) 'tnc_web.dart' as impl;

TncTransport createTncTransport() => impl.createTncTransport();

TncTransport createPkwdwplTransport() => impl.createPkwdwplTransport();

TncTransport createBoxTransport() => impl.createBoxTransport();

TncTransport createK10Transport() => impl.createK10Transport();

Future<void> holdK10TransportForReconnect(TncTransport transport, bool hold) =>
    impl.holdK10TransportForReconnect(transport, hold);

Future<List<TncDevice>> listK10Devices(TncTransport transport, {bool usbOnly = false}) =>
    impl.listK10Devices(transport, usbOnly: usbOnly);

TncTransport createGpsTransport() => impl.createGpsTransport();
