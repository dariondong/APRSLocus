import '../../domain/repositories/notice_repository.dart';
import '../../model/notice.dart';
import '../view_models/view_model.dart';

typedef NoticeLoadCached = Future<NoticeDoc?> Function();
typedef NoticeLoadNetwork = Future<NoticeDoc?> Function(String lang);
typedef NoticeSummarize = String Function(String markdown);

class NoticeBannerState {
  final bool noticeBanner;
  final NoticeDoc? doc;
  final String summary;
  final bool loading;
  final bool tried;

  const NoticeBannerState({
    this.noticeBanner = false,
    this.doc,
    this.summary = '',
    this.loading = false,
    this.tried = false,
  });

  bool get hasContent => doc != null && summary.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoticeBannerState &&
          other.noticeBanner == noticeBanner &&
          other.doc == doc &&
          other.summary == summary &&
          other.loading == loading &&
          other.tried == tried;

  @override
  int get hashCode => Object.hash(noticeBanner, doc, summary, loading, tried);
}

class NoticeBannerViewModel extends ViewModel<NoticeBannerState> {
  NoticeBannerViewModel({
    required NoticeRepository notice,
    required NoticeLoadCached loadCached,
    required NoticeLoadNetwork loadNetwork,
    required NoticeSummarize summarize,
  }) : this._(notice, loadCached, loadNetwork, summarize);

  NoticeBannerViewModel._(
    this._notice,
    this._loadCached,
    this._loadNetwork,
    this._summarize,
  ) : super(const NoticeBannerState()) {
    _notice.addListener(_syncFromRepo);
    _syncFromRepo();
  }

  final NoticeRepository _notice;
  final NoticeLoadCached _loadCached;
  final NoticeLoadNetwork _loadNetwork;
  final NoticeSummarize _summarize;
  bool _disposed = false;

  bool get noticeBanner => state.noticeBanner;

  void setNoticeBanner(bool v) {
    _notice.setNoticeBanner(v);
    _syncFromRepo();
  }

  void _syncFromRepo() {
    if (_disposed) return;
    final next = NoticeBannerState(
      noticeBanner: _notice.noticeBanner,
      doc: state.doc,
      summary: state.summary,
      loading: state.loading,
      tried: state.tried,
    );
    if (next == state) return;
    state = next;
  }

  Future<void> boot(String lang) async {
    if (_disposed || !_notice.noticeBanner) return;
    final cached = await _loadCached();
    if (_disposed) return;
    if (cached != null) {
      state = NoticeBannerState(
        noticeBanner: _notice.noticeBanner,
        doc: cached,
        summary: _summarize(cached.body),
        loading: state.loading,
        tried: state.tried,
      );
      _notice.onNoticeLoaded(cached.body);
    }
    await refresh(lang);
  }

  Future<void> refresh(String lang) async {
    if (_disposed || !_notice.noticeBanner || state.loading) return;
    state = NoticeBannerState(
      noticeBanner: _notice.noticeBanner,
      doc: state.doc,
      summary: state.summary,
      loading: true,
      tried: state.tried,
    );
    final doc = await _loadNetwork(lang);
    if (_disposed) return;
    final nextDoc = doc ?? state.doc;
    final nextSummary = doc != null ? _summarize(doc.body) : state.summary;
    state = NoticeBannerState(
      noticeBanner: _notice.noticeBanner,
      doc: nextDoc,
      summary: nextSummary,
      loading: false,
      tried: true,
    );
    if (doc != null) {
      _notice.onNoticeLoaded(doc.body);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _notice.removeListener(_syncFromRepo);
    super.dispose();
  }
}
