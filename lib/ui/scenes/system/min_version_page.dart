import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/check_update_page.dart';
import '../../../data/platform/exit_app.dart';
import '../../../domain/repositories/gate_repository.dart';
import '../../../model/app_info.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import 'min_version_view_model.dart';

class MinVersionPage extends StatefulWidget {
  final MinVersionViewModel? viewModel;

  const MinVersionPage({
    super.key,
    this.viewModel,
  });

  @override
  State<MinVersionPage> createState() => _MinVersionPageState();
}

class _MinVersionPageState extends State<MinVersionPage> {
  late final MinVersionViewModel _vm;
  late final bool _ownsVm;

  @override
  void initState() {
    super.initState();
    _ownsVm = widget.viewModel == null;
    final gate = context.read<GateRepository>();
    _vm = widget.viewModel ??
        MinVersionViewModel(
          readLimit: () {
            final limit = gate.minVersionLimit;
            if (limit == null) return null;
            return (minVersion: limit.minVersion, reason: limit.reason);
          },
          recheck: () => gate.recheckMinVersion(force: true),
          shutdown: gate.shutdownForExit,
        );
  }

  @override
  void dispose() {
    if (_ownsVm) _vm.dispose();
    super.dispose();
  }

  Future<void> _openUpdate() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CheckUpdatePage()),
    );
    if (!mounted) return;
    await _vm.recheckAfterUpdate();
  }

  Future<void> _quit() async {
    await _vm.quit();
    if (!mounted) return;
    await exitApplication();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final ms = _vm.state;
        final s = S.of(context);
        final min = ms.minVersion;
        final reason = ms.reason;
        final busy = ms.busy;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _quit();
          },
          child: Scaffold(
            backgroundColor: C.pageFill,
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                    decoration: BoxDecoration(
                      color: C.surfaceFill,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: C.border, width: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: C.blue.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(Icons.system_update_rounded,
                                size: 20, color: C.blue),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(s.mvTitle,
                                style: ts(16, w: FontWeight.w800, c: C.ink)),
                          ),
                        ]),
                        const SizedBox(height: 14),
                        Text(s.mvBody(min), style: ts(13, c: C.slate, h: 1.7)),
                        const SizedBox(height: 14),
                        Row(children: [
                          Expanded(
                            child: _kv(s.mvCurrent, AppInfo.version),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: _kv(s.mvRequired, min)),
                        ]),
                        if (reason.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(s.mvReason,
                              style:
                                  ts(11, c: C.grey, w: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text(reason, style: ts(13, c: C.ink, h: 1.6)),
                        ],
                        const SizedBox(height: 16),
                        Row(children: [
                          FilledButton.icon(
                            onPressed: busy ? null : _openUpdate,
                            icon: busy
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Icon(Icons.system_update_rounded,
                                    size: 16),
                            label: Text(busy ? s.mvChecking : s.mvUpdate),
                            style: FilledButton.styleFrom(
                              backgroundColor: C.blue,
                              textStyle: ts(12,
                                  c: Colors.white, w: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 10),
                          TextButton(
                            onPressed: busy ? null : _quit,
                            child: Text(s.mvExit, style: ts(12, c: C.slate)),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _kv(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: ts(11, c: C.grey, w: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(value,
              style: ts(13, c: C.ink, h: 1.5)
                  .copyWith(fontFamily: 'monospace')),
        ],
      );
}
