import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../model/honor.dart';
import 'achievements_store.dart';

const String kMembersJsonUrl = 'https://aprslocus.theez.top/members.json';

const String kMemberCardBase = 'https://aprslocus.theez.top/member-card.html';

List<String> get displayHonorKeys {
  final keys = <String>[];
  for (final k in _honorDefs.keys) {
    if (!keys.contains(k)) keys.add(k);
  }
  for (final k in kHonorOrder) {
    if (!keys.contains(k)) keys.add(k);
  }
  return keys;
}

final Map<String, Honor> _defaultHonorDefs = {
  'kaishan': const Honor('kaishan',
      '开山', '群山之始，你我曾一同点亮第一座灯塔；山高水长，此呼号为证。',
      colorValue: 0xFFE67E22,
      labels: {
        'zh': '开山',
        'zh-TW': '開山',
        'en': 'Founding pioneer',
      },
      descs: {
        'zh': '群山之始，你我曾一同点亮第一座灯塔；山高水长，此呼号为证。',
        'zh-TW': '群山之始，你我曾一同點亮第一座燈塔；山高水長，此呼號為證。',
        'en': 'Where the peaks begin — we lit the first beacon together; the callsign bears witness across the hills.',
      },
      criteria: {
        'zh': '参与极早期内测',
        'zh-TW': '參與極早期內測',
        'en': 'Took part in the very early closed beta',
      },
      iconName: 'kaishan'),
  'developer': const Honor('developer',
      '开发人员', '以代码为桨、翻译为桥，一砖一瓦把 APRSlocus 推向更远的频率。',
      colorValue: 0xFF1D6FF2,
      labels: {
        'zh': '开发人员',
        'zh-TW': '開發人員',
        'en': 'Developer',
      },
      descs: {
        'zh': '以代码为桨、翻译为桥，一砖一瓦把 APRSlocus 推向更远的频率。',
        'zh-TW': '以程式為槳、翻譯為橋，一磚一瓦把 APRSlocus 推向更遠的頻率。',
        'en': 'Oars of code and bridges of translation — brick by brick, tuned APRSlocus to farther frequencies.',
      },
      criteria: {
        'zh': '贡献代码、翻译或 PR',
        'zh-TW': '貢獻程式碼、翻譯或 PR',
        'en': 'Contributed code, translations, or pull requests',
      },
      iconName: 'developer'),
  'earlyMember': const Honor('earlyMember',
      '早期成员', '在最朦胧的电波里守候回响，陪它从微弱信号长成清晰呼号。',
      colorValue: 0xFFB08A34,
      labels: {
        'zh': '早期成员',
        'zh-TW': '早期成員',
        'en': 'Early member',
      },
      descs: {
        'zh': '在最朦胧的电波里守候回响，陪它从微弱信号长成清晰呼号。',
        'zh-TW': '在最朦朧的電波裡守候迴響，陪它從微弱訊號長成清晰呼號。',
        'en': 'Kept watch in the faintest signals, growing with it from a whisper to a clear call.',
      },
      criteria: {
        'zh': '参与早期公测',
        'zh-TW': '參與早期公測',
        'en': 'Took part in the early public beta',
      },
      iconName: 'earlyMember'),
  'mostBrain': const Honor('mostBrain',
      '最强大脑', '隐藏成就：于无声处托举算力洪流——为项目点亮超半数的光。',
      colorValue: 0xFF0EA5C4,
      labels: {
        'zh': '最强大脑',
        'zh-TW': '最強大腦',
        'en': 'Brightest mind',
      },
      descs: {
        'zh': '隐藏成就：于无声处托举算力洪流——为项目点亮超半数的光。',
        'zh-TW': '隱藏成就：於無聲處托舉算力洪流——為專案點亮超過半數的光。',
        'en': 'Hidden: silently channeled the tide of compute — lighting more than half the project\'s sky.',
      },
      criteria: {
        'zh': '为项目提供超过 50% 的算力支持（隐藏成就）',
        'zh-TW': '為專案提供超過 50% 的算力支援（隱藏成就）',
        'en': 'Provided more than 50% of the project\'s compute (hidden)',
      },
      iconName: 'mostBrain'),
  'firstFix': const Honor('firstFix',
      'FIRST FIX · 至高荣誉', 'APRSlocus 1.7.0 开放 —— 完成全部成就后向开发团队申请，获颁至高荣誉。',
      colorValue: 0xFFC9A227,
      labels: {
        'zh': 'FIRST FIX · 至高荣誉',
        'zh-TW': 'FIRST FIX · 至高榮譽',
        'en': 'FIRST FIX · Supreme Honor',
      },
      descs: {
        'zh': 'APRSlocus 1.7.0 开放 —— 完成全部成就后向开发团队申请，获颁至高荣誉。',
        'zh-TW': 'APRSlocus 1.7.0 開放 —— 完成全部成就後向開發團隊申請，獲頒至高榮譽。',
        'en': 'Opening in APRSlocus 1.7.0 — complete every achievement, then apply to the dev team for this supreme honor.',
      },
      criteria: {
        'zh': '完成全部成就后向开发团队申请',
        'zh-TW': '完成全部成就後向開發團隊申請',
        'en': 'Complete every achievement, then apply to the dev team',
      },
      iconName: 'firstFix'),
  'jadeGift': const Honor('jadeGift',
      '赠我以琼琚', '承君厚赠，藏之于心；唯有砥砺，以报清音。',
      colorValue: 0xFF0EA5B7,
      labels: {
        'zh': '赠我以琼琚',
        'zh-TW': '贈我以瓊琚',
        'en': 'Gifted with Jade',
      },
      descs: {
        'zh': '承君厚赠，藏之于心；唯有砥砺，以报清音。',
        'zh-TW': '承君厚贈，藏之於心；唯有砥礪，以報清音。',
        'en': 'Your gift is treasured in my heart; the only return I can offer is to strive, and answer your kindness with good work.',
      },
      criteria: {
        'zh': '馈赠或赞助项目',
        'zh-TW': '饋贈或贊助專案',
        'en': 'Gifted or sponsored the project',
      },
      iconName: 'jadeGift'),
  'sower': const Honor('sower',
      '播种', '在旷野埋下种子，等待遍地开花。',
      colorValue: 0xFF2E9E5B,
      labels: {
        'zh': '播种',
        'zh-TW': '播種',
        'en': 'Sower',
      },
      descs: {
        'zh': '在旷野埋下种子，等待遍地开花。',
        'zh-TW': '在曠野埋下種子，等待遍地開花。',
        'en': 'Sowing seeds in the open field — waiting for blossoms everywhere.',
      },
      criteria: {
        'zh': '在社交媒体上积极分享 APRSlocus',
        'zh-TW': '在社群媒體上積極分享 APRSlocus',
        'en': 'Actively share APRSlocus on social media',
      },
      iconName: 'sower'),
  'iSelfReliant': const Honor('iSelfReliant',
      'i力更生', '不求现成的果实，亲手编译一粒种子，让它在苹果的园子里长成一座信标。',
      colorValue: 0xFF8E8E93,
      labels: {
        'zh': 'i力更生',
        'zh-TW': 'i力更生',
        'en': 'iSelf-Reliant',
      },
      descs: {
        'zh': '不求现成的果实，亲手编译一粒种子，让它在苹果的园子里长成一座信标。',
        'zh-TW': '不求現成的果實，親手編譯一粒種子，讓它在蘋果的園子裡長成一座信標。',
        'en': 'Rather than wait for ripened fruit, they compiled the seed themselves — and let it grow into a beacon in Apple’s orchard.',
      },
      criteria: {
        'zh': '亲自编译 APRSlocus 并在苹果设备上运行',
        'zh-TW': '親自編譯 APRSlocus 並在蘋果裝置上執行',
        'en': 'Compile APRSlocus yourself and run it on Apple devices',
      },
      iconName: 'iSelfReliant'),
};

