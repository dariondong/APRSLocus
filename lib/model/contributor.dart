class Contributor {
  final String login;

  final int commits;

  final String avatar;

  const Contributor(this.login, this.commits, {this.avatar = ''});

  Map<String, dynamic> toJson() =>
      {'login': login, 'contributions': commits, 'avatar_url': avatar};

  static Contributor? fromJson(Object? j) {
    if (j is! Map) return null;
    final login = (j['login'] ?? '').toString().trim();
    if (login.isEmpty) return null;
    final raw = j['contributions'];
    final n = raw is int ? raw : int.tryParse('$raw') ?? 0;
    return Contributor(
      login,
      n < 0 ? 0 : n,
      avatar: (j['avatar_url'] ?? '').toString().trim(),
    );
  }
}
