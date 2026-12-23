import 'package:flutter/foundation.dart';

import '../../../domain/export/adif_codec.dart';
import '../../../domain/messaging/messaging_coordinator.dart';
import '../../../domain/repositories/adif_export_repository.dart';
import '../../../domain/result.dart';
import '../../../model/adif.dart';
import '../../../model/app_info.dart';
import '../../../model/chat_group.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

enum ExportAdifStatus { saved, noSelection, freqInvalid, failed }

class ExportAdifOutcome {
  final ExportAdifStatus status;
  final String? path;
  final int count;

  const ExportAdifOutcome._(
    this.status, {
    this.path,
    this.count = 0,
  });

  const ExportAdifOutcome.saved(String path, int count)
      : this._(ExportAdifStatus.saved, path: path, count: count);

  const ExportAdifOutcome.noSelection()
      : this._(ExportAdifStatus.noSelection);

  const ExportAdifOutcome.freqInvalid()
      : this._(ExportAdifStatus.freqInvalid);

  const ExportAdifOutcome.failed() : this._(ExportAdifStatus.failed);
}

class ExportAdifState {
  final AdifOptions options;
  final String freqText;
  final List<ChatGroup> exportableGroups;
  final List<String> exportableCalls;
  final Set<String> selectedGroups;
  final Set<String> selectedCalls;
  final Map<String, DateTime> groupFirstTimes;
  final Map<String, int> groupMessageCounts;
  final Map<String, DateTime> callFirstTimes;
  final Map<String, int> callMessageCounts;
  final bool busy;
  final String? lastPath;

  const ExportAdifState({
    this.options = const AdifOptions(),
    this.freqText = '',
    this.exportableGroups = const <ChatGroup>[],
    this.exportableCalls = const <String>[],
    this.selectedGroups = const <String>{},
    this.selectedCalls = const <String>{},
    this.groupFirstTimes = const <String, DateTime>{},
    this.groupMessageCounts = const <String, int>{},
    this.callFirstTimes = const <String, DateTime>{},
    this.callMessageCounts = const <String, int>{},
    this.busy = false,
    this.lastPath,
  });

  int get totalCount => exportableGroups.length + exportableCalls.length;

  int get selectedCount => selectedCalls.length + selectedGroups.length;

  bool get allSelected => totalCount > 0 && selectedCount >= totalCount;

  bool get freqInvalid =>
      freqText.trim().isNotEmpty && Adif.normalizeFreq(freqText) == null;

  bool get canExport => selectedCount > 0 && !busy && !freqInvalid;

  AdifRecord? get sampleRecord {
    for (final g in exportableGroups) {
      if (!selectedGroups.contains(g.id)) continue;
      final t = groupFirstTimes[g.id];
      if (t != null) return AdifRecord(call: g.groupCall, timeOn: t);
    }
    for (final p in exportableCalls) {
      if (!selectedCalls.contains(p)) continue;
      final t = callFirstTimes[p];
      if (t != null) return AdifRecord(call: p, timeOn: t);
    }
    if (exportableGroups.isNotEmpty) {
      final g = exportableGroups.first;
      final t = groupFirstTimes[g.id];
      if (t != null) return AdifRecord(call: g.groupCall, timeOn: t);
    }
    if (exportableCalls.isNotEmpty) {
      final p = exportableCalls.first;
      final t = callFirstTimes[p];
      if (t != null) return AdifRecord(call: p, timeOn: t);
    }
    return null;
  }

