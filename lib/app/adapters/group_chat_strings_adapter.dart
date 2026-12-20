import '../../domain/services/group_chat_strings.dart';
import '../../l10n/app_localizations.dart';

class GroupChatStringsAdapter implements GroupChatStrings {
  GroupChatStringsAdapter({required this.l10n});

  final AppLocalizations Function() l10n;

  @override
  String get grpInviteTitle => l10n().grpInviteTitle;

  @override
  String grpInviteBody(String from, String name) =>
      l10n().grpInviteBody(from, name);

  @override
  String grpSysJoined(String who) => l10n().grpSysJoined(who);

  @override
  String grpSysLeft(String who) => l10n().grpSysLeft(who);
}
