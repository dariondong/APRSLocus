class InstallMark {
  static const int keepHex = 12;

  static const String label = 'ID:';

  static String? of(String deviceId) {
    final hex = deviceId.trim().toLowerCase().replaceAll(
          RegExp(r'[^0-9a-f]'),
          '',
        );
    if (hex.isEmpty) return null;
    final keep = hex.length <= keepHex ? hex : hex.substring(0, keepHex);
    return '$label$keep';
  }

  static String text(String base, String mark, {int max = 60}) {
    final room = max - mark.length - 1;
    var head = base.trim();
    if (room <= 0) return mark;
    if (head.length > room) head = head.substring(0, room).trim();
    return head.isEmpty ? mark : '$head $mark';
  }
}
