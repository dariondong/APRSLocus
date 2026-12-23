import 'dart:async';

import 'package:flutter/foundation.dart';

import 'aprs_line_parser.dart';

abstract class AprsConnector with ChangeNotifier {
  bool connected = false;
  String server = '';
  int port = 14580;
  String? wsUrl;
  String callsign = 'BV2AAA';
  String passcode = '-1';

  String account = '';
  String password = '';

  String filter = 'r/39.90/116.40/300';
  String sourceTag = 'aprsis';
  bool fromAcn = false;
  int droppedCount = 0;

  bool get supportsAccountLogin => false;

  bool get emitsParsedBatches => false;

  void setIgnoredCalls(Set<String> calls) {}

  String get authSegment {
    if (!supportsAccountLogin) return '';
    final a = account.trim();
    if (a.isEmpty || password.isEmpty) return '';
    return ' auth $a $password';
  }
  int rxCount = 0;
  void Function(String line)? onLine;
  void Function()? onDisconnected;

  final StreamController<String> _linesController =
      StreamController<String>.broadcast();
  final StreamController<List<ParsedAprsLine>> _parsedBatchesController =
      StreamController<List<ParsedAprsLine>>.broadcast();
  final StreamController<void> _disconnectedController =
      StreamController<void>.broadcast();

  Stream<String> get lines => _linesController.stream;
  Stream<List<ParsedAprsLine>> get parsedBatches =>
      _parsedBatchesController.stream;
  Stream<void> get disconnectedEvents => _disconnectedController.stream;
  bool get hasLineListeners => _linesController.hasListener || onLine != null;

  bool _disposed = false;

  @protected
  void emitLine(String line) {
    if (!_disposed && !_linesController.isClosed) {
      _linesController.add(line);
    }
    onLine?.call(line);
  }

  @protected
  void emitParsedBatch(List<ParsedAprsLine> batch) {
    if (_disposed || batch.isEmpty) return;
    if (!_parsedBatchesController.isClosed) {
      _parsedBatchesController.add(batch);
    }
    if (hasLineListeners) {
      for (final item in batch) {
        emitLine(item.raw);
      }
    }
  }

  @protected
  void emitDisconnected() {
    if (!_disposed && !_disconnectedController.isClosed) {
      _disconnectedController.add(null);
    }
    onDisconnected?.call();
    if (!_disposed) notifyListeners();
  }

  @protected
  void notifyStateChanged() {
    if (!_disposed) notifyListeners();
  }

  Future<bool> connect();
  bool send(String raw);
  void disconnect();

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    onLine = null;
    onDisconnected = null;
    unawaited(_linesController.close());
    unawaited(_parsedBatchesController.close());
    unawaited(_disconnectedController.close());
    super.dispose();
  }
}
