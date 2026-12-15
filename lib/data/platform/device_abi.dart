import 'device_abi_io.dart' if (dart.library.html) 'device_abi_web.dart' as impl;

String? deviceAbi() => impl.deviceAbi();
