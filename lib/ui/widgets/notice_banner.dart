import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'markdown_view.dart';
import 'app_surface.dart';

import '../../domain/repositories/notice_repository.dart';
import '../theme/theme.dart';
import 'common_widgets.dart';
import '../../data/sources/notice_store.dart';
import 'notice_banner_view_model.dart';

class NoticeBanner extends StatelessWidget {
  const NoticeBanner({super.key, this.viewModel});

  final NoticeBannerViewModel? viewModel;

  static const double stripHeight = 34;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<NoticeBannerViewModel>.value(
        value: vm,
        child: const _NoticeBannerView(),
      );
    }
    return ChangeNotifierProvider<NoticeBannerViewModel>(
      create: (ctx) => NoticeBannerViewModel(
        notice: ctx.read<NoticeRepository>(),
        loadCached: () => NoticeStore.instance.cachedOnly(),
        loadNetwork: (lang) => NoticeStore.instance.load(lang: lang),
        summarize: NoticeStore.summaryOf,
      ),
      child: const _NoticeBannerView(),
    );
  }
}

class _NoticeBannerView extends StatefulWidget {
  const _NoticeBannerView();

  @override
  State<_NoticeBannerView> createState() => _NoticeBannerViewState();
}

class _NoticeBannerViewState extends State<_NoticeBannerView> {
  late NoticeBannerViewModel _notice;
  bool _hasVm = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final vm = context.read<NoticeBannerViewModel>();
    if (!_hasVm || !identical(_notice, vm)) {
      _notice = vm;
      _hasVm = true;
      _boot();
    }
  }

  Future<void> _boot() async {
    if (!_notice.noticeBanner) return;
    await _notice.boot(noticeLangOf(context));
  }

  Future<void> _refresh() async {
    await _notice.refresh(noticeLangOf(context));
  }

  void _open() {
    final d = _notice.state.doc;
    if (d == null) return;
    showNoticeSheet(context,
        markdown: d.body, fetchedAt: d.fetchedAt, fromCache: d.fromCache);
  }

  void _dismiss() => _notice.setNoticeBanner(false);

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NoticeBannerViewModel>();
    if (!identical(_notice, vm)) {
      _notice = vm;
    }
    if (!_notice.noticeBanner) return const SizedBox.shrink();
    final s = S.of(context);
    final st = _notice.state;
    final doc = st.doc;
    final hasContent = st.hasContent;

    return SizedBox(
      height: NoticeBanner.stripHeight,
      child: MaterialSurface(
        radius: 12,
        blurSigma: C.chipBlur,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: hasContent ? _open : null,
          child: Container(
            padding: const EdgeInsets.only(left: 10, right: 2),
            decoration: BoxDecoration(
              color: C.chipFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: C.cyan.withValues(alpha: 0.4)),
              boxShadow: elev2(),
            ),
            child: Row(
              children: [
                Icon(Icons.campaign_rounded, size: 15, color: C.cyan),
                const SizedBox(width: 8),
                Expanded(
                  child: hasContent
                      ? Text.rich(
                          TextSpan(children: [
                            TextSpan(
                                text: '${s.noticeTitle} · ',
                                style: ts(11, c: C.cyan, w: FontWeight.w700)),
                            TextSpan(
                                text: st.summary,
                                style: ts(11, c: C.ink, w: FontWeight.w600)),
                          ]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: Text(
                                st.loading ? s.noticeLoading : s.noticeEmpty,
                                style: ts(11, c: C.grey),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!st.loading && st.tried)
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _refresh,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4, vertical: 2),
                                  child: Text(s.retry,
                                      style: ts(11,
                                          c: C.blue, w: FontWeight.w700)),
                                ),
                              ),
                          ],
                        ),
                ),
                if (st.loading)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: SizedBox(
                      width: 11,
                      height: 11,
                      child: CircularProgressIndicator(
                          strokeWidth: 1.6, color: C.cyan),
                    ),
                  ),
                if (hasContent) ...[
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right_rounded, size: 15, color: C.cyan),
                ],
                if (hasContent && doc!.fromCache && doc.fetchedAt != null) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.cloud_off_rounded, size: 12, color: C.orange),
                ],
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _dismiss,
                  child: SizedBox(
                    width: 30,
                    height: NoticeBanner.stripHeight,
                    child: Icon(Icons.close_rounded,
                        size: 15, color: C.grey.withValues(alpha: 0.8)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showNoticeSheet(
  BuildContext context, {
  required String markdown,
  DateTime? fetchedAt,
  bool fromCache = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => NoticeSheet(
      markdown,
      fetchedAt: fetchedAt,
      fromCache: fromCache,
    ),
  );
}

String noticeLangOf(BuildContext context) {
  final code = Localizations.localeOf(context).toString();
  const known = {'zh', 'zh_TW', 'en', 'ja', 'es', 'id'};
  return known.contains(code) ? code : 'en';
}

class NoticeSheet extends StatefulWidget {
  final String markdown;
  final DateTime? fetchedAt;
  final bool fromCache;

  const NoticeSheet(this.markdown,
      {super.key, this.fetchedAt, this.fromCache = false});

  @override
  State<NoticeSheet> createState() => _NoticeSheetState();
}

class _NoticeSheetState extends State<NoticeSheet> {
  late String _md;
  DateTime? _at;
  bool _cache = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _md = widget.markdown;
    _at = widget.fetchedAt;
    _cache = widget.fromCache;
  }

  Future<void> _refresh() async {
    if (_loading) return;
    setState(() => _loading = true);
    final d = await NoticeStore.instance.load(lang: noticeLangOf(context));
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (d != null) {
        _md = d.body;
        _at = d.fetchedAt;
        _cache = d.fromCache;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final maxH = MediaQuery.of(context).size.height * 0.85;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxH),
        child: MaterialSurface(
          radius: 24,
          topOnly: true,
          child: Container(
            decoration: BoxDecoration(
              color: C.sheetFill,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 2),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: C.grey.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    const SizedBox(width: 18),
                    Icon(Icons.campaign_rounded, size: 17, color: C.cyan),
                    const SizedBox(width: 8),
                    Text(s.noticeTitle,
                        style: ts(15, w: FontWeight.w800, c: C.ink)),
                    const Spacer(),
                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else
                      IconButton(
                        tooltip: s.refresh,
                        icon: Icon(Icons.refresh_rounded,
                            size: 18, color: C.grey),
                        onPressed: _refresh,
                      ),
                    IconButton(
                      tooltip: s.close,
                      icon:
                          Icon(Icons.close_rounded, size: 18, color: C.grey),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
                    shrinkWrap: true,
                    children: [
                      if (_cache && _at != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: C.orangeBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.cloud_off_rounded,
                                    size: 14, color: C.orange),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                      s.noticeOfflineCache(
                                          _at!.toString().substring(0, 16)),
                                      style: ts(10,
                                          c: C.orange, w: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      MarkdownView(_md, baseUrl: NoticeStore.base),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