Map<String, Honor> _honorDefs = Map.of(_defaultHonorDefs);
Map<String, List<String>> _honorsCache = {};
Map<String, String> _primariesCache = {};
Map<String, String> _userPrimary = {};
int _loadSeq = 0;

final ValueNotifier<int> memberListVersion = ValueNotifier<int>(0);

String _base(String call) => call.trim().toUpperCase().split('-').first;

final List<Honor> _pendingQueue = [];
bool _honorSeenLoaded = false;
bool _membersLoaded = false;
Set<String> _knownHonorKeys = {};
String _myHonorCall = '';

Future<void> setHonorCelebrationCall(String call) async {
  _myHonorCall = _base(call);
  await _loadKnownHonors();
  onHonorsUpdated();
}

Honor? peekPendingHonorCelebrations() =>
    _pendingQueue.isEmpty ? null : _pendingQueue.first;

void consumeCurrentHonorCelebration() {
  if (_pendingQueue.isNotEmpty) _pendingQueue.removeAt(0);
}

Future<void> _loadKnownHonors() async {
  if (_honorSeenLoaded) return;
  _honorSeenLoaded = true;
  try {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('honorSeenKeys');
    if (raw != null) {
      final list = jsonDecode(raw);
      if (list is List) {
        _knownHonorKeys =
            list.map((e) => e.toString()).where((e) => e.isNotEmpty).toSet();
      }
    }
  } catch (_) {}
}

