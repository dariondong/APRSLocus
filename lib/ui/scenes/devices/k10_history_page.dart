import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/k10_repository.dart';
import '../../../model/device/k10_history.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/settings_widgets.dart';
import 'k10_history_view_model.dart';

class K10HistoryPage extends StatelessWidget {
  final K10HistoryViewModel? viewModel;

  const K10HistoryPage({super.key, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<K10HistoryViewModel>.value(
        value: vm,
        child: const _K10HistoryView(),
      );
    }
    return ChangeNotifierProvider<K10HistoryViewModel>(
      create: (ctx) => K10HistoryViewModel(repo: ctx.read<K10Repository>()),
      child: const _K10HistoryView(),
    );
  }
}

class _K10HistoryView extends StatelessWidget {
  const _K10HistoryView();

  String _category(S s, K10HistoryRing ring) => switch (ring) {
        K10HistoryRing.inbox => s.k10HistoryInbox,
        K10HistoryRing.outbox => s.k10HistoryOutbox,
        K10HistoryRing.reports => s.k10HistoryReports,
      };

  String _title(K10HistoryEntry entry) =>
      entry.ring == K10HistoryRing.outbox && entry.addressee.isNotEmpty
          ? entry.addressee
          : entry.sender;

  String _time(BuildContext context, K10HistoryEntry entry) {
    final time = entry.time;
    if (time == null) return S.of(context).k10HistoryNoTime;
    final format = MaterialLocalizations.of(context);
    return '${format.formatCompactDate(time)} '
        '${format.formatTimeOfDay(TimeOfDay.fromDateTime(time))}';
  }

  Widget _detail(BuildContext context, K10HistoryEntry entry) {
    final s = S.of(context);
    final type = [
      s.position,
      'Mic-E',
      s.message,
      s.objectType,
      s.k10AprsItem,
      s.weather,
      'NMEA',
      s.statusType,
    ][entry.type];
    final position = entry.position;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(_title(entry), style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('${_time(context, entry)} · $type'),
        if (position != null) ...[
          const SizedBox(height: 12),
          SelectableText(
            '${position.lat.toStringAsFixed(5)}, ${position.lng.toStringAsFixed(5)}',
          ),
        ],
        const SizedBox(height: 16),
        if (entry.ring != K10HistoryRing.reports) ...[
          SelectableText(entry.message),
          const SizedBox(height: 16),
        ],
        SelectableText(entry.line),
      ],
    );
  }

  Widget _records(
    BuildContext context,
    K10HistoryViewModel vm,
    K10HistoryState st,
  ) {
    final entries = st.ringEntries;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (entries.isEmpty) {
          return Center(child: Text(S.of(context).k10HistoryEmpty));
        }
        final wide = constraints.maxWidth >= 840;
        final selected = st.selectedEntry!;
        final list = ListView.builder(
          key: ValueKey(st.ring),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return ListTile(
              selected: wide && entry.key == selected.key,
              title: Text(_title(entry)),
              subtitle: Text(
                '${_time(context, entry)}\n${entry.message}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () {
                if (wide) {
                  vm.selectEntry(entry.key);
                } else {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (context) => Scaffold(
                        appBar: AppBar(
                          title: Text(_category(S.of(context), entry.ring)),
                        ),
                        body: _detail(context, entry),
                      ),
                    ),
                  );
                }
              },
            );
          },
        );
        if (!wide) return list;
        return Row(
          children: [
            Expanded(child: list),
            const VerticalDivider(width: 1),
            Expanded(flex: 2, child: _detail(context, selected)),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final vm = context.watch<K10HistoryViewModel>();
    final st = vm.state;
    return Scaffold(
      appBar: AppBar(title: Text(s.k10HistoryTitle)),
      body: SafeArea(
        child: Column(
          children: [
            SettingsChoice<K10HistoryWindow>(
              s.k10HistoryAuto,
              value: st.historyWindow,
              options: K10HistoryWindow.values,
              labelOf: (window) => switch (window) {
                K10HistoryWindow.off => s.k10AprsOff,
                K10HistoryWindow.quarterHour => s.k10HistoryMinutes,
                K10HistoryWindow.hour => s.k10HistoryHours(1),
                K10HistoryWindow.sixHours => s.k10HistoryHours(6),
                K10HistoryWindow.day => s.k10HistoryHours(24),
              },
              onChanged: vm.setHistoryWindow,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final ring in K10HistoryRing.values)
                    ChoiceChip(
                      label: Text(_category(s, ring)),
                      selected: ring == st.ring,
                      onSelected: (_) => vm.selectRing(ring),
                    ),
                  TextButton.icon(
                    onPressed: st.canRead
                        ? () => unawaited(vm.syncHistoryCommand.execute())
                        : null,
                    icon: const Icon(Icons.download_rounded),
                    label: Text(s.k10AprsRead),
                  ),
                ],
              ),
            ),
            if (st.historyBusy) const LinearProgressIndicator(),
            if (!st.historyBusy)
              SettingsHint(switch (st.historyFailure) {
                K10HistoryFailure.unsupported => s.k10HistoryFirmware,
                K10HistoryFailure.protected => s.k10AprsProtected,
                K10HistoryFailure.busy => s.k10AprsWorking,
                K10HistoryFailure.disconnected when !st.connected =>
                  s.k10AprsConnect,
                K10HistoryFailure.disconnected ||
                K10HistoryFailure.failed ||
                null
                    when st.automaticHistoryPaused => s.k10HistoryAutoPaused,
                null when !st.connected => s.k10AprsConnect,
                null => s.k10HistoryLocal,
                _ => s.k10HistoryFailed,
              }),
            const Divider(height: 1),
            Expanded(
              child: _records(context, vm, st),
            ),
          ],
        ),
      ),
    );
  }
}
