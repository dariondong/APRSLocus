library;

import 'dart:io' show InternetAddress, InternetAddressType;

int icomLanClientIdForEndpoint({
  InternetAddress? localAddress,
  required int localPort,
}) {
  if (localPort <= 0 || localPort > 0xffff) {
    throw ArgumentError('localPort must be a bound UDP port');
  }
  if (localAddress != null &&
      localAddress.type == InternetAddressType.IPv4 &&
      localAddress.rawAddress.any((byte) => byte != 0)) {
    final octets = localAddress.rawAddress;
    return ((octets[2] & 0xff) << 24) |
        ((octets[3] & 0xff) << 16) |
        localPort;
  }
  return 0x00010000 | localPort;
}
