library;

import 'icom_lan_rx_session_types.dart';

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
