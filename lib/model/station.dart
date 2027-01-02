import 'dart:math' as math;

import '../utils/geo.dart';
import 'telemetry_point.dart';
import 'track_point.dart';

enum St { online, moving, stopped, emergency, offline }

class Station {
  final String call;
  String symbol;
  String symbolTable;
  final String alias;
  double lat, lng;
  double? alt;
  double? speed, course;
  String? comment;
  DateTime lastHeard;
  St status;
  List<TrackPt> track;
  String? wx;
  Map<String, String>? fmo;
  Map<String, String>? aprslocus;
  String? path;
  String? toCall;

  String? statusText;

  bool favorite;
  bool manual;

  bool remote;

  String? heardVia;
  List<TelemetryPt> telemetry;
  int trackRev = 0;
  int telemetryRev = 0;

  Station({
    required this.call,
    required this.symbol,
    this.symbolTable = '/',
    this.alias = '',
    required this.lat,
    required this.lng,
    this.alt,
    this.speed,
    this.course,
    this.comment,
    required this.lastHeard,
    this.status = St.online,
    this.track = const [],
    this.telemetry = const [],
    this.wx,
    this.fmo,
    this.aprslocus,
    this.path,
    this.toCall,
    this.statusText,
    this.favorite = false,
    this.manual = false,
    this.remote = false,
    this.heardVia,
  });

  void appendTrack(TrackPt pt, int maxPts) {
    if (track.isEmpty) {
      track = <TrackPt>[pt];
    } else {
      track.add(pt);
      if (track.length > maxPts) {
        track.removeRange(0, track.length - maxPts);
      }
    }
    trackRev++;
  }

  void insertTrackAt(int index, TrackPt pt, int maxPts) {
    if (track.isEmpty) {
      if (index != 0) throw RangeError.range(index, 0, 0, 'index');
      track = <TrackPt>[pt];
    } else {
      track.insert(index, pt);
      if (track.length > maxPts) {
        track.removeRange(0, track.length - maxPts);
      }
    }
    trackRev++;
  }

  void trimTrack(int maxPts) {
    if (track.length <= maxPts) return;
    track.removeRange(0, track.length - maxPts);
    trackRev++;
  }

  void appendTelemetry(TelemetryPt pt, int maxPts) {
    if (telemetry.isEmpty) {
      telemetry = <TelemetryPt>[pt];
    } else {
      telemetry.add(pt);
      if (telemetry.length > maxPts) {
        telemetry.removeRange(0, telemetry.length - maxPts);
      }
    }
    telemetryRev++;
  }

  String get lastSeen {
    final d = DateTime.now().difference(lastHeard);
    if (d.inSeconds < 60) return '${d.inSeconds}秒前';
    if (d.inMinutes < 60) return '${d.inMinutes}分前';
    if (d.inHours < 24) return '${d.inHours}小时前';
    if (d.inDays < 7) return '${d.inDays}天前';
    return '${lastHeard.year}-${lastHeard.month.toString().padLeft(2, '0')}';
  }

  static int onlineWindowSec = 300;

  St effectiveStatusAt(DateTime now) {
    final d = now.difference(lastHeard);
    if (d.inSeconds >= onlineWindowSec) return St.offline;
    if (status == St.moving) return St.moving;
    if (status == St.stopped) return St.stopped;
    return St.online;
  }

  St get effectiveStatus => effectiveStatusAt(DateTime.now());

  bool get isIss {
    final c = baseCall.toUpperCase();
    if (c == 'RS0ISS' || c == 'NA1SS' || c == 'OR4ISS') return true;
    return (comment ?? '').toUpperCase().contains('ARISS') ||
        alias.toUpperCase().contains('ARISS');
  }

  String get baseCall =>
      call.contains('-') ? call.substring(0, call.indexOf('-')) : call;

  String get speedStr =>
      speed != null ? '${speed!.toStringAsFixed(0)} km/h' : '--';
  String get altStr => alt != null ? '${alt!.toStringAsFixed(0)} m' : '--';
  String get posStr => '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
  String get grid => maidenhead(lat, lng);

  static const aprslocusToCalls = {'APALOC', 'APRSLOCUS', 'APOLOCUS'};

  bool get isAprslocusStation =>
      aprslocusToCalls.contains((toCall ?? '').toUpperCase()) ||
      (aprslocus?.containsKey('软件') ?? false) ||
      (comment?.toLowerCase().contains('aprslocus') ?? false) ||
      call.toUpperCase().contains('APRSLOCUS');

  double distKm(double flat, double flng) => haversine(lat, lng, flat, flng);

  double bearingFrom(double flat, double flng) {
    final phi1 = flat * math.pi / 180;
    final phi2 = lat * math.pi / 180;
    final dLng = (lng - flng) * math.pi / 180;
    final y = math.sin(dLng) * math.cos(phi2);
    final x =
        math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(dLng);
    final brg = math.atan2(y, x) * 180 / math.pi;
    return (brg + 360) % 360;
  }

  String bearingStr(double? flat, double? flng) {
    if (flat == null || flng == null) return '--';
    return '${bearingFrom(flat, flng).toStringAsFixed(0)}°';
  }

  TypeGroup get typeGroup {
    final hasFmoData = (fmo != null && fmo!.isNotEmpty);
    final isFmoSymbol =
        symbol == 'i' || (symbolTable == '\\' && symbol == 'I');
    if (hasFmoData || isFmoSymbol) return TypeGroup.fmo;
    switch (symbol) {
      case '>':
      case '<':
      case 'c':
      case 'k':
      case 'x':
        return TypeGroup.mobile;
      case '!':
      case '/':
      case '_':
        return TypeGroup.fixed;
      case 'R':
      case '#':
        return TypeGroup.infra;
      case 'W':
      case 'w':
        return TypeGroup.wx;
      default:
        return TypeGroup.other;
    }
  }
}

enum TypeGroup { mobile, fixed, infra, wx, fmo, other }

TypeGroup? typeGroupByName(String name) {
  for (final g in TypeGroup.values) {
    if (g.name == name) return g;
  }
  return null;
}
