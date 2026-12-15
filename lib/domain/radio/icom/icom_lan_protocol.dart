library;

import 'dart:typed_data';

class IcomLanProtocolException implements Exception {
  IcomLanProtocolException(this.message);

  final String message;

  @override
  String toString() => 'IcomLanProtocolException: $message';
}

const int kIcomLanBaseHeaderSize = 0x10;

class IcomLanBytes {
  IcomLanBytes._();

  static void _require(Uint8List data, int offset, int width, String what) {
    if (offset < 0 || offset + width > data.length) {
      throw IcomLanProtocolException(
          '$what: need $width byte(s) at offset 0x${offset.toRadixString(16)}, '
          'but frame is ${data.length} byte(s)');
    }
  }

  static int readUInt16Le(Uint8List d, int off) {
    _require(d, off, 2, 'readUInt16Le');
    return d[off] | (d[off + 1] << 8);
  }

  static int readUInt16Be(Uint8List d, int off) {
    _require(d, off, 2, 'readUInt16Be');
    return (d[off] << 8) | d[off + 1];
  }

  static int readInt32Le(Uint8List d, int off) {
    _require(d, off, 4, 'readInt32Le');
    final v = d[off] |
        (d[off + 1] << 8) |
        (d[off + 2] << 16) |
        (d[off + 3] << 24);
    return v & 0xffffffff;
  }

  static int readInt32Be(Uint8List d, int off) {
    _require(d, off, 4, 'readInt32Be');
    final v = (d[off] << 24) |
        (d[off + 1] << 16) |
        (d[off + 2] << 8) |
        d[off + 3];
    return v & 0xffffffff;
  }

  static void writeUInt8(Uint8List d, int off, int value) {
    _requireUInt('value', value, 0xff);
    _require(d, off, 1, 'writeUInt8');
    d[off] = value;
  }

  static void writeUInt16Le(Uint8List d, int off, int value) {
    _requireUInt('value', value, 0xffff);
    _require(d, off, 2, 'writeUInt16Le');
    d[off] = value & 0xff;
    d[off + 1] = (value >> 8) & 0xff;
  }

  static void writeUInt16Be(Uint8List d, int off, int value) {
    _requireUInt('value', value, 0xffff);
    _require(d, off, 2, 'writeUInt16Be');
    d[off] = (value >> 8) & 0xff;
    d[off + 1] = value & 0xff;
  }

  static void writeInt32Le(Uint8List d, int off, int value) {
    _requireUInt('value', value, 0xffffffff);
    _require(d, off, 4, 'writeInt32Le');
    d[off] = value & 0xff;
    d[off + 1] = (value >> 8) & 0xff;
    d[off + 2] = (value >> 16) & 0xff;
    d[off + 3] = (value >> 24) & 0xff;
  }

  static void writeInt32Be(Uint8List d, int off, int value) {
    _requireUInt('value', value, 0xffffffff);
    _require(d, off, 4, 'writeInt32Be');
    d[off] = (value >> 24) & 0xff;
    d[off + 1] = (value >> 16) & 0xff;
    d[off + 2] = (value >> 8) & 0xff;
    d[off + 3] = value & 0xff;
  }

  static void _requireUInt(String field, int value, int max) {
    if (value < 0 || value > max) {
      throw IcomLanProtocolException(
          '$field must fit in an unsigned ${max == 0xff ? 8 : (max == 0xffff ? 16 : 32)}-bit value: $value');
    }
  }

  static void requireEnvelope(Uint8List data, int expectedSize,
      {int? expectedReceiverId, String what = 'packet'}) {
    if (data.length != expectedSize) {
      throw IcomLanProtocolException(
          '$what must be $expectedSize byte(s), got ${data.length}');
    }
    final declared = readInt32Le(data, 0x00);
    if (declared != expectedSize) {
      throw IcomLanProtocolException(
          '$what declares length $declared, expected $expectedSize');
    }
    validateReceiverId(readInt32Le(data, 0x0c), expectedReceiverId);
  }

  static void validateReceiverId(int actual, int? expected) {
    if (expected != null && actual != expected) {
      throw IcomLanProtocolException(
          'Datagram receiver ID $actual does not match local ID $expected');
    }
  }
}

class IcomLanPassCode {
  IcomLanPassCode._();

  static final RegExp _trailingWsRe = RegExp(r'\s+$');

  static const int size = 16;