  String? get previewText {
    final sample = sampleRecord;
    if (sample == null) return null;
    return Adif.record(sample, options).trim();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExportAdifState &&
          other.options.mode == options.mode &&
          other.options.subModeAprs == options.subModeAprs &&
          other.options.band == options.band &&
          other.options.freq == options.freq &&
          other.options.stripSsid == options.stripSsid &&
          other.freqText == freqText &&
          listEquals(other.exportableGroups, exportableGroups) &&
          listEquals(other.exportableCalls, exportableCalls) &&
          setEquals(other.selectedGroups, selectedGroups) &&
          setEquals(other.selectedCalls, selectedCalls) &&
          mapEquals(other.groupFirstTimes, groupFirstTimes) &&
          mapEquals(other.groupMessageCounts, groupMessageCounts) &&
          mapEquals(other.callFirstTimes, callFirstTimes) &&
          mapEquals(other.callMessageCounts, callMessageCounts) &&
          other.busy == busy &&
          other.lastPath == lastPath;

  @override
  int get hashCode => Object.hash(
        options.mode,
        options.subModeAprs,
        options.band,
        options.freq,
        options.stripSsid,
        freqText,
        Object.hashAll(exportableGroups),
        Object.hashAll(exportableCalls),
        Object.hashAll(selectedGroups),
        Object.hashAll(selectedCalls),
        busy,
        lastPath,
      );
}

class ExportAdifViewModel extends ViewModel<ExportAdifState> {
  ExportAdifViewModel({
    required this._repo,
    this._saveFile,
  }) : super(const ExportAdifState()) {
    _opts = _repo.adifOptions;
    _freqText = _opts.freq ?? '';
    exportCommand = Command0<ExportAdifOutcome>(_export);
    exportCommand.addListener(_sync);
    _repo.addListener(_sync);
    _sync();
  }

  final AdifExportRepository _repo;
  final Future<String?> Function(String filename, String content)? _saveFile;
  late final Command0<ExportAdifOutcome> exportCommand;

  late AdifOptions _opts;
  String _freqText = '';
  final Set<String> _selCalls = <String>{};
  final Set<String> _selGroups = <String>{};
  String? _lastPath;
  bool _disposed = false;

  DateTime? _firstTimeOfCall(String call) {
    final c = call.toUpperCase();
    DateTime? t;
    for (final m in _repo.messages) {
      if (m.groupId != null) continue;
      final isGroup = _repo.chatGroups.any(
        (g) =>
            g.groupCall.toUpperCase() == m.to.toUpperCase() ||
            g.groupCall.toUpperCase() == m.from.toUpperCase(),
      );
      if (isGroup) continue;
      if (m.from.toUpperCase() != c && m.to.toUpperCase() != c) continue;
      if (t == null || m.time.isBefore(t)) t = m.time;
    }
    return t;
  }

  DateTime? _firstTimeOfGroup(String groupId) {
    DateTime? t;
    for (final m in _repo.messages) {
      if (m.groupId != groupId) continue;
      if (t == null || m.time.isBefore(t)) t = m.time;
    }
    return t;
  }

  int _countOfCall(String call) {
    final c = call.toUpperCase();
    return _repo.messages.where((m) {
      if (m.groupId != null) return false;
      final isGroup = _repo.chatGroups.any(
        (g) =>
            g.groupCall.toUpperCase() == m.to.toUpperCase() ||
            g.groupCall.toUpperCase() == m.from.toUpperCase(),
      );
      if (isGroup) return false;
      return m.from.toUpperCase() == c || m.to.toUpperCase() == c;
    }).length;
  }

  int _countOfGroup(String groupId) =>
      _repo.messages.where((m) => m.groupId == groupId).length;

