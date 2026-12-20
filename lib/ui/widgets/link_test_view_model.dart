import '../../domain/repositories/link_test_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../model/diag.dart';
import '../view_models/view_model.dart';

enum LinkTestSource { tnc, audio }

class LinkTestState {
  final LinkTestSource source;
  final bool connected;
  final bool running;
  final DiagResult? result;

  const LinkTestState({
    this.source = LinkTestSource.tnc,
    this.connected = false,
    this.running = false,
    this.result,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LinkTestState &&
          other.source == source &&
          other.connected == connected &&
          other.running == running &&
          identical(other.result, result);

  @override
  int get hashCode => Object.hash(source, connected, running, result);
}

class LinkTestViewModel extends ViewModel<LinkTestState> {
  LinkTestViewModel({
    required LinkTestRepository repo,
    required LinkTestSource source,
  }) : this._(repo, source);

  LinkTestViewModel._(this._repo, this._source)
      : super(LinkTestState(source: _source)) {
    _repo.addListener(_sync);
    _sync();
  }

  final LinkTestRepository _repo;
  final LinkTestSource _source;
  bool _running = false;
  DiagResult? _result;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = LinkTestState(
      source: _source,
      connected: _repo.connected,
      running: _running,
      result: _result,
    );
    if (next == state) return;
    state = next;
  }

  Future<void> runDiagnostics(
    Future<DiagResult> Function({
      required int sampleRate,
      required Future<DiagItem> Function(AppLocalizations l) checkAudioPlatform,
      required Future<DiagItem> Function(AppLocalizations l) checkAudioPermission,
      required Future<DiagItem> Function(AppLocalizations l) checkAudioCapture,
      required Future<DiagItem> Function(AppLocalizations l) checkAudioSpeaker,
      required Future<bool> tncSupported,
    }) runner,
  ) async {
    if (_disposed || _running) return;
    _running = true;
    _result = null;
    _sync();
    DiagResult result;
    try {
      result = await runner(
        sampleRate: _repo.audioSampleRate,
        checkAudioPlatform: _repo.checkAudioPlatform,
        checkAudioPermission: _repo.checkAudioPermission,
        checkAudioCapture: _repo.checkAudioCapture,
        checkAudioSpeaker: _repo.checkAudioSpeaker,
        tncSupported: _repo.tncSupported(),
      );
    } catch (e) {
      result = DiagResult([DiagItem('', '$e', ok: false)]);
    }
    if (_disposed) return;
    _running = false;
    _result = result;
    _sync();
  }

  String? sendTestFrame() {
    if (_disposed) return null;
    final err = _repo.sendTestFrame();
    _sync();
    return err;
  }

  @override
  void dispose() {
    _disposed = true;
    _repo.removeListener(_sync);
    super.dispose();
  }
}
