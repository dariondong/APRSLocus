class BackRouter {
  BackRouter._();

  static final BackRouter instance = BackRouter._();

  bool Function()? _inner;

  bool consume() {
    final h = _inner;
    if (h == null) return false;
    return h();
  }

  void setInner(bool Function()? h) => _inner = h;

  void clearInner(bool Function()? h) {
    if (identical(_inner, h)) _inner = null;
  }
}
