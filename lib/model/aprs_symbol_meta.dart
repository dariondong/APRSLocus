class AprsSym {
  static const String atlasAsset = 'assets/aprs_syms_atlas/aprs_syms.webp';
  static const int atlasCols = 16;
  static const int atlasRows = 14;
  static const int cellSize = 24;
  static const int cellPadding = 1;
  static const int cellStride = 26;
  static const int atlasWidth = atlasCols * cellStride;
  static const int atlasHeight = atlasRows * cellStride;
  static const int slotCount = atlasCols * atlasRows;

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

  static int baseSlot(String table, String sym) {
    if (!isValidSymbol(table, sym)) return -1;
    final t = table.codeUnitAt(0);
    final offset = sym.codeUnitAt(0) - 0x21;
    return t == 0x2f ? offset : 94 + offset;
  }

  static int overlaySlot(String table) {
    if (table.isEmpty) return -1;
    final t = table.codeUnitAt(0);
    if (t >= 0x30 && t <= 0x39) return 188 + (t - 0x30);
    if (t >= 0x41 && t <= 0x5a) return 198 + (t - 0x41);
    return -1;
  }
}
