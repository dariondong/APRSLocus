import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/theme.dart';
import '../../../utils/coord.dart';
import '../../../utils/coord_format.dart';
import '../../widgets/guide.dart';
import '../../../model/station.dart';
import '../../../model/aprs_message.dart';
import '../../../model/chat_group.dart';

import '../../navigation/back_router.dart';
import '../../../domain/device/device_sources.dart';
import '../../../domain/repositories/beacon_repository.dart';
import '../../../domain/repositories/group_repository.dart';
import '../../../domain/repositories/identity_repository.dart';
import '../../../domain/repositories/k10_tx_repository.dart';
import '../../../domain/repositories/k10_usage_repository.dart';
import '../../../domain/repositories/location_repository.dart';
import '../../../domain/repositories/message_repository.dart';
import '../../../domain/repositories/on_air_repository.dart';
import '../../../domain/repositories/station_detail_repository.dart';
import '../../../domain/repositories/station_stats_repository.dart';
import '../../../domain/repositories/system_ui_repository.dart';
import '../../../domain/repositories/ui_intent_repository.dart';
import 'messages_view_model.dart';
import 'chat_dates.dart';
import 'chat_translate_ui.dart';

import '../agent/translate_page.dart';
import '../../widgets/common_widgets.dart';

import '../../../utils/msg_limit.dart';
import '../../widgets/msg_len_counter.dart';
import '../map/location_picker_page.dart';
import '../../widgets/app_surface.dart';
import '../map/station_detail.dart';
import '../tracker/tracker_page.dart';
import '../devices/k10_usage_page.dart';
import '../../../domain/messaging/group_protocol.dart';
import '../../../model/onair.dart';
import '../../../model/translate.dart';
import '../../../data/sources/translate_service.dart';

class MessagesPage extends StatelessWidget {
  final bool isActive;
  final MessagesViewModel? viewModel;
  const MessagesPage({super.key, this.isActive = true, this.viewModel});

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    if (vm != null) {
      return ChangeNotifierProvider<MessagesViewModel>.value(
        value: vm,
        child: _MessagesPageView(isActive: isActive),
      );
    }
    return ChangeNotifierProvider<MessagesViewModel>(
      create: (ctx) => MessagesViewModel(
        messages: ctx.read<MessageRepository>(),
        groups: ctx.read<GroupRepository>(),
        stations: ctx.read<StationStatsRepository>(),
        detail: ctx.read<StationDetailRepository>(),
        identity: ctx.read<IdentityRepository>(),
        location: ctx.read<LocationRepository>(),
        beacon: ctx.read<BeaconRepository>(),
        k10Usage: ctx.read<K10UsageRepository>(),
        k10Tx: ctx.read<K10TxRepository>(),
        onAir: ctx.read<OnAirRepository>(),
        intent: ctx.read<UiIntentRepository>(),
        systemUi: ctx.read<SystemUiRepository>(),
      ),
      child: _MessagesPageView(isActive: isActive),
    );
  }
}

class _MessagesPageView extends StatefulWidget {
  final bool isActive;
  const _MessagesPageView({super.key, required this.isActive});
  @override
  State<_MessagesPageView> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<_MessagesPageView> {
  MessagesViewModel get _vm => context.read<MessagesViewModel>();

  String? _watchedKey;

  ConvTransState get _trans {
    final key = _convKey;
    final st = ConvTransRegistry.instance.of(key);
    final old = _watchedKey;
    if (old != key) {
      if (old != null) {
        ConvTransRegistry.instance.of(old).removeListener(_onTransChanged);
      }
      _watchedKey = key;
      st.addListener(_onTransChanged);
    }
    return st;
  }

  final Set<int> _shownBubbles = <int>{};

  void _onTransChanged() {
    if (mounted) setState(() {});
  }

  String get _convKey => convKeyOf(groupId: _selectedGroupId, call: _selected);

  void _syncActiveConversation() {
    if (!widget.isActive || _showList) {
      _vm.setActiveConversation();
      return;
    }
    _vm.setActiveConversation(
      groupId: _selectedGroupId,
      call: _selected.isEmpty ? null : _selected,
    );
  }

  String? _outPreview;
  String? _outPreviewLang;
  String _outPreviewSrc = '';
  bool _outBusy = false;

  void _clearOutPreview() {
    if (_outPreview == null && _outPreviewLang == null) return;
    setState(() {
      _outPreview = null;
      _outPreviewLang = null;
      _outPreviewSrc = '';
    });
  }

  ConvTranslatePref get _pref => TranslateService.instance.prefFor(_convKey);

  String _selected = '';
  double _availW = 0;

  bool _compactPane = false;
  bool _showList = true;

  bool _askedSheetExpand = false;
  String? _selectedGroupId;
  final Set<String> _groupRecipients = {};
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  bool _composing = false;
  final _scroll = ScrollController();
  final _scrollGroup = ScrollController();
  final _scrollChat = ScrollController();
  final _manualAddCtrl = TextEditingController();

  bool _manageMode = false;
  final Set<String> _selCalls = {};
  final Set<String> _selGroups = {};

  bool _searchMode = false;
  final _searchCtrl = TextEditingController();

  Widget get _manualAddField => TextField(
    controller: _manualAddCtrl,
    style: ts(12),
    textCapitalization: TextCapitalization.characters,
    onSubmitted: (_) {
      final call = _manualAddCtrl.text.trim().toUpperCase();
      if (call.isNotEmpty && call.length >= 3) {
        _manualAddCtrl.clear();
      }
    },
    decoration: InputDecoration(
      hintText: S.of(context).manualCallsignHint,
      hintStyle: ts(11, c: C.greyLight),
      isDense: true,
      filled: true,
      fillColor: C.bgSoft,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
  );

  @override
  void initState() {
    super.initState();
    _inputFocus.addListener(_onFocusChange);
    _composing = _input.text.isNotEmpty;
  }

  void _onFocusChange() {
    if (!mounted) return;
    final want = _inputFocus.hasFocus || _input.text.isNotEmpty;
    if (want != _composing) setState(() => _composing = want);
  }

  @override
  void dispose() {
    _input.dispose();
    _inputFocus.removeListener(_onFocusChange);
    _inputFocus.dispose();
    _scroll.dispose();
    _scrollGroup.dispose();
    _scrollChat.dispose();
    _manualAddCtrl.dispose();
    _searchCtrl.dispose();
    final watched = _watchedKey;
    if (watched != null) {
      ConvTransRegistry.instance.of(watched).removeListener(_onTransChanged);
      _watchedKey = null;
    }
    super.dispose();
  }

  List<AprsMsg> _chatWith(MessagesState st, String call) => st.messages.where((m) {
    if (m.groupId != null) return false;
    final isGroupCall = st.chatGroups.any(
      (g) =>
          g.groupCall.toUpperCase() == m.to.toUpperCase() ||
          g.groupCall.toUpperCase() == m.from.toUpperCase(),
    );
    if (isGroupCall) return false;
    return m.from == call || m.to == call;
  }).toList();

  bool _isFav(MessagesState st, String call) {
    for (final s in st.stations) {
      if (s.call == call) return s.favorite;
    }
    return false;
  }

  void _openStation(MessagesState st, String call) {
    final up = call.toUpperCase();
    Station? found;
    for (final x in st.stations) {
      if (x.call.toUpperCase() == up) {
        found = x;
        break;
      }
    }
    final station =
        found ??
        Station(
          call: up,
          symbol: '/',
          lat: st.myLat ?? 0,
          lng: st.myLng ?? 0,
          lastHeard: DateTime.now(),
          status: St.offline,
          comment: S.of(context).noPacketReceived,
        );
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StationDetail(station: station),
    );
  }

  String _partnerGrid(MessagesState st, String call) {
    for (final s in st.stations) {
      if (s.call == call) return s.grid;
    }
    return 'APRS';
  }

  List<(AprsMsg, String)> _groupMessages(MessagesState st, {ChatGroup? group}) {
    final result = <(AprsMsg, String)>[];
    final members = group?.confirmedMembers ?? _groupRecipients;
    for (final m in st.messages) {
      if (group != null && m.groupId == group.id) {
        final sender = m.sent ? S.of(context).meLabel : m.from;
        result.add((m, sender));
        continue;
      }
      if (group == null) {
        if (members.isEmpty) continue;
        if (m.sent) {
          if (members.contains(m.to)) result.add((m, S.of(context).meLabel));
        } else {
          if (members.contains(m.from)) result.add((m, m.from));
        }
      }
    }
    result.sort((a, b) => b.$1.time.compareTo(a.$1.time));
    return result;
  }

  int _groupUnreadCount(ChatGroup group) =>
      _vm.groupUnreadCount(group.id);

  (String sender, String text, DateTime time)? _groupLastMsg(
    MessagesState st,
    ChatGroup group,
  ) {
    for (final m in st.messages) {
      if (m.groupId == group.id) {
        final sender = m.sent ? S.of(context).meLabel : m.from;
        return (sender, m.text, m.time);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MessagesViewModel>();
    _syncActiveConversation();
    final st = vm.state;
    final partners = vm.partners();
    if (_selected.isEmpty && partners.isNotEmpty)
      _selected = partners.first;

    return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _inputFocus.unfocus(),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GuideTipCard(
              guideId: 'messages',
              margin: EdgeInsets.zero,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _availW = constraints.maxWidth;
                  final narrow = constraints.maxWidth < 640;
                  _compactPane = constraints.maxWidth < 520;
                  final inChatDetail = narrow && !_showList;
                  if (!_showList) {
                    if (!_askedSheetExpand) {
                      _askedSheetExpand = true;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _vm.requestSheetExpand();
                      });
                    }
                  } else {
                    _askedSheetExpand = false;
                  }
                  final interceptBack = widget.isActive && inChatDetail;
                  BackRouter.instance.setInner(interceptBack ? (() => true) : null);
                  return PopScope(
                    canPop: !interceptBack,
                    onPopInvokedWithResult: (didPop, _) {
                      if (!didPop && interceptBack) {
                        setState(() {
                          _selectedGroupId = null;
                          _showList = true;
                        });
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(S.of(context).messages,
                                    style: T.h1,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              ),
                              const SizedBox(width: 10),
                              _recvButton(context, st),
                              const SizedBox(width: 8),
                              _sendBeaconButton(context, st,
                                  compact: _compactPane),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Expanded(
                            child: narrow
                                ? (_showList
                                      ? _listPane(st, partners)
                                      : _chatPane(st))
                                : Row(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      SizedBox(
                                        width: (constraints.maxWidth * 0.34)
                                            .clamp(240.0, 280.0),
                                        child: _listPane(st, partners),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(child: _chatPane(st)),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          ),
        );
  }

  void _maybeAutoTranslate(AprsMsg m) {
    if (m.system || m.sent) return;
    if (!TransSanity.needsTranslation(m.text)) return;
    final st = _trans;
    final key = msgKey(m);
    if (st.has(key) || st.pending.contains(key)) return;
    if (!_pref.auto) return;
    if (!TransDirection.worthAuto(_pref)) return;
    if (!TranslateService.instance.config.ready) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(translateMessage(
        context: context,
        m: m,
        side: TransSide.incoming,
        pref: _pref,
        st: st,
        convKey: _convKey,
        onPeerLangLearned: () {
          if (mounted) setState(() {});
        },
      ));
    });
  }

  Widget _transBtn({required VoidCallback onTap}) {
    final n = _trans.count;
    return Tooltip(
      message: S.of(context).translateSettings,
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: C.cyanBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.translate_rounded, size: 15, color: C.cyan),
            ),
            if (n > 0)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: C.cyan,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('$n',
                      style: ts(9, c: Colors.white, w: FontWeight.w700)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _openTranslateSettings() {
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const TranslateSettingsPage(),
      ),
    );
  }

  Future<void> _openTransSheet({required String title}) async {
    await showConvTranslateSheet(
      context: context,
      convKey: _convKey,
      title: title,
      icon: Icons.chat_bubble_rounded,
      color: C.cyan,
      myUiLocale: _vm.locale,
      allowOutgoing: _selectedGroupId == null,
      onChanged: () {
        if (mounted) setState(() {});
      },
      onOpenSettings: _openTranslateSettings,
    );
  }

  Widget _translateBtnSmall(MessagesState st) {
    final ready = TransDirection.canTranslateOutgoing(_pref);
    final active = _outPreview != null;
    return GestureDetector(
      onTap: _outBusy ? null : () => _translateInput(st),
      child: Tooltip(
        message: S.of(context).translateInput,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: active ? C.cyanBg : C.bgSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? C.cyan.withValues(alpha: 0.5) : C.border,
            ),
          ),
          child: Icon(
            Icons.translate_rounded,
            size: 20,
            color: ready ? C.cyan : C.greyLight,
          ),
        ),
      ),
    );
  }