  static const List<int> _printable = [
    0x47, 0x5d, 0x4c, 0x42, 0x66, 0x20, 0x23, 0x46, 0x4e, 0x57,
    0x45, 0x3d, 0x67, 0x76, 0x60, 0x41, 0x62, 0x39, 0x59, 0x2d,
    0x68, 0x7e, 0x7c, 0x65, 0x7d, 0x49, 0x29, 0x72, 0x73, 0x78,
    0x21, 0x6e, 0x5a, 0x5e, 0x4a, 0x3e, 0x71, 0x2c, 0x2a, 0x54,
    0x3c, 0x3a, 0x63, 0x4f, 0x43, 0x75, 0x27, 0x79, 0x5b, 0x35,
    0x70, 0x48, 0x6b, 0x56, 0x6f, 0x34, 0x32, 0x6c, 0x30, 0x61,
    0x6d, 0x7b, 0x2f, 0x4b, 0x64, 0x38, 0x2b, 0x2e, 0x50, 0x40,
    0x3f, 0x55, 0x33, 0x37, 0x25, 0x77, 0x24, 0x26, 0x74, 0x6a,
    0x28, 0x53, 0x4d, 0x69, 0x22, 0x5c, 0x44, 0x31, 0x36, 0x58,
    0x3b, 0x7a, 0x51, 0x5f, 0x52,
  ];

  static Uint8List encode(String value) {
    final encoded = ascii(value, size, 'credential');
    final out = Uint8List(size);
    for (var i = 0; i < encoded.length; i++) {
      var tableIndex = (encoded[i] + i) & 0xff;
      if (tableIndex > 126) {
        tableIndex = 32 + tableIndex % 127;
      }
      out[i] = tableIndex < 32 ? 0 : _printable[tableIndex - 32];
    }
    return out;
  }

  static Uint8List ascii(String value, int maxLength, String fieldName) {
    for (final code in value.codeUnits) {
      if (code > 0x7f) {
        throw IcomLanProtocolException('$fieldName must contain US-ASCII only');
      }
    }
    if (value.length > maxLength) {
      throw IcomLanProtocolException(
          '$fieldName must be at most $maxLength bytes, got ${value.length}');
    }
    return Uint8List.fromList(value.codeUnits);
  }

  static String decodeAscii(Uint8List data, int offset, int length) {
    var end = offset + length;
    for (var i = offset; i < offset + length; i++) {
      if (data[i] == 0) {
        end = i;
        break;
      }
    }
    final text = String.fromCharCodes(data.sublist(offset, end));
    return text.replaceAll(_trailingWsRe, '');
  }
}

class IcomLanAuthHeader {
  const IcomLanAuthHeader({
    required this.type,
    required this.sequence,
    required this.senderId,
    required this.receiverId,
    required this.requestReply,
    required this.requestType,
    required this.innerSequence,
    required this.tokenRequest,
    required this.token,
  });

  final int type;
  final int sequence;
  final int senderId;
  final int receiverId;
  final int requestReply;
  final int requestType;
  final int innerSequence;
  final int tokenRequest;
  final int token;
}

void writeAuthHeader(Uint8List destination, int packetSize, IcomLanAuthHeader h) {
  if (destination.length != packetSize) {
    throw IcomLanProtocolException(
        'Destination size ${destination.length} does not match packet size $packetSize');
  }
  if (packetSize < 0x20) {
    throw IcomLanProtocolException('Authenticated packet must be at least 32 bytes');
  }
  writeBaseHeader(destination, packetSize,
      type: h.type,
      sequence: h.sequence,
      senderId: h.senderId,
      receiverId: h.receiverId);
  IcomLanBytes.writeUInt16Be(
      destination, 0x12, packetSize - kIcomLanBaseHeaderSize);
  IcomLanBytes.writeUInt8(destination, 0x14, h.requestReply);
  IcomLanBytes.writeUInt8(destination, 0x15, h.requestType);
  IcomLanBytes.writeUInt16Be(destination, 0x16, h.innerSequence);
  IcomLanBytes.writeUInt16Be(destination, 0x1a, h.tokenRequest);
  IcomLanBytes.writeInt32Be(destination, 0x1c, h.token);
}

IcomLanAuthHeader decodeAuthHeader(Uint8List data, int expectedPacketSize,
    {int? expectedReceiverId}) {
  if (expectedPacketSize < 0x20) {
    throw IcomLanProtocolException('Authenticated packet must be at least 32 bytes');
  }
  IcomLanBytes.requireEnvelope(data, expectedPacketSize,
      expectedReceiverId: expectedReceiverId, what: 'Authenticated packet');
  final payloadSize = IcomLanBytes.readUInt16Be(data, 0x12);
  final expectedPayload = expectedPacketSize - kIcomLanBaseHeaderSize;
  if (payloadSize != expectedPayload) {
    throw IcomLanProtocolException(
        'Authenticated packet payload declares $payloadSize bytes, expected $expectedPayload');
  }
  return IcomLanAuthHeader(
    type: IcomLanBytes.readUInt16Le(data, 0x04),
    sequence: IcomLanBytes.readUInt16Le(data, 0x06),
    senderId: IcomLanBytes.readInt32Le(data, 0x08),
    receiverId: IcomLanBytes.readInt32Le(data, 0x0c),
    requestReply: data[0x14],
    requestType: data[0x15],
    innerSequence: IcomLanBytes.readUInt16Be(data, 0x16),
    tokenRequest: IcomLanBytes.readUInt16Be(data, 0x1a),
    token: IcomLanBytes.readInt32Be(data, 0x1c),
  );
}

