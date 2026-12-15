class AprsFmt {
  static String lat(double v) {
    final a = v.abs();
    final deg = a.floor();
    final min = (a - deg) * 60;
    final d = deg.toString().padLeft(2, '0');
    final mStr = min.toStringAsFixed(2);
    final m = mStr.padLeft(5, '0');
    return '$d$m${v >= 0 ? 'N' : 'S'}';
  }

  static String lng(double v) {
    final a = v.abs();
    final deg = a.floor();
    final min = (a - deg) * 60;
    final d = deg.toString().padLeft(3, '0');
    final mStr = min.toStringAsFixed(2);
    final m = mStr.padLeft(5, '0');
    return '$d$m${v >= 0 ? 'E' : 'W'}';
  }

  static String blur(String field, int digits) {
    if (digits <= 0) return field;
    final dir = field.substring(field.length - 1);
    final chars = field.substring(0, field.length - 1).split('');
    var left = digits;
    for (var i = chars.length - 1; i >= 0 && left > 0; i--) {
      if (chars[i] == '.') continue;
      chars[i] = ' ';
      left--;
    }
    return '${chars.join()}$dir';
  }

  static String position(
      String call, double latitude, double longitude, String symbol,
      {String? comment, String path = 'APALOC,TCPIP*', int ambiguity = 0}) {
    final body = '!${blur(lat(latitude), ambiguity)}'
        '/${blur(lng(longitude), ambiguity)}$symbol';
    final c = comment?.trim() ?? '';
    return '$call>$path:$body$c';
  }

  static String message(String call, String dest, String text, String id,
      {String path = 'APALOC,TCPIP*'}) {
    return '$call>$path::${dest.padRight(9)}:$text{$id';
  }

  static String messageNoAck(String call, String dest, String text, String id,
      {String path = 'APALOC,TCPIP*'}) {
    return '$call>$path::${dest.padRight(9)}:$text{${id}_';
  }
  static String randId() {
    final r = DateTime.now().millisecondsSinceEpoch;
    return '${r % 10000}'.padLeft(4, '0');
  }
}

class AprsPhg {
  AprsPhg._();

  static const List<int> powerSteps = [0, 1, 4, 9, 16, 25, 36, 49, 64, 81];

  static int heightStepFeet(int code) => 10 * (1 << code);

  static int powerCode(num watts) {
    final w = watts.toDouble();
    if (!w.isFinite || w <= 0) return 0;
    var best = 0;
    for (var i = 0; i < powerSteps.length; i++) {
      if (powerSteps[i] <= w) best = i;
    }
    return best;
  }

  static int heightCode(num feet) {
    final f = feet.toDouble();
    if (!f.isFinite || f <= 0) return 0;
    var best = 0;
    for (var i = 0; i < 10; i++) {
      if (heightStepFeet(i) <= f) best = i;
    }
    return best;
  }

  static int gainCode(num db) {
    final d = db.toDouble();
    if (!d.isFinite || d <= 0) return 0;
    final r = d.round();
    return r > 9 ? 9 : r;
  }

  static int directivityCode(int deg, {bool isOmni = true}) {
    if (isOmni) return 0;
    const table = [0, 45, 90, 135, 180, 225, 270, 315, 360];
    var best = 0;
    var bestDiff = 1 << 30;
    for (var i = 1; i < table.length; i++) {
      final diff = (table[i] - deg).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        best = i;
      }
    }
    return best;
  }

  static String encode({
    required num watts,
    required num heightFeet,
    required num gainDb,
    int directivityDeg = 0,
    bool isOmni = true,
  }) {
    return 'PHG'
        '${powerCode(watts)}'
        '${heightCode(heightFeet)}'
        '${gainCode(gainDb)}'
        '${directivityCode(directivityDeg, isOmni: isOmni)}';
  }

  static int heightStepMeters(int code) =>
      (heightStepFeet(code) * 0.3048).round();

  static ({int watts, int heightM, int gainDb, String dir})? decode(String text) {
    final m = RegExp(r'PHG([0-9])([0-9])([0-9])([0-9])').firstMatch(text);
    if (m == null) return null;
    const dirs = ['360°', 'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final d = int.parse(m.group(4)!);
    return (
      watts: powerStepWatts(int.parse(m.group(1)!)),
      heightM: heightStepMeters(int.parse(m.group(2)!)),
      gainDb: int.parse(m.group(3)!),
      dir: d < dirs.length ? dirs[d] : '?',
    );
  }


  static int powerStepWatts(int code) => powerSteps[code.clamp(0, 9)];
}
