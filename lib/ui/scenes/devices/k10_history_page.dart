import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/devices/k10/k10_link.dart';
import '../../../domain/repositories/k10_repository.dart';
import '../../../model/device/k10_config.dart';
import '../../../data/devices/k10/k10_aprs_cps.dart';
import '../../../model/device/k10_history.dart';
import '../../widgets/settings_widgets.dart';
import '../../widgets/common_widgets.dart';

class K10HistoryPage extends StatefulWidget {
  const K10HistoryPage({super.key});

  @override
  State<K10HistoryPage> createState() => _K10HistoryPageState();
}

class _K10HistoryPageState extends State<K10HistoryPage> {
  K10HistoryRing _ring = K10HistoryRing.inbox;
  String? _selected;
  late final Future<void> _loaded;
  late final K10Repository _k10Repo;

  K10Link get _link => _k10Repo.k10;

  @override
  void initState() {
    super.initState();
    _k10Repo = context.read<K10Repository>();
    _loaded = _link.loadHistory();
  }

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

  Widget _records(List<K10HistoryEntry> entries) => LayoutBuilder(
    builder: (context, constraints) {
      if (entries.isEmpty) {
        return Center(child: Text(S.of(context).k10HistoryEmpty));
      }
      final wide = constraints.maxWidth >= 840;
      final selected = entries.firstWhere(
        (entry) => entry.key == _selected,
        orElse: () => entries.first,
      );
      final list = ListView.builder(
        key: ValueKey(_ring),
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
                setState(() => _selected = entry.key);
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

  Future<void> _readSelected() async {
    final sync = _link.syncHistory(ring: _ring);
    setState(() {});
    await sync;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ListenableBuilder(
      listenable: _k10Repo,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(s.k10HistoryTitle)),
        body: SafeArea(
          child: Column(
            children: [
              SettingsChoice<K10HistoryWindow>(
                s.k10HistoryAuto,
                value: _link.config.historyWindow,
                options: K10HistoryWindow.values,
                labelOf: (window) => switch (window) {
                  K10HistoryWindow.off => s.k10AprsOff,
                  K10HistoryWindow.quarterHour => s.k10HistoryMinutes,
                  K10HistoryWindow.hour => s.k10HistoryHours(1),
                  K10HistoryWindow.sixHours => s.k10HistoryHours(6),
                  K10HistoryWindow.day => s.k10HistoryHours(24),
                },
                onChanged: (window) {
                  setState(() => _link.config.historyWindow = window);
                  unawaited(_link.persistConfig());
                },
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
                        selected: ring == _ring,
                        onSelected: (_) => setState(() {
                          _ring = ring;
                          _selected = null;
                        }),
                      ),
                    TextButton.icon(
                      onPressed: _link.connected && !_link.historyBusy
                          ? _readSelected
                          : null,
                      icon: const Icon(Icons.download_rounded),
                      label: Text(s.k10AprsRead),
                    ),
                  ],
                ),
              ),
              if (_link.historyBusy) const LinearProgressIndicator(),
              if (!_link.historyBusy)
                SettingsHint(switch (_link.historyFailure) {
                  K10AprsFailure.unsupported => s.k10HistoryFirmware,
                  K10AprsFailure.protected => s.k10AprsProtected,
                  K10AprsFailure.busy => s.k10AprsWorking,
                  K10AprsFailure.disconnected => s.k10AprsConnect,
                  null when !_link.connected => s.k10AprsConnect,
                  null => s.k10HistoryLocal,
                  _ => s.k10HistoryFailed,
                }),
              const Divider(height: 1),
              Expanded(
                child: FutureBuilder<void>(
                  future: _loaded,
                  builder: (context, _) => _records(
                    _link.history
                        .where((entry) => entry.ring == _ring)
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
