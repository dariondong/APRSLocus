import 'package:flutter/foundation.dart';

import '../../../domain/repositories/gate_repository.dart';
import '../../../domain/result.dart';
import '../../../model/consent.dart';
import '../../view_models/command.dart';
import '../../view_models/view_model.dart';

enum ConsentSubmitError { none, mustAgree, mustPickScope }

class ConsentState {
  final Set<ConsentScope> granted;
  final Set<ConsentScope> picked;
  final bool agree;
  final ConsentSubmitError error;
  final bool submitting;

  const ConsentState({
    this.granted = const <ConsentScope>{},
    this.picked = const <ConsentScope>{},
    this.agree = false,
    this.error = ConsentSubmitError.none,
    this.submitting = false,
  });

  bool isScopeSelected(ConsentScope scope) =>
      granted.contains(scope) || picked.contains(scope);

  bool isScopeLocked(ConsentScope scope) => granted.contains(scope);

  bool get hasError => error != ConsentSubmitError.none;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConsentState &&
          setEquals(other.granted, granted) &&
          setEquals(other.picked, picked) &&
          other.agree == agree &&
          other.error == error &&
          other.submitting == submitting;

  @override
  int get hashCode => Object.hash(
        Object.hashAll(granted),
        Object.hashAll(picked),
        agree,
        error,
        submitting,
      );
}

class ConsentViewModel extends ViewModel<ConsentState> {
  ConsentViewModel({
    required this._gate,
  }) : super(const ConsentState()) {
    submitCommand = Command0<bool>(_submit);
    submitCommand.addListener(_sync);
    _gate.addListener(_sync);
    _sync();
  }

  final GateRepository _gate;
  late final Command0<bool> submitCommand;
  final Set<ConsentScope> _picked = <ConsentScope>{};
  bool _agree = false;
  ConsentSubmitError _error = ConsentSubmitError.none;
  bool _disposed = false;

  void _sync() {
    if (_disposed) return;
    final next = ConsentState(
      granted: Set<ConsentScope>.unmodifiable(_gate.consent.granted),
      picked: Set<ConsentScope>.unmodifiable(_picked),
      agree: _agree,
      error: _error,
      submitting: submitCommand.running,
    );
    if (next == state) return;
    state = next;
  }

  void setAgree(bool value) {
    if (_disposed) return;
    _agree = value;
    _error = ConsentSubmitError.none;
    _sync();
  }

  void toggleScope(ConsentScope scope, bool selected) {
    if (_disposed) return;
    if (_gate.consent.granted.contains(scope)) return;
    if (selected) {
      _picked.add(scope);
    } else {
      _picked.remove(scope);
    }
    _error = ConsentSubmitError.none;
    _sync();
  }

  Future<Result<bool>> _submit() async {
    if (!_agree) {
      _error = ConsentSubmitError.mustAgree;
      _sync();
      return const Ok<bool>(false);
    }
    if (_picked.isEmpty) {
      _error = ConsentSubmitError.mustPickScope;
      _sync();
      return const Ok<bool>(false);
    }
    _error = ConsentSubmitError.none;
    _sync();
    await _gate.acceptConsent({..._picked});
    if (_disposed) return const Ok<bool>(false);
    return const Ok<bool>(true);
  }

  void decline() {
    if (_disposed) return;
    _gate.declineConsent();
  }

  @override
  void dispose() {
    _disposed = true;
    _gate.removeListener(_sync);
    submitCommand.removeListener(_sync);
    submitCommand.dispose();
    super.dispose();
  }
}
