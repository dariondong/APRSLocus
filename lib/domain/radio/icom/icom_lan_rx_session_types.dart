library;

import 'icom_lan_protocol.dart' show IcomLanCivCommands;

enum IcomLanChannelRole { control, civ, audio }

class IcomLanRxSessionTiming {
  IcomLanRxSessionTiming({
    this.discoveryPeriodMillis = 500,
    this.discoveryTimeoutMillis = 10000,
    this.pingPeriodMillis = 100,
    this.idleCheckPeriodMillis = 100,
    this.idleAfterMillis = 100,
    this.tokenRenewalMillis = 60000,
    this.watchdogPeriodMillis = 500,
    this.channelTimeoutMillis = 5000,
    this.civChannelTimeoutMillis = 3000,
    this.audioChannelTimeoutMillis = 30000,
    this.audioPostTxGraceMillis = 5000,
    this.streamRecoveryResponseMillis = 3000,
    this.streamRecoveryAttempts = 2,
    this.handshakeStageTimeoutMillis = 10000,
    this.negotiationTimeoutMillis = 45000,
    this.connectionInfoSettleMillis = 3000,
    this.connectionInfoRetryMillis = 10000,
    this.initialReconnectMillis = 1000,
    this.maximumReconnectMillis = 30000,
  }) {
    final values = <int>[
      discoveryPeriodMillis,
      discoveryTimeoutMillis,
      pingPeriodMillis,
      idleCheckPeriodMillis,
      idleAfterMillis,
      tokenRenewalMillis,
      watchdogPeriodMillis,
      channelTimeoutMillis,
      civChannelTimeoutMillis,
      audioChannelTimeoutMillis,
      audioPostTxGraceMillis,
      streamRecoveryResponseMillis,
      handshakeStageTimeoutMillis,
      negotiationTimeoutMillis,
      connectionInfoSettleMillis,
      connectionInfoRetryMillis,
      initialReconnectMillis,
      maximumReconnectMillis,
    ];
    if (values.any((v) => v <= 0)) {
      throw ArgumentError('IC-705 timing values must be positive');
    }
    if (streamRecoveryAttempts <= 0) {
      throw ArgumentError('streamRecoveryAttempts must be positive');
    }
    if (maximumReconnectMillis < initialReconnectMillis) {
      throw ArgumentError(
          'maximumReconnectMillis must be >= initialReconnectMillis');
    }
  }

  final int discoveryPeriodMillis;
  final int discoveryTimeoutMillis;

  final int pingPeriodMillis;
  final int idleCheckPeriodMillis;
  final int idleAfterMillis;
  final int tokenRenewalMillis;
  final int watchdogPeriodMillis;

  final int channelTimeoutMillis;

  final int civChannelTimeoutMillis;

  final int audioChannelTimeoutMillis;

  final int audioPostTxGraceMillis;

  final int streamRecoveryResponseMillis;

  final int streamRecoveryAttempts;

  final int handshakeStageTimeoutMillis;
  final int negotiationTimeoutMillis;

  final int connectionInfoSettleMillis;
  final int connectionInfoRetryMillis;
  final int initialReconnectMillis;
  final int maximumReconnectMillis;
}

class IcomLanRxSessionConfig {
  IcomLanRxSessionConfig({
    required this.radioAddress,
    required this.controlPort,
    required this.username,
    required String password,
    this.clientName = 'APRSdroid',
    this.autoReconnect = true,
    IcomLanRxSessionTiming? timing,
    this.radioCivAddress = IcomLanCivCommands.defaultRadioAddress,
  })  : _password = password,
        timing = timing ?? IcomLanRxSessionTiming() {
    if (controlPort < 1 || controlPort > 0xffff) {
      throw ArgumentError('controlPort must be a valid UDP port');
    }
    if (radioCivAddress < 1 || radioCivAddress > 0xef) {
      throw ArgumentError(
          'radioCivAddress must be a valid CI-V address (0x01..0xEF)');
    }
    if (username.trim().isEmpty) {
      throw ArgumentError('username must not be blank');
    }
    if (username.length > 16) {
      throw ArgumentError('username must be at most 16 characters');
    }
    if (password.length > 16) {
      throw ArgumentError('password must be at most 16 characters');
    }
    if (clientName.trim().isEmpty) {
      throw ArgumentError('clientName must not be blank');
    }
    if (clientName.length > 16) {
      throw ArgumentError('clientName must be at most 16 characters');
    }
    if (!_isAscii(username)) {
      throw ArgumentError('username must contain US-ASCII only');
    }
    if (!_isAscii(password)) {
      throw ArgumentError('password must contain US-ASCII only');
    }
    if (!_isAscii(clientName)) {
      throw ArgumentError('clientName must contain US-ASCII only');
    }
  }

  final String radioAddress;
  final int controlPort;
  final String username;
  final String _password;
  final String clientName;
  final bool autoReconnect;
  final IcomLanRxSessionTiming timing;
  final int radioCivAddress;

  String passwordValue() => _password;

  static bool _isAscii(String value) =>
      value.codeUnits.every((code) => code <= 0x7f);

  @override
  String toString() =>
      'IcomLanRxSessionConfig(radioAddress=$radioAddress, controlPort=$controlPort, '
      'username=<redacted>, password=<redacted>, clientName=$clientName, '
      'autoReconnect=$autoReconnect, '
      'radioCivAddress=${radioCivAddress.toRadixString(16).toUpperCase()})';
}

enum IcomLanRxSessionIssueCode {
  socketIo,
  malformedPacket,
  audioQueueOverflow,
}

enum IcomLanPacketReceiverKind { local, zero, other, absent }

enum IcomLanPacketRejectionKind {
  headerTooShort,
  declaredLengthMismatch,
  receiverZero,
  receiverOther,
  packetCodec,
}

class IcomLanPacketDiagnostic {
  const IcomLanPacketDiagnostic({
    required this.length,
    this.declaredLength,
    this.commonType,
    required this.receiverKind,
    this.payloadLength,
    this.requestReply,
    this.requestType,
    required this.rejection,
  });

  final int length;
  final int? declaredLength;
  final int? commonType;
  final IcomLanPacketReceiverKind receiverKind;
  final int? payloadLength;
  final int? requestReply;
  final int? requestType;
  final IcomLanPacketRejectionKind rejection;
}

class IcomLanRxSessionIssue {
  const IcomLanRxSessionIssue({
    required this.code,
    required this.channel,
    this.packet,
  });

  final IcomLanRxSessionIssueCode code;
  final IcomLanChannelRole? channel;
  final IcomLanPacketDiagnostic? packet;
}

enum IcomLanAudioResetReason {
  udpDiscontinuity,
  sessionRestart,
  streamRecovery,
  audioQueueOverflow,
}

class IcomLanAudioReset {
  const IcomLanAudioReset(this.reason, {this.discontinuity});

  final IcomLanAudioResetReason reason;
  final Object? discontinuity;
}

enum IcomLanStreamRecoveryOutcome { started, succeeded, escalated }

class IcomLanStreamRecoveryEvent {
  const IcomLanStreamRecoveryEvent({
    required this.role,
    required this.outcome,
    required this.attempt,
    required this.ageMillis,
  });

  final IcomLanChannelRole role;
  final IcomLanStreamRecoveryOutcome outcome;
  final int attempt;
  final int ageMillis;
}