void writeBaseHeader(
  Uint8List destination,
  int packetSize, {
  required int type,
  required int sequence,
  required int senderId,
  required int receiverId,
}) {
  if (destination.length != packetSize) {
    throw IcomLanProtocolException(
        'Destination size ${destination.length} does not match packet size $packetSize');
  }
  IcomLanBytes.writeInt32Le(destination, 0x00, packetSize);
  IcomLanBytes.writeUInt16Le(destination, 0x04, type);
  IcomLanBytes.writeUInt16Le(destination, 0x06, sequence);
  IcomLanBytes.writeInt32Le(destination, 0x08, senderId);
  IcomLanBytes.writeInt32Le(destination, 0x0c, receiverId);
}

class IcomLanControlPacket {
  const IcomLanControlPacket({
    required this.type,
    required this.sequence,
    required this.senderId,
    required this.receiverId,
  });

  final int type;
  final int sequence;
  final int senderId;
  final int receiverId;

  bool addressedTo(int localId) => receiverId == localId;
}

class IcomLanControlCodec {
  IcomLanControlCodec._();

  static const int packetSize = kIcomLanBaseHeaderSize;

  static const int typeNull = 0x00;
  static const int typeRetransmit = 0x01;
  static const int typeAreYouThere = 0x03;
  static const int typeIAmHere = 0x04;
  static const int typeDisconnect = 0x05;
  static const int typeReady = 0x06;
  static const int typePing = 0x07;

  static Uint8List encode(IcomLanControlPacket packet) {
    final out = Uint8List(packetSize);
    writeBaseHeader(out, packetSize,
        type: packet.type,
        sequence: packet.sequence,
        senderId: packet.senderId,
        receiverId: packet.receiverId);
    return out;
  }

  static IcomLanControlPacket decode(Uint8List data, {int? expectedReceiverId}) {
    IcomLanBytes.requireEnvelope(data, packetSize,
        expectedReceiverId: expectedReceiverId, what: 'Control packet');
    return IcomLanControlPacket(
      type: IcomLanBytes.readUInt16Le(data, 0x04),
      sequence: IcomLanBytes.readUInt16Le(data, 0x06),
      senderId: IcomLanBytes.readInt32Le(data, 0x08),
      receiverId: IcomLanBytes.readInt32Le(data, 0x0c),
    );
  }

  static List<int> decodeRetransmitRequest(Uint8List data,
      {int? expectedReceiverId}) {
    if (data.length < packetSize) {
      throw IcomLanProtocolException(
          'Retransmit request must be at least $packetSize byte(s), got ${data.length}');
    }
    final declared = IcomLanBytes.readInt32Le(data, 0x00);
    if (declared != data.length) {
      throw IcomLanProtocolException(
          'Retransmit request declares length $declared, actual length is ${data.length}');
    }
    final type = IcomLanBytes.readUInt16Le(data, 0x04);
    if (type != typeRetransmit) {
      throw IcomLanProtocolException(
          'Retransmit request type must be $typeRetransmit, got $type');
    }
    IcomLanBytes.validateReceiverId(
        IcomLanBytes.readInt32Le(data, 0x0c), expectedReceiverId);

    if (data.length == packetSize) {
      return [IcomLanBytes.readUInt16Le(data, 0x06)];
    }
    final sequenceBytes = data.length - packetSize;
    if (sequenceBytes.isOdd) {
      throw IcomLanProtocolException(
          'Retransmit sequence list must contain complete 16-bit values');
    }
    final sequences = <int>[];
    for (var offset = packetSize; offset < data.length; offset += 2) {
      sequences.add(IcomLanBytes.readUInt16Le(data, offset));
    }
    return sequences;
  }
}

class IcomLanPingPacket {
  const IcomLanPingPacket({
    required this.sequence,
    required this.senderId,
    required this.receiverId,
    required this.isReply,
    required this.timestampBits,
  });

  final int sequence;
  final int senderId;
  final int receiverId;
  final bool isReply;

  final int timestampBits;
}

enum IcomLanCivChannelAction {
  close(0x00),
  open(0x04);

  const IcomLanCivChannelAction(this.wireValue);

  final int wireValue;
}

class IcomLanCivOpenClosePacket {
  const IcomLanCivOpenClosePacket({
    required this.sequence,
    required this.senderId,
    required this.receiverId,
    required this.civSequence,
    required this.action,
  });

  final int sequence;
  final int senderId;
  final int receiverId;
  final int civSequence;
  final IcomLanCivChannelAction action;
}

class IcomLanLoginResponse {
  const IcomLanLoginResponse({
    required this.header,
    required this.authStartId,
    required this.errorCode,
    required this.connectionName,
  });

  final IcomLanAuthHeader header;
  final int authStartId;
  final int errorCode;
  final String connectionName;

  bool get isAuthenticated => errorCode == 0;
}

class IcomLanTokenPacket {
  const IcomLanTokenPacket({required this.header, required this.responseCode});

  final IcomLanAuthHeader header;
  final int responseCode;

