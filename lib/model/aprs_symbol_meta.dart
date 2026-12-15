class AprsSym {
  static bool isValidSymbol(String table, String sym) {
    if (table.isEmpty || sym.isEmpty) return false;
    final t = table.codeUnitAt(0);
    final c = sym.codeUnitAt(0);
    final okTable =
        t == 0x2f ||
        t == 0x5c ||
        (t >= 0x30 && t <= 0x39) ||
        (t >= 0x41 && t <= 0x5a);
    return okTable && c >= 0x21 && c <= 0x7e;
  }

  static String? iconAsset(String table, String sym) {
    if (!isValidSymbol(table, sym)) return null;
    final t = table.codeUnitAt(0);
    final c = sym.codeUnitAt(0);
    final name = '${t.toRadixString(16)}${c.toRadixString(16)}.png';
    return 'assets/aprs_syms/$name';
  }
}
