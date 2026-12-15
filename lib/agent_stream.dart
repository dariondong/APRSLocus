library;

import 'dart:convert';

import 'agent.dart' show AgentMessage, AgentToolCall;

String? sseData(String line) {
  final t = line.trim();
  if (t.isEmpty || t.startsWith(':')) return null;
  if (!t.startsWith('data:')) return null;
  final v = t.substring(5).trim();
  return v.isEmpty ? null : v;
}

class AgentStreamAssembler {
  final StringBuffer _text = StringBuffer();
  final Map<int, _ToolPart> _tools = {};

  String? error;

  String get text => _text.toString();

  bool get isEmpty => _text.isEmpty && _tools.isEmpty;

  bool feed(String line) {
    final payload = sseData(line);
    if (payload == null || payload == '[DONE]') return false;
    Object? decoded;
    try {
      decoded = jsonDecode(payload);
    } catch (_) {
      return false;
    }
    if (decoded is! Map) return false;
    final err = decoded['error'];
    if (err != null) {
      error = err is Map ? '${err['message'] ?? err}' : '$err';
      return false;
    }
    final choices = decoded['choices'];
    if (choices is! List || choices.isEmpty) return false;
    final first = choices.first;
    if (first is! Map) return false;
    final block = first['delta'] is Map
        ? first['delta'] as Map
        : (first['message'] is Map ? first['message'] as Map : null);
    if (block == null) return false;
    var grew = false;
    final c = block['content'];
    if (c is String && c.isNotEmpty) {
      _text.write(c);
      grew = true;
    }
    final tcs = block['tool_calls'];
    if (tcs is List) {
      for (final raw in tcs) {
        if (raw is! Map) continue;
        final i = int.tryParse('${raw['index']}') ?? _tools.length;
        (_tools[i] ??= _ToolPart()).add(raw);
      }
    }
    return grew;
  }

  AgentMessage build() => AgentMessage(
        role: 'assistant',
        content: _text.toString(),
        toolCalls: [
          for (final i in _tools.keys.toList()..sort()) _tools[i]!.toCall(),
        ],
      );
}

class _ToolPart {
  String id = '';
  final StringBuffer name = StringBuffer();
  final StringBuffer args = StringBuffer();

  void add(Map raw) {
    if (id.isEmpty) {
      final v = raw['id'];
      if (v is String && v.isNotEmpty) id = v;
    }
    final fn = raw['function'];
    if (fn is! Map) return;
    final n = fn['name'];
    if (n is String && n.isNotEmpty && name.isEmpty) name.write(n);
    final a = fn['arguments'];
    if (a is String) args.write(a);
  }

  AgentToolCall toCall() => AgentToolCall.fromJson({
        'id': id.isEmpty ? 'call_${name}_${args.length}' : id,
        'function': {'name': name.toString(), 'arguments': args.toString()},
      });
}
