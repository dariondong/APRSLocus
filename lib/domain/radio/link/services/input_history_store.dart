import '../../../contracts/persistable_section.dart';
import '../../../contracts/pref_reader.dart';
import '../../../contracts/pref_writer.dart';
import '../../input_history.dart';
import '../ports/link_environment.dart';

class InputHistoryStore implements PersistableSection {
  InputHistoryStore({required this.env});

  final LinkEnvironment env;

  static const int historyLimit = 8;

  final List<String> packetSearchHistory = [];
  final List<String> serverHistory = [];

  @override
  Set<String> get prefKeys => const {'packetSearchHistory', 'serverHistory'};

  List<String> historyOf(InputHistory which) =>
      which == InputHistory.server ? serverHistory : packetSearchHistory;

  void rememberInput(InputHistory which, String value) {
    final v = value.trim();
    if (v.isEmpty) return;
    final list = historyOf(which);
    if (list.isNotEmpty && list.first == v) return;
    list.remove(v);
    list.insert(0, v);
    if (list.length > historyLimit) list.removeRange(historyLimit, list.length);
    env.persist();
    env.notify();
  }

  void forgetInput(InputHistory which, String value) {
    if (!historyOf(which).remove(value)) return;
    env.persist();
    env.notify();
  }

  void clearInputHistory(InputHistory which) {
    final list = historyOf(which);
    if (list.isEmpty) return;
    list.clear();
    env.persist();
    env.notify();
  }

  @override
  Future<void> load(PrefReader prefs) async {
    try {
      final ps = prefs.getStringList('packetSearchHistory');
      if (ps != null) {
        packetSearchHistory
          ..clear()
          ..addAll(ps);
      }
    } catch (_) {}
    try {
      final sh = prefs.getStringList('serverHistory');
      if (sh != null) {
        serverHistory
          ..clear()
          ..addAll(sh);
      }
    } catch (_) {}
  }

  @override
  Future<void> save(PrefWriter writer) async {
    await writer.setStringList('packetSearchHistory', packetSearchHistory);
    await writer.setStringList('serverHistory', serverHistory);
  }

  @override
  Future<void> resetToDefaults() async {
    packetSearchHistory.clear();
    serverHistory.clear();
  }
}
