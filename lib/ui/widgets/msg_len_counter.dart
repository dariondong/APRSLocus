import 'dart:convert';

import 'package:flutter/material.dart';

import '../../utils/msg_limit.dart';
import '../theme/theme.dart';
import 'common_widgets.dart';

class MsgLenCounter extends StatelessWidget {
  final TextEditingController controller;

  final String from;

  final String path;

  final String to;

  final String? preview;
  final String? previewSrc;
  final int? radioByteLimit;

  const MsgLenCounter({
    super.key,
    required this.controller,
    required this.from,
    required this.path,
    required this.to,
    this.preview,
    this.previewSrc,
    this.radioByteLimit,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final typed = controller.text.trim();
        final wired =
            (preview != null && previewSrc == typed) ? preview! : typed;
        if (radioByteLimit case final limit?) {
          final used = utf8.encode(wired).length;
          return Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('$used / $limit B',
                  style: ts(10, c: used > limit ? C.red : C.slate)),
            ),
          );
        }
        final fit = MsgLimit.check(
          from: from,
          path: path,
          to: to,
          text: wired,
        );
        final tone = fit.fit == MsgFit.ok
            ? C.grey
            : fit.fit == MsgFit.overSpec
                ? C.orange
                : C.red;
        final icon = fit.fit == MsgFit.ok
            ? Icons.check_circle_outline_rounded
            : fit.fit == MsgFit.overSpec
                ? Icons.warning_amber_rounded
                : Icons.error_rounded;
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
          child: Row(children: [
            Icon(icon, size: 12, color: tone),
            const SizedBox(width: 5),
            Text(
              S.of(context).msgLenCounter(fit.textChars, fit.packetBytes),
              style: ts(9, c: tone),
            ),
          ]),
        );
      },
    );
  }
}
