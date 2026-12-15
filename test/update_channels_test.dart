library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:aprslocus/model/update_channel.dart';


void main() {
  group('解析', () {
    test('空 / 坏数据一律退回内置清单', () {
      for (final bad in [
        null,
        '',
        '   ',
        'not json',
        '[]',
        '{"channels": []}',
        '{"channels": [{"id": "x", "base": "ftp://nope"}]}',
      ]) {
        final cfg = UpdateChannelConfig.parse(bad);
        expect(cfg.channels.length, kFallbackChannels.length, reason: '$bad');
        expect(cfg.resolvedDefault, kFallbackChannelId);
      }
    });

    test('顺序、默认与地址都按官网那份来', () {
      const text = '''
{"default":"b","channels":[
  {"id":"a","name":"A","base":"https://a.example/api/"},
  {"id":"b","name":"B","base":"https://b.example"}
]}''';
      final cfg = UpdateChannelConfig.parse(text);
      expect(cfg.channels.map((c) => c.id).toList(), ['a', 'b']);
      expect(cfg.resolvedDefault, 'b');
      expect(cfg.channels.first.base, 'https://a.example/api');
      expect(cfg.channels.first.displayHost, 'a.example');
      expect(cfg.byId('b')?.name, 'B');
      expect(cfg.byId('nope'), isNull);
    });

    test('默认写错时用第一条，不至于没有默认', () {
      const text = '''
{"default":"ghost","channels":[{"id":"a","base":"https://a.example"}]}''';
      final cfg = UpdateChannelConfig.parse(text);
      expect(cfg.resolvedDefault, 'a');
    });

    test('不合法的条目跳过，name 缺省用 id', () {
      final list = parseChannelList(jsonDecode('''
{"channels":[
  {"id":"","base":"https://a.example"},
  {"id":"nobase"},
  {"id":"bad","base":"javascript:alert(1)"},
  {"id":"ok","base":"https://ok.example"},
  {"id":"ok","base":"https://dup.example"}
]}'''));
      expect(list, isNotNull);
      expect(list!.map((c) => c.id).toList(), ['ok']);
      expect(list.first.name, 'ok');
    });

    test('最多收八条，官网刷满也不至于糊满屏', () {
      final many = {
        'channels': [
          for (var i = 0; i < 20; i++)
            {'id': 'c$i', 'base': 'https://c$i.example'},
        ],
      };
      final list = parseChannelList(many);
      expect(list!.length, kMaxChannels);
    });
  });

  group('内置兜底与官网那份一致', () {
    test('docs/assets/update_channels.json', () {
      final f = File('docs/assets/update_channels.json');
      expect(f.existsSync(), isTrue,
          reason: '官网那份渠道清单不在仓库里（docs/assets/）');
      final cfg = UpdateChannelConfig.parse(f.readAsStringSync());
      expect(cfg.channels.map((c) => c.id).toList(),
          kFallbackChannels.map((c) => c.id).toList());
      for (final c in cfg.channels) {
        final fb = kFallbackChannels.firstWhere((x) => x.id == c.id);
        expect(c.base, fb.base, reason: '${c.id} 的地址与内置兜底不一致');
      }
      expect(cfg.resolvedDefault, kFallbackChannelId);
    });
  });
}
