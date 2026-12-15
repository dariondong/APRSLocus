import 'package:flutter/material.dart';

import '../theme/theme.dart';
import 'common_widgets.dart';


class HistoryButton extends StatelessWidget {
  final List<String> entries;

  final ValueChanged<String> onPick;

  final String title;

  final ValueChanged<String>? onDelete;

  final VoidCallback? onClear;

  final double iconSize;

  const HistoryButton({
    super.key,
    required this.entries,
    required this.onPick,
    required this.title,
    this.onDelete,
    this.onClear,
    this.iconSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () async {
        final v = await showInputHistory(
          context,
          title: title,
          entries: entries,
          onDelete: onDelete,
          onClear: onClear,
        );
        if (v != null && v.isNotEmpty) onPick(v);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
        child: Tooltip(
          message: title,
          child: Icon(Icons.history_rounded, size: iconSize, color: C.grey),
        ),
      ),
    );
  }
}

Future<String?> showInputHistory(
  BuildContext context, {
  required String title,
  required List<String> entries,
  ValueChanged<String>? onDelete,
  VoidCallback? onClear,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (_) => _HistorySheet(
      title: title,
      entries: entries,
      onDelete: onDelete,
      onClear: onClear,
    ),
  );
}

class _HistorySheet extends StatefulWidget {
  final String title;
  final List<String> entries;
  final ValueChanged<String>? onDelete;
  final VoidCallback? onClear;

  const _HistorySheet({
    required this.title,
    required this.entries,
    this.onDelete,
    this.onClear,
  });

  @override
  State<_HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends State<_HistorySheet> {
  late final List<String> _items = List<String>.from(widget.entries);

  void _remove(String v) {
    widget.onDelete?.call(v);
    setState(() => _items.remove(v));
    if (_items.isEmpty) Navigator.pop(context);
  }

  void _clearAll() {
    widget.onClear?.call();
    setState(_items.clear);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final maxH = MediaQuery.of(context).size.height * 0.5;
    return Container(
      decoration: BoxDecoration(
        color: C.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.history_rounded, size: 16, color: C.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(widget.title,
                    style: ts(13, w: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              if (widget.onClear != null)
                TextButton(
                  onPressed: _clearAll,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    foregroundColor: C.grey,
                  ),
                  child: Text(s.clear, style: ts(11.5, c: C.grey)),
                ),
            ]),
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxH),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _items.length,
                separatorBuilder: (_, _) =>
                    Divider(height: 0.5, color: C.border),
                itemBuilder: (_, i) {
                  final v = _items[i];
                  return InkWell(
                    onTap: () => Navigator.pop(context, v),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(2, 11, 2, 11),
                      child: Row(children: [
                        Expanded(
                          child: Text(
                            v,
                            style: ts(13, c: C.ink, w: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (widget.onDelete != null)
                          InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => _remove(v),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 12),
                              child: Tooltip(
                                message: s.delete,
                                child: Icon(Icons.close_rounded,
                                    size: 15, color: C.greyLight),
                              ),
                            ),
                          ),
                      ]),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}
