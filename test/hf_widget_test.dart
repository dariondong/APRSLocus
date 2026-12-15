import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';


import 'package:aprslocus/ui/widgets/hf_widget.dart';
import 'package:aprslocus/l10n/app_localizations.dart';
import 'package:aprslocus/ui/widgets/weather_widget.dart';
import 'package:aprslocus/model/hf_state.dart';
import 'package:aprslocus/data/network/hf_service.dart';
import 'package:aprslocus/ui/presentation/hf_presentation.dart';

void main() {
  final zh = lookupAppLocalizations(const Locale('zh'));
  final en = lookupAppLocalizations(const Locale('en'));
  final id = lookupAppLocalizations(const Locale('id'));
  final es = lookupAppLocalizations(const Locale('es'));

  HfNow sample({
    String sfi = '100',
    String aIndex = '9',
    String kIndex = '3',
    String geomag = 'UNSETTLD',
    String noise = 'S2-S3',
    String muf = 'NoRpt',
    List<HfBand>? bands,
    HfVhf vhf = const HfVhf(),
  }) =>
      HfNow(
        sfi: sfi,
        aIndex: aIndex,
        kIndex: kIndex,
        xray: 'B2.2',
        sunspots: '23',
        solarWind: '508.8',
        geomag: geomag,
        noise: noise,
        muf: muf,
        vhf: vhf,
        bands: bands ??
            const [
              HfBand(name: '80m-40m', day: 'Poor', night: 'Fair'),
              HfBand(name: '30m-20m', day: 'Good', night: 'Good'),
              HfBand(name: '17m-15m', day: 'Fair', night: 'Fair'),
              HfBand(name: '12m-10m', day: 'Poor', night: 'Band Closed'),
            ],
        updated: '17 Sep 2026 0513 GMT',
      );

  void seedHf(HfNow? now) => HfCenter.instance.now = now;

  group('短波组件快照', () {
    test('没有数据时给占位，不抛异常', () {
      seedHf(null);
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);

      expect(snap['hasData'], isFalse);
      expect(snap['v'], kHfWidgetSnapshotVersion);
      expect((snap['emptyLabel'] as String).isNotEmpty, isTrue);
      expect(snap['bands'], isEmpty);
      expect((snap['dayLabel'] as String).isNotEmpty, isTrue);
      expect((snap['nightLabel'] as String).isNotEmpty, isTrue);
      expect(() => jsonEncode(snap), returnsNormally);
    });

    test('有数据时汇总三格 + 四行波段，且可 JSON 编码', () {
      seedHf(sample());
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);

      expect(snap['hasData'], isTrue);
      final sum = snap['indices'] as List;
      expect(sum.length, kHfWidgetSummaryCells);
      expect((sum[0] as Map)['label'], zh.hfSfi);
      expect((sum[1] as Map)['label'], zh.hfKp);
      expect((sum[2] as Map)['label'], zh.hfAIndex);

      final bands = snap['bands'] as List;
      expect(bands.length, 4);
      expect((bands[0] as Map)['name'], '80m/40m');
      expect(() => jsonEncode(snap), returnsNormally);
    });

    test('字段名与 Kotlin 侧读的键一致（跨语言契约）', () {
      seedHf(sample());
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);

      for (final k in ['v', 'hasData', 'title', 'indices', 'dayLabel', 'nightLabel',
        'nowPrefix', 'dayFrom', 'dayTo',
        'bands', 'six', 'tip',
        'emptyLabel']) {
        expect(snap.containsKey(k), isTrue, reason: '快照缺 $k');
      }
      expect((snap['nowPrefix'] as String).isNotEmpty, isTrue);
      expect(snap['dayFrom'], kHfDayFromHour);
      expect(snap['dayTo'], kHfDayToHour);
      for (final c in snap['indices'] as List) {
        expect((c as Map).keys.toSet(), {'label', 'value', 'color'});
      }
      for (final b in snap['bands'] as List) {
        final map = b as Map;
        for (final k in ['name', 'dayLabel', 'dayLevel', 'nightLabel',
          'nightLevel']) {
          expect(map.containsKey(k), isTrue, reason: '波段行缺 $k');
        }
      }
    });

    test('波段行数不超过布局的行数（多余会被静默丢弃）', () {
      seedHf(sample(bands: const [
        HfBand(name: 'a', day: 'Good', night: 'Good'),
        HfBand(name: 'b', day: 'Good', night: 'Good'),
        HfBand(name: 'c', day: 'Good', night: 'Good'),
        HfBand(name: 'd', day: 'Good', night: 'Good'),
        HfBand(name: 'e', day: 'Good', night: 'Good'),
      ]));
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      expect((snap['bands'] as List).length, kHfWidgetBandRows);
      expect(kHfWidgetBandRows, 4, reason: '与布局行数必须一致');
    });

    test('条件文案已本地化，且带上了颜色', () {
      seedHf(sample());
      final zhSnap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      final enSnap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: en);

      final zhRow = (zhSnap['bands'] as List).first as Map;
      final enRow = (enSnap['bands'] as List).first as Map;
      expect(zhRow['dayLabel'], zh.hfQPoor);
      expect(enRow['dayLabel'], en.hfQPoor);
      expect(zhRow['dayLabel'], isNot(enRow['dayLabel']),
          reason: '中英文案应该不同');
      expect(zhRow['dayLevel'], enRow['dayLevel']);
    });

    test('Band Closed 用灰色，不是红/绿', () {
      seedHf(sample());
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      final last = (snap['bands'] as List).last as Map;
      expect(last['nightLabel'], zh.hfQClosed);
      expect(last['nightLevel'], 'closed');
    });
  });

  group('昼夜判定（规则只有一处，钉住它）', () {
    test('07:00–19:00 记作日间，两端闭合方向按 [from, to)', () {
      expect(hfIsDaytime(DateTime(2026, 9, 18, 6, 59)), isFalse);
      expect(hfIsDaytime(DateTime(2026, 9, 18, 7, 0)), isTrue);
      expect(hfIsDaytime(DateTime(2026, 9, 18, 18, 59)), isTrue);
      expect(hfIsDaytime(DateTime(2026, 9, 18, 19, 0)), isFalse);
    });

    test('bestBandAt 与建议用的是同一个判定（否则面板与组件会互相矛盾）', () {
      final n = sample(bands: const [
        HfBand(name: '80m-40m', day: 'Good', night: 'Poor'),
      ]);
      seedHf(n);
      final now = HfCenter.instance.now!;
      final at20 = now.bestBandAt(DateTime(2026, 9, 18, 20));
      final at10 = now.bestBandAt(DateTime(2026, 9, 18, 10));
      expect(at20?.name, '80m-40m');
      expect(at10?.name, '80m-40m');
    });
  });

  group('谈联提示（组件底部那一行）', () {
    test('有数据时一定给出提示，且键名与 Kotlin 读取的一致', () {
      seedHf(sample());
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      final tip = snap['tip'];
      expect(tip, isNotNull, reason: 'Kp=3 / SFI=100 时应给出传播类提示');
      final m = tip! as Map;
      expect(m.keys.toSet(),
          {'iconName', 'levelLabel', 'level', 'color', 'text', 'shortText'});
      expect((m['text'] as String).isNotEmpty, isTrue);
      expect((m['shortText'] as String).isNotEmpty, isTrue);
      expect(
        [zh.hamLevelDanger, zh.hamLevelWarn, zh.hamLevelGood, zh.hamLevelTip],
        contains(m['levelLabel']),
        reason: '级别文案必须是本地化标签，而不是英文枚举名',
      );
    });

    test('提示与面板同源：地磁暴时给出风暴级提示', () {
      seedHf(sample(geomag: 'STORM', kIndex: '6'));
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      final m = snap['tip']! as Map;
      expect(m['level'], 'warn', reason: '地磁暴是「注意」级，应排在最前');
      expect(m['text'], zh.hfTipStorm);
    });

    test('没有数据时 tip 为 null（整行收起，而不是留空壳）', () {
      seedHf(null);
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      expect(snap['tip'], isNull);
    });
  });

  group('chip 等级契约', () {
    test('level 名落在 Kotlin 认识的集合里', () {
      const known = {'good', 'fair', 'poor', 'closed', 'unknown'};
      const chipLevels = {'good', 'fair', 'poor', 'closed'};
      for (final (day, night) in const [
        ('Good', 'Poor'),
        ('Fair', 'Band Closed'),
        ('no report', 'NoRpt'),
        ('--', 'Band Closed'),
      ]) {
        seedHf(sample(bands: [HfBand(name: 'x', day: day, night: night)]));
        final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
        final row = (snap['bands'] as List).first as Map;
        for (final key in ['dayLevel', 'nightLevel']) {
          expect(known, contains(row[key]),
              reason: 'level=${row[key]} 不在允许集合里');
        }
        for (final (raw, key) in [(day, 'dayLevel'), (night, 'nightLevel')]) {
          final q = hfQualityOf(raw);
          if (q == HfQuality.unknown) continue;
          expect(chipLevels, contains(row[key]),
              reason: '源数据 $raw 有明确条件，却落到了灰底（${row[key]}）');
        }
      }
    });
  });

  group('Kp / A 阈值染色', () {
    int kpColor(int k) {
      seedHf(sample(kIndex: '$k'));
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      return ((snap['indices'] as List)[1] as Map)['color'] as int;
    }

    int aColor(int a) {
      seedHf(sample(aIndex: '$a'));
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      return ((snap['indices'] as List)[2] as Map)['color'] as int;
    }

    test('Kp ≤3 绿、=4 橙、≥5 红（与 hf.dart 的 geomagActive/Storm 同阈值）', () {
      const green = 0xFF16A34A;
      const orange = 0xFFD97706;
      const red = 0xFFE11D48;
      expect(kpColor(0), green);
      expect(kpColor(3), green);
      expect(kpColor(4), orange);
      expect(kpColor(5), red);
      expect(kpColor(9), red);
    });

    test('A ≤15 绿、≤30 橙、>30 红', () {
      const green = 0xFF16A34A;
      const orange = 0xFFD97706;
      const red = 0xFFE11D48;
      expect(aColor(5), green);
      expect(aColor(15), green);
      expect(aColor(16), orange);
      expect(aColor(30), orange);
      expect(aColor(31), red);
    });

    test('Kp 阈值与 HfNow.geomagActive / geomagStorm 一致', () {
      expect(sample(kIndex: '3', geomag: 'QUIET').geomagActive, isFalse);
      expect(sample(kIndex: '4', geomag: 'QUIET').geomagActive, isTrue);
      expect(sample(kIndex: '5', geomag: 'QUIET').geomagStorm, isTrue);
    });

    test('没有数值时不染色（color = 0），而不是误染绿', () {
      seedHf(sample(kIndex: '--', aIndex: '--'));
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      expect(((snap['indices'] as List)[1] as Map)['color'], 0);
      expect(((snap['indices'] as List)[2] as Map)['color'], 0);
    });

    test('SFI 不染色（它只是太阳活动强度，高低各有玩法）', () {
      seedHf(sample(sfi: '250'));
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      expect(((snap['indices'] as List)[0] as Map)['color'], 0);
    });
  });

  group('6m 波段预测', () {
    test('Es 优先取 6m 专门项，而不是欧洲区那项', () {
      seedHf(sample(vhf: const HfVhf(
        eSkip: {'europe': 'Poor', 'europe_6m': 'Good', 'europe_4m': 'Fair'},
      )));
      expect(hfSixMeter(HfCenter.instance.now).es, 'Good');
    });

    test('没有 6m 专门项时，取各区域里**最好**的一档', () {
      seedHf(sample(vhf: const HfVhf(
        eSkip: {'europe': 'Band Closed', 'north_america': 'Fair'},
      )));
      expect(hfSixMeter(HfCenter.instance.now).es, 'Fair');
    });

    test('合成结论取三条通路里最好的一档（任一开通就值得上机）', () {
      seedHf(sample(
        kIndex: '5',
        vhf: const HfVhf(
          eSkip: {'europe_6m': 'Band Closed'},
          aurora: 'Fair',
        ),
      ));
      final six = hfSixMeter(HfCenter.instance.now);
      expect(six.quality, HfQuality.fair);
      expect(six.es, 'Band Closed');
      expect(six.aurora, 'Fair');
    });

    test('F2 需要 MUF ≥ 50MHz；NoRpt 时按不成立处理（不猜）', () {
      seedHf(sample(muf: 'NoRpt'));
      expect(hfSixMeter(HfCenter.instance.now).f2, isFalse);

      seedHf(sample(muf: '48'));
      expect(hfSixMeter(HfCenter.instance.now).f2, isFalse,
          reason: '48 < 50，不够');

      seedHf(sample(muf: '52'));
      expect(hfSixMeter(HfCenter.instance.now).f2, isTrue);
      expect(hfSixMeter(HfCenter.instance.now).quality, HfQuality.good);
    });

    test('没有 VHF 数据时，6m 三项都是 -- 而不是「未开通」', () {
      seedHf(sample(vhf: const HfVhf()));
      final six = hfSixMeter(HfCenter.instance.now);
      expect(six.es, HfNow.none);
      expect(six.aurora, HfNow.none);
      expect(six.quality, HfQuality.unknown);

      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      final sixSnap = snap['six'] as Map;
      expect(sixSnap['esValue'], HfNow.none);
      expect(sixSnap['esValue'], isNot(zh.hfQClosed));
    });
  });

  group('本地化完整性（防未翻译文本漏进快照）', () {
    test('中文快照里不残留英文质量词', () {
      seedHf(sample(
        bands: const [
          HfBand(name: '80m-40m', day: 'Good', night: 'Fair'),
          HfBand(name: '30m-20m', day: 'Poor', night: 'Band Closed'),
          HfBand(name: '17m-15m', day: 'Fair', night: 'Good'),
          HfBand(name: '12m-10m', day: 'Poor', night: 'Poor'),
        ],
      ));
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      final json = jsonEncode(snap);
      for (final w in ['Good', 'Fair', 'Poor', 'Band Closed', 'NoRpt']) {
        expect(json.contains(w), isFalse,
            reason: '中文快照里出现了未本地化的「$w」——'
                '检查是否有字段直接把源数据原始串当展示文案下发');
      }
    });

    test('英文快照里这些词是**正常**的（说明上一条不是把英文一刀切）', () {
      seedHf(sample(bands: const [
        HfBand(name: '80m-40m', day: 'Good', night: 'Fair'),
      ]));
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: en);
      final json = jsonEncode(snap);
      expect(json.contains('Good'), isTrue,
          reason: '英文界面本来就该显示 Good/Fair/Poor');
    });

    test('6m 段的 Es / 极光值已本地化，且与源数据取值一致', () {
      seedHf(sample(
        bands: const [HfBand(name: '80m-40m', day: 'Good', night: 'Good')],
        vhf: const HfVhf(
          eSkip: {'europe_6m': 'Band Closed', 'north_america': 'Band Closed'},
          aurora: 'Band Closed',
        ),
      ));
      final snap = buildHfWidgetSnapshot(hf: HfCenter.instance, s: zh);
      final six = snap['six'] as Map;
      expect(six['esValue'], zh.hfQClosed);
      expect(six['auroraValue'], zh.hfQClosed);
      expect(six['esValue'], isNot('Band Closed'));
      expect(six['label'], zh.hfQClosed, reason: '合成结论也应为未开通');
    });
  });

  group('质量文案（chip 内显示）', () {
    double textWidth(String v, double sizeSp, double em) {
      final cjk = v.runes.where((r) => r > 0x2E80).length;
      final lat = v.runes.length - cjk;
      return (cjk + lat * em) * sizeSp;
    }

    test('四种质量文案能放进两个格子（不靠省略号）', () {
      for (final s in [zh, en, id, es]) {
        for (final label in [s.hfQGood, s.hfQFair, s.hfQPoor, s.hfQClosed]) {
          expect(label, isNotEmpty);
          final w = textWidth(label, 8.5, 0.60);
          expect(w, lessThanOrEqualTo(42),
              reason: '「$label」约 ${w.toStringAsFixed(1)}dp，'
                  '超出格子的内宽 42dp（8.5sp），会被省略号截断');
        }
      }
    });

    test('波段名放得下，且留出系统字体放大（1.3 倍）的余量', () {
      for (final (size, colW) in const [(9.0, 56.0), (10.5, 68.0)]) {
        for (final name in ['80m/40m', '30m/20m', '17m/15m', '12m/10m']) {
          final scaled = textWidth(name, size * 1.3, 0.667);
          expect(scaled, lessThanOrEqualTo(colW),
              reason: '「$name」在 ${size}sp、字体放大 1.3 倍时约需 '
                  '${scaled.toStringAsFixed(1)}dp，超出 ${colW}dp 列宽会被截断');
        }
      }
    });

    test('「Band Closed」的文案不能是该语言的 UI 关闭动词', () {
      const uiCloseWords = {'关闭', '關閉', 'クローズ', 'Tutup', 'Close'};
      for (final s in [zh, en]) {
        expect(uiCloseWords.contains(s.hfQClosed), isFalse,
            reason: '「${s.hfQClosed}」在 chip 里会被读成关闭按钮，'
                '应改用表示「无传播」的状态词');
      }
      expect(zh.hfQClosed, '未开通');
    });
  });

  group('短波建议接入面板', () {
    test('地磁暴会给出风暴级建议', () {
      final tips = hfTips(sample(kIndex: '6', geomag: 'STORM'), zh);
      expect(tips, isNotEmpty);
      expect(tips.any((t) => t.level == TipLevel.warn), isTrue,
          reason: '地磁暴应当至少是「注意」级别');
    });

    test('地磁平静且 SFI 高时给出「高波段有戏」的通联机会', () {
      final tips = hfTips(
        sample(kIndex: '1', aIndex: '3', sfi: '180', geomag: 'QUIET'),
        zh,
      );
      expect(tips.isNotEmpty, isTrue);
    });

    test('没有短波数据时不产出建议（不能凭空造）', () {
      expect(hfTips(null, zh), isEmpty);
    });
  });
}
