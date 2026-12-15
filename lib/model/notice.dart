class NoticeDoc {
  final String body;

  final DateTime? fetchedAt;

  final bool fromCache;

  const NoticeDoc(this.body, {this.fetchedAt, this.fromCache = false});
}
