final RegExp ssidPattern = RegExp(r'^[0-9A-Z]{1,2}$');

String? normalizeSsid(String raw) {
  var v = raw.trim().toUpperCase();
  if (v.startsWith('-')) v = v.substring(1);
  if (v.isEmpty || v == '0') return '';
  if (!ssidPattern.hasMatch(v)) return null;
  return v;
}
