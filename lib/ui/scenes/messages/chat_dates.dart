import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';

class ChatDateDivider {
  ChatDateDivider._();

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String label(BuildContext context, DateTime t) {
    final s = S.of(context);
    final now = DateTime.now();
    if (sameDay(t, now)) return s.dateToday;
    if (sameDay(t, now.subtract(const Duration(days: 1)))) {
      return s.dateYesterday;
    }
    final w = s.dateWeekday('${t.weekday}');
    return s.dateDividerFull(t.year, t.month, t.day, w);
  }

  static Widget build(BuildContext context, DateTime t) {
    final text = label(context, t);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Expanded(child: Container(height: 1, color: C.border)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: C.greyBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            text,
            style: ts(10, c: C.slate, w: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 1, color: C.border)),
      ]),
    );
  }
}

class ChatRow<T> {
  final T? item;
  final DateTime? divider;

  const ChatRow.message(this.item) : divider = null;
  const ChatRow.divider(this.divider) : item = null;

  bool get isDivider => item == null;
}

List<ChatRow<T>> buildChatRows<T>(
  List<T> items,
  DateTime Function(T) timeOf,
) {
  final rows = <ChatRow<T>>[];
  for (var i = 0; i < items.length; i++) {
    final cur = items[i];
    final older = i + 1 < items.length ? items[i + 1] : null;
    rows.add(ChatRow<T>.message(cur));
    final needDivider = older == null ||
        !ChatDateDivider.sameDay(timeOf(cur), timeOf(older));
    if (needDivider) {
      rows.add(ChatRow<T>.divider(timeOf(cur)));
    }
  }
  return rows;
}
