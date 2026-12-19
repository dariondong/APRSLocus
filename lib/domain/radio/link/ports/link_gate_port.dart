import '../../../../model/blacklist.dart';
import '../../../../model/consent.dart';

abstract interface class LinkConsentPort {
  bool get dataNoticeAccepted;

  void requestDataNotice();

  bool ensureConsent(Set<ConsentScope> want, {void Function()? then});

  bool hasConsent(ConsentScope scope);
}

abstract interface class LinkGuardPort {
  BlacklistHit? get blacklistHit;

  bool get versionBlocked;
}