  bool get isSuccessfulRenewal =>
      header.type == IcomLanHandshakeCodec.responseType &&
      header.requestReply == IcomLanHandshakeCodec.requestReplyResponse &&
      header.requestType == IcomLanHandshakeCodec.tokenRequestRenewal &&
      responseCode == 0;
}

class IcomLanStatusPacket {
  const IcomLanStatusPacket({
    required this.header,
    required this.errorCode,
    required this.disconnectFlag,
    required this.civPort,
    required this.audioPort,
  });

  final IcomLanAuthHeader header;
  final int errorCode;
  final int disconnectFlag;
  final int civPort;
  final int audioPort;

  bool get isAuthenticated => errorCode == 0;
  bool get isConnected => disconnectFlag == 0;
}

class IcomLanHandshakeCodec {
  IcomLanHandshakeCodec._();

  static const int pingPacketSize = 0x15;
  static const int civOpenClosePacketSize = 0x16;
  static const int tokenPacketSize = 0x40;
  static const int statusPacketSize = 0x50;
  static const int loginResponsePacketSize = 0x60;
  static const int loginRequestPacketSize = 0x80;

  static const int responseType = 0x01;
  static const int requestReplyRequest = 0x01;
  static const int requestReplyResponse = 0x02;

  static const int tokenRequestDelete = 0x01;
  static const int tokenRequestConfirm = 0x02;
  static const int tokenRequestDisconnect = 0x04;
  static const int tokenRequestRenewal = 0x05;

  static const int _pingType = 0x07;
  static const int _pingRequest = 0x00;
  static const int _pingReply = 0x01;
  static const int _civOpenCloseMarker = 0xc0;
  static const int _tokenResetCapabilityOffset = 0x24;
  static const int _tokenResetCapability = 0x0798;

  static Uint8List encodePing(IcomLanPingPacket packet) {
    final out = Uint8List(pingPacketSize);
    writeBaseHeader(out, pingPacketSize,
        type: _pingType,
        sequence: packet.sequence,
        senderId: packet.senderId,
        receiverId: packet.receiverId);
    IcomLanBytes.writeUInt8(out, 0x10, packet.isReply ? _pingReply : _pingRequest);
    IcomLanBytes.writeInt32Le(out, 0x11, packet.timestampBits);
    return out;
  }

  static IcomLanPingPacket decodePing(Uint8List data, {int? expectedReceiverId}) {
    if (data.length != pingPacketSize) {
      throw IcomLanProtocolException(
          'Ping packet must be $pingPacketSize byte(s), got ${data.length}');
    }
    final declaredLength = IcomLanBytes.readInt32Le(data, 0x00);
    if (declaredLength != 0 && declaredLength != pingPacketSize) {
      throw IcomLanProtocolException(
          'Ping packet declares length $declaredLength, expected 0 or $pingPacketSize');
    }
    IcomLanBytes.validateReceiverId(
        IcomLanBytes.readInt32Le(data, 0x0c), expectedReceiverId);
    final type = IcomLanBytes.readUInt16Le(data, 0x04);
    if (type != _pingType) {
      throw IcomLanProtocolException(
          'Ping packet type must be $_pingType, got $type');
    }
    final reply = data[0x10];
    if (reply != _pingRequest && reply != _pingReply) {
      throw IcomLanProtocolException(
          'Ping reply marker must be 0 or 1, got $reply');
    }
    return IcomLanPingPacket(
      sequence: IcomLanBytes.readUInt16Le(data, 0x06),
      senderId: IcomLanBytes.readInt32Le(data, 0x08),
      receiverId: IcomLanBytes.readInt32Le(data, 0x0c),
      isReply: reply == _pingReply,
      timestampBits: IcomLanBytes.readInt32Le(data, 0x11),
    );
  }

  static Uint8List encodeCivOpenClose(IcomLanCivOpenClosePacket packet) {
    final out = Uint8List(civOpenClosePacketSize);
    writeBaseHeader(out, civOpenClosePacketSize,
        type: 0,
        sequence: packet.sequence,
        senderId: packet.senderId,
        receiverId: packet.receiverId);
    IcomLanBytes.writeUInt8(out, 0x10, _civOpenCloseMarker);
    IcomLanBytes.writeUInt16Le(out, 0x11, 1);
    IcomLanBytes.writeUInt16Be(out, 0x13, packet.civSequence);
    IcomLanBytes.writeUInt8(out, 0x15, packet.action.wireValue);
    return out;
  }

