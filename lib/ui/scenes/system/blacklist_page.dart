import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/gate_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/common_widgets.dart';
import '../../../model/blacklist.dart';
import '../../../data/sources/blacklist_store.dart';

class BlacklistPage extends StatefulWidget {
  final BlacklistHit hit;
  const BlacklistPage({super.key, required this.hit});

  @override
  State<BlacklistPage> createState() => _BlacklistPageState();
}

class _BlacklistPageState extends State<BlacklistPage> {
  bool _busy = false;
  String _deviceId = '';

  @override
  void initState() {
    super.initState();
    Blacklist.deviceId().then((v) {
      if (mounted) setState(() => _deviceId = v);
    });
  }

  Future<void> _retry() async {
    final gate = context.read<GateRepository>();
    setState(() => _busy = true);
    await gate.recheckBlacklist(force: true);
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _exemptLocally() async {
    if (widget.hit.hard) return;
    final gate = context.read<GateRepository>();
    await Blacklist.setLocalExempt(true);
    await gate.recheckBlacklist(force: true);
  }

  Future<void> _copyId() async {
    if (_deviceId.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _deviceId));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(S.of(context).copiedClipboard),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: C.ink,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final hit = widget.hit;
    return Scaffold(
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
                        color: C.red.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(Icons.block_rounded, size: 20, color: C.red),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(s.blTitle,
                          style: ts(16, w: FontWeight.w800, c: C.ink)),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  Text(s.blBody, style: ts(13, c: C.slate, h: 1.7)),
                  const SizedBox(height: 14),
                  if (hit.reason.isNotEmpty) ...[
                    Text(s.blReason, style: ts(11, c: C.grey, w: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(hit.reason, style: ts(13, c: C.ink, h: 1.6)),
                    const SizedBox(height: 12),
                  ],
                  Text(s.blMatched, style: ts(11, c: C.grey, w: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(hit.matched,
                      style: ts(12, c: C.ink, h: 1.5)
                          .copyWith(fontFamily: 'monospace')),
                  if (_deviceId.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(s.blId, style: ts(11, c: C.grey, w: FontWeight.w700)),
                    const SizedBox(height: 3),
                    DeviceIdRow(
                      deviceId: _deviceId,
                      onCopy: _copyId,
                      onLongPress: _exemptLocally,
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(s.blContact, style: ts(12, c: C.slate, h: 1.6)),
                  const SizedBox(height: 16),
                  Row(children: [
                    FilledButton.icon(
                      onPressed: _busy ? null : _retry,
                      icon: _busy
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh_rounded, size: 16),
                      label: Text(_busy ? s.blChecking : s.blRetry),
                      style: FilledButton.styleFrom(
                        backgroundColor: C.blue,
                        textStyle: ts(12, c: Colors.white, w: FontWeight.w600),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DeviceIdRow extends StatelessWidget {
  final String deviceId;
  final VoidCallback onCopy;
  final VoidCallback onLongPress;

  const DeviceIdRow({
    super.key,
    required this.deviceId,
    required this.onCopy,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onCopy,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: C.pageFill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: C.border, width: 0.5),
          ),
          child: Row(children: [
            Expanded(
              child: Text(
                deviceId,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ts(12, c: C.ink, h: 1.5)
                    .copyWith(fontFamily: 'monospace'),
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.copy_rounded, size: 16, color: C.grey),
          ]),
        ),
      ),
    );
  }
}
