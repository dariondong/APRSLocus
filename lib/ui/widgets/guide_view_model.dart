import '../../domain/repositories/guide_repository.dart';
import '../view_models/view_model.dart';

class GuideTipState {
  final String guideId;
  final bool seen;

  const GuideTipState({
    this.guideId = '',
    this.seen = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GuideTipState &&
          other.guideId == guideId &&
          other.seen == seen;

  @override
  int get hashCode => Object.hash(guideId, seen);
}

class GuideViewModel extends ViewModel<GuideTipState> {
  GuideViewModel({
    required GuideRepository guides,
    required String guideId,
  }) : this._(guides, guideId);

  GuideViewModel._(this._guides, String guideId)
      : _guideId = guideId,
        super(GuideTipState(guideId: guideId)) {
    _guides.addListener(_sync);
    _sync();
  }

  final GuideRepository _guides;
  String _guideId;
  bool _disposed = false;

  String get guideId => _guideId;
  bool get seen => state.seen;

  void setGuideId(String guideId) {
    if (_guideId == guideId) return;
    _guideId = guideId;
    _sync();
  }

  void markSeen([String? id]) {
    _guides.markSeen(id ?? _guideId);
    _sync();
  }

  void _sync() {
    if (_disposed) return;
    final next = GuideTipState(
      guideId: _guideId,
      seen: _guides.isSeen(_guideId),
    );
    if (next == state) return;
    state = next;
  }

  @override
  void dispose() {
    _disposed = true;
    _guides.removeListener(_sync);
    super.dispose();
  }
}