Future<void> markHonorsSeen(Iterable<String> keys) async {
  _knownHonorKeys = keys.where((e) => e.isNotEmpty).toSet();
  try {
    final p = await SharedPreferences.getInstance();
    await p.setString('honorSeenKeys', jsonEncode(_knownHonorKeys.toList()));
  } catch (_) {}
}

Future<void> resetHonorSeen() async {
  _knownHonorKeys = {};
  _pendingQueue.clear();
  try {
    final p = await SharedPreferences.getInstance();
    await p.remove('honorSeenKeys');
  } catch (_) {}
}

List<Honor> newHonorsToCelebrate(Set<String> owned, Set<String> seen) {
  final fresh = owned.difference(seen);
  if (fresh.isEmpty) return const [];
  final ordered = displayHonorKeys.where(fresh.contains);
  final out = <Honor>[];
  for (final k in ordered) {
    final h = _honorDefs[k];
    if (h != null) out.add(h);
  }
  return out;
}

void _updateKnownHonors({bool online = false}) {
  if (!_membersLoaded && !online) return;
  if (_myHonorCall.isEmpty || !_honorSeenLoaded) return;
  final owned = memberHonorKeys(_myHonorCall).toSet();
  final fresh = newHonorsToCelebrate(owned, _knownHonorKeys);
  if (fresh.isEmpty) return;
  final queued = _pendingQueue.map((h) => h.key).toSet();
  final toAdd = fresh.where((h) => !queued.contains(h.key)).toList();
  if (toAdd.isEmpty) return;
  _pendingQueue.addAll(toAdd);
  memberListVersion.value++;
}

void onHonorsUpdated({bool online = false}) {
  try {
    _updateKnownHonors(online: online);
  } catch (_) {}
}

Future<void> resetHonorsAndRecheck() async {
  await resetHonorSeen();
  onHonorsUpdated(online: true);
}

void _seedDefaults() {
  _honorsCache = {
    'BG7LZQ': ['kaishan', 'developer', 'earlyMember', 'sower', 'jadeGift'],
    'BG2HCB': ['kaishan', 'developer', 'earlyMember', 'sower'],
    'BA4UAX': ['kaishan', 'developer', 'earlyMember'],
    'BD3QID': ['kaishan', 'developer', 'earlyMember'],
    'BA7KSM': ['developer'],
    'BH7GZB': ['developer'],
    'BG7PGW': ['kaishan', 'earlyMember'],
    'BG7LMW': ['kaishan', 'earlyMember'],
    'BG7OSL': ['kaishan', 'earlyMember', 'jadeGift'],
    'BG2EFX': ['jadeGift'],
    'BG2WX': ['jadeGift'],
    'BD4TYW': ['jadeGift'],
    'BG4LZY': ['earlyMember'],
    'BA3RZL': ['earlyMember', 'mostBrain', 'jadeGift'],
    'BA7NFI': ['sower'],
    'BH2WIX': ['jadeGift'],
    'BI8AQ': ['sower'],
    'BG7QZC': ['jadeGift'],
    'BH4HGA': ['jadeGift'],
    'BA7JKT': ['sower'],
    'BG2GNI': ['jadeGift'],
    'BG5AON': ['jadeGift'],
    'BG5WRY': ['jadeGift'],
    'BI2RPW': ['earlyMember'],
    'BD6JQR': ['jadeGift'],
    'BG0EBT': ['sower'],
  };
  _primariesCache = {
    'BG7LZQ': 'kaishan',
    'BG2HCB': 'kaishan',
    'BA4UAX': 'kaishan',
    'BD3QID': 'kaishan',
    'BA7KSM': 'developer',
    'BH7GZB': 'developer',
    'BG7PGW': 'kaishan',
    'BG7LMW': 'kaishan',
    'BG7OSL': 'kaishan',
    'BG2EFX': 'jadeGift',
    'BG2WX': 'jadeGift',
    'BD4TYW': 'jadeGift',
    'BG4LZY': 'earlyMember',
    'BA3RZL': 'earlyMember',
    'BA7NFI': 'sower',
    'BH2WIX': 'jadeGift',
    'BI8AQ': 'sower',
    'BG7QZC': 'jadeGift',
    'BH4HGA': 'jadeGift',
    'BA7JKT': 'sower',
    'BG2GNI': 'jadeGift',
    'BG5AON': 'jadeGift',
    'BG5WRY': 'jadeGift',
    'BI2RPW': 'earlyMember',
    'BD6JQR': 'jadeGift',
    'BG0EBT': 'sower',
  };
}