  static IcomLanCivOpenClosePacket decodeCivOpenClose(Uint8List data,
      {int? expectedReceiverId}) {
    IcomLanBytes.requireEnvelope(data, civOpenClosePacketSize,
        expectedReceiverId: expectedReceiverId,
        what: 'CI-V open/close packet');
    final type = IcomLanBytes.readUInt16Le(data, 0x04);
    if (type != 0) {
      throw IcomLanProtocolException(
          'CI-V open/close packet type must be 0, got $type');
    }
    final marker = data[0x10];
    if (marker != _civOpenCloseMarker) {
      throw IcomLanProtocolException(
          'CI-V open/close marker must be 0xc0, got 0x${marker.toRadixString(16)}');
    }
    final payloadLength = IcomLanBytes.readUInt16Le(data, 0x11);
    if (payloadLength != 1) {
      throw IcomLanProtocolException(
          'CI-V open/close payload must be 1 byte, got $payloadLength');
    }
    final actionByte = data[0x15];
    IcomLanCivChannelAction? action;
    for (final candidate in IcomLanCivChannelAction.values) {
      if (candidate.wireValue == actionByte) {
        action = candidate;
        break;
      }
    }
    if (action == null) {
      throw IcomLanProtocolException(
          'Unknown CI-V open/close action 0x${actionByte.toRadixString(16)}');
    }
    return IcomLanCivOpenClosePacket(
      sequence: IcomLanBytes.readUInt16Le(data, 0x06),
      senderId: IcomLanBytes.readInt32Le(data, 0x08),
      receiverId: IcomLanBytes.readInt32Le(data, 0x0c),
      civSequence: IcomLanBytes.readUInt16Be(data, 0x13),
      action: action,
    );
  }

  static Uint8List encodeLoginRequest({
    required int sequence,
    required int senderId,
    required int receiverId,
    required int innerSequence,
    required int tokenRequest,
    required int token,
    required String username,
    required String password,
    required String clientName,
  }) {
    final out = Uint8List(loginRequestPacketSize);
    writeAuthHeader(
      out,
      loginRequestPacketSize,
      IcomLanAuthHeader(
        type: 0,
        sequence: sequence,
        senderId: senderId,
        receiverId: receiverId,
        requestReply: requestReplyRequest,
        requestType: 0,
        innerSequence: innerSequence,
        tokenRequest: tokenRequest,
        token: token,
      ),
    );
    out.setRange(0x40, 0x50, IcomLanPassCode.encode(username));
    out.setRange(0x50, 0x60, IcomLanPassCode.encode(password));
    final name = IcomLanPassCode.ascii(clientName, IcomLanPassCode.size, 'clientName');
    out.setRange(0x60, 0x60 + name.length, name);
    return out;
  }

  static IcomLanLoginResponse decodeLoginResponse(Uint8List data,
      {int? expectedReceiverId}) {
    final header = decodeAuthHeader(data, loginResponsePacketSize,
        expectedReceiverId: expectedReceiverId);
    return IcomLanLoginResponse(
      header: header,
      authStartId: IcomLanBytes.readUInt16Be(data, 0x20),
      errorCode: IcomLanBytes.readInt32Le(data, 0x30),
      connectionName: IcomLanPassCode.decodeAscii(data, 0x40, IcomLanPassCode.size),
    );
  }

  static Uint8List encodeTokenConfirm({
    required int sequence,
    required int senderId,
    required int receiverId,
    required int innerSequence,
    required int tokenRequest,
    required int token,
  }) =>
      _encodeTokenRequest(
        sequence: sequence,
        senderId: senderId,
        receiverId: receiverId,
        requestType: tokenRequestConfirm,
        innerSequence: innerSequence,
        tokenRequest: tokenRequest,
        token: token,
      );

  static Uint8List encodeTokenRenewal({
    required int sequence,
    required int senderId,
    required int receiverId,
    required int innerSequence,
    required int tokenRequest,
    required int token,
  }) =>
      _encodeTokenRequest(
        sequence: sequence,
        senderId: senderId,
        receiverId: receiverId,
        requestType: tokenRequestRenewal,
        innerSequence: innerSequence,
        tokenRequest: tokenRequest,
        token: token,
      );

  static Uint8List encodeTokenDelete({
    required int sequence,
    required int senderId,
    required int receiverId,
    required int innerSequence,
    required int tokenRequest,
    required int token,
  }) =>
      _encodeTokenRequest(
        sequence: sequence,
        senderId: senderId,
        receiverId: receiverId,
        requestType: tokenRequestDelete,
        innerSequence: innerSequence,
        tokenRequest: tokenRequest,
        token: token,
      );

  static IcomLanTokenPacket decodeTokenPacket(Uint8List data,
      {int? expectedReceiverId}) {
    final header = decodeAuthHeader(data, tokenPacketSize,
        expectedReceiverId: expectedReceiverId);
    return IcomLanTokenPacket(
      header: header,
      responseCode: IcomLanBytes.readInt32Be(data, 0x30),
    );
  }

  static IcomLanStatusPacket decodeStatusPacket(Uint8List data,
      {int? expectedReceiverId}) {
    final header = decodeAuthHeader(data, statusPacketSize,
        expectedReceiverId: expectedReceiverId);
    return IcomLanStatusPacket(
      header: header,
      errorCode: IcomLanBytes.readInt32Le(data, 0x30),
      disconnectFlag: data[0x40],
      civPort: IcomLanBytes.readUInt16Be(data, 0x42),
      audioPort: IcomLanBytes.readUInt16Be(data, 0x46),
    );
  }

