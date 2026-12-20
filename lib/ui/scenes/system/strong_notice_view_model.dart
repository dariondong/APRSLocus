import 'package:flutter/foundation.dart';

import '../../../domain/system/update_service.dart';
import '../../../model/strong_notice.dart';
import '../../view_models/view_model.dart';

class StrongNoticeState {
  final StrongNotice notice;
  final List<NoticeBlock> blocks;

  const StrongNoticeState({
    required this.notice,
    this.blocks = const <NoticeBlock>[],
  });

  bool get canPop => !notice.hard;

  bool get hasSubtitle => notice.subtitle.isNotEmpty;

  String get level => notice.level;

  List<StrongNoticeAction> get actions => notice.actions;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StrongNoticeState &&
          identical(other.notice, notice) &&
          listEquals(other.blocks, blocks);

  @override
  int get hashCode => Object.hash(notice, Object.hashAll(blocks));
}

class StrongNoticeViewModel extends ViewModel<StrongNoticeState> {
  StrongNoticeViewModel({
    required this._updateService,
    required StrongNotice notice,
  }) : super(
          StrongNoticeState(
            notice: notice,
            blocks: List<NoticeBlock>.unmodifiable(
              parseNoticeBody(notice.body),
            ),
          ),
        );

  final UpdateService _updateService;
  bool _disposed = false;

  void dismiss() {
    if (_disposed) return;
    _updateService.dismissStrongNotice(state.notice);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
