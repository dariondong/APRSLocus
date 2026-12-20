import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../data/network/garmin_track_service.dart' show garminFetchSupported;
import '../../../domain/repositories/health_repository.dart';
import '../../../domain/result.dart';
import '../../../model/garmin.dart';
import '../../theme/theme.dart';
import '../../widgets/app_surface.dart';
import '../../widgets/common_widgets.dart';
import 'garmin_view_model.dart';

class GarminTrackPage extends StatelessWidget {
  final GarminTrackViewModel? viewModel;

  const GarminTrackPage({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<GarminTrackViewModel>.value(
        value: vm,
        child: const _GarminTrackView(),
      );
    }
    return ChangeNotifierProvider<GarminTrackViewModel>(
      create: (ctx) =>
          GarminTrackViewModel(health: ctx.read<HealthRepository>()),
      child: const _GarminTrackView(),
    );
  }
}

class _GarminTrackView extends StatefulWidget {
  const _GarminTrackView();

  @override
  State<_GarminTrackView> createState() => _GarminTrackViewState();
}

class _GarminTrackViewState extends State<_GarminTrackView> {
  late final GarminTrackViewModel _vm;
  late final TextEditingController _url;
  final FocusNode _urlFocus = FocusNode();

  bool _badUrl = false;
  bool _autoFilled = false;
  String _lastStateUrl = '';

  @override
  void initState() {
    super.initState();
    _vm = context.read<GarminTrackViewModel>();
    _url = TextEditingController(text: _vm.state.garminUrl);
    _lastStateUrl = _vm.state.garminUrl;
    _vm.addListener(_syncFromState);
  }

  @override
  void dispose() {
    _vm.removeListener(_syncFromState);
    _urlFocus.dispose();
    _url.dispose();
    super.dispose();
  }

  void _syncFromState() {
    if (!mounted) return;
    final u = _vm.state.garminUrl;
    if (u == _lastStateUrl) return;
    _lastStateUrl = u;
    if (u.isEmpty) return;
    if (_urlFocus.hasFocus) return;
    setState(() {
      _url.text = u;
      _badUrl = false;
      _autoFilled = true;
    });
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text ?? '';
    if (!mounted || text.isEmpty) return;
    final url = extractLiveTrackUrl(text) ?? text.trim();
    setState(() {
      _url.text = url;
      _badUrl = false;
      _autoFilled = false;
    });
  }

  Future<void> _start() async {
    if (_vm.state.busy) return;
    await _vm.startCommand.execute(_url.text);
    if (!mounted) return;
    final res = _vm.startCommand.result;
    final ok = res is Ok<bool> && res.value;
    setState(() {
      _badUrl = !ok;
      if (ok) _autoFilled = false;
    });
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).garminRunning),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _stop() async {
    await _vm.stopCommand.execute();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      backgroundColor: C.pageFill,
      appBar: MaterialAppBar(
        AppBar(
          backgroundColor: C.surfaceFillStrong,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: C.ink, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(s.garminCardTitle, style: ts(16, w: FontWeight.w700)),
          centerTitle: true,
        ),
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) {
          final st = _vm.state;
          final linkOk = extractLiveTrackUrl(_url.text) != null;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 40),
            children: [
              SoftCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _statusRow(st),
                    if (st.on) ...[
                      _kv(
                        s.garminStats(
                          '${st.forwarded}',
                          st.lastFetchAt == null
                              ? '--'
                              : '${st.lastFetchAt!.hour.toString().padLeft(2, '0')}:'
                                  '${st.lastFetchAt!.minute.toString().padLeft(2, '0')}',
                        ),
                      ),
                      if (st.lastError.isNotEmpty && st.lastError != 'badurl')
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                          child: _hint(
                            s.garminError(st.lastError),
                            C.orange,
                            Icons.warning_amber_rounded,
                          ),
                        )
                      else if (st.forwarded == 0)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                          child: _hint(
                            s.garminNoPoints,
                            C.grey,
                            Icons.hourglass_empty_rounded,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(s.garminUrlLabel, style: ts(12, c: C.grey, w: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _url,
                focusNode: _urlFocus,
                style: ts(13),
                decoration: InputDecoration(
                  hintText: s.garminUrlHint,
                  hintStyle: ts(12, c: C.greyLight),
                  filled: true,
                  fillColor: C.bgSoft,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    tooltip: s.garminPaste,
                    icon: Icon(Icons.content_paste_rounded, size: 18, color: C.blue),
                    onPressed: _pasteFromClipboard,
                  ),
                ),
                onChanged: (_) {
                  if (_badUrl) setState(() => _badUrl = false);
                },
              ),
              if (_autoFilled) ...[
                const SizedBox(height: 8),
                _hint(s.garminAutoFilled, C.green, Icons.check_circle_outline_rounded),
              ],
              if (_badUrl) ...[
                const SizedBox(height: 8),
                _hint(s.garminBadUrl, C.red, Icons.error_outline_rounded),
              ],
              if (!_badUrl && _url.text.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                _hint(
                  linkOk ? s.garminLinkOk : s.garminBadUrl,
                  linkOk ? C.grey : C.red,
                  linkOk
                      ? Icons.check_circle_outline_rounded
                      : Icons.error_outline_rounded,
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  onPressed: (st.on || st.busy) ? null : _start,
                  icon: const Icon(Icons.play_arrow_rounded, size: 20),
                  label: Text(
                    st.on ? s.garminRunning : s.garminStart,
                    style: ts(13.5, c: Colors.white, w: FontWeight.w700),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: C.green,
                    disabledBackgroundColor: C.greyBg,
                    disabledForegroundColor: C.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              if (st.on) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: st.busy ? null : () => unawaited(_stop()),
                    icon: const Icon(Icons.stop_rounded, size: 18),
                    label: Text(s.garminStop,
                        style: ts(13, c: C.red, w: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: C.red,
                      side: BorderSide(color: C.red.withValues(alpha: 0.4)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (!garminFetchSupported)
                _hint(s.garminWebUnsupported, C.orange, Icons.public_off_rounded),
              const SizedBox(height: 20),
              Text(s.garminHowTo, style: ts(11.5, c: C.slate, h: 1.7)),
            ],
          );
        },
      ),
    );
  }

  Widget _statusRow(GarminTrackState st) {
    final s = S.of(context);
    final Color c;
    final IconData icon;
    final String label;
    if (!st.on) {
      c = C.grey;
      icon = Icons.pause_circle_outline_rounded;
      label = s.garminNotStarted;
    } else if (st.lastError.isNotEmpty &&
        st.lastError != 'badurl' &&
        st.forwarded == 0) {
      c = C.orange;
      icon = Icons.warning_amber_rounded;
      label = s.garminError(st.lastError);
    } else {
      c = C.green;
      icon = Icons.play_circle_outline_rounded;
      label = s.garminRunning;
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label, style: ts(12.5, c: c, w: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _kv(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(text, style: ts(11, c: C.grey)),
        ),
      );

  Widget _hint(String text, Color c, IconData icon) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: c),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text, style: ts(11, c: c, h: 1.5)),
          ),
        ],
      );
}