List<String> memberHonorKeys(String call) {
  final base = _base(call);
  final got = _honorsCache[base] ?? const <String>[];
  final set = got.toSet();
  if (AchievementCenter.instance.isFirstFixHolder(base)) set.add('firstFix');
  return displayHonorKeys.where(set.contains).toList();
}

bool hasAnyHonor(String call) => memberHonorKeys(call).isNotEmpty;

List<Honor> honorsOf(String call) =>
    memberHonorKeys(call).map((k) => _honorDefs[k]).whereType<Honor>().toList();

List<({Honor honor, bool owned})> allHonorsWithState(String call) {
  final owned = memberHonorKeys(call).toSet();
  return [
    for (final k in displayHonorKeys)
      if (_honorDefs[k] != null)
        (honor: _honorDefs[k]!, owned: owned.contains(k)),
  ];
}

String? userPrimaryKeyOf(String call) {
  final base = _base(call);
  final v = _userPrimary[base];
  if (v != null && memberHonorKeys(call).contains(v)) return v;
  return null;
}

Future<void> setUserPrimary(String call, String honorKey) async {
  final base = _base(call);
  if (!memberHonorKeys(call).contains(honorKey)) return;
  _userPrimary[base] = honorKey;
  memberListVersion.value++;
  try {
    final p = await SharedPreferences.getInstance();
    await p.setString('honorPrimary_$base', honorKey);
  } catch (_) {}
}

Honor? primaryHonorOf(String call) {
  final keys = memberHonorKeys(call);
  if (keys.isEmpty) return null;
  final base = _base(call);
  final user = _userPrimary[base];
  if (user != null && keys.contains(user) && _honorDefs[user] != null) {
    return _honorDefs[user];
  }
  final p = _primariesCache[base];
  if (p != null && _honorDefs[p] != null && keys.contains(p)) return _honorDefs[p];
  return _honorDefs[keys.first];
}

List<Honor> ownedHonorsOf(String call) => honorsOf(call);

int _parseColor(dynamic v) {
  if (v is String) {
    final s = v.replaceFirst('#', '');
    if (s.length == 6) {
      final val = int.tryParse(s, radix: 16);
      if (val != null) return 0xFF000000 | val;
    }
  }
  return 0xFF7A879D;
}

void _parseMembers(Map d) {
  final hDefs = d['honors'];
  if (hDefs is Map && hDefs.isNotEmpty) {
    final m = <String, Honor>{};
    hDefs.forEach((k, v) {
      if (v is Map) {
        String pick(Map src, String lang, String fb) =>
            (src[lang] ?? fb).toString();
        final zh = pick(v, 'zh', k.toString());
        final dm = v['desc'];
        final dmap = dm is Map ? dm : const {};
        final descZh = pick(dmap, 'zh', '');
        final cm = v['criteria'];
        final cmap = cm is Map ? cm : const {};
        m[k.toString()] = Honor(k.toString(), zh, descZh,
            colorValue: _parseColor(v['color']),
            iconName: v['icon']?.toString(),
            labels: {
              'zh': zh,
              'zh-TW': pick(v, 'zh-TW', zh),
              'en': pick(v, 'en', zh),
            },
            descs: {
              'zh': descZh,
              'zh-TW': pick(dmap, 'zh-TW', descZh),
              'en': pick(dmap, 'en', descZh),
            },
            criteria: cmap.isEmpty
                ? null
                : {
                    'zh': pick(cmap, 'zh', ''),
                    'zh-TW': pick(cmap, 'zh-TW', pick(cmap, 'zh', '')),
                    'en': pick(cmap, 'en', pick(cmap, 'zh', '')),
                  });
      }
    });
    if (m.isNotEmpty) {
      for (final e in _defaultHonorDefs.entries) {
        m.putIfAbsent(e.key, () => e.value);
      }
      _honorDefs = m;
    }
  }
  final cache = <String, List<String>>{};
  final prim = <String, String>{};
  void addMember(dynamic it, String defHonor) {
    String? call;
    List? honors;
    Object? primary;
    if (it is String) {
      call = it;
    } else if (it is Map) {
      call = it['call'] as String?;
      honors = it['honors'] as List?;
      primary = it['primary'];
    }
    if (call == null || call.toString().isEmpty) return;
    final key = call.toString().toUpperCase();
    if (honors != null && honors.isNotEmpty) {
      cache[key] = honors.map((x) => x.toString()).toList();
    } else {
      cache[key] = [defHonor];
    }
    if (primary != null) prim[key] = primary.toString();
  }

  for (final m in (d['developers'] as List?) ?? const []) {
    addMember(m, 'kaishan');
  }
  for (final m in (d['earlyMembers'] as List?) ?? const []) {
    addMember(m, 'earlyMember');
  }
  if (cache.isNotEmpty) _honorsCache = cache;
  if (prim.isNotEmpty) _primariesCache = prim;
}

