library;

import 'dart:typed_data';

import 'icom_lan_protocol.dart';
import 'icom_lan_rx_session_types.dart';

final Set<int> kIcomLanAuthenticatedPacketSizes = {
  IcomLanHandshakeCodec.tokenPacketSize,
  IcomLanHandshakeCodec.statusPacketSize,
  IcomLanHandshakeCodec.loginResponsePacketSize,
  IcomLanConnectionInfoCodec.packetSize,
};

IcomLanPacketDiagnostic icomLanPacketDiagnostic(
    Uint8List data, int localId) {
  final declaredLength =
      data.length >= 4 ? IcomLanBytes.readInt32Le(data, 0) : null;
  final commonType =
      data.length >= 6 ? IcomLanBytes.readUInt16Le(data, 4) : null;
  final receiverKind = data.length < IcomLanControlCodec.packetSize
      ? IcomLanPacketReceiverKind.absent
      : switch (IcomLanBytes.readInt32Le(data, 0x0c)) {
          final id when id == localId => IcomLanPacketReceiverKind.local,
          0 => IcomLanPacketReceiverKind.zero,
          _ => IcomLanPacketReceiverKind.other,
        };
  final rejection = data.length < IcomLanControlCodec.packetSize
      ? IcomLanPacketRejectionKind.headerTooShort
      : declaredLength != data.length
          ? IcomLanPacketRejectionKind.declaredLengthMismatch
          : receiverKind == IcomLanPacketReceiverKind.zero
              ? IcomLanPacketRejectionKind.receiverZero
              : receiverKind == IcomLanPacketReceiverKind.other
                  ? IcomLanPacketRejectionKind.receiverOther
                  : IcomLanPacketRejectionKind.packetCodec;
  final hasAuthenticatedHeader =
      kIcomLanAuthenticatedPacketSizes.contains(data.length);
  return IcomLanPacketDiagnostic(
    length: data.length,
    declaredLength: declaredLength,
    commonType: commonType,
    receiverKind: receiverKind,
    payloadLength: hasAuthenticatedHeader
        ? IcomLanBytes.readUInt16Be(data, 0x12)
        : null,
    requestReply: hasAuthenticatedHeader ? data[0x14] : null,
    requestType: hasAuthenticatedHeader ? data[0x15] : null,
    rejection: rejection,
  );
}

void validateIcomLanCommonEnvelope(Uint8List data, int expectedReceiverId) {
  if (data.length < IcomLanControlCodec.packetSize) {
    throw IcomLanProtocolException('Datagram is shorter than the common Icom header');
  }
  final declaredLength = IcomLanBytes.readInt32Le(data, 0);
  if (declaredLength != data.length) {
    throw IcomLanProtocolException('Datagram length does not match its common header');
  }
  final receiverId = IcomLanBytes.readInt32Le(data, 0x0c);
  if (receiverId != expectedReceiverId) {
    throw IcomLanProtocolException('Datagram receiver ID does not match this channel');
  }
}

bool isIcomLanVariableRetransmit(Uint8List data) =>
    data.length > IcomLanControlCodec.packetSize &&
    data.length % 2 == 0 &&
    IcomLanBytes.readUInt16Le(data, 0x04) == IcomLanControlCodec.typeRetransmit;

bool looksLikeIcomLanAudio(Uint8List data) {
  try {
    return data.length > IcomLanAudioCodec.headerSize &&
        IcomLanBytes.readInt32Le(data, 0) == data.length &&
        IcomLanBytes.readUInt16Le(data, 0x04) !=
            IcomLanControlCodec.typeRetransmit &&
        IcomLanBytes.readUInt16Be(data, 0x16) ==
            data.length - IcomLanAudioCodec.headerSize;
  } catch (_) {
    return false;
  }
}
