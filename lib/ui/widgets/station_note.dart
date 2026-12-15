import 'package:flutter/material.dart';

import 'markdown_view.dart';
import '../theme/theme.dart';

class StationNote extends StatelessWidget {
  final String text;

  final TextStyle? style;

  final IconData? icon;
  final Color? iconColor;

  final int? maxLines;

  const StationNote(
    this.text, {
    super.key,
    this.style,
    this.icon,
    this.iconColor,
    this.maxLines,
  });

  static final RegExp _url = RegExp(
    r'(https?://[^\s]+|www\.[^\s]+)',
    caseSensitive: false,
  );
  static const String _trailing = '.,;:!?)]}>\u3002\uff0c\uff09\uff1b\uff1a';

  @override
  Widget build(BuildContext context) {
    final base = style ?? ts(12, c: C.slate);
    final content = Text.rich(
      TextSpan(children: _spans(context, base)),
      style: base,
      maxLines: maxLines,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
    );
    if (icon == null) return content;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 13, color: iconColor ?? base.color),
        ),
        const SizedBox(width: 5),
        Expanded(child: content),
      ],
    );
  }

  List<InlineSpan> _spans(BuildContext context, TextStyle base) {
    final linkStyle = base.copyWith(
      color: C.blue,
      decoration: TextDecoration.underline,
      decorationColor: C.blue,
    );
    final out = <InlineSpan>[];
    var i = 0;
    for (final m in _url.allMatches(text)) {
      if (m.start > i) {
        out.add(TextSpan(text: text.substring(i, m.start)));
      }
      var raw = m.group(0)!;
      while (raw.isNotEmpty && _trailing.contains(raw[raw.length - 1])) {
        raw = raw.substring(0, raw.length - 1);
      }
      if (raw.isEmpty) continue;
      out.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: GestureDetector(
            onTap: () => openExternal(context, _abs(raw)),
            child: Text(raw, style: linkStyle),
          ),
        ),
      );
      i = m.start + raw.length;
    }
    if (i < text.length) out.add(TextSpan(text: text.substring(i)));
    return out;
  }

  static String _abs(String url) =>
      url.toLowerCase().startsWith('http') ? url : 'https://$url';
}
