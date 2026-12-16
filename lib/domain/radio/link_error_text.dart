import '../../l10n/app_localizations.dart';

String linkErrorText(AppLocalizations l, String code) {
  final c = code.toLowerCase();
  if (c.contains('no-device')) return l.tncErrNoDevice;
  if (c.contains('no-permission')) return l.audioNeedPermission;
  if (c.contains('tx-disabled')) return l.tncErrNotConnected;
  if (c.contains('read-only')) return l.pkwdwplErrReadOnly;
  if (c.contains('unsupported')) return l.tncErrUnsupported;
  if (c.contains('not-connected')) return l.tncErrNotConnected;
  if (c.contains('open-read')) return l.tncErrOpenRead;
  if (c.contains('open-write')) return l.tncErrOpenWrite;
  if (c.contains('bad-format')) return l.tncErrBadFormat;
  if (c.contains('frame-too-long')) return l.tncErrFrameTooLong;
  if (c.contains('timeout')) return l.tncErrTimeout;
  return code;
}
