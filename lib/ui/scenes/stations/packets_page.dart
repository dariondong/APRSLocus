import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../theme/theme.dart';
import '../../widgets/guide.dart';
import '../../widgets/input_history.dart';
import '../../../model/packet.dart';
import '../../../model/packet_filter.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/radio/link_error_text.dart';
import '../../../domain/repositories/aprs_is_repository.dart';
import '../../../domain/repositories/k10_tx_repository.dart';
import '../../../domain/repositories/packet_tx_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/tnc_device_repository.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/smooth_scroll_controller.dart';
import '../map/station_detail.dart';
import 'packets_view_model.dart';

class PacketsPage extends StatelessWidget {
  const PacketsPage({
    super.key,
    this.isActive = true,
    this.viewModel,
  });

  final bool isActive;
  final PacketsViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<PacketsViewModel>.value(
        value: vm,
        child: _PacketsView(isActive: isActive),
      );
    }
    return ChangeNotifierProvider<PacketsViewModel>(
      create: (ctx) => PacketsViewModel(
        stats: ctx.read<StationStatsRepository>(),
        aprsIs: ctx.read<AprsIsRepository>(),
        k10Tx: ctx.read<K10TxRepository>(),
        tnc: ctx.read<TncDeviceRepository>(),
        packetTx: ctx.read<PacketTxRepository>(),
      ),
      child: _PacketsView(isActive: isActive),
    );
  }
}

class _PacketsView extends StatefulWidget {
  const _PacketsView({required this.isActive});

  final bool isActive;

  @override
  State<_PacketsView> createState() => _PacketsViewState();
}

class _PacketsViewState extends State<_PacketsView> {
  String _filter = 'all';

  String _source = 'all';

  bool _paused = false;
  List<Packet>? _frozen;
  int _frozenTotal = 0;

  final _scroll = SmoothScrollController();

