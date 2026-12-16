import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/gate_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../../model/consent.dart';

class ConsentPage extends StatefulWidget {
  final VoidCallback? onFinished;
  const ConsentPage({super.key, this.onFinished});

  @override
  State<ConsentPage> createState() => _ConsentPageState();
}

class _ConsentPageState extends State<ConsentPage> {
  bool _agree = false;
  final Set<ConsentScope> _picked = {};
  String? _error;

  Future<void> _submit() async {
    final s = S.of(context);
    if (!_agree) {
      setState(() => _error = s.consentPickAgree);
      return;
    }
    if (_picked.isEmpty) {
      setState(() => _error = s.consentPickOne);
      return;
    }
    await context.read<GateRepository>().acceptConsent({..._picked});
    if (mounted) widget.onFinished?.call();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final gate = context.read<GateRepository>();
    final granted = gate.consent.granted;
    return Scaffold(
      backgroundColor: C.pageFill,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: C.blue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(Icons.shield_outlined,
                              size: 20, color: C.blue),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            s.consentTitle,
                            style: ts(16, w: FontWeight.w800, c: C.ink),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(s.consentLead, style: ts(13, c: C.slate, h: 1.7)),
                    _point(s.consentNatureTitle, s.consentNatureBody),
                    _point(s.consentNeedTitle, s.consentNeedBody),
                    _point(s.consentImpactTitle, s.consentImpactBody),
                    const SizedBox(height: 6),
                    Divider(height: 20, color: C.border),
                    _check(
                      label: s.consentAgree,
                      value: _agree,
                      onChanged: (v) => setState(() {
                        _agree = v;
                        _error = null;
                      }),
                      strong: true,
                    ),
                    const SizedBox(height: 4),
                    for (final scope in ConsentScope.values)
                      _check(
                        label: _scopeLabel(s, scope),
                        value: granted.contains(scope) || _picked.contains(scope),
                        onChanged: granted.contains(scope)
                            ? null
                            : (v) => setState(() {
                                  if (v) {
                                    _picked.add(scope);
                                  } else {
                                    _picked.remove(scope);
                                  }
                                  _error = null;
                                }),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(_error!, style: ts(12, c: C.orange)),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        gate.declineConsent();
                        widget.onFinished?.call();
                      },
                      child: Text(s.consentCancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(backgroundColor: C.blue),
                      child: Text(s.consentAccept),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _scopeLabel(S s, ConsentScope scope) {
    switch (scope) {
      case ConsentScope.internet:
        return s.consentScopeInternet;
      case ConsentScope.rf:
        return s.consentScopeRf;
      case ConsentScope.igate:
        return s.consentScopeIgate;
    }
  }

  Widget _point(String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: ts(13, w: FontWeight.w700, c: C.ink)),
          const SizedBox(height: 4),
          Text(body, style: ts(13, c: C.slate, h: 1.75)),
        ],
      ),
    );
  }

  Widget _check({
    required String label,
    required bool value,
    required ValueChanged<bool>? onChanged,
    bool strong = false,
  }) {
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Checkbox(
              value: value,
              onChanged: onChanged == null ? null : (v) => onChanged(v ?? false),
              activeColor: C.blue,
              visualDensity: VisualDensity.compact,
            ),
            Expanded(
              child: Text(
                label,
                style: strong
                    ? ts(13, w: FontWeight.w700, c: C.ink)
                    : ts(13, c: onChanged == null ? C.grey : C.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
