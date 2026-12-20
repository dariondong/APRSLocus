enum UiMaterial {
  none,

  glass,

  mica,

  glassFull;
}

UiMaterial uiMaterialOf(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'glass':
      return UiMaterial.glass;
    case 'mica':
      return UiMaterial.mica;
    case 'glass_full':
      return UiMaterial.glassFull;
  }
  return UiMaterial.none;
}

enum UiLayout {
  classic,

  sheet;
}

UiLayout uiLayoutOf(String? raw) {
  switch ((raw ?? '').trim().toLowerCase()) {
    case 'sheet':
      return UiLayout.sheet;
  }
  return UiLayout.classic;
}

String uiLayoutName(UiLayout l) =>
    l == UiLayout.sheet ? 'sheet' : '';

String uiMaterialName(UiMaterial m) {
  switch (m) {
    case UiMaterial.glass:
      return 'glass';
    case UiMaterial.mica:
      return 'mica';
    case UiMaterial.glassFull:
      return 'glass_full';
    case UiMaterial.none:
      return '';
  }
}