  bool _raw = false;
  final _tx = TextEditingController();
  final _search = TextEditingController();

  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_onSearchFocus);
  }

  void _onSearchFocus() {
    if (_searchFocus.hasFocus) return;
    context.read<PacketsViewModel>().rememberSearch(_search.text);
  }

  List<Packet> _list(PacketsState st) {
    final base = (_paused && _frozen != null) ? _frozen! : st.packets;
    return filterPackets(
      base,
      type: _filter,
      source: _source,
      query: _search.text,
    );
  }

  bool get _hasActiveFilter =>
      _filter != 'all' || _source != 'all' || _search.text.trim().isNotEmpty;

  void _togglePause(PacketsState st) {
    setState(() {
      _paused = !_paused;
      if (_paused) {
        _frozen = List<Packet>.from(st.packets);
        _frozenTotal = st.packets.length;
      } else {
        _frozen = null;
        _frozenTotal = 0;
        if (_scroll.hasClients) _scroll.jumpTo(0);
      }
    });
  }

  void _copyFiltered(List<Packet> list) {
    if (list.isEmpty) return;
    final text = list.map((p) => p.raw).join('\n');
    Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${S.of(context).copiedPacket} (${list.length})',
          style: ts(12),
        ),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Color _tc(String t) {
    switch (t) {
      case 'position':
        return C.green;
      case 'message':
        return C.blue;
      case 'weather':
        return C.yellow;
      case 'status':
        return C.purple;
      case 'telemetry':
        return C.cyan;
      default:
        return C.cyan;
    }
  }

  String _tn(BuildContext context, String t) {
    switch (t) {
      case 'position':
        return S.of(context).position;
      case 'message':
        return S.of(context).message;
      case 'weather':
        return S.of(context).weather;
      case 'status':
        return S.of(context).statusType;
      case 'telemetry':
        return S.of(context).aprsTelemetry;
      default:
        return S.of(context).objectType;
    }
  }

  String _sn(BuildContext context, String s) {
    final l = S.of(context);
    switch (s) {
      case DeviceSources.aprsIs:
        return l.packetSrcAprsIs;
      case DeviceSources.tnc:
        return l.packetSrcTnc;
      case DeviceSources.audio:
        return l.packetSrcAudio;
      case DeviceSources.pkwdwpl:
        return l.packetSrcPkwdwpl;
      case DeviceSources.k10:
        return l.packetSrcK10;
      case DeviceSources.k10History:
        return l.packetSrcK10History;
      case DeviceSources.acn:
        return l.packetSrcAcn;
      default:
        return l.packetSrcLocal;
    }
  }

  Color _sc(String s) {
    switch (s) {
      case DeviceSources.aprsIs:
        return C.blue;
      case DeviceSources.tnc:
        return C.green;
      case DeviceSources.audio:
        return C.orange;
      case DeviceSources.pkwdwpl:
        return C.purple;
      case DeviceSources.k10:
      case DeviceSources.k10History:
        return C.orange;
      case DeviceSources.acn:
        return C.cyan;
      default:
        return C.slate;
    }
  }

  @override
  void dispose() {
    _searchFocus.removeListener(_onSearchFocus);
    _searchFocus.dispose();
    _scroll.dispose();
    _tx.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isActive) {
      context.read<PacketsViewModel>().setActive(false);
      return const SizedBox.shrink();
    }
    final vm = context.watch<PacketsViewModel>();
    vm.setActive(true, notify: false);
    final st = vm.state;
    final list = _list(st);
    return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GuideTipCard(
                guideId: 'packets',
                margin: EdgeInsets.zero,
              ),
              const SizedBox(height: 8),
              _consoleHeader(st, list),
              const SizedBox(height: 12),
              _filterPanel(context, st, list),
              const SizedBox(height: 6),
              if (_paused) ...[
                _pausedBanner(st),
                const SizedBox(height: 6),
              ],

              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Text(
                          _hasActiveFilter
                              ? S.of(context).noMatchingPackets
                              : S.of(context).noPackets,
                          style: ts(13, c: C.grey),
                        ),
                      )
                    : _raw
                    ? _rawList(list)
                    : _parsedList(list),
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tx,
                      style: mono(11),
                      decoration: InputDecoration(
                        hintText: S.of(context).manualInject,
                        hintStyle: ts(11.5, c: C.grey),
                        filled: true,
                        fillColor: C.surfaceFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: C.border),
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _sendRaw(),
                    ),
                  ),
                  SizedBox(width: 8),
                  RoundIconBtn(
                    Icons.send_rounded,
                    color: C.blue,
                    tooltip: S.of(context).send,
                    onTap: _sendRaw,
                  ),
                ],
              ),
              SizedBox(height: 6),
              _injectHint(st, S.of(context)),
            ],
          ),
        );
  }

  Widget _consoleHeader(PacketsState st, List<Packet> list) {
    final s = S.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final raw = constraints.maxWidth - 190;
        final titleMax = raw < 60 ? 60.0 : (raw > 240 ? 240.0 : raw);
        return Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: titleMax),
              child: Text(
                s.packetConsole,
                style: ts(14, w: FontWeight.w800),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: st.connected ? C.green : C.greyLight,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                '${st.connected ? s.connected : s.disconnected}'
                ' · ${s.packetStats(st.packetsPerMin, st.packetsRx, st.packetsTx)}',
                style: ts(10, c: C.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            RoundIconBtn(
              _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              color: _paused ? C.orange : C.slate,
              tooltip: _paused ? s.packetResume : s.packetLive,
              onTap: () => _togglePause(st),
            ),
            const SizedBox(width: 4),
            RoundIconBtn(
              Icons.copy_all_rounded,
              color: C.slate,
              tooltip: s.packetCopyFiltered,
              onTap: () => _copyFiltered(list),
            ),
            const SizedBox(width: 4),
            RoundIconBtn(
              _raw ? Icons.code_rounded : Icons.view_list_rounded,
              color: _raw ? C.blue : C.slate,
              tooltip: _raw ? s.rawMode : s.parsedMode,
              onTap: () => setState(() => _raw = !_raw),
            ),
          ],
        );
      },
    );
  }

  Widget _pausedBanner(PacketsState st) {
    final s = S.of(context);
    final extra = st.packets.length - _frozenTotal;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
      decoration: BoxDecoration(
        color: C.orangeBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: C.orange.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Icon(Icons.pause_circle_outline_rounded, size: 13, color: C.orange),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              extra.clamp(0, 999) > 0
                  ? '${s.packetPaused} · $extra'
                  : s.packetPaused,
              style: ts(10.5, c: C.orange, w: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            onPressed: () => _togglePause(st),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 26),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              foregroundColor: C.blue,
            ),
            child: Text(
              s.packetResume,
              style: ts(10.5, c: C.blue, w: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _injectHint(PacketsState st, S l) {
    final bytes = utf8.encode(_tx.text.trim()).length;
    final parts = <String>[
      st.usingRf
          ? l.packetLimitRf(bytes, st.rfMaxFrame)
          : l.packetLimitIs(bytes),
      '${l.kissRfPath}: ${st.txPath}',
    ];
    if (st.usingRf && _tx.text.toUpperCase().contains('TCPIP')) {
      parts.add(l.packetTcpipWarning);
    }
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        parts.join(' · '),
        style: ts(10, c: st.usingRf ? C.orange : C.greyLight, h: 1.4),
      ),
    );
  }

  Future<void> _sendRaw() async {
    final line = _tx.text.trim();
    if (line.isEmpty) return;
    final l = S.of(context);
    final err = context.read<PacketsViewModel>().sendPacket(line);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err == null ? l.packetSent(line) : l.packetSendFailed(linkErrorText(l, err)),
          style: ts(12),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: err == null ? C.green : C.red,
        duration: Duration(seconds: err == null ? 2 : 5),
      ),
    );
    if (err == null) {
      _tx.clear();
      setState(() {});
    }
  }

  Widget _filterPanel(BuildContext context, PacketsState st, List<Packet> list) {
    final s = S.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: C.bgSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _searchField(context, s, st)),
              const SizedBox(width: 6),
              _countPill(st, list),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _typeChips(s)),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 130),
                child: _sourceMenu(context, s),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _searchField(BuildContext context, S s, PacketsState st) {
    final hasText = _search.text.isNotEmpty;
    return TextField(
      controller: _search,
      focusNode: _searchFocus,
      onChanged: (_) => setState(() {}),
      onSubmitted: (v) {
        context.read<PacketsViewModel>().rememberSearch(v);
      },
      textInputAction: TextInputAction.search,
      style: ts(12.5),
      decoration: InputDecoration(
        hintText: s.searchPacket,
        hintStyle: ts(11.5, c: C.greyLight),
        prefixIcon: Icon(Icons.search_rounded, size: 16, color: C.grey),
        prefixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 0),
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: (st.searchHistory.isEmpty && !hasText)
            ? null
            : Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (st.searchHistory.isNotEmpty)
                      HistoryButton(
                        entries: st.searchHistory,
                        title: s.searchHistoryTitle,
                        onPick: (v) => setState(() => _search.text = v),
                        onDelete: (v) => context
                            .read<PacketsViewModel>()
                            .forgetSearch(v),
                        onClear: () => context
                            .read<PacketsViewModel>()
                            .clearSearchHistory(),
                        iconSize: 15,
                      ),
                    if (hasText)
                      _SearchClearButton(
                        tooltip: s.clear,
                        onTap: () {
                          _search.clear();
                          setState(() {});
                        },
                      ),
                  ],
                ),
              ),
        filled: true,
        fillColor: C.white,
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: C.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: C.blue.withValues(alpha: 0.45), width: 1.1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 7),
      ),
    );
  }

  Widget _typeChips(S s) {
    Widget chip(String value, String label, IconData icon, Color color) {
      return _TypeFilterChip(
        label: label,
        icon: icon,
        selected: _filter == value,
        color: color,
        onTap: () => setState(() => _filter = value),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          chip('all', s.all, Icons.grid_view_rounded, C.slate),
          const SizedBox(width: 5),
          chip('position', s.position, Icons.my_location_rounded, C.green),
          const SizedBox(width: 5),
          chip('message', s.message, Icons.chat_bubble_outline_rounded, C.blue),
          const SizedBox(width: 5),
          chip('weather', s.weather, Icons.cloud_outlined, C.yellow),
          const SizedBox(width: 5),
          chip('status', s.statusType, Icons.flag_rounded, C.purple),
          const SizedBox(width: 5),
          chip('object', s.objectType, Icons.category_rounded, C.cyan),
        ],
      ),
    );
  }

  Widget _countPill(PacketsState st, List<Packet> list) {
    final active = _hasActiveFilter;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: active ? C.blue.withValues(alpha: 0.10) : C.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active ? C.blue.withValues(alpha: 0.28) : C.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (active) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: C.blue,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            '${list.length}/${st.packets.length}',
            style: ts(11, c: active ? C.blue : C.slate, w: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _sourceMenu(BuildContext context, S l) {
    final label = _source == 'all' ? l.all : _sn(context, _source);
    final active = _source != 'all';
    final color = active ? _sc(_source) : C.slate;
    return PopupMenuButton<String>(
      tooltip: l.packetSource,
      initialValue: _source,
      onSelected: (v) => setState(() => _source = v),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'all', child: Text(l.all, style: ts(12))),
        for (final src in const [
          DeviceSources.aprsIs,
          DeviceSources.tnc,
          DeviceSources.audio,
          DeviceSources.pkwdwpl,
          DeviceSources.k10,
          DeviceSources.k10History,
          DeviceSources.acn,
          'local',
        ])
          PopupMenuItem(
            value: src,
            child: Row(children: [
              Container(
                width: 6,
                height: 6,
                decoration:
                    BoxDecoration(shape: BoxShape.circle, color: _sc(src)),
              ),
              const SizedBox(width: 8),
              Text(_sn(context, src), style: ts(12)),
            ]),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.10) : C.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? color.withValues(alpha: 0.28) : C.border,
          ),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (active)
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            )
          else
            Icon(Icons.filter_alt_outlined, size: 13, color: C.slate),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: ts(11, c: color, w: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 1),
          Icon(Icons.expand_more_rounded, size: 14, color: C.grey),
        ]),
      ),
    );
  }

  Widget _parsedList(List<Packet> list) {
    return ListView.separated(
      controller: _scroll,
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final p = list[i];
        final tc = _tc(p.type);
        return _FadeInOnce(
          delayMs: (i % 8) * 18,
          child: SoftCard(
            padding: const EdgeInsets.all(12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _openStation(p.src),
                onLongPress: () {
                  Clipboard.setData(ClipboardData(text: p.raw));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(S.of(context).copiedPacket, style: ts(12)),
                      duration: const Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tc.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _tn(context, p.type),
                            style: ts(9, c: tc, w: FontWeight.w700, ls: 0.5),
                          ),
                        ),
                        SizedBox(width: 6),
                        Tooltip(
                          message: S.of(context).packetSource,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _sc(p.source).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _sc(p.source),
                                  ),
                                ),
                                SizedBox(width: 4),
                                Text(
                                  _sn(context, p.source),
                                  style: ts(9,
                                      c: _sc(p.source), w: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(_fmt(p.time), style: ts(10, c: C.grey)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(children: [
                      Flexible(
                        child: Text(
                          p.src,
                          style: ts(13, c: C.blue, w: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(Icons.arrow_forward_rounded,
                            size: 13, color: C.greyLight),
                      ),
                      Flexible(
                        child: Text(
                          p.dest,
                          style: ts(13, c: C.slate),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ]),
                    if (p.info != null) ...[
                      SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: C.bgSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(p.info!, style: mono(11, c: C.slate)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _rawList(List<Packet> list) {
    return ListView.builder(
      controller: _scroll,
      itemCount: list.length,
      itemBuilder: (_, i) {
        final p = list[i];
        return GestureDetector(
          onLongPress: () {
            Clipboard.setData(ClipboardData(text: p.raw));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(S.of(context).copiedPacket, style: ts(12)),
                duration: const Duration(seconds: 1),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 5),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: C.surfaceFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: C.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_fts(p.time), style: mono(10, c: C.greyLight)),
                SizedBox(width: 8),
                Text(
                  _sn(context, p.source),
                  style: mono(10, c: _sc(p.source)),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    p.raw,
                    style: mono(11, c: C.green),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openStation(String call) {
    final s = context.read<PacketsViewModel>().stationFor(call);
    if (s != null) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => StationDetail(station: s),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).noPositionInfo(call)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _fmt(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inSeconds < 60) return S.of(context).secondsAgo(d.inSeconds);
    if (d.inMinutes < 60) return S.of(context).minutesAgo(d.inMinutes);
    if (d.inHours < 24) return S.of(context).hoursAgo(d.inHours);
    return S.of(context).daysAgo(d.inDays);
  }

  String _fts(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';
}

class _FadeInOnce extends StatefulWidget {
  final Widget child;
  final int delayMs;
  const _FadeInOnce({required this.child, this.delayMs = 0});

  @override
  State<_FadeInOnce> createState() => _FadeInOnceState();
}

class _FadeInOnceState extends State<_FadeInOnce> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
        opacity: _shown ? 1 : 0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: widget.child,
      );
}

class _TypeFilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypeFilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ClickCursor(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.14) : C.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? color.withValues(alpha: 0.30) : C.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: selected ? color : C.grey),
              const SizedBox(width: 4),
              Text(
                label,
                style: ts(
                  11,
                  c: selected ? color : C.slate,
                  w: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchClearButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;

  const _SearchClearButton({required this.tooltip, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.only(left: 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: C.bgSoft,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.close_rounded, size: 12, color: C.slate),
        ),
      ),
    );
  }
}