  void _sync() {
    if (_disposed) return;
    final groupFirstTimes = <String, DateTime>{};
    final groupCounts = <String, int>{};
    final groups = <ChatGroup>[];
    for (final g in _repo.chatGroups) {
      final t = _firstTimeOfGroup(g.id);
      if (t != null) {
        groups.add(g);
        groupFirstTimes[g.id] = t;
        groupCounts[g.id] = _countOfGroup(g.id);
      }
    }

    final callFirstTimes = <String, DateTime>{};
    final callCounts = <String, int>{};
    final calls = <String>[];
    final partners = MessagingCoordinator.partnersOf(
      _repo.messages,
      _repo.chatGroups,
      _repo.stations,
    );
    for (final p in partners) {
      final t = _firstTimeOfCall(p);
      if (t != null) {
        calls.add(p);
        callFirstTimes[p] = t;
        callCounts[p] = _countOfCall(p);
      }
    }

    final next = ExportAdifState(
      options: _opts,
      freqText: _freqText,
      exportableGroups: List<ChatGroup>.unmodifiable(groups),
      exportableCalls: List<String>.unmodifiable(calls),
      selectedGroups: Set<String>.unmodifiable(_selGroups),
      selectedCalls: Set<String>.unmodifiable(_selCalls),
      groupFirstTimes: Map<String, DateTime>.unmodifiable(groupFirstTimes),
      groupMessageCounts: Map<String, int>.unmodifiable(groupCounts),
      callFirstTimes: Map<String, DateTime>.unmodifiable(callFirstTimes),
      callMessageCounts: Map<String, int>.unmodifiable(callCounts),
      busy: exportCommand.running,
      lastPath: _lastPath,
    );
    if (next == state) return;
    state = next;
  }

  void setFreqText(String v) {
    if (_disposed) return;
    _freqText = v;
    _opts = _opts.copyWith(freq: Adif.normalizeFreq(v));
    _sync();
  }

  void commitOptions() {
    if (_disposed) return;
    _repo.setAdifOptions(_opts);
  }

  void setOptions(AdifOptions o) {
    if (_disposed) return;
    _opts = o;
    _repo.setAdifOptions(o);
    _sync();
  }

  void toggleGroup(String id) {
    if (_disposed) return;
    if (!_selGroups.remove(id)) _selGroups.add(id);
    _sync();
  }

  void toggleCall(String call) {
    if (_disposed) return;
    if (!_selCalls.remove(call)) _selCalls.add(call);
    _sync();
  }

  void toggleSelectAll() {
    if (_disposed) return;
    if (state.allSelected) {
      _selCalls.clear();
      _selGroups.clear();
    } else {
      _selGroups
        ..clear()
        ..addAll(state.exportableGroups.map((g) => g.id));
      _selCalls
        ..clear()
        ..addAll(state.exportableCalls);
    }
    _sync();
  }

  Future<Result<ExportAdifOutcome>> _export() async {
    final records = <AdifRecord>[];
    for (final g in state.exportableGroups) {
      if (!_selGroups.contains(g.id)) continue;
      final t = state.groupFirstTimes[g.id];
      if (t != null) records.add(AdifRecord(call: g.groupCall, timeOn: t));
    }
    for (final p in state.exportableCalls) {
      if (!_selCalls.contains(p)) continue;
      final t = state.callFirstTimes[p];
      if (t != null) records.add(AdifRecord(call: p, timeOn: t));
    }
    if (records.isEmpty) {
      return const Ok<ExportAdifOutcome>(ExportAdifOutcome.noSelection());
    }
    if (state.freqInvalid) {
      return const Ok<ExportAdifOutcome>(ExportAdifOutcome.freqInvalid());
    }
    _repo.setAdifOptions(_opts);

    final text = await Adif.encodeAsync(
      records,
      options: _opts,
      programVersion: AppInfo.version,
    );
    if (_disposed) return const Ok<ExportAdifOutcome>(ExportAdifOutcome.failed());
    final saver = _saveFile;
    final path =
        saver == null ? null : await saver(Adif.fileName(DateTime.now()), text);
    if (_disposed) return const Ok<ExportAdifOutcome>(ExportAdifOutcome.failed());
    _lastPath = path;
    _sync();
    if (path == null) {
      return const Ok<ExportAdifOutcome>(ExportAdifOutcome.failed());
    }
    return Ok<ExportAdifOutcome>(ExportAdifOutcome.saved(path, records.length));
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    exportCommand.removeListener(_sync);
    exportCommand.dispose();
    super.dispose();
  }
}
