library;

enum AppFeature {
  rank('rank'),
  honor('honor'),
  sponsor('sponsor'),
  lifeGuard('lifeGuard'),
  translate('translate'),
  tracks('tracks'),
  adif('adif'),
  cloudSync('cloudSync');

  const AppFeature(this.id);
  final String id;
}

AppFeature? appFeatureById(String id) {
  for (final f in AppFeature.values) {
    if (f.id == id) return f;
  }
  return null;
}
