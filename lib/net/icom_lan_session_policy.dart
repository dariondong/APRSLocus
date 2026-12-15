library;

import 'dart:io' show InternetAddress, InternetAddressType;

import 'icom_lan_rx_session_types.dart';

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

bool shouldSendIcomLanTrackedIdle({
  required int millisSinceLastTracked,
  required int idleAfterMillis,
}) =>
    millisSinceLastTracked >= idleAfterMillis;

int icomLanChannelWatchdogTimeoutMillis(
  IcomLanRxSessionTiming timing,
  IcomLanChannelRole role,
) =>
    switch (role) {
      IcomLanChannelRole.control => timing.channelTimeoutMillis,
      IcomLanChannelRole.civ => timing.civChannelTimeoutMillis,
      IcomLanChannelRole.audio => timing.audioChannelTimeoutMillis,
    };

bool shouldSuppressIcomLanAudioWatchdog({
  required bool pttPossiblyAsserted,
  required int nowMillis,
  required int graceUntilMillis,
}) =>
    pttPossiblyAsserted || nowMillis < graceUntilMillis;

enum IcomLanWatchdogDecision {
  healthy,
  waitForSoftRecovery,
  startSoftRecovery,
  retrySoftRecovery,
  escalate,
}

IcomLanWatchdogDecision icomLanWatchdogDecision({
  required IcomLanChannelRole role,
  required int ageMillis,
  required int timeoutMillis,
  required bool pttPossiblyAsserted,
  required int? activeRecoveryAttempt,
  required bool recoveryDeadlineReached,
  required int maxSoftRecoveryAttempts,
}) {
  if (ageMillis <= timeoutMillis) return IcomLanWatchdogDecision.healthy;
  if (role == IcomLanChannelRole.control) {
    return IcomLanWatchdogDecision.escalate;
  }
  if (role == IcomLanChannelRole.civ && pttPossiblyAsserted) {
    return IcomLanWatchdogDecision.escalate;
  }
  if (activeRecoveryAttempt == null) {
    return IcomLanWatchdogDecision.startSoftRecovery;
  }
  if (!recoveryDeadlineReached) {
    return IcomLanWatchdogDecision.waitForSoftRecovery;
  }
  return activeRecoveryAttempt < maxSoftRecoveryAttempts
      ? IcomLanWatchdogDecision.retrySoftRecovery
      : IcomLanWatchdogDecision.escalate;
}