  static Uint8List _encodeTokenRequest({
    required int sequence,
    required int senderId,
    required int receiverId,
    required int requestType,
    required int innerSequence,
    required int tokenRequest,
    required int token,
  }) {
    final out = Uint8List(tokenPacketSize);
    writeAuthHeader(
      out,
      tokenPacketSize,
      IcomLanAuthHeader(
        type: 0,
        sequence: sequence,
        senderId: senderId,
        receiverId: receiverId,
        requestReply: requestReplyRequest,
        requestType: requestType,
        innerSequence: innerSequence,
        tokenRequest: tokenRequest,
        token: token,
      ),
    );
    IcomLanBytes.writeUInt16Be(out, _tokenResetCapabilityOffset, _tokenResetCapability);
    return out;
  }
}

class IcomLanConnectionParameters {
  const IcomLanConnectionParameters({
    required this.sequence,
    required this.senderId,
    required this.receiverId,
    required this.innerSequence,
    required this.tokenRequest,
    required this.token,
    required this.radioIdentityBlock,
    required this.radioName,
    required this.username,
    required this.localCivPort,
    required this.localAudioPort,
    this.receiveEnabled = true,
    this.transmitEnabled = false,
    this.receiveSampleRateHz = IcomLanAudioCodec.sampleRateHz,
    this.transmitSampleRateHz = IcomLanAudioCodec.sampleRateHz,
    this.transmitBufferSamples = IcomLanConnectionInfoCodec.defaultTxBufferSamples,
  });

  final int sequence;
  final int senderId;
  final int receiverId;
  final int innerSequence;
  final int tokenRequest;
  final int token;
  final Uint8List radioIdentityBlock;
  final String radioName;
  final String username;
  final int localCivPort;
  final int localAudioPort;
  final bool receiveEnabled;
  final bool transmitEnabled;
  final int receiveSampleRateHz;
  final int transmitSampleRateHz;
  final int transmitBufferSamples;
}

class IcomLanConnectionInfo {
  const IcomLanConnectionInfo({
    required this.header,
    required this.radioIdentityBlock,
    required this.radioName,
    required this.isBusy,
    required this.busyClientName,
  });

  final IcomLanAuthHeader header;
  final Uint8List radioIdentityBlock;
  final String radioName;
  final bool isBusy;

  final String? busyClientName;
}

class IcomLanConnectionInfoCodec {
  IcomLanConnectionInfoCodec._();

  static const int packetSize = 0x90;
  static const int identityBlockSize = 0x20;
  static const int radioNameSize = 0x20;
  static const int codecLpcmMono16Bit = 0x04;

  static const int defaultTxBufferSamples = 0xf0;

  static const int _requestTypeConnection = 0x03;
  static const int _convertAudio = 0x01;

  static Uint8List initialClientIdentityBlock() {
    final out = Uint8List(identityBlockSize);
    out[0x06] = 0x10;
    out[0x07] = 0x80;
    return out;
  }

  static Uint8List encodeParameters(IcomLanConnectionParameters p) {
    if (p.radioIdentityBlock.length != identityBlockSize) {
      throw IcomLanProtocolException(
          'radioIdentityBlock must be $identityBlockSize bytes');
    }
    if (p.localCivPort <= 0 || p.localCivPort > 0xffff) {
      throw IcomLanProtocolException('localCivPort must be a valid UDP port');
    }
    if (p.localAudioPort <= 0 || p.localAudioPort > 0xffff) {
      throw IcomLanProtocolException('localAudioPort must be a valid UDP port');
    }
    final out = Uint8List(packetSize);
    writeAuthHeader(
      out,
      packetSize,
      IcomLanAuthHeader(
        type: 0,
        sequence: p.sequence,
        senderId: p.senderId,
        receiverId: p.receiverId,
        requestReply: IcomLanHandshakeCodec.requestReplyRequest,
        requestType: _requestTypeConnection,
        innerSequence: p.innerSequence,
        tokenRequest: p.tokenRequest,
        token: p.token,
      ),
    );
    out.setRange(0x20, 0x40, p.radioIdentityBlock);
    final name = IcomLanPassCode.ascii(p.radioName, radioNameSize, 'radioName');
    out.setRange(0x40, 0x40 + name.length, name);
    out.setRange(0x60, 0x70, IcomLanPassCode.encode(p.username));
    out[0x70] = p.receiveEnabled ? 1 : 0;
    out[0x71] = p.transmitEnabled ? 1 : 0;
    out[0x72] = codecLpcmMono16Bit;
    out[0x73] = codecLpcmMono16Bit;
    IcomLanBytes.writeInt32Be(out, 0x74, p.receiveSampleRateHz);
    IcomLanBytes.writeInt32Be(out, 0x78, p.transmitSampleRateHz);
    IcomLanBytes.writeInt32Be(out, 0x7c, p.localCivPort);
    IcomLanBytes.writeInt32Be(out, 0x80, p.localAudioPort);
    IcomLanBytes.writeInt32Be(out, 0x84, p.transmitBufferSamples);
    out[0x88] = _convertAudio;
    return out;
  }

