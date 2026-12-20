import 'dart:math' as math;

String maidenhead(double lat, double lng, [int precision = 6]) {
  var lngW = lng;
  if (lngW < -180) lngW += 360;
  if (lngW > 180) lngW -= 360;
  final buf = StringBuffer();
  buf.writeCharCode(65 + ((lngW + 180) / 20).floor().clamp(0, 17));
  buf.writeCharCode(65 + ((lat + 90) / 10).floor().clamp(0, 17));
  if (precision >= 4) {
    buf.writeCharCode(48 + (((lngW + 180) % 20) / 2).floor());
    buf.writeCharCode(48 + ((lat + 90) % 10).floor());
  }
  if (precision >= 6) {
    buf.writeCharCode(97 + (((lngW + 180) % 2) * 12).floor());
    buf.writeCharCode(97 + (((lat + 90) % 1) * 24).floor());
  }
  if (precision >= 8) {
    buf.writeCharCode(48 + ((((lngW + 180) % (1 / 12)) * 240).floor() % 10));
    buf.writeCharCode(48 + ((((lat + 90) % (1 / 24)) * 480).floor() % 10));
  }
  return buf.toString();
}

double haversine(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  final dLat = _rad(lat2 - lat1);
  final dLng = _rad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_rad(lat1)) *
          math.cos(_rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * r * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

double _rad(double deg) => deg * math.pi / 180.0;
