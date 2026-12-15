library;

const int kIcomLanMaxConnectionInfoAttempts = 4;

enum IcomLanConnectionInfoStatusDecision {
  ignore,
  retrySameSession,
  rejectSession,
}

IcomLanConnectionInfoStatusDecision icomLanConnectionInfoStatusDecision({
  required bool connectionInfoSent,
  required bool hasStreamEndpoints,
  required int errorCode,
  required int disconnectFlag,
}) {
  if (!connectionInfoSent || hasStreamEndpoints) {
    return IcomLanConnectionInfoStatusDecision.ignore;
  }
  return errorCode == 0 && disconnectFlag == 0
      ? IcomLanConnectionInfoStatusDecision.retrySameSession
      : IcomLanConnectionInfoStatusDecision.rejectSession;
}

enum IcomLanConnectionInfoRetryDecision { ignore, retry, exhausted }

IcomLanConnectionInfoRetryDecision icomLanConnectionInfoRetryDecision({
  required bool connectionInfoSent,
  required bool hasStreamEndpoints,
  required int attempts,
}) {
  if (!connectionInfoSent || hasStreamEndpoints) {
    return IcomLanConnectionInfoRetryDecision.ignore;
  }
  return attempts >= kIcomLanMaxConnectionInfoAttempts
      ? IcomLanConnectionInfoRetryDecision.exhausted
      : IcomLanConnectionInfoRetryDecision.retry;
}
