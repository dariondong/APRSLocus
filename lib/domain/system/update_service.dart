import 'dart:convert';

import '../contracts/persistable_section.dart';
import '../../model/app_info.dart';
import '../../model/log_entry.dart';
import '../../model/strong_notice.dart';
import '../../model/update_channel.dart';
import '../contracts/pref_reader.dart';
import '../contracts/pref_writer.dart';

class UpdateService implements PersistableSection {
  UpdateService({
    void Function()? onChanged,
    void Function()? onPersist,
    void Function(LogLevel, String, String)? onLog,
    String Function()? locale,
    Future<String?> Function({required String userAgent})? fetchUpdateChannels,
    Future<String?> Function({required String userAgent})? fetchStrongNotice,
    this.appVersion = AppInfo.version,
  }) : _onChanged = onChanged ?? _noop,
       _onPersist = onPersist ?? _noop,
       _onLog = onLog ?? _noopLog,
       _locale = locale ?? _defaultLocale,
       _fetchUpdateChannels = fetchUpdateChannels ?? _noopFetch,
       _fetchStrongNotice = fetchStrongNotice ?? _noopFetch;

  static void _noop() {}

  static void _noopLog(LogLevel level, String source, String message) {}

  static String _defaultLocale() => '';

  static Future<String?> _noopFetch({required String userAgent}) async => null;

  final void Function() _onChanged;
  final void Function() _onPersist;
  final void Function(LogLevel, String, String) _onLog;
  final String Function() _locale;
  final Future<String?> Function({required String userAgent})
      _fetchUpdateChannels;
  final Future<String?> Function({required String userAgent})
      _fetchStrongNotice;
  final String appVersion;

  static const int updateChannelsTtlMs = 6 * 60 * 60 * 1000;

  static const int strongNoticeTtlMs = 10 * 60 * 1000;

  static const List<String> updatePkgActions = ['ask', 'delete', 'keep'];

  String updateChannel = kFallbackChannelId;

  String updateChannelsJson = '';
  int updateChannelsAt = 0;

  UpdateChannelConfig? _channelCfg;

  UpdateChannelConfig get updateChannels =>
      _channelCfg ??= UpdateChannelConfig.parse(updateChannelsJson);

  String get updateChannelId {
    final cfg = updateChannels;
    return cfg.byId(updateChannel) != null
        ? updateChannel
        : cfg.resolvedDefault;
  }

  UpdateChannel? get updateChannelNow => updateChannels.byId(updateChannelId);

  String get updateChannelBase =>
      updateChannelNow?.base ?? kFallbackChannels.first.base;

  String get updateChannelName => updateChannelNow?.name ?? updateChannelId;

