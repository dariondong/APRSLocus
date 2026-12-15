import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const double _barWidth = 252;

Future<void> _pumpBar(WidgetTester tester, String title, {required bool expanded}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: _barWidth,
            child: Row(
              key: const ValueKey('bar'),
              children: [
                if (expanded)
                  Expanded(child: _title(title))
                else
                  Flexible(child: _title(title)),
                if (!expanded) const Spacer(),
                Container(
                  key: const ValueKey('count'),
                  height: 26,
                  width: 30,
                  color: Colors.blue,
                ),
                const SizedBox(width: 6),
                Container(
                  key: const ValueKey('manage'),
                  height: 26,
                  width: 60,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _title(String t) => Text(
  t,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: const TextStyle(fontSize: 20),
);

double _rightGap(WidgetTester tester) {
  final bar = tester.getRect(find.byKey(const ValueKey('bar')));
  final manage = tester.getRect(find.byKey(const ValueKey('manage')));
  return bar.right - manage.right;
}

void main() {
  testWidgets('Expanded：尾按钮严格贴右（中文短标题也不例外）', (tester) async {
    for (final title in ['会话', '会话列表', 'Conversations']) {
      await _pumpBar(tester, title, expanded: true);
      expect(
        _rightGap(tester),
        moreOrLessEquals(0, epsilon: 0.01),
        reason: 'title=$title 时尾部按钮未贴右',
      );
    }
  });

  testWidgets('Flexible + Spacer 会把尾按钮顶离右边缘（记录此陷阱）', (tester) async {
    await _pumpBar(tester, '会话', expanded: false);
    expect(_rightGap(tester), greaterThan(1.0));
    await _pumpBar(tester, 'Conversations', expanded: false);
    expect(_rightGap(tester), moreOrLessEquals(0, epsilon: 0.01));
  });

  test('源码守卫：_listHead / _manageHead 不得同时使用 Flexible 与 Spacer', () {
    final src = File('lib/ui/scenes/messages/messages_page.dart').readAsStringSync();
    for (final name in ['_listHead', '_manageHead']) {
      final body = _methodBody(src, name);
      expect(body, contains('Expanded('), reason: '$name 应使用 Expanded');
      expect(body, isNot(contains('Flexible(')),
          reason: '$name 不应使用 Flexible（会让尾按钮不贴右）');
      expect(body, isNot(contains('Spacer()')),
          reason: '$name 不应使用 Spacer（残留空白会落在最右侧）');
    }
  });
}

String _methodBody(String src, String name) {
  final i = src.indexOf('Widget $name(');
  if (i < 0) {
    throw StateError('未找到方法 $name');
  }
  final j = src.indexOf('{', i);
  var depth = 0;
  for (var k = j; k < src.length; k++) {
    final ch = src[k];
    if (ch == '{') depth++;
    if (ch == '}') {
      depth--;
      if (depth == 0) return _strip(src.substring(i, k + 1));
    }
  }
  throw StateError('$name 方法体未闭合');
}

String _strip(String t) {
  final out = StringBuffer();
  var i = 0;
  while (i < t.length) {
    final ch = t[i];
    if (ch == '/' && i + 1 < t.length && t[i + 1] == '/') {
      final j = t.indexOf('\n', i);
      i = j < 0 ? t.length : j;
      continue;
    }
    if (ch == "'" || ch == '"') {
      i++;
      while (i < t.length) {
        if (t[i] == r'\') {
          i += 2;
          continue;
        }
        if (t[i] == ch) {
          i++;
          break;
        }
        i++;
      }
      continue;
    }
    out.write(ch);
    i++;
  }
  return out.toString();
}
