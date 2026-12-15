library;

const String ssidCmdPrefix = '!AL ';

enum SsidCmd {
  activate,

  beacon,

  stop,
}

String ssidCmdCode(SsidCmd c) => switch (c) {
      SsidCmd.activate => 'ACT',
      SsidCmd.beacon => 'BCN',
      SsidCmd.stop => 'STP',
    };

String ssidCmdText(SsidCmd c) => '$ssidCmdPrefix${ssidCmdCode(c)}';

SsidCmd? parseSsidCommand(String text) {
  final t = text.trim().toUpperCase();
  if (!t.startsWith(ssidCmdPrefix.trim().toUpperCase())) return null;
  final rest = t.substring(ssidCmdPrefix.trim().length).trim();
  final word = rest.split(RegExp(r'\s+')).first;
  for (final c in SsidCmd.values) {
    if (ssidCmdCode(c) == word) return c;
  }
  return null;
}