  Future<void> refreshUpdateChannels({bool force = false}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!force &&
        updateChannelsAt > 0 &&
        now - updateChannelsAt < updateChannelsTtlMs) {
      return;
    }
    final text = await _fetchUpdateChannels(
      userAgent: 'APRSlocus/$appVersion',
    );
    if (_detached || text == null || text.trim().isEmpty) return;
    if (UpdateChannelConfig.parse(text).channels.isEmpty) return;
    updateChannelsAt = now;
    if (updateChannelsJson == text) {
      _persist();
      return;
    }
    updateChannelsJson = text;
    _channelCfg = null;
    _persist();
    _changed();
  }

  void setUpdateChannel(String c) {
    updateChannel = c;
    _persist();
    _changed();
  }

  String strongNoticeJson = '';
  int strongNoticeAt = 0;

  String strongNoticeSeen = '';
  bool _strongNoticeFetched = false;
  bool _detached = false;

  void detach() {
    _detached = true;
  }

  void _changed() {
    if (!_detached) _onChanged();
  }

  void _persist() {
    if (!_detached) _onPersist();
  }

  void _log(LogLevel level, String source, String message) {
    if (!_detached) _onLog(level, source, message);
  }

  Set<String> get strongNoticeSeenIds => strongNoticeSeen.isEmpty
      ? const <String>{}
      : strongNoticeSeen.split(',').where((e) => e.isNotEmpty).toSet();

  final Set<String> _strongNoticeShownNow = <String>{};

  StrongNotice? get strongNoticeNow {
    final n = StrongNotice.pick(
      strongNoticeJson,
      _locale(),
      strongNoticeSeenIds,
    );
    if (n == null) return null;
    if (_strongNoticeShownNow.contains(n.key)) return null;
    return n;
  }

  void dismissStrongNotice(StrongNotice n) {
    if (n.id.isEmpty) return;
    _strongNoticeShownNow.add(n.key);
    final ids = strongNoticeSeenIds.toList();
    if (!ids.contains(n.key)) {
      ids.add(n.key);
      while (ids.length > 20) {
        ids.removeAt(0);
      }
      strongNoticeSeen = ids.join(',');
      _persist();
    }
    _changed();
  }

  Future<void> refreshStrongNotice({bool force = false}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (!force &&
        _strongNoticeFetched &&
        strongNoticeAt > 0 &&
        now - strongNoticeAt < strongNoticeTtlMs) {
      return;
    }
    final text = await _fetchStrongNotice(
      userAgent: 'APRSlocus/$appVersion',
    );
    if (_detached || text == null || text.trim().isEmpty) return;
    strongNoticeAt = now;
    _strongNoticeFetched = true;
    final parsed = StrongNotice.parseAll(text, _locale());
    _log(
      LogLevel.info,
      '强提醒',
      '拉到一份，本次可用 ${parsed.where((e) => e.worthShowing(strongNoticeSeenIds)).length} 条',
    );
    if (parsed.isEmpty) {
      if (strongNoticeJson.isNotEmpty) {
        strongNoticeJson = '';
        _persist();
        _changed();
      }
      return;
    }
    if (strongNoticeJson == text) {
      _persist();
      return;
    }
    strongNoticeJson = text;
    _persist();
    _changed();
  }

  String updatePkgAction = 'ask';
  String updatePkgJson = '';
  String updatePkgAsked = '';

  String updatePkgWelcomeSeen = '';

  Map<String, dynamic> get updatePkg {
    if (updatePkgJson.isEmpty) return const {};
    try {
      final j = jsonDecode(updatePkgJson);
      if (j is Map) return j.map((k, v) => MapEntry(k.toString(), v));
    } catch (_) {}
    return const {};
  }

  String get updatePkgTag => (updatePkg['tag'] ?? '').toString();
  String get updatePkgName => (updatePkg['name'] ?? '').toString();
  String get updatePkgPath => (updatePkg['path'] ?? '').toString();
  int get updatePkgSize => ((updatePkg['size'] as num?) ?? 0).toInt();

  List<String> get updatePkgNotes {
    final raw = updatePkg['notes'];
    if (raw is List) {
      return [for (final e in raw) e.toString()];
    }
    return const [];
  }

  void rememberUpdatePackage({
    required String tag,
    required String name,
    required String path,
    int size = 0,
    List<String> notes = const [],
  }) {
    updatePkgJson = jsonEncode({
      'tag': tag,
      'name': name,
      'path': path,
      'size': size,
      if (notes.isNotEmpty) 'notes': notes,
    });
    _persist();
    _changed();
  }

  void forgetUpdatePackage() {
    if (updatePkgJson.isEmpty) return;
    updatePkgJson = '';
    _persist();
    _changed();
  }

  void markUpdatePkgWelcomeSeen(String tag) {
    if (tag.isEmpty || updatePkgWelcomeSeen == tag) return;
    updatePkgWelcomeSeen = tag;
    _persist();
  }

  void markUpdatePkgAsked(String tag) {
    if (tag.isEmpty || updatePkgAsked == tag) return;
    updatePkgAsked = tag;
    _persist();
    _changed();
  }

  void setUpdatePkgAction(String v) {
    if (!updatePkgActions.contains(v) || updatePkgAction == v) return;
    updatePkgAction = v;
    _persist();
    _changed();
  }

  @override
  Set<String> get prefKeys => const {
        'updateChannel',
        'updateChannelsJson',
        'updateChannelsAt',
        'updatePkgAction',
        'updatePkgJson',
        'updatePkgAsked',
        'updatePkgWelcomeSeen',
        'strongNoticeJson',
        'strongNoticeAt',
        'strongNoticeSeen',
      };

  @override
  Future<void> load(PrefReader p) async {
    updateChannel = p.getString('updateChannel') ?? updateChannel;
    updateChannelsJson =
        p.getString('updateChannelsJson') ?? updateChannelsJson;
    updateChannelsAt = p.getInt('updateChannelsAt') ?? updateChannelsAt;
    _channelCfg = null;
    updatePkgAction = p.getString('updatePkgAction') ?? updatePkgAction;
    if (!updatePkgActions.contains(updatePkgAction)) updatePkgAction = 'ask';
    updatePkgJson = p.getString('updatePkgJson') ?? updatePkgJson;
    updatePkgAsked = p.getString('updatePkgAsked') ?? updatePkgAsked;
    updatePkgWelcomeSeen =
        p.getString('updatePkgWelcomeSeen') ?? updatePkgWelcomeSeen;
    strongNoticeJson = p.getString('strongNoticeJson') ?? strongNoticeJson;
    strongNoticeAt = p.getInt('strongNoticeAt') ?? strongNoticeAt;
    strongNoticeSeen = p.getString('strongNoticeSeen') ?? strongNoticeSeen;
  }

  @override
  Future<void> save(PrefWriter p) async {
    await p.setString('updateChannel', updateChannel);
    await p.setString('updateChannelsJson', updateChannelsJson);
    await p.setInt('updateChannelsAt', updateChannelsAt);
    await p.setString('updatePkgAction', updatePkgAction);
    await p.setString('updatePkgJson', updatePkgJson);
    await p.setString('updatePkgAsked', updatePkgAsked);
    await p.setString('updatePkgWelcomeSeen', updatePkgWelcomeSeen);
    await p.setString('strongNoticeJson', strongNoticeJson);
    await p.setInt('strongNoticeAt', strongNoticeAt);
    await p.setString('strongNoticeSeen', strongNoticeSeen);
  }

  @override
  Future<void> resetToDefaults() async {
    reset();
  }

  void reset() {
    updateChannel = kFallbackChannelId;
    updateChannelsJson = '';
    updateChannelsAt = 0;
    _channelCfg = null;
    updatePkgAction = 'ask';
    updatePkgJson = '';
    updatePkgAsked = '';
    updatePkgWelcomeSeen = '';
    strongNoticeJson = '';
    strongNoticeAt = 0;
    strongNoticeSeen = '';
    _strongNoticeShownNow.clear();
    _strongNoticeFetched = false;
  }
}
