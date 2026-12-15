class DiagItem {
  final String label;

  final String detail;

  final bool ok;

  final bool warn;

  const DiagItem(this.label, this.detail, {this.ok = true, this.warn = false});
}

class DiagResult {
  final List<DiagItem> items;
  const DiagResult(this.items);

  bool get ok => items.every((i) => i.ok || i.warn);

  int get failures => items.where((i) => !i.ok).length;

  int get passed => items.where((i) => i.ok && !i.warn).length;

  DiagResult plus(DiagItem i) => DiagResult([...items, i]);

  DiagResult plusAll(Iterable<DiagItem> more) =>
      DiagResult([...items, ...more]);
}