Future<void> refreshMembers() async {
  try {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req =
          await client.getUrl(Uri.parse(kMembersJsonUrl)).timeout(const Duration(seconds: 8));
      req.headers.set(HttpHeaders.userAgentHeader, 'APRSlocus');
      final resp = await req.close().timeout(const Duration(seconds: 8));
      if (resp.statusCode != 200) return;
      final body = await resp.transform(utf8.decoder).join();
      final d = jsonDecode(body);
      if (d is! Map) return;
      _parseMembers(d);
      memberListVersion.value++;
      onHonorsUpdated(online: true);
      try {
        final p = await SharedPreferences.getInstance();
        await p.setString('honorDefsJson', jsonEncode(_serializeDefs()));
        await p.setString('honorsCacheJson', jsonEncode(_honorsCache));
        await p.setString('primariesJson', jsonEncode(_primariesCache));
      } catch (_) {}
    } finally {
      client.close(force: true);
    }
  } catch (_) {}
}

Map<String, dynamic> _serializeDefs() => _honorDefs.map((k, h) => MapEntry(k, {
      'label': h.label,
      'labelZhTw': h.labelOf('zh-TW'),
      'labelEn': h.labelOf('en'),
      'desc': h.desc,
      'descZhTw': h.descOf('zh-TW'),
      'descEn': h.descOf('en'),
      'color': '#${h.colorValue.toRadixString(16).padLeft(8, '0').substring(2)}',
      'criteria': h.criteria,
      'icon': h.iconName ?? k,
    }));

Future<void> ensureMembersLoaded() async {
  if (_loadSeq > 0) return;
  _seedDefaults();
  _loadSeq++;
  try {
    final p = await SharedPreferences.getInstance();
    final defs = p.getString('honorDefsJson');
    final cache = p.getString('honorsCacheJson');
    final prim = p.getString('primariesJson');
    if (defs != null && cache != null) {
      try {
        _userPrimary.clear();
        final allKeys = p.getKeys();
        for (final k in allKeys) {
          if (k.startsWith('honorPrimary_')) {
            final base = k.substring('honorPrimary_'.length);
            final v = p.getString(k);
            if (v != null) _userPrimary[base] = v;
          }
        }
        final dd = jsonDecode(defs) as Map;
        final dm = <String, Honor>{};
        dd.forEach((k, v) {
          if (v is Map) {
            String t(String key, String fb) => (v[key] ?? fb).toString();
            final lzh = t('label', k.toString());
            final dzh = t('desc', '');
            final cRaw = v['criteria'];
            final cmap = cRaw is Map ? cRaw : const {};
            dm[k.toString()] = Honor(
              k.toString(),
              lzh,
              dzh,
              colorValue: _parseColor(v['color']),
              iconName: v['icon']?.toString(),
              labels: {
                'zh': lzh,
                'zh-TW': t('labelZhTw', lzh),
                'en': t('labelEn', lzh),
              },
              descs: {
                'zh': dzh,
                'zh-TW': t('descZhTw', dzh),
                'en': t('descEn', dzh),
              },
              criteria: cmap.isEmpty
                  ? null
                  : {
                      'zh': (cmap['zh'] ?? '').toString(),
                      'zh-TW':
                          (cmap['zh-TW'] ?? cmap['zh'] ?? '').toString(),
                      'en': (cmap['en'] ?? cmap['zh'] ?? '').toString(),
                    },
            );
          }
        });
        if (dm.isNotEmpty) {
          for (final e in _defaultHonorDefs.entries) {
            dm.putIfAbsent(e.key, () => e.value);
          }
          _honorDefs = dm;
        }
        final cc = jsonDecode(cache) as Map;
        final cm = <String, List<String>>{};
        cc.forEach((k, v) {
          if (v is List) cm[k.toString()] = v.map((x) => x.toString()).toList();
        });
        if (cm.isNotEmpty) _honorsCache = cm;
        if (prim != null) {
          final pm = jsonDecode(prim) as Map;
          _primariesCache =
              pm.map((k, v) => MapEntry(k.toString(), v.toString()));
        }
      } catch (_) {}
    }
  } catch (_) {}
  _membersLoaded = true;
  onHonorsUpdated();
  unawaited(refreshMembers());
}
