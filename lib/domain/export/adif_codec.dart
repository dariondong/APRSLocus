import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;

import '../../model/adif.dart';

class _AdifEncodeArgs {
  final List<AdifRecord> records;
  final AdifOptions options;
  final String programId;
  final String programVersion;
  final DateTime? created;

  const _AdifEncodeArgs({
    required this.records,
    required this.options,
    required this.programId,
    required this.programVersion,
    this.created,
  });
}

String _encodeAdifTask(_AdifEncodeArgs a) => Adif.encode(
      a.records,
      options: a.options,
      programId: a.programId,
      programVersion: a.programVersion,
      created: a.created,
    );

class Adif {
  Adif._();

  static const version = '3.1.4';

  static const int asyncThreshold = 200;

  static const modeChoices = <String?>['PKT', 'FM', 'DATA', null];

  static const bandChoices = <String?>[null, '2m', '70cm', '1.25m', '23cm', '6m'];

  static const freqPresets = <String>['144.640', '144.800', '144.390', '145.825'];

  static String? normalizeFreq(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return null;
    s = s.replaceAll(RegExp(r'\s*mhz$', caseSensitive: false), '').trim();
    s = s.replaceAll(',', '.');
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(s)) return null;
    final v = double.tryParse(s);
    if (v == null || v <= 0 || v > 30000) return null;
    return s;
  }

  static String stripSsid(String call) {
    final c = call.trim();
    final i = c.indexOf('-');
    return i <= 0 ? c : c.substring(0, i);
  }

  static String encode(
    List<AdifRecord> records, {
    AdifOptions options = const AdifOptions(),
    String programId = 'APRSlocus',
    String programVersion = '',
    DateTime? created,
  }) {
    final b = StringBuffer()
      ..write(_field('ADIF_VER', version))
      ..write(_field('PROGRAMID', programId));
    if (programVersion.isNotEmpty) {
      b.write(_field('PROGRAMVERSION', programVersion));
    }
    final c = (created ?? DateTime.now()).toUtc();
    b
      ..write(_field('CREATED_TIMESTAMP', '${dateOf(c)} ${timeOf(c)}'))
      ..write('<EOH>')
      ..write('\n');

    for (final r in records) {
      b.write(record(r, options));
    }
    return b.toString();
  }

  static Future<String> encodeAsync(
    List<AdifRecord> records, {
    AdifOptions options = const AdifOptions(),
    String programId = 'APRSlocus',
    String programVersion = '',
    DateTime? created,
  }) {
    if (records.length < asyncThreshold) {
      return Future<String>.value(
        encode(
          records,
          options: options,
          programId: programId,
          programVersion: programVersion,
          created: created,
        ),
      );
    }
    return compute(
      _encodeAdifTask,
      _AdifEncodeArgs(
        records: records,
        options: options,
        programId: programId,
        programVersion: programVersion,
        created: created,
      ),
    );
  }

  static String record(AdifRecord r, AdifOptions options) {
    final t = r.timeOn.toUtc();
    final call = r.call.trim().toUpperCase();
    final b = StringBuffer()
      ..write(_field('CALL', options.stripSsid ? stripSsid(call) : call))
      ..write(_field('QSO_DATE', dateOf(t)))
      ..write(_field('TIME_ON', timeOf(t)));
    if (options.mode != null) {
      b.write(_field('MODE', options.mode!));
      if (options.subModeAprs) b.write(_field('SUBMODE', 'APRS'));
    }
    if (options.band != null) b.write(_field('BAND', options.band!));
    if (options.freq != null) b.write(_field('FREQ', options.freq!));
    b
      ..write('<EOR>')
      ..write('\n');
    return b.toString();
  }

  static String _field(String name, String value) =>
      '<$name:${utf8.encode(value).length}>$value';

  static String dateOf(DateTime utc) {
    final u = utc.toUtc();
    return '${u.year.toString().padLeft(4, '0')}'
        '${u.month.toString().padLeft(2, '0')}'
        '${u.day.toString().padLeft(2, '0')}';
  }

  static String timeOf(DateTime utc) {
    final u = utc.toUtc();
    return '${u.hour.toString().padLeft(2, '0')}'
        '${u.minute.toString().padLeft(2, '0')}'
        '${u.second.toString().padLeft(2, '0')}';
  }

  static String fileName(DateTime local) => 'APRSlocus_'
      '${local.year.toString().padLeft(4, '0')}'
      '${local.month.toString().padLeft(2, '0')}'
      '${local.day.toString().padLeft(2, '0')}_'
      '${local.hour.toString().padLeft(2, '0')}'
      '${local.minute.toString().padLeft(2, '0')}'
      '${local.second.toString().padLeft(2, '0')}.adi';
}