  static IcomLanConnectionInfo decodeAnnouncement(Uint8List data,
      {int? expectedReceiverId}) {
    final header = decodeAuthHeader(data, packetSize,
        expectedReceiverId: expectedReceiverId);
    final isBusy = data[0x60] != 0;
    return IcomLanConnectionInfo(
      header: header,
      radioIdentityBlock:
          Uint8List.fromList(data.sublist(0x20, 0x20 + identityBlockSize)),
      radioName: IcomLanPassCode.decodeAscii(data, 0x40, radioNameSize),
      isBusy: isBusy,
      busyClientName: isBusy
          ? IcomLanPassCode.decodeAscii(data, 0x64, radioNameSize)
          : null,
    );
  }
}

class IcomLanAudioHeader {
  const IcomLanAudioHeader({
    this.type = 0,
    required this.sequence,
    required this.senderId,
    required this.receiverId,
    required this.identity,
    required this.audioSequence,
    this.unused = 0,
    required this.payloadLength,
  });

  final int type;
  final int sequence;
  final int senderId;
  final int receiverId;
  final int identity;
  final int audioSequence;
  final int unused;
  final int payloadLength;

  int get packetLength => IcomLanAudioCodec.headerSize + payloadLength;
}

class IcomLanAudioPacket {
  const IcomLanAudioPacket({required this.header, required this.pcmPayload});

  final IcomLanAudioHeader header;
  final Uint8List pcmPayload;
}

class IcomLanAudioCodec {
  IcomLanAudioCodec._();

  static const int headerSize = 0x18;

  static const int sampleRateHz = 12000;

  static const int samplesPerPacket = 0xf0;

  static const int bytesPerSample = 2;

  static const int bytesPerPacket = samplesPerPacket * bytesPerSample;

  static const int identityFor160BytePayload = 0x8197;

  static const int identityForOtherPayloads = 0x8000;

  static int transmitIdentity(int payloadLength) =>
      payloadLength == 0xa0 ? identityFor160BytePayload : identityForOtherPayloads;

  static Uint8List encode({
    required int sequence,
    required int senderId,
    required int receiverId,
    required int audioSequence,
    required Uint8List pcmPayload,
    int type = 0,
    int? identity,
    int unused = 0,
  }) {
    final header = IcomLanAudioHeader(
      type: type,
      sequence: sequence,
      senderId: senderId,
      receiverId: receiverId,
      identity: identity ?? transmitIdentity(pcmPayload.length),
      audioSequence: audioSequence,
      unused: unused,
      payloadLength: pcmPayload.length,
    );
    final out = Uint8List(header.packetLength);
    out.setRange(0, headerSize, encodeHeader(header));
    out.setRange(headerSize, header.packetLength, pcmPayload);
    return out;
  }

  static Uint8List encodeHeader(IcomLanAudioHeader header) {
    final out = Uint8List(headerSize);
    IcomLanBytes.writeInt32Le(out, 0x00, header.packetLength);
    IcomLanBytes.writeUInt16Le(out, 0x04, header.type);
    IcomLanBytes.writeUInt16Le(out, 0x06, header.sequence);
    IcomLanBytes.writeInt32Le(out, 0x08, header.senderId);
    IcomLanBytes.writeInt32Le(out, 0x0c, header.receiverId);
    IcomLanBytes.writeUInt16Be(out, 0x10, header.identity);
    IcomLanBytes.writeUInt16Be(out, 0x12, header.audioSequence);
    IcomLanBytes.writeUInt16Be(out, 0x14, header.unused);
    IcomLanBytes.writeUInt16Be(out, 0x16, header.payloadLength);
    return out;
  }

  static IcomLanAudioHeader decodeHeader(Uint8List data,
      {int? expectedReceiverId}) {
    if (data.length < headerSize) {
      throw IcomLanProtocolException(
          'Audio datagram must contain a $headerSize-byte header, got ${data.length} byte(s)');
    }
    final declaredLength = IcomLanBytes.readInt32Le(data, 0x00);
    if (declaredLength != data.length) {
      throw IcomLanProtocolException(
          'Audio datagram declares length $declaredLength, actual length is ${data.length}');
    }
    final payloadLength = IcomLanBytes.readUInt16Be(data, 0x16);
    if (payloadLength != data.length - headerSize) {
      throw IcomLanProtocolException(
          'Audio payload declares $payloadLength bytes, actual payload is ${data.length - headerSize}');
    }
    final header = IcomLanAudioHeader(
      type: IcomLanBytes.readUInt16Le(data, 0x04),
      sequence: IcomLanBytes.readUInt16Le(data, 0x06),
      senderId: IcomLanBytes.readInt32Le(data, 0x08),
      receiverId: IcomLanBytes.readInt32Le(data, 0x0c),
      identity: IcomLanBytes.readUInt16Be(data, 0x10),
      audioSequence: IcomLanBytes.readUInt16Be(data, 0x12),
      unused: IcomLanBytes.readUInt16Be(data, 0x14),
      payloadLength: payloadLength,
    );
    IcomLanBytes.validateReceiverId(header.receiverId, expectedReceiverId);
    return header;
  }

