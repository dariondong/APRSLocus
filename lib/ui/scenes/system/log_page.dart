import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/log_repository.dart';
import '../../theme/theme.dart';
import '../../widgets/guide.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/smooth_scroll_controller.dart';
import '../../widgets/app_surface.dart';
import '../../presentation/log_presentation.dart';
import 'log_view_model.dart';

class LogPage extends StatefulWidget {
  final LogViewModel? viewModel;

  const LogPage({
    super.key,
    this.viewModel,
  });

  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  late final LogViewModel _vm;
  late final bool _ownsVm;
  final _scroll = SmoothScrollController();

  @override
  void initState() {
    super.initState();
    _ownsVm = widget.viewModel == null;
    final repo = context.read<LogRepository>();
    _vm = widget.viewModel ??
        LogViewModel(store: repo.logStore, onClear: repo.clearLogs);
  }

  @override
  void dispose() {
    _scroll.dispose();
    if (_ownsVm) _vm.dispose();
    super.dispose();
  }

  String _fmt(DateTime t) =>
      '${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')} '
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:'
      '${t.second.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) {
        final logState = _vm.state;
        final logs = logState.logs;
        return Scaffold(
          backgroundColor: C.pageFill,
          appBar: MaterialAppBar(
            AppBar(
              backgroundColor: C.surfaceFillStrong,
              title: Text(S.of(context).systemLog),
              centerTitle: false,
              actions: [
                IconButton(
                  tooltip: S.of(context).copyAllLogs,
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  onPressed: () {
                    final sb = StringBuffer();
                    for (final l in logs) {
                      sb.writeln(
                        '${_fmt(l.time)} [${localizedLogLevelName(context, l.level)}] ${l.source} ${l.message}',
                      );
                    }
                    Clipboard.setData(ClipboardData(text: sb.toString()));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(S.of(context).copiedLogs(logs.length)),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                IconButton(
                  tooltip: S.of(context).clearLogs,
                  icon: const Icon(Icons.delete_sweep_rounded, size: 20),
                  onPressed: _vm.clearLogs,
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
          body: Column(
            children: [
              GuideTipCard(
                guideId: 'log',
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              ),
              Expanded(
                child: logState.isEmpty
                    ? Center(
                        child: Text(
                          S.of(context).noLogs,
                          style: TextStyle(color: C.grey, fontSize: 13),
                        ),
                      )
                    : ListView.separated(
                        controller: _scroll,
                        padding: const EdgeInsets.all(12),
                        itemCount: logs.length,
                        separatorBuilder: (_, _) => SizedBox(height: 6),
                        itemBuilder: (_, i) {
                          final e = logs[i];
                          final c = logLevelColor(e.level);
                          return Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: C.surfaceFill,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: C.border),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    localizedLogLevelName(context, e.level),
                                    style: ts(9, c: c, w: FontWeight.w700),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(_fmt(e.time), style: mono(9, c: C.grey)),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '[${e.source}]',
                                        style:
                                            ts(10, c: c, w: FontWeight.w700),
                                      ),
                                      SizedBox(height: 2),
                                      Text(e.message,
                                          style: ts(12, c: C.ink, h: 1.3)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