  Widget _moreButton(MessagesState st, {required bool canLocate}) {
    return GestureDetector(
      onTap: () => _showMoreSheet(st, canLocate: canLocate),
      child: Tooltip(
        message: S.of(context).chatMore,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: C.bgSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: C.border),
          ),
          child: Icon(Icons.add_rounded, size: 22, color: C.slate),
        ),
      ),
    );
  }

  Widget _sendButton() {
    return Tooltip(
      message: S.of(context).send,
      child: GestureDetector(
        onTap: _send,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: C.blue,
            borderRadius: BorderRadius.circular(16),
            boxShadow: elev2(),
          ),
          child: const Icon(
            Icons.send_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
      ),
    );
  }

  void _showChatCreateSheet(MessagesState st) {
    final s = S.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MaterialSurface(
        radius: 20,
        topOnly: true,
        child: Material(
          color: C.sheetFill,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(s.chatNew,
                        style: ts(15, w: FontWeight.w800)),
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.add_comment_rounded, color: C.blue),
                  title: Text(s.newConversation,
                      style: ts(13.5, w: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showAddConversationDialog(st);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.campaign_rounded, color: C.purple),
                  title: Text(s.broadcastShort,
                      style: ts(13.5, w: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showBroadcastDialog(st);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.group_add_rounded, color: C.orange),
                  title: Text(s.newGroup,
                      style: ts(13.5, w: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(ctx);
                    if (!st.groupChatAllowed) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(s.tncGroupDisabled),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } else {
                      _showCreateGroupDialog(st);
                    }
                  },
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMoreSheet(MessagesState st, {required bool canLocate}) {
    final s = S.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => MaterialSurface(
        radius: 18,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                ListTile(
                  leading: Icon(Icons.record_voice_over_rounded,
                      color: canLocate ? C.green : C.grey),
                  title: Text(s.onAirQso, style: ts(13, w: FontWeight.w600)),
                  enabled: canLocate,
                  onTap: canLocate
                      ? () {
                          Navigator.pop(ctx);
                          _showQsyInviteSheet(st);
                        }
                      : null,
                ),
                ListTile(
                  leading: Icon(Icons.place_rounded,
                      color: canLocate ? C.blue : C.grey),
                  title: Text(s.sendLocation, style: ts(13, w: FontWeight.w600)),
                  enabled: canLocate,
                  onTap: canLocate
                      ? () {
                          Navigator.pop(ctx);
                          _pickLocationAndSend(st);
                        }
                      : null,
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _showQsyInviteSheet(MessagesState st) async {
    final s = S.of(context);
    final ctrl = TextEditingController(
      text: _vm.state.onAirFreq.isNotEmpty ? _vm.state.onAirFreq : '',
    );
    var suffix = '?';
    String? error;
    final text = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: MaterialSurface(
          radius: 24,
          topOnly: true,
          child: Container(
            decoration: BoxDecoration(
              color: C.sheetFill,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: StatefulBuilder(
              builder: (ctx, setSheet) {
                final f = normalizeOnAirFreq(ctrl.text);
                final preview =
                    f.isEmpty ? 'QSY — MHz$suffix' : 'QSY ${f}MHz$suffix';
                final hint = suffix == '!'
                    ? s.qsyNow
                    : suffix == '?'
                        ? s.qsyAuto
                        : s.qsyManual;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${s.onAirQso} · $_selected',
                        style: ts(13, w: FontWeight.w700)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: ctrl,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      style: ts(13),
                      onChanged: (_) => setSheet(() => error = null),
                      decoration: InputDecoration(
                        labelText: s.onAirFreq,
                        hintText: '145.500',
                        hintStyle: ts(13, c: C.greyLight),
                        errorText: error,
                        filled: true,
                        fillColor: C.surfaceFill,
                        isDense: true,
                        suffixText: 'MHz',
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: C.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: C.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: C.blue, width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final v in const ['?', '!', '.'])
                          ChoiceChip(
                            label: Text(v, style: ts(12, w: FontWeight.w700)),
                            selected: suffix == v,
                            selectedColor: C.green.withValues(alpha: 0.15),
                            onSelected: (_) => setSheet(() => suffix = v),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(hint, style: ts(11, c: C.slate, h: 1.35)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: C.green.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: C.green.withValues(alpha: 0.30)),
                      ),
                      child: Text(
                        preview,
                        style: ts(13, c: C.green, w: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: OutlinedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 11),
                            ),
                            child: Text(S.of(ctx).cancel, style: ts(13)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: C.green,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 11),
                            ),
                            onPressed: () {
                              final n = normalizeOnAirFreq(ctrl.text);
                              if (n.isEmpty) {
                                setSheet(() => error = s.onAirFreqBad);
                                return;
                              }
                              Navigator.pop(ctx, 'QSY ${n}MHz$suffix');
                            },
                            child: Text(s.onAirQsoSend, style: ts(13)),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    ctrl.dispose();
    if (text == null || text.isEmpty || !mounted) return;
    if (!_vm.state.msgLinkUp) {
      _toast(S.of(context).onAirQsoNoLink);
      return;
    }
    if (!_submitPrivateMessage(_vm.state, _selected, text)) return;
    _toast(_vm.state.dataSourceMsg == DeviceSources.k10
        ? s.k10SmsQueued
        : s.onAirQsoSent);
  }

  void _showPointSheet(double lat, double lng, String label) {
    final s = S.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => MaterialSurface(
        radius: 18,
        topOnly: true,
        child: Container(
          decoration: BoxDecoration(
            color: C.sheetFill,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: C.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.location_on_rounded, size: 16, color: C.blue),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label.isEmpty ? s.msgLocation : label,
                              style: ts(13, w: FontWeight.w700)),
                          Text(
                            fmtLatLng(lat, lng, _vm.state.coordFmt),
                            style: mono(10, c: C.slate),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _pointAction(
                        Icons.map_rounded,
                        s.openInMap,
                        C.blue,
                        () {
                          Navigator.pop(ctx);
                          _vm.focusOnMap(
                            Station(
                              call: label.isEmpty ? s.msgLocation : label,
                              symbol: '>',
                              lat: lat,
                              lng: lng,
                              lastHeard: DateTime.now(),
                              status: St.moving,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _pointAction(
                        Icons.navigation_rounded,
                        s.navigate,
                        C.green,
                        () {
                          Navigator.pop(ctx);
                          _navigateToPoint(lat, lng, label);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pointAction(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 6),
            Text(label, style: ts(12, c: color, w: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateToPoint(double lat, double lng, String label) async {
    Future<bool> tryLaunch(Uri uri) async {
      try {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          return true;
        }
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      } catch (_) {
        return false;
      }
    }

    final name = Uri.encodeComponent(label.isEmpty ? 'APRS' : label);
    if (await tryLaunch(
      Uri.parse('geo:$lat,$lng?q=$lat,$lng($name)'),
    )) {
      return;
    }
    if (await tryLaunch(
      Uri.parse('https://www.openstreetmap.org/?mlat=$lat&mlon=$lng#map=16/$lat/$lng'),
    )) {
      return;
    }
    _snack(S.of(context).navigationUnavailable, C.red);
  }

  Future<void> _pickLocationAndSend(MessagesState st) async {
    if (_selected.isEmpty) return;
    if (!_vm.state.connected) {
      _snack(S.of(context).chatNeedConnect, C.red);
      return;
    }
    final r = await Navigator.of(context).push<((double, double), String?)>(
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(call: _selected),
      ),
    );
    if (r == null || !mounted) return;
    final (ll, station) = r;
    if (!_vm.sendLocation(_selected, ll.$1, ll.$2, asStation: station)) {
      _snack(S.of(context).needFixToSendLocation, C.red);
      return;
    }
    Future.delayed(const Duration(milliseconds: 80), () {
      if (_scrollChat.hasClients) {
        _scrollChat.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }


  Future<void> _translateInput(MessagesState st) async {
    final s = S.of(context);
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final pref = _pref;
    if (!TransDirection.canTranslateOutgoing(pref)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.translateOutNeedPeer),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final svc = TranslateService.instance;
    if (!svc.config.ready) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.translateNeedConfig),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _outBusy = true);
    try {
      final r = await svc.translate(text, to: pref.peerLang);
      if (!mounted) return;
      setState(() {
        _outPreview = r.text;
        _outPreviewLang = pref.peerLang;
        _outPreviewSrc = text;
      });
      final limit = _vm.state.msgLenLimit;
      if (TransDirection.exceedsLimit(r.text, limit)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.translateTooLongAfter(limit)),
            backgroundColor: C.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on TranslateException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(explainTranslateError(s, e)),
          backgroundColor: C.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _outBusy = false);
    }
  }

  Widget _outPreviewBar(MessagesState st) {
    final t = _outPreview;
    if (t == null) return const SizedBox.shrink();
    final s = S.of(context);
    final limit = st.msgLenLimit;
    final k10 = st.dataSourceMsg == DeviceSources.k10;
    final tooLong = k10 ? utf8.encode(t).length > st.k10MessageByteLimit
        : TransDirection.exceedsLimit(t, limit);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
      decoration: BoxDecoration(
        color: tooLong ? C.orangeBg : C.cyanBg,
        border: Border(top: BorderSide(color: C.border)),
      ),
      child: Row(children: [
        Icon(Icons.translate_rounded,
            size: 14, color: tooLong ? C.orange : C.cyan),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.translateOutPreview(t),
                  style: ts(11,
                      c: tooLong ? C.orange : C.cyan,
                      w: FontWeight.w700,
                      h: 1.3)),
              const SizedBox(height: 2),
              Text(
                tooLong && limit > 0
                    ? (k10 ? s.k10SmsBytesHint : s.translateTooLongAfter(limit))
                    : s.translateOutPreviewHint(
                        langName(context, _outPreviewLang ?? '')),
                style: ts(10,
                    c: tooLong
                        ? C.orange.withValues(alpha: 0.9)
                        : C.cyan.withValues(alpha: 0.85)),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(Icons.close_rounded, size: 16, color: C.grey),
          tooltip: s.translateOutCancel,
          onPressed: _clearOutPreview,
        ),
      ]),
    );
  }

  Widget _inputBar(MessagesState st) {
    final inGroupChat = _selectedGroupId != null;
    final group = inGroupChat
        ? st.chatGroups.where((g) => g.id == _selectedGroupId).firstOrNull
        : null;
    final canLocate = !inGroupChat && _selected.isNotEmpty;
    final limit = st.msgLenLimit;
    final k10 = st.dataSourceMsg == DeviceSources.k10;
    final hintText = inGroupChat
        ? S.of(context).sendToGroupHint(group?.name ?? S.of(context).groupChat)
        : k10
        ? S.of(context).k10SmsBytesHint
        : limit > 0
        ? S.of(context).tncMsgLimitHint('$limit')
        : _selected.isNotEmpty
        ? S.of(context).sendToCallHint(_selected)
        : S.of(context).selectMessageReply;
    final counter = MsgLenCounter(
      controller: _input,
      from: k10 ? st.msgSendCall : st.myFullCall,
      path: st.txPathMsg,
      to: inGroupChat ? (group?.groupCall ?? '') : _selected,
      preview: _outPreview,
      previewSrc: _outPreviewSrc,
      radioByteLimit: k10 ? st.k10MessageByteLimit : null,
    );

    final tncBanner = !inGroupChat && k10
        ? Material(
            type: MaterialType.transparency,
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.radio_rounded),
              title: Text(S.of(context).k10SmsRoute),
              subtitle: Text(st.msgLinkUp
                  ? S.of(context).k10SmsReady : S.of(context).k10SmsSetupHint),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(
                builder: (_) => const K10GuidePage(fromMessages: true),
              )),
            ),
          )
        : limit > 0
        ? Container(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            decoration: BoxDecoration(
              color: C.orangeBg,
              border: Border(top: BorderSide(color: C.border)),
            ),
            child: Row(children: [
              Icon(Icons.settings_input_antenna_rounded,
                  size: 14, color: C.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.of(context).tncMsgTitle,
                        style: ts(10, c: C.orange, w: FontWeight.w700)),
                    Text(S.of(context).tncGroupDisabled,
                        style: ts(10, c: C.orange.withValues(alpha: 0.85))),
                  ],
                ),
              ),
            ]),
          )
        : const SizedBox.shrink();

    return Column(mainAxisSize: MainAxisSize.min, children: [
      _outPreviewBar(st),
      counter,
      if (!k10) _sendAsBar(st),
      tncBanner,
      _quickTextsBar(st),
      Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: C.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  focusNode: _inputFocus,
                  textInputAction: TextInputAction.send,
                  style: ts(13),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: ts(13, c: C.grey),
                    filled: true,
                    fillColor: C.bgSoft,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: C.border, width: 0.6),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: C.border, width: 0.6),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  onSubmitted: (_) => _send(),
                  onTap: _onFocusChange,
                  onChanged: (v) {
                    if (_outPreview != null && v.trim() != _outPreviewSrc) {
                      _clearOutPreview();
                    }
                    _onFocusChange();
                  },
                ),
              ),
              const SizedBox(width: 8),
              if (!inGroupChat) ...[
                _translateBtnSmall(st),
                const SizedBox(width: 8),
              ],
              _composing
                  ? _sendButton()
                  : _moreButton(st, canLocate: canLocate),
            ],
          ),
        ),
      ),
      ),
      ],
    );
  }

  List<String> _sendAsOptions(MessagesState st) {
    final me = st.myFullCall.toUpperCase();
    final base = me.split('-').first;
    final names = <String>[me];
    for (final m in st.messages) {
      if (m.sent || m.groupId != null) continue;
      if (_selected.isEmpty || m.from.toUpperCase() != _selected.toUpperCase()) {
        continue;
      }
      final to = m.to.toUpperCase();
      if (to == me) continue;
      if (to.split('-').first != base) continue;
      if (!names.contains(to)) names.add(to);
    }
    return names;
  }

  Widget _sendAsBar(MessagesState st) {
    if (_selectedGroupId != null || _selected.isEmpty) {
      return const SizedBox.shrink();
    }
    final opts = _sendAsOptions(st);
    if (opts.length < 2) return const SizedBox.shrink();
    final cur = st.msgSendCall;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: C.border, width: 0.6)),
      ),
      child: Row(children: [
        Text(S.of(context).msgSendId, style: ts(10, c: C.grey, w: FontWeight.w600)),
        const SizedBox(width: 8),
        for (final c in opts) ...[
          GestureDetector(
            onTap: () => _vm.setMsgSendAs(c.toUpperCase() == st.myFullCall.toUpperCase() ? null : c),
            child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: c.toUpperCase() == cur.toUpperCase() ? C.blue : C.bgSoft,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: c.toUpperCase() == cur.toUpperCase() ? C.blue : C.border,
                ),
              ),
              child: Text(
                c,
                style: ts(10,
                    c: c.toUpperCase() == cur.toUpperCase()
                        ? Colors.white
                        : C.slate,
                    w: FontWeight.w700),
              ),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _listPane(MessagesState st, List<String> partners) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final groups = q.isEmpty
        ? st.chatGroups
        : st.chatGroups
            .where((g) =>
                g.name.toLowerCase().contains(q) ||
                g.groupCall.toLowerCase().contains(q))
            .toList();
    final people = q.isEmpty
        ? partners
        : partners.where((p) => p.toLowerCase().contains(q)).toList();
    return SoftCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_manageMode)
                  _manageHead(st, partners)
                else
                  _listHead(st, partners),
                if (_searchMode) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    onChanged: (_) => setState(() {}),
                    style: ts(13),
                    decoration: InputDecoration(
                      hintText: S.of(context).chatSearchHint,
                      hintStyle: ts(12, c: C.grey),
                      prefixIcon:
                          Icon(Icons.search_rounded, size: 18, color: C.grey),
                      suffixIcon: q.isEmpty
                          ? null
                          : IconButton(
                              tooltip: S.of(context).clearSearch,
                              icon: Icon(Icons.close_rounded,
                                  size: 17, color: C.grey),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                            ),
                      isDense: true,
                      filled: true,
                      fillColor: C.bgSoft,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: C.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: C.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: C.blue, width: 1.2),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                if (_manageMode)
                  Text(S.of(context).chatManageHint, style: ts(10, c: C.grey)),
              ],
            ),
          ),
          Divider(height: 1),
          Expanded(
            child: groups.isEmpty && people.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          q.isNotEmpty
                              ? S.of(context).chatNoResult
                              : S.of(context).noConversations,
                          style: ts(12, c: C.grey),
                        ),
                        if (q.isEmpty) ...[
                          const SizedBox(height: 6),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              S.of(context).chatNoConvHint,
                              textAlign: TextAlign.center,
                              style: ts(10.5, c: C.greyLight, h: 1.4),
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: groups.length + people.length,
                    itemBuilder: (_, i) {
                      if (i < groups.length) {
                        final g = groups[i];
                        return _swipeable(
                          key: 'grp-${g.id}',
                          onDelete: () => _confirmDeleteConversation(
                            st,
                            g.groupCall,
                            (id: g.id, name: g.name),
                          ),
                          child: _groupListItem(st, g),
                        );
                      }
                      final p = people[i - groups.length];
                      return _swipeable(
                        key: 'conv-$p',
                        onDelete: () => _confirmDeleteConversation(st, p, null),
                        child: _chatListItem(st, p),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  int get _selCount => _selCalls.length + _selGroups.length;

  void _toggleSearch() {
    setState(() {
      _searchMode = !_searchMode;
      if (!_searchMode) _searchCtrl.clear();
    });
  }

  void _toggleManage() {
    setState(() {
      _manageMode = !_manageMode;
      if (!_manageMode) {
        _selCalls.clear();
        _selGroups.clear();
      }
    });
  }

  void _toggleSelectAll(MessagesState st, List<String> partners) {
    setState(() {
      final total = st.chatGroups.length + partners.length;
      if (total > 0 && _selCount >= total) {
        _selCalls.clear();
        _selGroups.clear();
      } else {
        _selGroups
          ..clear()
          ..addAll(st.chatGroups.map((g) => g.id));
        _selCalls
          ..clear()
          ..addAll(partners);
      }
    });
  }


  Widget _pill(
    String label,
    Color fg,
    Color bg, {
    VoidCallback? onTap,
    bool bold = true,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          maxLines: 1,
          style: ts(11, c: fg, w: bold ? FontWeight.w700 : FontWeight.w600),
        ),
      ),
    );
  }

  Widget _iconBtn(
    IconData icon,
    String tip,
    Color fg,
    Color bg,
    VoidCallback? onTap,
  ) {
    return Tooltip(
      message: tip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 26,
          width: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: fg),
        ),
      ),
    );
  }

  Widget _recvButton(BuildContext context, MessagesState st) {
    return Tooltip(
      message: S.of(context).msgRecvTitle,
      child: GestureDetector(
        onTap: () => _showRecvSheet(st),
        child: Container(
          height: 34,
          width: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: C.purpleBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.tune_rounded, size: 17, color: C.purple),
        ),
      ),
    );
  }

  void _showRecvSheet(MessagesState st) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final s = S.of(ctx);
          return MaterialSurface(
            radius: 18,
            topOnly: true,
            child: Container(
              decoration: BoxDecoration(
                color: C.sheetFill,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(18)),
              ),
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 12),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.msgRecvTitle, style: ts(15, w: FontWeight.w800)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(s.msgRecvSsid,
                              style: ts(13, w: FontWeight.w600)),
                        ),
                        const SizedBox(width: 8),
                        Switch(
                          value: _vm.state.acceptOtherSsidMsgs,
                          onChanged: (v) {
                            _vm.setAcceptOtherSsidMsgs(v);
                            setSheet(() {});
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sendBeaconButton(BuildContext context, MessagesState st,
      {required bool compact}) {
    final label = S.of(context).sendPositionBeacon;
    void send() {
      _vm.sendBeacon();
      final cur = _vm.state;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(cur.myPositionReportable
              ? S.of(context).positionBeaconDetail(
                  cur.myGrid, cur.beaconAttachedDetail)
              : S.of(context).beaconWaitingFix),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    final fg = C.green;
    final bg = C.greenBg;
    if (compact) {
      return Tooltip(
        message: label,
        child: GestureDetector(
          onTap: send,
          child: Container(
            height: 34,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.send_rounded, size: 17, color: fg),
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: send,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.send_rounded, size: 16, color: fg),
            const SizedBox(width: 6),
            Text(label,
                maxLines: 1,
                style: ts(12.5, c: fg, w: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _listHead(MessagesState st, List<String> partners) {
    final hasConvs = st.chatGroups.isNotEmpty || partners.isNotEmpty;
    return Row(
      children: [
        Expanded(
          child: Text(
            S.of(context).conversations,
            style: T.h2,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (hasConvs)
          _iconBtn(
            Icons.search_rounded,
            S.of(context).search,
            C.slate,
            C.bgSoft,
            _toggleSearch,
          ),
        if (hasConvs) const SizedBox(width: 6),
        if (hasConvs)
          _iconBtn(
            Icons.checklist_rounded,
            S.of(context).manage,
            C.slate,
            C.bgSoft,
            _toggleManage,
          ),
        if (hasConvs) const SizedBox(width: 6),
        _iconBtn(
          Icons.add_rounded,
          S.of(context).chatNew,
          C.blue,
          C.blueBg,
          () => _showChatCreateSheet(st),
        ),
      ],
    );
  }

  Widget _manageHead(MessagesState st, List<String> partners) {
    final total = st.chatGroups.length + partners.length;
    final all = total > 0 && _selCount >= total;
    final s = S.of(context);
    final has = _selCount > 0;
    return Row(
      children: [
        Expanded(
          child: Text(
            s.selectedCount(_selCount),
            style: T.h2,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        _iconBtn(
          all ? Icons.remove_done_rounded : Icons.done_all_rounded,
          all ? s.deselectAll : s.selectAll,
          C.slate,
          C.bgSoft,
          () => _toggleSelectAll(st, partners),
        ),
        const SizedBox(width: 6),
        _iconBtn(
          Icons.delete_outline_rounded,
          s.deleteSelected(_selCount),
          has ? C.red : C.greyLight,
          has ? C.redBg : C.bgSoft,
          has ? () => _deleteSelectedConversations(st) : null,
        ),
        const SizedBox(width: 6),
        _pill(s.done, Colors.white, C.blue, onTap: _toggleManage),
      ],
    );
  }

  Widget _swipeable({
    required String key,
    required Future<void> Function() onDelete,
    required Widget child,
  }) {
    return Dismissible(
      key: ValueKey(key),
      direction: _manageMode
          ? DismissDirection.none
          : DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: C.redBg,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delete_outline_rounded, size: 18, color: C.red),
            const SizedBox(width: 6),
            Text(
              S.of(context).delete,
              style: ts(12, c: C.red, w: FontWeight.w700),
            ),
          ],
        ),
      ),
      confirmDismiss: (_) async {
        await onDelete();
        return false;
      },
      child: child,
    );
  }

  Widget _selCheck(bool on) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Icon(
        on ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
        size: 20,
        color: on ? C.red : C.greyLight,
      ),
    );
  }

  Future<void> _deleteSelectedConversations(MessagesState st) async {
    final n = _selCount;
    if (n == 0) return;
    if (n == 1) {
      if (_selCalls.length == 1) {
        await _confirmDeleteConversation(st, _selCalls.first, null);
      } else {
        final g = st.chatGroups
            .where((x) => x.id == _selGroups.first)
            .firstOrNull;
        if (g == null) return;
        await _confirmDeleteConversation(
          st,
          g.groupCall,
          (id: g.id, name: g.name),
        );
      }
      if (!mounted) return;
      setState(() {
        _manageMode = false;
        _selCalls.clear();
        _selGroups.clear();
      });
      return;
    }
    final loc = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.deleteConversation, style: T.h2),
        content: Text(loc.deleteSelectedConfirm(n), style: ts(13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(loc.cancel, style: ts(13, c: C.slate)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(loc.delete, style: ts(13)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final calls = Set<String>.from(_selCalls);
    final groups = Set<String>.from(_selGroups);
    _vm.deleteConversations(calls, groups);
    if (!mounted) return;
    setState(() {
      _manageMode = false;
      _selCalls.clear();
      _selGroups.clear();
      final hitCall = _selected.isNotEmpty &&
          calls.any((c) => c.toUpperCase() == _selected.toUpperCase());
      final hitGroup =
          _selectedGroupId != null && groups.contains(_selectedGroupId);
      if (hitCall || hitGroup) _showList = true;
    });
    messenger.showSnackBar(
      SnackBar(
        content: Text(loc.conversationsDeleted(n)),
        backgroundColor: C.blue,
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _groupListItem(MessagesState st, ChatGroup g) {
    final unread = _groupUnreadCount(g);
    final last = _groupLastMsg(st, g);
    final sel = _selectedGroupId == g.id;
    final checked = _selGroups.contains(g.id);
    return GestureDetector(
      onTap: () {
        if (_manageMode) {
          setState(() {
            checked ? _selGroups.remove(g.id) : _selGroups.add(g.id);
          });
          return;
        }
        _vm.markGroupRead(g.id);
        setState(() {
          _selectedGroupId = g.id;
          _selected = '';
          _showList = false;
        });
      },
      onLongPress: () {
        if (_manageMode) return;
        setState(() {
          _manageMode = true;
          _selGroups.add(g.id);
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: checked ? C.redBg : (sel ? C.orangeBg : Colors.transparent),
          border: Border(
            left: BorderSide(
              color: checked
                  ? C.red
                  : (sel ? C.orange : Colors.transparent),
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            if (_manageMode) _selCheck(checked),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: C.orangeBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.group_rounded, color: C.orange, size: 20),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          g.name,
                          style: ts(
                            13,
                            w: FontWeight.w600,
                            c: sel ? C.orange : C.slate,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: C.orangeBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          S.of(context).groupShortLabel,
                          style: ts(9, c: C.orange, w: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 1),
                  Text(
                    last != null
                        ? '${last.$1}: ${last.$2}'
                        : S.of(context).memberCount(g.confirmedMembers.length),
                    style: ts(11, c: C.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (last != null)
                  Text(_chatClock(last.$3), style: ts(9.5, c: C.grey)),
                if (last != null && unread > 0) const SizedBox(height: 4),
                if (unread > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: C.orange,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$unread',
                      style: ts(9, c: Colors.white, w: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _chatClock(DateTime t) {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    if (t.year == now.year && t.month == now.month && t.day == now.day) {
      return '${two(t.hour)}:${two(t.minute)}';
    }
    if (t.year == now.year) return '${two(t.month)}/${two(t.day)}';
    return '${t.year}/${two(t.month)}/${two(t.day)}';
  }

  String _convPreview(AprsMsg? m) {
    if (m == null) return '';
    if (m.type == 'location' && m.lat != null && m.lng != null) {
      final s = S.of(context);
      final call = m.stationCall;
      if (call != null && call.isNotEmpty) {
        return '${s.stationTapToView} · $call';
      }
      return '${s.msgLocation} · ${m.lat!.toStringAsFixed(3)}, '
          '${m.lng!.toStringAsFixed(3)}';
    }
    return m.text;
  }

  Widget _chatListItem(MessagesState st, String p) {
    final msgs = _chatWith(st, p);
    final last = msgs.isNotEmpty ? msgs.first : null;
    final unread = _vm.conversationUnread(p);
    final sel = _selected == p && _selectedGroupId == null;
    final checked = _selCalls.contains(p);
    return GestureDetector(
      onTap: () {
        if (_manageMode) {
          setState(() {
            checked ? _selCalls.remove(p) : _selCalls.add(p);
          });
          return;
        }
        _vm.markConversationRead(p);
        _vm.setMsgSendAs(null);
        setState(() {
          _selected = p;
          _selectedGroupId = null;
          _showList = false;
        });
      },
      onLongPress: () {
        if (_manageMode) return;
        setState(() {
          _manageMode = true;
          _selCalls.add(p);
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: checked ? C.redBg : (sel ? C.blueBg : Colors.transparent),
          border: Border(
            left: BorderSide(
              color: checked ? C.red : (sel ? C.blue : Colors.transparent),
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            if (_manageMode) _selCheck(checked),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: C.blueBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  p.length >= 2 ? p.substring(p.length - 2) : p,
                  style: ts(11, c: C.blue, w: FontWeight.w700),
                ),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p,
                    style: ts(13, w: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2),
                  Text(
                    _convPreview(last),
                    style: ts(11, c: C.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (last != null)
                  Text(_chatClock(last.time), style: ts(9.5, c: C.grey)),
                if (last != null && unread > 0) const SizedBox(height: 4),
                if (unread > 0)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: C.blue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$unread',
                      style: ts(9, c: Colors.white, w: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chatPane(MessagesState st) {
    if (_selectedGroupId != null) {
      final group = st.chatGroups
          .where((g) => g.id == _selectedGroupId)
          .firstOrNull;
      if (group == null) {
        _selectedGroupId = null;
        return Center(
          child: Text(S.of(context).groupNotFound, style: ts(13, c: C.grey)),
        );
      }
      final msgs = _groupMessages(st, group: group);
      if (_selectedGroupId == group.id) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _selectedGroupId == group.id) {
            _vm.markGroupRead(group.id);
          }
        });
      }
      return SoftCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: C.border)),
              ),
              child: _compactPane
                ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() {
                              _selectedGroupId = null;
                              _showList = true;
                            }),
                          child: Icon(Icons.arrow_back_rounded, color: C.grey),
                        ),
                        SizedBox(width: 10),
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: C.orangeBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.group_rounded, color: C.orange, size: 18),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _showGroupMembersSheet(st, group),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(group.name, style: ts(13, w: FontWeight.w700)),
                                SizedBox(height: 1),
                                Text(
                                  S.of(context).groupCallsignLine(group.groupCall),
                                  style: ts(10, c: C.orange, w: FontWeight.w600),
                                ),
                                SizedBox(height: 1),
                                Text(
                                  S
                                  .of(context)
                                  .memberCountTap(group.confirmedMembers.length),
                                  style: ts(10, c: C.grey),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        runSpacing: 6,
                        alignment: WrapAlignment.end,
                        children: [
                          _transBtn(
                            onTap: () => _openTransSheet(
                              title: group.name,
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (group.isOwner(st.myCall))
                          GestureDetector(
                            onTap: () => _showInviteMemberDialog(st, group),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: C.greenBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.person_add_rounded,
                                    size: 12,
                                    color: C.green,
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    S.of(context).invite,
                                    style: ts(10, c: C.green, w: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 6),
                          if (!group.isOwner(st.myCall))
                          GestureDetector(
                            onTap: () => _showLeaveGroupConfirm(st, group),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: C.redBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                S.of(context).leaveAction,
                                style: ts(10, c: C.red, w: FontWeight.w600),
                              ),
                            ),
                          ),
                          if (!group.isOwner(st.myCall)) SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => _showEditGroupDialog(st, group),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: C.blueBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                S.of(context).manage,
                                style: ts(10, c: C.blue, w: FontWeight.w600),
                              ),
                            ),
                          ),
                          SizedBox(width: 6),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                  TrackerPage(group: group),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: C.cyanBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.gps_fixed_rounded,
                                    size: 12, color: C.cyan),
                                  SizedBox(width: 3),
                                  Text(
                                    S.of(context).groupTracking,
                                    style: ts(10, c: C.cyan, w: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
                : Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() {
                          _selectedGroupId = null;
                          _showList = true;
                        }),
                      child: Icon(Icons.arrow_back_rounded, color: C.grey),
                    ),
                    SizedBox(width: 10),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: C.orangeBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.group_rounded, color: C.orange, size: 18),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showGroupMembersSheet(st, group),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(group.name, style: ts(13, w: FontWeight.w700)),
                            SizedBox(height: 1),
                            Text(
                              S.of(context).groupCallsignLine(group.groupCall),
                              style: ts(10, c: C.orange, w: FontWeight.w600),
                            ),
                            SizedBox(height: 1),
                            Text(
                              S
                              .of(context)
                              .memberCountTap(group.confirmedMembers.length),
                              style: ts(10, c: C.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                    _transBtn(
                      onTap: () => _openTransSheet(
                        title: group.name,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (group.isOwner(st.myCall))
                    GestureDetector(
                      onTap: () => _showInviteMemberDialog(st, group),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: C.greenBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.person_add_rounded,
                              size: 12,
                              color: C.green,
                            ),
                            SizedBox(width: 3),
                            Text(
                              S.of(context).invite,
                              style: ts(10, c: C.green, w: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 6),
                    if (!group.isOwner(st.myCall))
                    GestureDetector(
                      onTap: () => _showLeaveGroupConfirm(st, group),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: C.redBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          S.of(context).leaveAction,
                          style: ts(10, c: C.red, w: FontWeight.w600),
                        ),
                      ),
                    ),
                    if (!group.isOwner(st.myCall)) SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => _showEditGroupDialog(st, group),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: C.blueBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          S.of(context).manage,
                          style: ts(10, c: C.blue, w: FontWeight.w600),
                        ),
                      ),
                    ),
                    SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            TrackerPage(group: group),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: C.cyanBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.gps_fixed_rounded,
                              size: 12, color: C.cyan),
                            SizedBox(width: 3),
                            Text(
                              S.of(context).groupTracking,
                              style: ts(10, c: C.cyan, w: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
            ),
            Expanded(
              child: msgs.isEmpty
                  ? Center(
                      child: Text(
                        S.of(context).noGroupMessages,
                        style: ts(13, c: C.grey),
                      ),
                    )
                  : Builder(builder: (context) {
                      final rows = buildChatRows<(AprsMsg, String)>(
                        msgs,
                        (e) => e.$1.time,
                      );
                      return ListView.builder(
                        controller: _scrollGroup,
                        reverse: true,
                        padding: const EdgeInsets.all(14),
                        itemCount: rows.length,
                        itemBuilder: (_, i) {
                          final row = rows[i];
                          if (row.isDivider) {
                            return ChatDateDivider.build(context, row.divider!);
                          }
                          final (msg, sender) = row.item!;
                          return _bubble(
                            msg,
                            groupSender: sender,
                            onSenderTap: sender == S.of(context).meLabel
                                ? null
                                : () => _openStation(st, sender),
                          );
                        },
                      );
                    }),
            ),
            _inputBar(st),
          ],
        ),
      );
    }
    if (_selected.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _selectedGroupId == null && _selected.isNotEmpty) {
          _vm.markConversationRead(_selected);
        }
      });
    }
    return _selected.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.forum_outlined, size: 52, color: C.greyLight),
                SizedBox(height: 12),
                Text(
                  S.of(context).selectConversation,
                  style: ts(13, c: C.grey),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    S.of(context).chatEmptyHint,
                    textAlign: TextAlign.center,
                    style: ts(10.5, c: C.greyLight, h: 1.4),
                  ),
                ),
              ],
            ),
          )
        : SoftCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: C.border)),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => _showList = true),
                        child: Icon(Icons.arrow_back_rounded, color: C.grey),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _openStation(st, _selected),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: C.blueBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    _selected.length >= 2
                                        ? _selected.substring(
                                            _selected.length - 2,
                                          )
                                        : _selected,
                                    style: ts(10, c: C.blue, w: FontWeight.w700),
                                  ),
                                ),
                              ),
                              SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  _selected,
                                  style: ts(16, w: FontWeight.w700),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      _transBtn(
                        onTap: () => _openTransSheet(title: _selected),
                      ),
                      const SizedBox(width: 10),
                      Tooltip(
                        message: _isFav(st, _selected)
                            ? S.of(context).unfavorite
                            : S.of(context).favorite,
                        child: GestureDetector(
                          onTap: () => _vm.toggleFavorite(_selected),
                          child: Icon(
                            _isFav(st, _selected)
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 22,
                            color:
                                _isFav(st, _selected) ? C.orange : C.grey,
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      if (!_compactPane)
                        Text(
                          _partnerGrid(st, _selected),
                          style: mono(10, c: C.grey),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: Builder(builder: (context) {
                    final rows = buildChatRows<AprsMsg>(
                      _chatWith(st, _selected),
                      (m) => m.time,
                    );
                    return ListView.builder(
                      controller: _scrollChat,
                      reverse: true,
                      padding: const EdgeInsets.all(14),
                      itemCount: rows.length,
                      itemBuilder: (_, i) {
                        final row = rows[i];
                        if (row.isDivider) {
                          return ChatDateDivider.build(context, row.divider!);
                        }
                        return _bubble(row.item!);
                      },
                    );
                  }),
                ),
                _inputBar(st),
              ],
            ),
          );
  }

  Widget _locationBubble(AprsMsg m) {
    final mine = m.sent;
    final s = S.of(context);
    final call = m.stationCall;
    final isStation = call != null && call.isNotEmpty;
    final tint = isStation ? C.green : C.blue;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onTap: () {
          if (isStation) {
            _openStation(_vm.state, call!);
          } else {
            _showPointSheet(m.lat!, m.lng!, m.text);
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          constraints: const BoxConstraints(maxWidth: 240),
          decoration: BoxDecoration(
            color: mine ? C.blueBg : C.bgSoft,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(mine ? 14 : 4),
              bottomRight: Radius.circular(mine ? 4 : 14),
            ),
            border: Border.all(color: tint.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 52,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(15),
                    bottomLeft: Radius.circular(mine ? 13 : 3),
                  ),
                ),
                child: Icon(
                  isStation
                      ? Icons.radio_rounded
                      : Icons.location_on_rounded,
                  size: 22,
                  color: tint,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(isStation ? call! : s.msgLocation,
                        style: ts(12, w: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      fmtLatLng(m.lat!, m.lng!, _vm.state.coordFmt),
                      style: mono(10, c: C.slate),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isStation
                              ? Icons.badge_outlined
                              : Icons.map_rounded,
                          size: 11,
                          color: tint,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          isStation
                              ? s.stationTapToView
                              : s.locationTapToView,
                          style: ts(9, c: tint, w: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bubble(AprsMsg m, {String? groupSender, VoidCallback? onSenderTap}) {
    final id = identityHashCode(m);
    Widget body = _bubbleBody(m,
        groupSender: groupSender, onSenderTap: onSenderTap);
    if (_vm.msgResendCounting(m)) {
      body = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _cancelResend(m),
        child: body,
      );
    } else if (_vm.msgResendGaveUp(m) ||
        _vm.msgResendCancelled(m)) {
      body = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _retrySend(m),
        child: body,
      );
    }
    return _BubbleAppear(
      key: ValueKey<int>(id),
      play: _shownBubbles.add(id),
      child: body,
    );
  }

  void _cancelResend(AprsMsg m) {
    _vm.cancelMsgResend(m);
  }

  void _retrySend(AprsMsg m) {
    if (_vm.resendMessage(m)) return;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(S.of(context).msgResendNoLink),
      behavior: SnackBarBehavior.floating,
    ));
  }

  Widget _qsyCard(AprsMsg m) {
    final q = QsyRequest.parse(m.text);
    if (q == null) return const SizedBox.shrink();
    final mine = m.sent;
    final s = S.of(context);
    final st = _vm.state;
    final applied = st.onAirOn && st.onAirFreq == q.freq;
    final hint = switch (q.suffix) {
      '!' => s.qsyNow,
      '?' => s.qsyAuto,
      _ => s.qsyManual,
    };
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: C.green.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: C.green.withValues(alpha: 0.40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.radio_rounded, size: 15, color: C.green),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${mine ? s.onAirQso : s.qsyRequest} · ${q.freq} MHz',
                style: ts(12, c: C.green, w: FontWeight.w700),
              ),
            ),
          ]),
          const SizedBox(height: 3),
          Text(hint, style: ts(10.5, c: C.slate, h: 1.35)),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: applied ? null : () => _applyQsy(q, m),
              style: FilledButton.styleFrom(
                backgroundColor: C.green,
                disabledBackgroundColor: C.green.withValues(alpha: 0.25),
                disabledForegroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: const Size(0, 0),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                applied ? s.qsySetDone : s.qsySetMine,
                style: ts(11.5, w: FontWeight.w700, c: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _applyQsy(QsyRequest q, AprsMsg m) {
    final st = _vm.state;
    var mode = 'FM';
    var tone = '';
    var offset = '';
    for (final stn in st.stations) {
      if (stn.call.toUpperCase() != m.from.toUpperCase()) continue;
      final info = OnAirInfo.decode(stn.comment);
      if (info != null && info.freq == q.freq) {
        mode = info.mode;
        tone = info.tone;
        offset = info.offset;
      }
      break;
    }
    final ok = _vm.applyQsy(q.freq, mode: mode, tone: tone, offset: offset);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? S.of(context).qsySetDone : S.of(context).onAirFreqBad),
        behavior: SnackBarBehavior.floating,
      ),
    );
    if (ok) setState(() {});
  }

  Widget _bubbleBody(
    AprsMsg m, {
    String? groupSender,
    VoidCallback? onSenderTap,
  }) {
    final mine = m.sent;
    if (m.type == 'location' && m.lat != null && m.lng != null) {
      return _locationBubble(m);
    }
    if (m.system) {
      if (m.type == 'strategy') {
        return Center(
          child: GestureDetector(
            onTap: () => _vm.openStrategyMap(m.to),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: C.blue.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: C.blue.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.map_rounded, size: 13, color: C.blue),
                  const SizedBox(width: 5),
                  Text(
                    localizedSystemMessage(context, m.text),
                    style: ts(10, c: C.blue, w: FontWeight.w600),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '· ${S.of(context).strategySeeInMap}',
                    style: ts(9, c: C.blue.withValues(alpha: 0.75)),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: C.greyLight.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            localizedSystemMessage(context, m.text),
            style: ts(10, c: C.grey, w: FontWeight.w500),
          ),
        ),
      );
    }
    _maybeAutoTranslate(m);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () => showMessageActions(
          context: context,
          m: m,
          pref: _pref,
          st: _trans,
          convKey: _convKey,
          onChanged: () {
            if (mounted) setState(() {});
          },
          onOpenSettings: _openTranslateSettings,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: BoxConstraints(
            maxWidth: (_availW > 0
                    ? _availW
                    : MediaQuery.of(context).size.width) *
                0.55,
          ),
          decoration: BoxDecoration(
            color: mine ? C.blueBg : C.bgSoft,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(mine ? 14 : 4),
              bottomRight: Radius.circular(mine ? 4 : 14),
            ),
            border: Border.all(
              color: mine ? C.blue.withValues(alpha: 0.15) : C.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!mine && groupSender != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: GestureDetector(
                    onTap: onSenderTap,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          groupSender,
                          style: ts(
                            10,
                            c: _memberColor(groupSender),
                            w: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.open_in_new_rounded,
                          size: 10,
                          color: C.greyLight,
                        ),
                      ],
                    ),
                  ),
                ),
              _urlRichText(m.text, ts(13)),
              _qsyCard(m),
              sentAsBlock(context: context, m: m),
              translationBlock(
                context: context,
                m: m,
                st: _trans,
                pref: _pref,
              ),
              SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${m.time.hour.toString().padLeft(2, '0')}:${m.time.minute.toString().padLeft(2, '0')}',
                    style: ts(9, c: C.grey),
                  ),
                  if (mine && m.groupId == null) ...[
                    SizedBox(width: 4),
                    Icon(
                      switch ((m.acked, m.k10Tx)) {
                        (true, _) => Icons.done_all_rounded,
                        (false, K10MessageTx.queued) => Icons.schedule_rounded,
                        (false, K10MessageTx.unconfirmed) => Icons.error_outline_rounded,
                        _ => Icons.done_rounded,
                      },
                      size: 12,
                      color: m.acked ? C.blue : C.greyLight,
                    ),
                  ],
                ],
              ),
              if (mine && m.groupId == null) _resendLine(m),
              if (!mine &&
                  m.groupId == null &&
                  m.to.isNotEmpty &&
                  m.to.toUpperCase() !=
                      _vm.state.myFullCall.toUpperCase())
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.alternate_email_rounded,
                          size: 10, color: C.orange),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          S.of(context).msgOtherSsid(m.to.toUpperCase()),
                          style: ts(9, c: C.orange, h: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resendLine(AprsMsg m) {
    final st = _vm.state;
    final s = S.of(context);
    final task = _vm.msgResendOf(m.id);
    String? text;
    var c = C.grey;
    if (m.k10Tx != null) {
      text = k10MessageStatus(s, m);
      c = m.acked ? C.green : C.orange;
    } else if (m.acked) {
      if (m.tries > 0) {
        text = s.msgResendOk('${m.tries}');
        c = C.green;
      }
    } else if (task != null) {
      final left = _vm.msgResendInSec(m.id) ?? 0;
      text = s.msgResendWaiting('$left', '${m.tries}', '${st.msgResendTimes}');
      c = C.orange;
    } else if (_vm.msgResendCancelled(m)) {
      text = '${s.msgResendStopped} · ${s.msgResendTapRetry}';
      c = C.grey;
    } else if (m.tries > 0) {
      text = '${s.msgResendFailed('${m.tries}')} · ${s.msgResendTapRetry}';
      c = C.orange;
    }
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.autorenew_rounded, size: 10, color: c),
          const SizedBox(width: 3),
          Flexible(child: Text(text, style: ts(9, c: c, h: 1.3))),
        ],
      ),
    );
  }

  static final _memberColors = [
    C.blue,
    C.green,
    C.orange,
    C.purple,
    Color(0xFF0D9488),
    Color(0xFFDB2777),
    Color(0xFFB45309),
  ];

  Color _memberColor(String call) {
    final h = call.codeUnits.fold<int>(0, (acc, u) => (acc + u) * 31);
    return _memberColors[h.abs() % _memberColors.length];
  }

  Widget _urlRichText(String text, TextStyle baseStyle) {
    final urlRe = RegExp(
      r'(https?://[^\s<>"{}|\\^`\[\]]+|www\.[^\s<>"{}|\\^`\[\]]+)',
      caseSensitive: false,
    );
    final callRe = RegExp(
      r'(?:\d[A-Za-z]{1,2}|[A-Za-z]{1,2}\d{1,2})[A-Za-z]{1,3}(?:-\d{1,2})?',
    );
    final alnumRe = RegExp(r'[A-Za-z0-9-]');

    final hits = <(int start, int end, String text, bool isUrl)>[];
    for (final m in urlRe.allMatches(text)) {
      hits.add((m.start, m.end, m.group(0)!, true));
    }
    bool boundaryOk(int s, int e) {
      bool bad(int i) {
        if (i < 0 || i >= text.length) return false;
        return alnumRe.hasMatch(text[i]);
      }

      return !bad(s - 1) && !bad(e);
    }

    final known = _vm.state.stations
        .map((s) => s.call.toUpperCase())
        .toSet();

    for (final m in callRe.allMatches(text)) {
      if (!boundaryOk(m.start, m.end)) continue;
      final up = m.group(0)!.toUpperCase();
      if (!_vm.isValidCallsign(up)) continue;
      if (hits.any((h) => h.$4 && m.start < h.$2 && m.end > h.$1)) {
        continue;
      }
      hits.add((m.start, m.end, m.group(0)!, false));
    }
    final knownSpans = <int>{};
    for (final h in hits) {
      if (!h.$4 && known.contains(h.$3.toUpperCase())) knownSpans.add(h.$1);
    }
    hits.sort((a, b) => a.$1.compareTo(b.$1));

    final spans = <TextSpan>[];
    int lastEnd = 0;
    for (final h in hits) {
      if (h.$1 < lastEnd) continue;
      if (h.$1 > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, h.$1)));
      }
      if (h.$4) {
        final url = h.$3;
        final fullUrl = url.startsWith('http') ? url : 'https://$url';
        spans.add(
          TextSpan(
            text: url,
            style: TextStyle(
              color: C.blue,
              decoration: TextDecoration.underline,
              decorationColor: C.blue,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => launchUrl(
                Uri.parse(fullUrl),
                mode: LaunchMode.externalApplication,
              ),
          ),
        );
      } else {
        final call = h.$3.toUpperCase();
        final isKnown = knownSpans.contains(h.$1);
        spans.add(
          TextSpan(
            text: h.$3,
            style: TextStyle(
              color: C.green,
              decoration: TextDecoration.underline,
              decorationStyle: isKnown
                  ? TextDecorationStyle.solid
                  : TextDecorationStyle.dotted,
              decorationColor: C.green,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => _openStation(_vm.state, call),
          ),
        );
      }
      lastEnd = h.$2;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }
    if (spans.isEmpty) spans.add(TextSpan(text: text));
    return RichText(
      text: TextSpan(children: spans, style: baseStyle),
    );
  }

  Future<void> _confirmDeleteConversation(
    MessagesState st,
    String call,
    ({String id, String name})? group,
  ) async {
    final s = S.of(context);
    final isGroup = group != null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteConversation, style: T.h2),
        content: Text(
          isGroup
              ? s.clearGroupChatConfirm(group.name)
              : s.deleteConversationConfirm(call),
          style: ts(13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel, style: ts(13, c: C.slate)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.delete, style: ts(13)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    if (isGroup) {
      _vm.clearGroupConversation(group.id);
    } else {
      _vm.deleteConversation(call);
    }

    if (!mounted) return;
    if (!isGroup && _selected == call && _selectedGroupId == null) {
      setState(() => _showList = true);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.chatCleared),
        backgroundColor: C.blue,
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _showAddConversationDialog(MessagesState st) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final q = ctrl.text.trim().toUpperCase();
          final suggestions = q.isEmpty
              ? <Station>[]
              : _vm.state.stations
                    .where(
                      (s) =>
                          s.call.toUpperCase().contains(q) &&
                          s.call != _vm.state.myFullCall,
                    )
                    .take(8)
                    .toList();
          return AlertDialog(
            backgroundColor: C.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              S.of(context).newConversation,
              style: ts(16, w: FontWeight.w700),
            ),
            content: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    S.of(context).newConversationDesc,
                    style: ts(12, c: C.grey),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: ctrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.characters,
                    style: ts(13),
                    onChanged: (_) => setDialogState(() {}),
                    onSubmitted: (_) => _startConversation(st, ctrl.text),
                    decoration: InputDecoration(
                      hintText: S.of(context).callsignExample,
                      hintStyle: ts(13, c: C.greyLight),
                      filled: true,
                      fillColor: C.bgSoft,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        _pickFavoriteAndStart(st);
                      },
                      icon: Icon(Icons.star_rounded,
                          size: 16, color: C.orange),
                      label: Text(
                        S.of(context).startFromFavorites,
                        style: ts(12, w: FontWeight.w600),
                      ),
                    ),
                  ),
                  if (suggestions.isNotEmpty) ...[
                    SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: C.bgSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: suggestions.map((s) {
                          return GestureDetector(
                            onTap: () {
                              ctrl.text = s.call;
                              setDialogState(() {});
                              _startConversation(st, s.call);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: C.border,
                                    width: 0.3,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.radio_button_checked_rounded,
                                    size: 14,
                                    color: C.blue,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    s.call,
                                    style: ts(13, w: FontWeight.w600),
                                  ),
                                  Spacer(),
                                  Text(localizedAprsSymbolName(context, s.symbol),
                                      style: ts(10, c: C.grey)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
              ),
              FilledButton(
                onPressed: () => _startConversation(st, ctrl.text),
                style: FilledButton.styleFrom(
                  backgroundColor: C.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  S.of(context).start,
                  style: ts(13, c: Colors.white, w: FontWeight.w700),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pickFavoriteAndStart(MessagesState st) async {
    final favs = _vm.state.stations.where((s) => s.favorite).toList()
      ..sort((a, b) => a.call.compareTo(b.call));
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: C.pageFill,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: C.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Text(S.of(context).favoriteStations,
                style: ts(14, w: FontWeight.w700)),
            const SizedBox(height: 6),
            if (favs.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 22),
                child: Text(
                  S.of(context).addOrFavoriteContact,
                  textAlign: TextAlign.center,
                  style: ts(12, c: C.grey, h: 1.6),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: favs.length,
                  itemBuilder: (_, i) {
                    final f = favs[i];
                    return ListTile(
                      dense: true,
                      leading: Icon(Icons.star_rounded,
                          size: 18, color: C.orange),
                      title: Text(f.call, style: ts(13, w: FontWeight.w600)),
                      onTap: () => Navigator.of(ctx).pop(f.call),
                    );
                  },
                ),
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      _startConversation(st, picked, closeDialog: false);
    }
  }

  void _startConversation(MessagesState st, String callRaw,
      {bool closeDialog = true}) {
    final call = callRaw.trim().toUpperCase();
    if (call.isEmpty || call == _vm.state.myFullCall.toUpperCase()) return;
    _vm.addManualStation(call);
    if (closeDialog && mounted) Navigator.pop(context);
    setState(() {
      _selectedGroupId = null;
      _selected = call;
      _showList = false;
    });
  }

  void _showBroadcastDialog(MessagesState st) {
    final selected = <String>{};
    final searchCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    bool onlyOnline = true;
    int step = 1;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          var list = _vm.state.stations
              .where((s) => s.call != _vm.state.myFullCall)
              .toList();
          if (onlyOnline) {
            list = list.where((s) => s.status != St.offline).toList();
          }
          final q = searchCtrl.text.trim().toUpperCase();
          if (q.isNotEmpty) {
            list = list.where((s) => s.call.toUpperCase().contains(q)).toList();
          }
          list.sort((a, b) {
            if (a.status == St.online && b.status != St.online) return -1;
            if (a.status != St.online && b.status == St.online) return 1;
            return a.call.compareTo(b.call);
          });
          return AlertDialog(
            backgroundColor: C.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.campaign_rounded, size: 18, color: C.purple),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    S.of(context).broadcastMessage,
                    style: ts(16, w: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: C.purple.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$step/2',
                    style: ts(11, c: C.purple, w: FontWeight.w700),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: MediaQuery.of(context).size.height * 0.55,
              child: Column(
                children: [
                  Row(
                    children: [
                      _stepDot(1, step, S.of(context).stepRecipients),
                      Expanded(
                        child: Container(
                          height: 2,
                          color: step >= 2 ? C.purple : C.greyLight,
                        ),
                      ),
                      _stepDot(2, step, S.of(context).stepContent),
                    ],
                  ),
                  SizedBox(height: 12),
                  if (step == 1) ...[
                    TextField(
                      controller: searchCtrl,
                      onChanged: (_) => setDialogState(() {}),
                      style: ts(13),
                      decoration: InputDecoration(
                        hintText: S.of(context).searchCallsign,
                        hintStyle: ts(12, c: C.greyLight),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: C.grey,
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: C.bgSoft,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    SizedBox(height: 6),
                    Row(
                      children: [
                        _pickerActionBtn(
                          S.of(context).selectAllOnline,
                          Icons.check_circle_outline_rounded,
                          () {
                            setDialogState(() {
                              for (final s in list) {
                                if (s.status != St.offline)
                                  selected.add(s.call);
                              }
                            });
                          },
                        ),
                        SizedBox(width: 6),
                        _pickerActionBtn(
                          S.of(context).clearSelection,
                          Icons.cancel_outlined,
                          () {
                            setDialogState(() => selected.clear());
                          },
                        ),
                        Spacer(),
                        GestureDetector(
                          onTap: () =>
                              setDialogState(() => onlyOnline = !onlyOnline),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: onlyOnline
                                  ? C.purple.withValues(alpha: 0.12)
                                  : C.bgSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  onlyOnline
                                      ? Icons.filter_list_rounded
                                      : Icons.filter_list_off_rounded,
                                  size: 14,
                                  color: onlyOnline ? C.purple : C.grey,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  onlyOnline
                                      ? S.of(context).onlineOnly
                                      : S.of(context).all,
                                  style: ts(
                                    10,
                                    c: onlyOnline ? C.purple : C.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: C.purple.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        selected.isEmpty
                            ? S.of(context).noRecipients
                            : S.of(context).selectedRecipients(selected.length),
                        style: ts(
                          11,
                          c: selected.isEmpty ? C.grey : C.purple,
                          w: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: 6),
                    Expanded(
                      child: list.isEmpty
                          ? Center(
                              child: Text(
                                S.of(context).noStations,
                                style: ts(12, c: C.grey),
                              ),
                            )
                          : ListView.builder(
                              itemCount: list.length,
                              itemBuilder: (_, i) {
                                final s = list[i];
                                final sel = selected.contains(s.call);
                                return GestureDetector(
                                  onTap: () => setDialogState(() {
                                    if (sel)
                                      selected.remove(s.call);
                                    else
                                      selected.add(s.call);
                                  }),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 7,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          sel
                                              ? Icons.check_circle_rounded
                                              : Icons
                                                    .radio_button_unchecked_rounded,
                                          size: 20,
                                          color: sel ? C.purple : C.greyLight,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          s.call,
                                          style: ts(13, w: FontWeight.w600),
                                        ),
                                        Spacer(),
                                        Text(
                                          localizedAprsSymbolName(
                                            context, s.symbol),
                                          style: ts(10, c: C.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                  if (step == 2) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: C.purple.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        S
                            .of(context)
                            .sendRecipientsList(
                              selected.length,
                              selected.join(', '),
                            ),
                        style: ts(11, c: C.purple, w: FontWeight.w600),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: 12),
                    TextField(
                      controller: msgCtrl,
                      style: ts(13),
                      autofocus: true,
                      maxLines: 5,
                      onChanged: (_) => setDialogState(() {}),
                      decoration: InputDecoration(
                        hintText: S.of(context).broadcastContentHint,
                        hintStyle: ts(12, c: C.greyLight),
                        filled: true,
                        fillColor: C.bgSoft,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      S.of(context).broadcastHint,
                      style: ts(10, c: C.greyLight),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  if (step == 1) {
                    Navigator.pop(context);
                  } else {
                    setDialogState(() => step = 1);
                  }
                },
                child: Text(
                  step == 1 ? S.of(context).cancel : S.of(context).previous,
                  style: ts(13, c: C.grey),
                ),
              ),
              if (step == 1)
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: C.purple,
                    disabledBackgroundColor: C.greyLight,
                  ),
                  onPressed: selected.isEmpty
                      ? null
                      : () => setDialogState(() => step = 2),
                  child: Text(
                    S.of(context).next,
                    style: ts(13, c: Colors.white, w: FontWeight.w700),
                  ),
                )
              else
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: C.purple,
                    disabledBackgroundColor: C.greyLight,
                  ),
                  onPressed: msgCtrl.text.trim().isEmpty
                      ? null
                      : () {
                          final text = msgCtrl.text.trim();
                          for (final call in selected) {
                            _vm.sendMessage(call, text);
                          }
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                S.of(context).broadcastSent(selected.length),
                              ),
                              backgroundColor: C.purple,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                  child: Text(
                    S.of(context).send,
                    style: ts(13, c: Colors.white, w: FontWeight.w700),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _stepDot(int n, int current, String label) {
    final active = n <= current;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: active ? C.purple : C.greyLight,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$n',
              style: ts(10, c: Colors.white, w: FontWeight.w700),
            ),
          ),
        ),
        SizedBox(width: 4),
        Text(label, style: ts(10, c: active ? C.purple : C.grey)),
      ],
    );
  }

  void _showCreateGroupDialog(MessagesState st) {
    final nameCtrl = TextEditingController();
    final selected = <String>{};
    bool onlyOnline = true;
    final searchCtrl = TextEditingController();
    int step = 1;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          var list = _vm.state.stations
              .where((s) => s.call != _vm.state.myFullCall)
              .toList();
          if (onlyOnline)
            list = list.where((s) => s.status != St.offline).toList();
          final q = searchCtrl.text.trim().toUpperCase();
          if (q.isNotEmpty)
            list = list.where((s) => s.call.toUpperCase().contains(q)).toList();
          list.sort((a, b) {
            if (a.status == St.online && b.status != St.online) return -1;
            if (a.status != St.online && b.status == St.online) return 1;
            return a.call.compareTo(b.call);
          });
          return AlertDialog(
            backgroundColor: C.white,
            title: Row(
              children: [
                Icon(Icons.group_add_rounded, size: 18, color: C.orange),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    S.of(context).newGroup,
                    style: ts(16, w: FontWeight.w700),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: C.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$step/2',
                    style: ts(11, c: C.orange, w: FontWeight.w700),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: MediaQuery.of(context).size.height * 0.5,
              child: Column(
                children: [
                  Row(
                    children: [
                      _stepDot(1, step, S.of(context).stepName),
                      Expanded(
                        child: Container(
                          height: 2,
                          color: step >= 2 ? C.orange : C.greyLight,
                        ),
                      ),
                      _stepDot(2, step, S.of(context).stepMembers),
                    ],
                  ),
                  SizedBox(height: 14),
                  if (step == 1) ...[
                    TextField(
                      controller: nameCtrl,
                      autofocus: true,
                      style: ts(13),
                      onChanged: (_) => setDialogState(() {}),
                      onSubmitted: (_) {
                        if (nameCtrl.text.trim().isNotEmpty) {
                          setDialogState(() => step = 2);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: S.of(context).groupNameHint,
                        hintStyle: ts(13, c: C.greyLight),
                        prefixIcon: Icon(
                          Icons.group_rounded,
                          size: 18,
                          color: C.orange,
                        ),
                        filled: true,
                        fillColor: C.bgSoft,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: C.orangeBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 15,
                            color: C.orange,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              S.of(context).groupChatExplain,
                              style: ts(
                                11,
                                c: C.orange,
                                w: FontWeight.w500,
                                h: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_vm.state.usingRf) ...[
                      SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: C.blueBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.cell_tower_rounded,
                              size: 15,
                              color: C.blue,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                S.of(context).groupRfNotice,
                                style: ts(
                                  11,
                                  c: C.blue,
                                  w: FontWeight.w500,
                                  h: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    Spacer(),
                  ],
                  if (step == 2) ...[
                    TextField(
                      controller: searchCtrl,
                      onChanged: (_) => setDialogState(() {}),
                      style: ts(13),
                      decoration: InputDecoration(
                        hintText: S.of(context).searchCallsign,
                        hintStyle: ts(12, c: C.greyLight),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: C.grey,
                        ),
                        isDense: true,
                        filled: true,
                        fillColor: C.bgSoft,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        _pickerActionBtn(
                          S.of(context).selectAllOnline,
                          Icons.check_circle_outline_rounded,
                          () {
                            setDialogState(() {
                              for (final s in list) {
                                if (s.status != St.offline)
                                  selected.add(s.call);
                              }
                            });
                          },
                        ),
                        SizedBox(width: 6),
                        _pickerActionBtn(
                          S.of(context).clearSelection,
                          Icons.cancel_outlined,
                          () {
                            setDialogState(() => selected.clear());
                          },
                        ),
                        Spacer(),
                        GestureDetector(
                          onTap: () =>
                              setDialogState(() => onlyOnline = !onlyOnline),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: onlyOnline ? C.blueBg : C.bgSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  onlyOnline
                                      ? Icons.filter_list_rounded
                                      : Icons.filter_list_off_rounded,
                                  size: 14,
                                  color: onlyOnline ? C.blue : C.grey,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  onlyOnline
                                      ? S.of(context).onlineOnly
                                      : S.of(context).all,
                                  style: ts(
                                    10,
                                    c: onlyOnline ? C.blue : C.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: C.orange.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        selected.isEmpty
                            ? S.of(context).noMembersSelected
                            : S.of(context).selectedRecipients(selected.length),
                        style: ts(
                          11,
                          c: selected.isEmpty ? C.grey : C.orange,
                          w: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Expanded(
                      child: list.isEmpty
                          ? Center(
                              child: Text(
                                S.of(context).noStations,
                                style: ts(13, c: C.grey),
                              ),
                            )
                          : ListView.builder(
                              itemCount: list.length,
                              itemBuilder: (_, i) {
                                final s = list[i];
                                final sel = selected.contains(s.call);
                                return GestureDetector(
                                  onTap: () => setDialogState(() {
                                    if (sel)
                                      selected.remove(s.call);
                                    else
                                      selected.add(s.call);
                                  }),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          sel
                                              ? Icons.check_circle_rounded
                                              : Icons
                                                    .radio_button_unchecked_rounded,
                                          size: 20,
                                          color: sel ? C.orange : C.greyLight,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          s.call,
                                          style: ts(13, w: FontWeight.w600),
                                        ),
                                        Spacer(),
                                        Text(
                                          localizedAprsSymbolName(
                                            context, s.symbol),
                                          style: ts(10, c: C.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  if (step == 1) {
                    Navigator.pop(ctx);
                  } else {
                    setDialogState(() => step = 1);
                  }
                },
                child: Text(
                  step == 1 ? S.of(context).cancel : S.of(context).previous,
                  style: ts(13, c: C.grey),
                ),
              ),
              if (step == 1)
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: C.orange,
                    disabledBackgroundColor: C.greyLight,
                  ),
                  onPressed: nameCtrl.text.trim().isEmpty
                      ? null
                      : () {
                          final err = GroupProto.validateName(nameCtrl.text);
                          if (err != null) {
                            final l = S.of(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(err == 'too-long'
                                    ? l.grpNameTooLong(GroupProto.maxGroupNameLen)
                                    : l.grpNameInvalid),
                                backgroundColor: C.red,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          setDialogState(() => step = 2);
                        },
                  child: Text(
                    S.of(context).next,
                    style: ts(13, c: Colors.white, w: FontWeight.w700),
                  ),
                )
              else
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: C.orange,
                    disabledBackgroundColor: C.greyLight,
                  ),
                  onPressed: selected.isEmpty
                      ? null
                      : () async {
                          final ok = await _confirmAction(
                            S.of(context).invite,
                            S.of(context).confirmCreateGroup(selected.length),
                          );
                          if (!ok || !mounted) return;
                          final g = _vm.createGroup(
                            nameCtrl.text.trim(),
                            selected,
                          );
                          for (final m in selected) {
                            _vm.sendInvite(g.groupCall, m, g.name);
                          }
                          final inviteCount = selected.length;
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  S.of(context).grpInviteSent(inviteCount)),
                              backgroundColor: C.green,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          setState(() {
                            _selectedGroupId = g.id;
                            _selected = '';
                            _showList = false;
                          });
                        },
                  child: Text(
                    S.of(context).create,
                    style: ts(13, c: Colors.white, w: FontWeight.w700),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showEditGroupDialog(MessagesState st, ChatGroup group) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        expand: false,
        builder: (ctx, scrollCtrl) => StatefulBuilder(
          builder: (ctx, setSheetState) {
            final allMembers = <String>{...group.allMemberCalls};
            allMembers.removeWhere(
              (m) => m.toUpperCase() == _vm.state.myFullCall.toUpperCase(),
            );

            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: C.greyLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: C.orangeBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.group_rounded,
                              color: C.orange,
                              size: 22,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group.name,
                                  style: ts(16, w: FontWeight.w700),
                                ),
                                Text(
                                  S
                                      .of(context)
                                      .groupCallsignLine(group.groupCall),
                                  style: ts(
                                    12,
                                    c: C.orange,
                                    w: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(ctx);
                              _showDeleteGroupConfirm(st, group);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: C.redBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.delete_outline_rounded,
                                color: C.red,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                    ],
                  ),
                ),
                Divider(height: 1),
                Expanded(
                  child: allMembers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.group_off_rounded,
                                size: 48,
                                color: C.greyLight,
                              ),
                              SizedBox(height: 8),
                              Text(
                                S.of(context).noMembers,
                                style: ts(13, c: C.grey),
                              ),
                              SizedBox(height: 4),
                              Text(
                                S.of(context).inviteMembersHint,
                                style: ts(11, c: C.greyLight),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: scrollCtrl,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: allMembers.length,
                          itemBuilder: (_, i) {
                            final call = allMembers.elementAt(i);
                            final status =
                                group.memberStatus[call.toUpperCase()];
                            final isOnline = _vm.state.stations.any(
                              (s) =>
                                  s.call.toUpperCase() == call.toUpperCase() &&
                                  s.status == St.online,
                            );

                            String statusText;
                            Color statusColor;
                            final isOnlineStation = _vm.state.stations.any(
                              (s) =>
                                  s.call.toUpperCase() == call.toUpperCase() &&
                                  s.status != St.offline,
                            );
                            if (status == GroupMemberStatus.joined) {
                              statusText = isOnlineStation
                                  ? S.of(context).online
                                  : S.of(context).memberJoined;
                              statusColor = isOnlineStation ? C.green : C.blue;
                            } else if (status == GroupMemberStatus.pending) {
                              statusText = S.of(context).memberPending;
                              statusColor = C.yellow;
                            } else if (status == GroupMemberStatus.declined) {
                              statusText = S.of(context).memberDeclined;
                              statusColor = C.red;
                            } else if (status == GroupMemberStatus.left) {
                              statusText = S.of(context).memberLeft;
                              statusColor = C.grey;
                            } else if (status == GroupMemberStatus.timeout) {
                              statusText = S.of(context).memberTimeout;
                              statusColor = C.grey;
                            } else {
                              statusText = isOnlineStation
                                  ? S.of(context).online
                                  : S.of(context).offline;
                              statusColor = isOnlineStation ? C.green : C.grey;
                            }

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          call,
                                          style: ts(13, w: FontWeight.w600),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          statusText,
                                          style: ts(11, c: statusColor),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setSheetState(() {
                                        group.memberStatus.remove(
                                          call.toUpperCase(),
                                        );
                                        group.activeMembers.remove(
                                          call.toUpperCase(),
                                        );
                                      });
                                      _vm.saveGroupNow();
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: C.redBg,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        S.of(context).remove,
                                        style: ts(
                                          11,
                                          c: C.red,
                                          w: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                Divider(height: 1),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(ctx);
                              _showInviteMemberDialog(st, group);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: C.orangeBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person_add_rounded,
                                    size: 16,
                                    color: C.orange,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    S.of(context).inviteMembers,
                                    style: ts(
                                      13,
                                      c: C.orange,
                                      w: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showDeleteGroupConfirm(MessagesState st, ChatGroup group) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        title: Text(
          S.of(context).deleteGroup,
          style: ts(16, w: FontWeight.w700),
        ),
        content: Text(
          S.of(context).deleteGroupConfirm(group.name),
          style: ts(13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red),
            onPressed: () {
              _vm.deleteGroup(group.id);
              Navigator.pop(ctx);
              setState(() {
                _selectedGroupId = null;
                _showList = true;
              });
            },
            child: Text(
              S.of(context).delete,
              style: ts(13, c: Colors.white, w: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _showGroupMembersSheet(MessagesState st, ChatGroup group) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final allMembers = <String>{...group.allMemberCalls};
          final members =
              allMembers
                  .where(
                    (m) => m.toUpperCase() != _vm.state.myFullCall.toUpperCase(),
                  )
                  .toList()
                ..sort();
          final onlineCount = members
              .where(
                (m) => _vm.state.stations.any(
                  (s) =>
                      s.call.toUpperCase() == m.toUpperCase() &&
                      s.status == St.online,
                ),
              )
              .length;

          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(top: 12),
                  decoration: BoxDecoration(
                    color: C.greyLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(height: 14),
                Row(
                  children: [
                    SizedBox(width: 20),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: C.orangeBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.group_rounded,
                        color: C.orange,
                        size: 22,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(group.name, style: ts(16, w: FontWeight.w700)),
                          Text(
                            S
                                .of(context)
                                .memberOnlineCount(members.length, onlineCount),
                            style: ts(12, c: C.grey),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        if (group.isOwner(_vm.state.myCall)) {
                          _showInviteMemberDialog(st, group);
                        }
                      },
                      child: Text(
                        group.isOwner(_vm.state.myCall)
                            ? '+ ${S.of(context).invite}'
                            : S.of(context).done,
                        style: ts(13, c: C.orange, w: FontWeight.w700),
                      ),
                    ),
                    SizedBox(width: 8),
                  ],
                ),
                SizedBox(height: 8),
                Divider(height: 1),
                Flexible(
                  child: members.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(30),
                          child: Center(
                            child: Text(
                              S.of(context).noMembers,
                              style: ts(13, c: C.grey),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: members.length,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          itemBuilder: (_, i) {
                            final call = members[i];
                            final isOnline = _vm.state.stations.any(
                              (s) =>
                                  s.call.toUpperCase() == call.toUpperCase() &&
                                  s.status == St.online,
                            );
                            final isOwner = group.isOwner(call);
                            return ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: isOnline
                                    ? C.greenBg
                                    : C.bgSoft,
                                child: Icon(
                                  isOnline
                                      ? Icons.person_rounded
                                      : Icons.person_off_outlined,
                                  size: 18,
                                  color: isOnline ? C.green : C.grey,
                                ),
                              ),
                              title: Row(
                                children: [
                                  Text(call, style: ts(13, w: FontWeight.w600)),
                                  if (isOwner) ...[
                                    SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: C.orangeBg,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        S.of(context).groupOwner,
                                        style: ts(
                                          9,
                                          c: C.orange,
                                          w: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              subtitle: Text(
                                isOnline
                                    ? S.of(context).online
                                    : S.of(context).offline,
                                style: ts(11, c: isOnline ? C.green : C.grey),
                              ),
                              onTap: () {
                                Navigator.pop(ctx);
                                _openStation(_vm.state, call);
                              },
                            );
                          },
                        ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showLeaveGroupConfirm(MessagesState st, ChatGroup group) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: C.white,
        title: Text(
          S.of(context).leaveGroup,
          style: ts(16, w: FontWeight.w700),
        ),
        content: Text(
          S.of(context).leaveGroupConfirm(group.name),
          style: ts(13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.red),
            onPressed: () {
              _vm.sendLeave(group.owner, group.groupCall);
              _vm.deleteGroup(group.id);
              Navigator.pop(ctx);
              setState(() {
                _selectedGroupId = null;
                _showList = true;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(S.of(context).leftGroup(group.name)),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              S.of(context).leave,
              style: ts(13, c: Colors.white, w: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _showInviteMemberDialog(MessagesState st, ChatGroup group) {
    final searchCtrl = TextEditingController();
    final manualCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          var list = _vm.state.stations
              .where(
                (s) =>
                    s.call != _vm.state.myFullCall &&
                    !group.confirmedMembers.contains(s.call.toUpperCase()) &&
                    !group.memberStatus.containsKey(s.call.toUpperCase()),
              )
              .toList();
          list = list.where((s) => s.status != St.offline).toList();
          final q = searchCtrl.text.trim().toUpperCase();
          if (q.isNotEmpty)
            list = list.where((s) => s.call.toUpperCase().contains(q)).toList();
          list.sort((a, b) => a.call.compareTo(b.call));
          return AlertDialog(
            backgroundColor: C.white,
            title: Text(
              S.of(context).inviteMembersTo(group.name),
              style: ts(16, w: FontWeight.w700),
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: MediaQuery.of(context).size.height * 0.45,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    S.of(context).groupCallsignLine(group.groupCall),
                    style: ts(11, c: C.orange, w: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: searchCtrl,
                    onChanged: (_) => setDialogState(() {}),
                    style: ts(13),
                    decoration: InputDecoration(
                      hintText: S.of(context).searchCallsign,
                      hintStyle: ts(12, c: C.greyLight),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: C.grey,
                      ),
                      isDense: true,
                      filled: true,
                      fillColor: C.bgSoft,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: manualCtrl,
                          textCapitalization: TextCapitalization.characters,
                          style: ts(13),
                          decoration: InputDecoration(
                            hintText: S.of(context).manualCallsign,
                            hintStyle: ts(12, c: C.greyLight),
                            isDense: true,
                            filled: true,
                            fillColor: C.bgSoft,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 6),
                      GestureDetector(
                        onTap: () async {
                          final call = manualCtrl.text.trim().toUpperCase();
                          if (call.isEmpty || call.length < 3) return;
                          final ok = await _confirmAction(
                            S.of(context).invite,
                            S.of(context).confirmInviteMember(call),
                          );
                          if (!ok || !mounted) return;
                          _vm.sendInvite(
                            group.groupCall,
                            call,
                            group.name,
                          );
                          manualCtrl.clear();
                          setDialogState(() {});
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(S.of(context).inviteSent(call)),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: C.orangeBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            S.of(context).invite,
                            style: ts(11, c: C.orange, w: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Expanded(
                    child: list.isEmpty
                        ? Center(
                            child: Text(
                              S.of(context).noMoreOnlineStations,
                              style: ts(12, c: C.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: list.length,
                            itemBuilder: (_, i) {
                              final s = list[i];
                              final invited = group.memberStatus.containsKey(
                                s.call.toUpperCase(),
                              );
                              return GestureDetector(
                                onTap: invited
                                    ? null
                                    : () async {
                                        final ok = await _confirmAction(
                                          S.of(context).invite,
                                          S.of(context)
                                              .confirmInviteMember(s.call),
                                        );
                                        if (!ok || !mounted) return;
                                        _vm.sendInvite(
                                          group.groupCall,
                                          s.call,
                                          group.name,
                                        );
                                        setDialogState(() {});
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              S.of(context).inviteSent(s.call),
                                            ),
                                            duration: const Duration(
                                              seconds: 2,
                                            ),
                                          ),
                                        );
                                      },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        invited
                                            ? Icons.check_circle_rounded
                                            : Icons
                                                  .radio_button_unchecked_rounded,
                                        size: 18,
                                        color: invited ? C.green : C.greyLight,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        s.call,
                                        style: ts(13, w: FontWeight.w600),
                                      ),
                                      Spacer(),
                                      if (invited)
                                        Text(
                                          S.of(context).invited,
                                          style: ts(10, c: C.green),
                                        )
                                      else
                                        Text(
                                          S.of(context).tapToInvite,
                                          style: ts(10, c: C.orange),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(S.of(context).done, style: ts(13, c: C.blue)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _pickerActionBtn(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: C.bgSoft,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: C.slate),
            SizedBox(width: 3),
            Text(label, style: ts(10, c: C.slate)),
          ],
        ),
      ),
    );
  }

  void _showAddContactDialog(MessagesState st) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final q = ctrl.text.trim().toUpperCase();
          final suggestions = q.isEmpty
              ? <Station>[]
              : _vm.state.stations
                    .where(
                      (s) =>
                          s.call.toUpperCase().contains(q) &&
                          s.call != _vm.state.myFullCall,
                    )
                    .take(8)
                    .toList();
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              S.of(context).addContact,
              style: ts(16, w: FontWeight.w700),
            ),
            content: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(S.of(context).addContactDesc, style: ts(12, c: C.grey)),
                  SizedBox(height: 12),
                  TextField(
                    controller: ctrl,
                    autofocus: true,
                    textCapitalization: TextCapitalization.characters,
                    style: ts(13),
                    onChanged: (_) => setDialogState(() {}),
                    decoration: InputDecoration(
                      hintText: S.of(context).callsignExample,
                      hintStyle: ts(13, c: C.greyLight),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: C.grey,
                      ),
                      filled: true,
                      fillColor: C.bgSoft,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                  if (suggestions.isNotEmpty) ...[
                    SizedBox(height: 8),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      decoration: BoxDecoration(
                        color: C.bgSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: suggestions.length,
                        itemBuilder: (_, i) {
                          final s = suggestions[i];
                          return ListTile(
                            dense: true,
                            leading: Icon(
                              s.favorite
                                  ? Icons.star_rounded
                                  : Icons.radio_rounded,
                              size: 16,
                              color: s.favorite ? C.orange : C.blue,
                            ),
                            title: Text(
                              s.call,
                              style: ts(13, w: FontWeight.w600),
                            ),
                            subtitle: Text(
                              s.status == St.offline
                                  ? S.of(context).offline
                                  : S.of(context).online,
                              style: ts(10, c: C.grey),
                            ),
                            trailing: Icon(
                              Icons.add_circle_outline_rounded,
                              size: 18,
                              color: C.blue,
                            ),
                            onTap: () {
                              ctrl.text = s.call;
                              ctrl.selection = TextSelection.collapsed(
                                offset: ctrl.text.length,
                              );
                              setDialogState(() {});
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(S.of(context).cancel, style: ts(13, c: C.grey)),
              ),
              FilledButton(
                onPressed: () {
                  final call = ctrl.text.trim().toUpperCase();
                  if (call.isNotEmpty) {
                    _vm.addManualStation(call);
                    setState(() => _selected = call);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(S.of(context).contactAdded(call)),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: C.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  S.of(context).add,
                  style: ts(13, c: Colors.white, w: FontWeight.w600),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<bool> _confirmAction(String title, String message) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: T.h2),
        content: Text(message, style: ts(13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.of(ctx).cancel, style: ts(13, c: C.slate)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.orange),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.of(ctx).confirm, style: ts(13)),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<bool> _confirmLength(MessagesState st, String to, String text) async {
    final l = S.of(context);
    final cur = _vm.state;
    if (cur.dataSourceMsg == DeviceSources.k10) return true;
    final r = MsgLimit.check(
      from: cur.msgSendCall,
      path: cur.txPathMsg,
      to: to,
      text: text,
    );
    if (r.fit == MsgFit.overServerLimit) {
      _snack(l.msgBlockedTooLong, C.red);
      _snack(l.msgOverServerLimit(r.packetBytes, -r.bytesLeft), C.red);
      return false;
    }
    if (r.fit == MsgFit.overSpec) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.msgSpecLimitHint),
          content: Text(l.msgOverSpecAsk(r.textChars)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(S.of(ctx).cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(S.of(ctx).msgSendAnyway),
            ),
          ],
        ),
      );
      return ok == true;
    }
    return true;
  }

  void _snack(String text, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  bool _checkMessageLink(MessagesState state) {
    final cur = _vm.state;
    if (cur.msgLinkUp) return true;
    final s = S.of(context);
    _snack(cur.dataSourceMsg == DeviceSources.k10
        ? s.k10SmsSetupHint : s.chatNeedConnect, C.red);
    return false;
  }

  bool _submitPrivateMessage(MessagesState state, String to, String text,
      {String? sentAs}) {
    if (!_checkMessageLink(state)) return false;
    final error = _vm.sendMessage(to, text, sentAs: sentAs);
    if (error == null) return true;
    final s = S.of(context);
    _snack(switch (error) {
      'too-long' => _vm.state.dataSourceMsg == DeviceSources.k10
          ? s.k10SmsBytesHint : s.msgBlockedTooLong,
      'bad-format' => s.k10SmsInvalid,
      'busy' => s.k10AprsWorking,
      'not-connected' => s.k10SmsSetupHint,
      _ => s.k10RfTxUnconfirmed,
    }, C.red);
    return false;
  }

  Widget _quickTextsBar(MessagesState st) {
    if (_selectedGroupId == null && _selected.isEmpty) {
      return const SizedBox.shrink();
    }
    final s = S.of(context);
    final items = st.quickTexts;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: C.border, width: 0.6)),
      ),
      child: Row(children: [
        Expanded(
          child: items.isEmpty
              ? Text(s.quickTextsEmpty, style: ts(11, c: C.grey))
              : SizedBox(
                  height: 28,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (_, i) {
                      final t = items[i];
                      return GestureDetector(
                        onTap: () => _sendQuickText(t),
                        onLongPress: () {
                          _input.text = t;
                          _inputFocus.requestFocus();
                        },
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: C.blueBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: C.blue.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Text(
                            t,
                            style: ts(11.5, c: C.blue, w: FontWeight.w600),
                            maxLines: 1,
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
        IconButton(
          icon: Icon(Icons.edit_note_rounded, size: 18, color: C.grey),
          tooltip: s.quickTextsManage,
          onPressed: _editQuickTexts,
        ),
      ]),
    );
  }

  Future<void> _sendQuickText(String text) async {
    final st = _vm.state;
    if (!_checkMessageLink(st)) return;
    final route = st.dataSourceMsg;
    final group = _selectedGroupId != null
        ? st.chatGroups.where((g) => g.id == _selectedGroupId).firstOrNull
        : null;
    if (_selectedGroupId != null && group == null) return;
    if (_selectedGroupId == null && _selected.isEmpty) return;
    if (group != null && route == DeviceSources.k10) {
      _snack(S.of(context).tncGroupDisabled, C.orange);
      return;
    }
    final to = group?.groupCall ?? _selected;
    if (!await _confirmLength(st, to, text)) return;
    if (!mounted) return;
    if (group == null && _selected != to) return;
    if (route != _vm.state.dataSourceMsg) {
      _snack(S.of(context).k10SmsRouteChanged, C.orange);
      return;
    }
    if (group != null) {
      _vm.sendGroupMessage(group.groupCall, text, groupId: group.id);
      if (_scrollGroup.hasClients) {
        _scrollGroup.animateTo(0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut);
      }
    } else {
      if (!_submitPrivateMessage(st, to, text)) return;
      if (_scrollChat.hasClients) {
        _scrollChat.animateTo(0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut);
      }
    }
  }

  Future<void> _editQuickTexts() async {
    final ctrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final s = S.of(ctx);
          void add() {
            if (_vm.addQuickText(ctrl.text)) {
              ctrl.clear();
              setSheet(() {});
            }
          }

          return MaterialSurface(
            radius: 18,
            topOnly: true,
            child: Container(
              decoration: BoxDecoration(
                color: C.sheetFill,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(18)),
              ),
              padding: EdgeInsets.fromLTRB(
                  16, 14, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.quickTextsManage, style: ts(15, w: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(s.quickTextsHint, style: ts(11, c: C.grey, h: 1.4)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        maxLength: MessagesState.kQuickTextMaxLen,
                        style: ts(13),
                        decoration: InputDecoration(
                          hintText: s.quickTextsAddHint,
                          hintStyle: ts(12, c: C.grey),
                          isDense: true,
                          counterText: '',
                          filled: true,
                          fillColor: C.bgSoft,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onSubmitted: (_) => add(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: add,
                      child: Text(s.add, style: ts(12)),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  if (_vm.state.quickTexts.isEmpty)
                    Text(s.quickTextsEmpty, style: ts(12, c: C.grey))
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in List<String>.from(_vm.state.quickTexts))
                          GestureDetector(
                            onTap: () {
                              _vm.removeQuickText(t);
                              setSheet(() {});
                            },
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
                              decoration: BoxDecoration(
                                color: C.bgSoft,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: C.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(t, style: ts(11.5, c: C.slate)),
                                  const SizedBox(width: 6),
                                  Icon(Icons.close_rounded,
                                      size: 13, color: C.grey),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(s.cancel, style: ts(12)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    ctrl.dispose();
  }

  Future<void> _send() async {
    debugPrint('SEND start text="${_input.text.trim()}" selected=$_selected link=${_vm.state.msgLinkUp} route=${_vm.state.dataSourceMsg}');
    if (_input.text.isEmpty) return;
    final st = _vm.state;
    if (!_checkMessageLink(st)) return;
    final route = st.dataSourceMsg;
    if (_selectedGroupId != null) {
      if (route == DeviceSources.k10) {
        _snack(S.of(context).tncGroupDisabled, C.orange);
        return;
      }
      final group = _vm.state.chatGroups
          .where((g) => g.id == _selectedGroupId)
          .firstOrNull;
      if (group != null) {
        final text = _input.text.trim();
        if (!await _confirmLength(st, group.groupCall, text)) return;
        if (!mounted) return;
        if (route != _vm.state.dataSourceMsg) {
          _snack(S.of(context).k10SmsRouteChanged, C.orange);
          return;
        }
        _vm.sendGroupMessage(group.groupCall, text, groupId: group.id);
      }
      _input.clear();
      Future.delayed(const Duration(milliseconds: 80), () {
        if (_scrollGroup.hasClients) {
          _scrollGroup.animateTo(
            0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
      _inputFocus.requestFocus();
      return;
    }
    if (_selected.isEmpty) return;
    final recipient = _selected;
    final typed = _input.text.trim();
    final pref = _pref;
    String? sentAs;
    if (_outPreview != null && _outPreviewSrc == typed) {
      sentAs = _outPreview;
    } else if (pref.translateOutgoing &&
        TransDirection.canTranslateOutgoing(pref) &&
        TranslateService.instance.config.ready) {
      try {
        sentAs = (await TranslateService.instance
                .translate(typed, to: pref.peerLang))
            .text;
      } on TranslateException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(explainTranslateError(S.of(context), e)),
            backgroundColor: C.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    }
    if (!mounted) return;
    if (!await _confirmLength(st, recipient, sentAs ?? typed)) return;
    if (!mounted) return;
    if (_selected != recipient || _input.text.trim() != typed) return;
    if (route != _vm.state.dataSourceMsg) {
      _snack(S.of(context).k10SmsRouteChanged, C.orange);
      return;
    }
    if (!_submitPrivateMessage(st, recipient, typed, sentAs: sentAs)) return;
    _clearOutPreview();
    _input.clear();
    Future.delayed(const Duration(milliseconds: 80), () {
      if (_scrollChat.hasClients) {
        _scrollChat.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
    _inputFocus.requestFocus();
  }
}

class _BubbleAppear extends StatefulWidget {
  final bool play;
  final Widget child;
  const _BubbleAppear({super.key, required this.play, required this.child});

  @override
  State<_BubbleAppear> createState() => _BubbleAppearState();
}

class _BubbleAppearState extends State<_BubbleAppear>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;
  late final Animation<double> _t;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    if (widget.play) {
      final c = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 220),
      );
      _c = c;
      _t = CurvedAnimation(parent: c, curve: Curves.easeOutCubic);
      _slide = Tween<Offset>(
        begin: const Offset(0, 0.10),
        end: Offset.zero,
      ).animate(_t);
      _scale = Tween<double>(begin: 0.96, end: 1).animate(_t);
      c.forward();
    } else {
      _t = const AlwaysStoppedAnimation<double>(1);
      _slide = const AlwaysStoppedAnimation<Offset>(Offset.zero);
      _scale = const AlwaysStoppedAnimation<double>(1);
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_c == null) return widget.child;
    return FadeTransition(
      opacity: _t,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
  }
}