  static IcomLanAudioPacket decode(Uint8List data, {int? expectedReceiverId}) {
    final header = decodeHeader(data, expectedReceiverId: expectedReceiverId);
    return IcomLanAudioPacket(
      header: header,
      pcmPayload: Uint8List.fromList(data.sublist(headerSize)),
    );
  }
}

class IcomLanCivDatagram {
  const IcomLanCivDatagram({
    this.type = 0,
    required this.sequence,
    required this.senderId,
    required this.receiverId,
    required this.civSequence,
    required this.civFrame,
  });

  final int type;
  final int sequence;
  final int senderId;
  final int receiverId;
  final int civSequence;
  final Uint8List civFrame;
}

class IcomLanCivDatagramCodec {
  IcomLanCivDatagramCodec._();

  static const int headerSize = 0x15;
  static const int civMarker = 0xc1;

  static Uint8List encode(IcomLanCivDatagram packet) {
    if (packet.civFrame.isEmpty) {
      throw IcomLanProtocolException('CI-V frame must not be empty');
    }
    final out = Uint8List(headerSize + packet.civFrame.length);
    IcomLanBytes.writeInt32Le(out, 0x00, out.length);
    IcomLanBytes.writeUInt16Le(out, 0x04, packet.type);
    IcomLanBytes.writeUInt16Le(out, 0x06, packet.sequence);
    IcomLanBytes.writeInt32Le(out, 0x08, packet.senderId);
    IcomLanBytes.writeInt32Le(out, 0x0c, packet.receiverId);
    IcomLanBytes.writeUInt8(out, 0x10, civMarker);
    IcomLanBytes.writeUInt16Le(out, 0x11, packet.civFrame.length);
    IcomLanBytes.writeUInt16Be(out, 0x13, packet.civSequence);
    out.setRange(headerSize, out.length, packet.civFrame);
    return out;
  }

  static IcomLanCivDatagram decode(Uint8List data, {int? expectedReceiverId}) {
    if (data.length <= headerSize) {
      throw IcomLanProtocolException(
          'CI-V datagram must contain a frame after its $headerSize-byte header');
    }
    final declaredLength = IcomLanBytes.readInt32Le(data, 0x00);
    if (declaredLength != data.length) {
      throw IcomLanProtocolException(
          'CI-V datagram declares length $declaredLength, actual length is ${data.length}');
    }
    final type = IcomLanBytes.readUInt16Le(data, 0x04);
    if (type == IcomLanControlCodec.typeRetransmit) {
      throw IcomLanProtocolException(
          'Retransmit request is not a CI-V data envelope');
    }
    if (data[0x10] != civMarker) {
      throw IcomLanProtocolException('CI-V datagram marker must be 0xc1');
    }
    final frameLength = IcomLanBytes.readUInt16Le(data, 0x11);
    if (frameLength != data.length - headerSize) {
      throw IcomLanProtocolException(
          'CI-V frame declares $frameLength bytes, actual frame is ${data.length - headerSize}');
    }
    final datagram = IcomLanCivDatagram(
      type: type,
      sequence: IcomLanBytes.readUInt16Le(data, 0x06),
      senderId: IcomLanBytes.readInt32Le(data, 0x08),
      receiverId: IcomLanBytes.readInt32Le(data, 0x0c),
      civSequence: IcomLanBytes.readUInt16Be(data, 0x13),
      civFrame: Uint8List.fromList(data.sublist(headerSize)),
    );
    IcomLanBytes.validateReceiverId(datagram.receiverId, expectedReceiverId);
    return datagram;
  }
}

class IcomLanCivCommands {
  IcomLanCivCommands._();

  static const int defaultRadioAddress = 0xa4;
  static const int defaultControllerAddress = 0xe0;

  static const int _preamble = 0xfe;
  static const int _terminator = 0xfd;
  static const int _commandTransceiverStatus = 0x1c;
  static const int _subcommandPtt = 0x00;

  static Uint8List buildPttFrame({
    required bool pttOn,
    int radioAddress = defaultRadioAddress,
    int controllerAddress = defaultControllerAddress,
  }) =>
      Uint8List.fromList([
        _preamble,
        _preamble,
        radioAddress,
        controllerAddress,
        _commandTransceiverStatus,
        _subcommandPtt,
        pttOn ? 0x01 : 0x00,
        _terminator,
      ]);

  static Uint8List buildPttQueryFrame({
    int radioAddress = defaultRadioAddress,
    int controllerAddress = defaultControllerAddress,
  }) =>
      Uint8List.fromList([
        _preamble,
        _preamble,
        radioAddress,
        controllerAddress,
        _commandTransceiverStatus,
        _subcommandPtt,
        _terminator,
      ]);

  static bool isPttOffReport(Uint8List civFrame) =>
      civFrame.length >= 7 &&
      civFrame[4] == _commandTransceiverStatus &&
      civFrame[5] == _subcommandPtt &&
      civFrame[6] == 0x00;
}
