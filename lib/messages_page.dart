import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';

import 'theme.dart';
import 'coord.dart';
import 'coord_format.dart';
import 'guide.dart';
import 'models.dart';
import 'onair.dart';
import 'back_router.dart';
import 'state.dart';
import 'chat_dates.dart';
import 'chat_translate_ui.dart';
import 'translate.dart';
import 'translate_page.dart';
import 'widgets.dart';
import 'group_chat.dart';
import 'msg_limit.dart';
import 'msg_len_counter.dart';
import 'location_picker_page.dart';
import 'material.dart';
import 'station_detail.dart';
import 'tracker_page.dart';
import 'k10_usage_page.dart';

class MessagesPage extends StatefulWidget {
  final AppState state;
  final bool isActive; // 是否当前显示的 tab（IndexedStack 中非活动页不拦截返回键）
  const MessagesPage({super.key, required this.state, this.isActive = true});
  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  /// 当前会话的翻译状态（按会话键取，切会话不丢译文）
  ConvTransState get _trans {
    final key = _convKey;
    final st = ConvTransRegistry.instance.of(key);
    // 首次取用时挂监听，译文/状态变化会重建气泡
    if (!_watched.contains(key)) {
      _watched.add(key);
      st.addListener(_onTransChanged);
    }
    return st;
  }

  final Set<String> _watched = {};

  /// 已经播过出现动画的消息（以消息对象身份记账）。
  ///
  /// 列表是 reverse 的，滚动时元素回收又重建，不记账的话往回滑一下整屏
  /// 气泡会集体再飘一次 —— 那个不是「出现」，是随手指节拍。
  final Set<int> _shownBubbles = <int>{};

  void _onTransChanged() {
    if (mounted) setState(() {});
  }

  /// 当前会话键：群聊按 groupId、私聊按呼号
  /// （与 state 的 convKeyOfMsg 同一套前缀，便于「当前会话」判定）
  String get _convKey => convKeyOf(groupId: _selectedGroupId, call: _selected);

  void _syncActiveConversation() {
    if (!widget.isActive || _showList) {
      widget.state.setActiveConversation();
      return;
    }
    widget.state.setActiveConversation(
      groupId: _selectedGroupId,
      call: _selected.isEmpty ? null : _selected,
    );
  }

  /// 发送前翻译的预览：原文 → 译文。
  ///
  /// 必须记录 [String] 的**原文**（[_outPreviewSrc]），因为用户可能在
  /// 预览之后继续改字 —— 那时旧译文就不再对应当前输入，必须失效。
  /// 直接拿预览当发送内容而不管输入变化，会把「你以为发的是新改的内容」
  /// 变成「实际发的是旧译文」，这在射频上是不可撤销的。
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

  /// 本会话的翻译偏好（目标语言 + 自动翻译）
  ConvTranslatePref get _pref => TranslateService.instance.prefFor(_convKey);

  String _selected = '';
  /// 本次布局里「消息区」的实际可用宽度（见下方 LayoutBuilder 里的赋值）。
  ///
  /// 气泡最大宽度必须按**它**算，不能按屏幕宽度算：2.0 横屏把消息页装进左侧
  /// 面板（宽 ≤560，手机上常 200~280），而面板外面套着 ClipRect —— 用屏幕宽度
  /// （桌面 1920 × 0.55 = 1056）会算出远超面板的宽度，超出的部分被默默裁掉，
  /// 长消息读不全且不报任何错。
  double _availW = 0;

  /// 容器窄到需要**行内降级**（不是换栏：换栏由上面的 narrow 管）。
  ///
  /// 单聊标题行挂着一串固定宽度的东西（返回 24 + 头像 34 + 译发钮 + 星标 22 +
  /// 网格 6 位），群聊那行更是 5 个操作胶囊 —— 宽度不够时它们会**撑爆 Row**
  /// （debug 下溢出条纹、release 下直接被裁，不报任何错），这就是「面板显示
  /// 不全」的现场。这里按可用宽度把它们逐个降级。
  bool _compactPane = false;
  bool _showList = true;

  /// 本次进入会话是否已经请求过「把外壳面板展开到最高档」（见下）。
  bool _askedSheetExpand = false;
  String? _selectedGroupId; // 当前打开的群聊ID
  final Set<String> _groupRecipients = {}; // 临时群发目标（创建群聊用）
  final _input = TextEditingController();
  final _inputFocus = FocusNode();
  // 输入框是否有内容：决定主操作键显示「+」（空）还是「发送」（有字）。
  bool _composing = false;
  final _scroll = ScrollController();
  final _scrollGroup = ScrollController();
  final _scrollChat = ScrollController();
  final _manualAddCtrl = TextEditingController(); // 手动添加呼号

  // _partners 缓存：消息/台站/群组未变化时复用，避免每秒/每次 build 全量扫描
  String _partnersKey = '';
  List<String> _partnersCache = const [];

  // 会话管理（多选删除）：可见的「管理」入口，不依赖长按
  bool _manageMode = false;
  final Set<String> _selCalls = {}; // 选中的单聊呼号
  final Set<String> _selGroups = {}; // 选中的群聊 ID

  // 会话搜索：只筛列表，不改消息数据。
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
    // 主操作键形态：聚焦（键盘弹起）或有内容 → 「发送」，否则「＋」。
    _inputFocus.addListener(_onFocusChange);
    _composing = _input.text.isNotEmpty;
  }

  /// 输入框聚焦/失焦时切换主操作键（＋ ↔ 发送）。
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
    // 翻译状态监听要显式摘掉：注册表是全局单例，不摘会在页面销毁后
    // 仍持有回调并触发对已卸载 State 的 setState。
    for (final k in _watched) {
      ConvTransRegistry.instance.of(k).removeListener(_onTransChanged);
    }
    super.dispose();
  }

  List<String> _partners(AppState st) {
    final key =
        '${st.messages.length}|${st.messages.isEmpty ? 0 : st.messages.first.time.millisecondsSinceEpoch}|${st.stationsVersion}|${st.chatGroups.length}';
    if (key == _partnersKey) return _partnersCache;
    _partnersKey = key;
    // 规则集中在 AppState.partnersOf：会话列表与 ADIF 导出共用，避免两处漂移。
    // （这里仍保留上面的 key 缓存 —— 会话页重建很频繁，不能每次全量扫描。）
    _partnersCache = AppState.partnersOf(
      st.messages,
      st.chatGroups,
      st.stations,
    );
    return _partnersCache;
  }

  List<AprsMsg> _chatWith(AppState st, String call) => st.messages.where((m) {
    // 排除群聊消息
    if (m.groupId != null) return false;
    final isGroupCall = st.chatGroups.any(
      (g) =>
          g.groupCall.toUpperCase() == m.to.toUpperCase() ||
          g.groupCall.toUpperCase() == m.from.toUpperCase(),
    );
    if (isGroupCall) return false;
    return m.from == call || m.to == call;
  }).toList();

  bool _isFav(AppState st, String call) {
    for (final s in st.stations) {
      if (s.call == call) return s.favorite;
    }
    return false;
  }

  /// 按呼号打开站台面板（找不到时用临时对象）
  void _openStation(AppState st, String call) {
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
      builder: (_) => StationDetail(state: st, station: station),
    );
  }

  /// 会话对方的网格定位
  String _partnerGrid(AppState st, String call) {
    for (final s in st.stations) {
      if (s.call == call) return s.grid;
    }
    return 'APRS';
  }

  /// 群聊消息：合并所有群成员的收发消息，返回 (消息, 发送者呼号) 按时间倒序
  List<(AprsMsg, String)> _groupMessages(AppState st, {ChatGroup? group}) {
    final result = <(AprsMsg, String)>[];
    final members = group?.confirmedMembers ?? _groupRecipients;
    for (final m in st.messages) {
      // 新版：通过 groupId 匹配（不依赖成员是否已确认）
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

  /// 获取某个群聊的未读消息数
  int _groupUnreadCount(AppState st, ChatGroup group) =>
      st.groupUnreadCount(group.id);

  /// 获取某个群聊的最后一条消息预览
  (String sender, String text, DateTime time)? _groupLastMsg(
    AppState st,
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
    // 每次重建都把「当前会话」同步给状态层（很便宜：键相同就直接返回）
    _syncActiveConversation();
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final st = widget.state;
        final partners = _partners(st);
        if (_selected.isEmpty && partners.isNotEmpty)
          _selected = partners.first;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _inputFocus.unfocus(),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 功能引导（首次进入显示；看过后不占位置）
            GuideTipCard(
              guideId: 'messages',
              state: widget.state,
              margin: EdgeInsets.zero,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // 记录下来给 _bubble 用（同帧内先父后子，安全；与 map_page 的
                  // `_lastSize = size` 同一做法）。
                  _availW = constraints.maxWidth;
                  // 单栏还是「列表 + 会话」双栏，**只看可用宽度，不看朝向**。
                  //
                  final narrow = constraints.maxWidth < 640;
                  // 「窄容器」：个别**行内**元素要降级（见 _compactPane）。
                  _compactPane = constraints.maxWidth < 520;
                  // 是否处于"聊天详情"（窄屏下非列表页）
                  final inChatDetail = narrow && !_showList;
                  // ── 进了会话 → 请求外壳把内容面板展开到最高档 ──
                  //
                  // 为什么必须有这一步：2.0 的面板**按最高档高度布局、只裁出可视区**
                  // （治「拖动卡 + 一拖就变白」的设计，见 shell2），于是半屏档下页面
                  if (!_showList) {
                    if (!_askedSheetExpand) {
                      _askedSheetExpand = true;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) widget.state.requestSheetExpand();
                      });
                    }
                  } else {
                    _askedSheetExpand = false;
                  }
                  // 非活动 tab（IndexedStack 隐藏时）不拦截返回键
                  final interceptBack = widget.isActive && inChatDetail;
                  // 登记「这次返回由我接手」：外壳也有一个 PopScope，同一个 route 上
                  // 两个回调会全部触发 —— 不登记的话，从会话详情按返回会同时
                  // 「回到会话列表」和「跳到地图」（后者把前者盖掉）。
                  // 这里只**声明**会接手，真正的状态切换仍由下面的 PopScope 做，
                  // 免得两处各 setState 一次。
                  BackRouter.instance.setInner(interceptBack ? (() => true) : null);
                  return PopScope(
                    canPop: !interceptBack,
                    onPopInvokedWithResult: (didPop, _) {
                      // 系统返回键：从聊天详情回到会话列表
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
                                      // 列表栏宽度**跟着容器走**（不再是写死的 280）：
                                      // 2.0 横屏的面板最宽 560，而 1.0 平板/桌面可以很宽，
                                      // 固定 280 在窄容器里会把会话区挤到看不见。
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
      },
    );
  }

  /// 自动翻译（按会话开关）：只处理收到的消息
  void _maybeAutoTranslate(AprsMsg m) {
    if (m.system || m.sent) return;
    // 无需翻译的内容（数字/符号/呼号）在自动模式下直接跳过，连请求都不发
    if (!TransSanity.needsTranslation(m.text)) return;
    final st = _trans;
    final key = msgKey(m);
    if (st.has(key) || st.pending.contains(key)) return;
    if (!_pref.auto) return;
    if (!TransDirection.worthAuto(_pref)) return;
    if (!TranslateService.instance.config.ready) return;
    // 在首帧后发起：避免在 build 过程中 setState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(translateMessage(
        context: context,
        m: m,
        side: TransSide.incoming,
        pref: _pref,
        st: st,
        convKey: _convKey,
        // 接口识别出「对方的语言」后立即刷新（角标/标签会变）
        onPeerLangLearned: () {
          if (mounted) setState(() {});
        },
      ));
    });
  }

  /// 会话头部的翻译入口。
  /// 已翻译条数做成角标：否则用户看不出「这个开关到底生效没」。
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

  /// 跳转翻译设置页（长按面板与会话面板共用）
  void _openTranslateSettings() {
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TranslateSettingsPage(state: widget.state),
      ),
    );
  }

  /// 打开会话翻译设置面板
  Future<void> _openTransSheet({required String title}) async {
    await showConvTranslateSheet(
      context: context,
      convKey: _convKey,
      title: title,
      icon: Icons.chat_bubble_rounded,
      color: C.cyan,
      myUiLocale: widget.state.locale,
      // 群聊对方语言不唯一，不提供「发送前翻译」
      allowOutgoing: _selectedGroupId == null,
      onChanged: () {
        if (mounted) setState(() {});
      },
      onOpenSettings: _openTranslateSettings,
    );
  }

  // ─── 输入栏（瀑布流 / 会话共用） ───
  /// 主操作键左侧的「译发」按钮：把当前输入译成对方语言。
  ///
  /// 从「+」浮出菜单里**提出来常驻**（用户要求）：译发是高频动作，藏在菜单里
  /// 每次都要两步。仅单聊提供（群聊对方语言不唯一，不做发送前翻译）。
  Widget _translateBtnSmall(AppState st) {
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

  /// 主操作键「＋」：打开浮出菜单（发送位置点等）。仅在未输入时显示。
  Widget _moreButton(AppState st, {required bool canLocate}) {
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

  /// 主操作键「发送」：输入框聚焦/有内容时替换掉「＋」。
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

  /// 新建会话 / 广播 / 群聊统一收进一个「＋」菜单，列表顶部不再摆三颗按钮。
  void _showChatCreateSheet(AppState st) {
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
                      // 射频模式下群聊广播不可用：入口保留但说明原因，
                      // 直接隐藏会让用户以为「功能被砍了」。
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

  /// 「+」浮出菜单：发送位置点（译发已提到输入栏外，不在这里）。
  void _showMoreSheet(AppState st, {required bool canLocate}) {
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
                // 邀请通联：用标准 QSY 报文把对方约到某个频点。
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

  /// 「邀请通联」面板：用标准 QSY 报文把对方约到一个频点。
  ///
  /// 与 On-Air 页的自由文本不同，这里把频率与请求方式做成结构化输入，
  /// 发出去的就是标准 `QSY 145.500MHz?`：
  ///   * `?` 自动改频（可以拒绝）；
  ///   * `!` 立即改频；
  ///   * `.` 手动 TUNE。
  Future<void> _showQsyInviteSheet(AppState st) async {
    final s = S.of(context);
    final ctrl = TextEditingController(
      text: st.onAirFreq.isNotEmpty ? st.onAirFreq : '',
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
    if (!st.msgLinkUp) {
      _toast(S.of(context).onAirQsoNoLink);
      return;
    }
    if (!_submitPrivateMessage(st, _selected, text)) return;
    _toast(st.dataSourceMsg == AppState.srcK10 ? s.k10SmsQueued : s.onAirQsoSent);
  }

  /// 自由选点的小面板（用户要求）：位置点气泡点按后不直接跳，而是让用户选
  /// 「在地图上查看」或「导航」。两者都复用既有机制（[AppState.focusOnMap] /
  /// 系统地图 URI），不新增跳转通道。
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
                            fmtLatLng(lat, lng, widget.state.coordFmt),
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
                          widget.state.focusOnMap(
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

  /// 用系统地图导航到某个坐标（WGS-84，geo: 直接吃）。
  /// 依次尝试 geo:，失败退回浏览器 OSM，与台站面板的兜底一致。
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

  /// 打开选点浮层（[LocationPickerPage]）→ 取回坐标 → 走 [AppState.sendLocation]。
  Future<void> _pickLocationAndSend(AppState st) async {
    if (_selected.isEmpty) return;
    if (!st.connected) {
      _snack(S.of(context).chatNeedConnect, C.red);
      return;
    }
    final r = await Navigator.of(context).push<((double, double), String?)>(
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(state: st, call: _selected),
      ),
    );
    if (r == null || !mounted) return;
    final (ll, station) = r;
    if (!st.sendLocation(_selected, ll.$1, ll.$2, asStation: station)) {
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


  /// 翻译当前输入（不发送）。结果进了预览，用户可确认后再按发送。
  Future<void> _translateInput(AppState st) async {
    final s = S.of(context);
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final pref = _pref;
    if (!TransDirection.canTranslateOutgoing(pref)) {
      // 不知道对方的语言就译不了 —— 给出可操作的提示，而不是静默失败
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
      // 译完顺手检查长度：射频上有 67 字符上限，等到发送时才拦会白打一遍字
      final limit = st.msgLenLimit;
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

  /// 发送前翻译的预览条（在输入栏上方）
  Widget _outPreviewBar(AppState st) {
    final t = _outPreview;
    if (t == null) return const SizedBox.shrink();
    final s = S.of(context);
    final limit = st.msgLenLimit;
    final k10 = st.dataSourceMsg == AppState.srcK10;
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

  Widget _inputBar(AppState st) {
    final inGroupChat = _selectedGroupId != null;
    final group = inGroupChat
        ? st.chatGroups.where((g) => g.id == _selectedGroupId).firstOrNull
        : null;
    // 浮出「+」菜单：把翻译（仅单聊）/ 位置点（仅单聊）收进加号，输入栏只剩
    // 输入框与发送键 —— 与微信一致，主操作区干净。群聊暂不支持位置点。
    final canLocate = !inGroupChat && _selected.isNotEmpty;
    // TNC（射频）模式：单条消息上限 67 字符（APRS101）。
    // 直接写进输入提示，比「打完发送才发现被拦」友好。
    final limit = st.msgLenLimit;
    final k10 = st.dataSourceMsg == AppState.srcK10;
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

    // 射频模式的限制说明：紧贴输入栏，解释「为什么这里能做的事变少了」。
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
                builder: (_) => K10GuidePage(state: st, fromMessages: true),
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
      // 译发预览在输入栏正上方：用户能同时看到「要发的译文」与输入框里的原文
      _outPreviewBar(st),
      counter,
      if (!k10) _sendAsBar(st),
      tncBanner,
      _quickTextsBar(st),
      Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: C.border)),
      ),
      // 输入栏原先所有元素紧紧挤在一起（内边距 12、输入框与发送键间距 8），
      // 且底部没有留安全区，在手势导航的机型上与系统导航条贴死。
      // 这里：① 包一层安全区；② 加大内边距与间距；③ 输入框加描边，
      // 让「输入框」和「发送键」成为两个可分辨的独立控件。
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
              // 译发常驻在外（用户要求）：单聊才有；群聊对方语言不唯一，不出。
              if (!inGroupChat) ...[
                _translateBtnSmall(st),
                const SizedBox(width: 8),
              ],
              // 主操作键：未聚焦且无内容 = 「＋」（位置点）；否则 = 「发送」。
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

  /// 这个会话里「发给我的其他 SSID」的那些收件人（去重，含本机 ID）
  List<String> _sendAsOptions(AppState st) {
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

  /// 「发送 ID」选择条：只有这个会话里真的收到过发给我另一个 SSID 的消息时才出现。
  ///
  /// 不放进输入框提示里：那不是一句提示能承载的选择，而且它改动的是
  /// **下一条报文从哪个呼号发出**，必须一直看得见。
  Widget _sendAsBar(AppState st) {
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
            onTap: () => st.setMsgSendAs(c.toUpperCase() == st.myFullCall.toUpperCase() ? null : c),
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

  Widget _listPane(AppState st, List<String> partners) {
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
                // 管理模式与普通模式整行切换，避免两套控件挤在同一行
                // 两种模式内的胶囊/按钮都固定高度 26，杜绝字体度量差异造成的错位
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
          // ─── 统一会话列表（群聊 + 单聊） ───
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
                      // 群聊在前，单聊在后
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

  // ─── 会话管理（多选删除） ───
  /// 选中项总数
  int get _selCount => _selCalls.length + _selGroups.length;

  /// 进入 / 退出会话搜索。
  void _toggleSearch() {
    setState(() {
      _searchMode = !_searchMode;
      if (!_searchMode) _searchCtrl.clear();
    });
  }

  /// 进入 / 退出管理模式
  void _toggleManage() {
    setState(() {
      _manageMode = !_manageMode;
      if (!_manageMode) {
        _selCalls.clear();
        _selGroups.clear();
      }
    });
  }

  /// 全选 / 取消全选
  void _toggleSelectAll(AppState st, List<String> partners) {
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

  // ─── 列表头部 / 管理头部 ───
  // 统一固定高度 26：计数徽章、「管理」、「完成」、图标按钮彼此严格对齐

  /// 等高胶囊：计数徽章 / 「管理」 / 「完成」共用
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

  /// 等高方形图标按钮（管理模式），与胶囊严格同高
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

  Widget _recvButton(BuildContext context, AppState st) {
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

  void _showRecvSheet(AppState st) {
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
                          value: st.acceptOtherSsidMsgs,
                          onChanged: (v) {
                            st.setAcceptOtherSsidMsgs(v);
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

  /// 标题右侧「发射位置信标」：手动发一次位置信标（不改自动上报开关）。
  ///
  /// 与地图页的「立即上报」同源（[AppState.sendBeacon] → force），但按用户
  /// 说法用「发射」措辞。窄面板（[compact]，2.0 横屏把消息页装进 ≤560 左栏）
  /// 下标题已占满宽度，按钮降级成纯图标 + Tooltip，避免把标题压没。
  Widget _sendBeaconButton(BuildContext context, AppState st,
      {required bool compact}) {
    final label = S.of(context).sendPositionBeacon;
    // ⚠ 与地图页关键区别：不能 `Navigator.pop` —— 消息页不是弹层路由，pop 会把
    // 整个页面/外壳弹掉，人还在消息页看着，点了却跳出应用。这里只用 SnackBar
    // 反馈，不 pop。
    void send() {
      st.sendBeacon();
      // 上报闸（myPositionReportable）会挡住「还没本轮定位」的点；如实反馈，
      // 别弹一条假的「已发送」。
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(st.myPositionReportable
              ? S.of(context).positionBeaconDetail(
                  st.myGrid, st.beaconAttachedDetail)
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

  /// 普通模式头部：标题 + 消息计数 + 管理入口
  Widget _listHead(AppState st, List<String> partners) {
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

  /// 管理模式头部：已选数量 + 全选 + 删除 + 完成
  Widget _manageHead(AppState st, List<String> partners) {
    final total = st.chatGroups.length + partners.length;
    final all = total > 0 && _selCount >= total;
    final s = S.of(context);
    final has = _selCount > 0;
    return Row(
      children: [
        // 同 _listHead：用 Expanded 而非 Flexible + Spacer，否则尾部按钮不贴右
        Expanded(
          child: Text(
            s.selectedCount(_selCount),
            // 与普通模式标题同字号：两种模式头部行高一致，
            // 切换管理时下方列表不会因头部变矮而跳动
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

  /// 左滑删除（管理模式下禁用，避免选择时误删）
  /// 与「管理」入口互补：既能快速单删，也能批量删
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
      // 复用现成的确认流程；返回 false 让行由数据变更自然消失，
      // 避免 Dismissible 自身的移除动画与列表重建竞争
      confirmDismiss: (_) async {
        await onDelete();
        return false;
      },
      child: child,
    );
  }

  /// 选中标记（管理模式）
  /// 选中统一用红色，与选中行的红底/红边构成同一个「待删除」信号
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

  /// 删除选中的会话（单聊删消息；群聊只清消息，保留群组）
  Future<void> _deleteSelectedConversations(AppState st) async {
    final n = _selCount;
    if (n == 0) return;
    // 只选中一个时走原有的单会话确认流程（文案更具体，复用已有键与提示）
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
    st.deleteConversations(calls, groups);
    if (!mounted) return;
    setState(() {
      _manageMode = false;
      _selCalls.clear();
      _selGroups.clear();
      // 若当前正停留在被删掉的会话上，退回列表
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

  Widget _groupListItem(AppState st, ChatGroup g) {
    final unread = _groupUnreadCount(st, g);
    final last = _groupLastMsg(st, g);
    final sel = _selectedGroupId == g.id;
    final checked = _selGroups.contains(g.id);
    return GestureDetector(
      onTap: () {
        // 管理模式下：点击 = 选中/取消，而不是打开会话
        if (_manageMode) {
          setState(() {
            checked ? _selGroups.remove(g.id) : _selGroups.add(g.id);
          });
          return;
        }
        st.markGroupRead(g.id);
        setState(() {
          _selectedGroupId = g.id;
          _selected = '';
          _showList = false;
        });
      },
      // 长按 = 进入管理模式并选中该项（不再直接删除，避免误触又难发现）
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

  /// 会话列表右上角的时间：今天只显示 HH:mm，今年显示 MM/dd，跨年带年份。
  String _chatClock(DateTime t) {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    if (t.year == now.year && t.month == now.month && t.day == now.day) {
      return '${two(t.hour)}:${two(t.minute)}';
    }
    if (t.year == now.year) return '${two(t.month)}/${two(t.day)}';
    return '${t.year}/${two(t.month)}/${two(t.day)}';
  }

  /// 会话列表的最后一条预览。位置点消息给出可读文案（而不是空/坐标），
  /// 分享台站则显示台站卡片前缀，一眼能分辨这条是什么。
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

  Widget _chatListItem(AppState st, String p) {
    final msgs = _chatWith(st, p);
    final last = msgs.isNotEmpty ? msgs.first : null;
    final unread = st.conversationUnread(p);
    final sel = _selected == p && _selectedGroupId == null;
    final checked = _selCalls.contains(p);
    return GestureDetector(
      onTap: () {
        // 管理模式下：点击 = 选中/取消，而不是打开会话
        if (_manageMode) {
          setState(() {
            checked ? _selCalls.remove(p) : _selCalls.add(p);
          });
          return;
        }
        widget.state.markConversationRead(p);
        // 换会话就回到本机 ID：上一个会话里选的「用另一个 SSID 发」
        // 如果带过来，下一条消息会从一个对方根本不认识的 ID 发出去。
        widget.state.setMsgSendAs(null);
        setState(() {
          _selected = p;
          _selectedGroupId = null;
          _showList = false;
        });
      },
      // 长按 = 进入管理模式并选中该项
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

  Widget _chatPane(AppState st) {
    // ─── 群聊视图 ───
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
      // 正在查看该群时，标记为已读
      if (_selectedGroupId == group.id) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _selectedGroupId == group.id) {
            st.markGroupRead(group.id);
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
              // 窄面板下**拆两行**：标题一行，操作胶囊换行排（一个都不藏）。
              // 原先是**一整行 Row**：标题 + 5 个固定宽度的操作胶囊；2.0 横屏
              // 把消息页装进 ≤560 的面板（手机常 200~280）时这一行必然撑爆 ——
              // 右边的胶囊被裁掉，用户看到的就是「面板显示不全」（release 下
              // 不报错，只是默默少东西）。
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
                      // Wrap 自己的宽度只等于内容宽，所以要靠 Align 靠右
                      alignment: Alignment.centerRight,
                      child: Wrap(
                        // spacing 交给胶囊之间原有的 6px 间隔（含
                        // 「非群主才有的那一个」条件间隔）
                        runSpacing: 6,
                        alignment: WrapAlignment.end,
                        children: [
                          _transBtn(
                            onTap: () => _openTransSheet(
                              title: group.name,
                            ),
                          ),
                          const SizedBox(width: 6),
                          // 邀请按钮（仅群主可见）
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
                          // 非群主显示退出按钮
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
                          // 群跟踪：把该群成员放到地图持续跟踪
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                  TrackerPage(state: st, group: group),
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
                    // 邀请按钮（仅群主可见）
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
                    // 非群主显示退出按钮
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
                    // 群跟踪：把该群成员放到地图持续跟踪
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            TrackerPage(state: st, group: group),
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
          widget.state.markConversationRead(_selected);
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
                          onTap: () => st.toggleFavorite(_selected),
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
                      // 网格那段最先让位：信息量最小，却要占 6 个字符位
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
                    // 日期分界线。列表本身是时间倒序（最新在前）+ reverse 渲染，
                    // 因此下标 0 在视觉最底部，按数组顺序摊平即可 ——
                    // 详见 buildChatRows 里关于「按视觉顺序分组」的说明。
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

  /// 位置点气泡：显示坐标 + 提示，点一下把主地图聚焦到该点。
  /// 若是「分享台站」（[AprsMsg.stationCall] 非空），改用台站卡片样式，点按打开
  /// 该台站的详细面板 —— 与文本里呼号链接的行为一致。
  ///
  /// 复用 [AppState.focusOnMap]（「在地图查看」的同一机制），坐标包装成临时
  /// Station —— 与策略地图「在地图查看」一致，不新增跳转通道。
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
            _openStation(widget.state, call!);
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
                      fmtLatLng(m.lat!, m.lng!, widget.state.coordFmt),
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

  /// 聊天气泡 + 出现动画。
  ///
  /// 动画只在某条消息**第一次**出现时播一遍（见 [_shownBubbles]）；
  /// 已经出现过的直接给原样，滚动来回不会重播。
  Widget _bubble(AprsMsg m, {String? groupSender, VoidCallback? onSenderTap}) {
    final id = identityHashCode(m);
    Widget body = _bubbleBody(m,
        groupSender: groupSender, onSenderTap: onSenderTap);
    // 正在倒计时：点一下这条就取消这一轮重发（用户要的「选择该消息取消重发」）。
    if (widget.state.msgResendCounting(m)) {
      body = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _cancelResend(m),
        child: body,
      );
    } else if (widget.state.msgResendGaveUp(m) ||
        widget.state.msgResendCancelled(m)) {
      // 发了几轮都没回执 / 用户自己按停了：点一下这条消息再发一轮
      //（用户要的「重新激活发送」）。取消后 tries 可能还是 0，所以不能只靠
      // msgResendGaveUp —— 那需要 tries > 0，正好把「取消后」漏掉。
      body = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _retrySend(m),
        child: body,
      );
    }
    return _BubbleAppear(
      // 必须带 key：列表按下标复用元素，新消息插在最前面时如果不带 key，
      // 它会接手上一条已经播完的动画状态，于是「新消息没有动画」。
      key: ValueKey<int>(id),
      play: _shownBubbles.add(id),
      child: body,
    );
  }

  /// 点一条正在倒计时的消息：取消这一轮重发。
  ///
  /// 不弹任何东西：气泡底下那行立刻从「N 秒后重发」变成「已取消重发」，
  /// 点同一条又能再发一轮，比一个盖在聊天上的浮层更清楚。
  void _cancelResend(AprsMsg m) {
    widget.state.cancelMsgResend(m);
  }

  /// 点一条没送达的消息：再发一轮。发不出去（没链路）时如实说一声。
  void _retrySend(AprsMsg m) {
    if (widget.state.resendMessage(m)) return;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(S.of(context).msgResendNoLink),
      behavior: SnackBarBehavior.floating,
    ));
  }

  /// 收到的标准 QSY 报文（`QSY 145.500MHz?`）：在气泡里给一个可执行卡片。
  ///
  /// 不自动改频：QSY 只是对方的请求，改不改由用户点。点「设为我的守听频率」
  /// 会把本机 On-Air 频率设为该频点、打开 On-Air 并立即带进下一帧信标
  ///（见 AppState.applyQsy）。如果对方在同一频点声明了模式/音调，沿用他的。
  Widget _qsyCard(AprsMsg m) {
    final q = QsyRequest.parse(m.text);
    if (q == null) return const SizedBox.shrink();
    final mine = m.sent;
    final s = S.of(context);
    final st = widget.state;
    final applied = st.onAirOn && st.onAirFreq == q.freq;
    final hint = switch (q.suffix) {
      '!' => s.qsyNow,
      '?' => s.qsyAuto,
      _ => s.qsyManual, // '.' 或没有后缀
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
    final st = widget.state;
    // 如果对方在同一频点的备注里声明了模式/音调，沿用他的 —— 比默认 FM 准。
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
    final ok = st.applyQsy(q.freq, mode: mode, tone: tone, offset: offset);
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
    // 系统消息：居中灰色小字
    if (m.system) {
      // 策略提示特殊：带 type=strategy，可点击跳进对应群的策略地图。
      // 其余系统消息仍是不可点的纯文本。
      if (m.type == 'strategy') {
        return Center(
          child: GestureDetector(
            onTap: () => widget.state.openStrategyMap(m.to),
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
    // 自动翻译：只翻对方发来的消息（自己发的没必要翻），
    // 且同一条消息只排一次（pending/已完成都不重复排）。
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
            // 按消息区的实际宽度取 55%（不是屏幕宽度）—— 见字段 [_availW]。
            // 退化兜底：万一 _bubble 在没有 LayoutBuilder 的场合被复用。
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
              // 「已译发」：这条当时是按对方语言发出的，显示实际发出的文本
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
              // 重发说明：间隔 / 等待秒数 / 已重发几次，都写在这条消息底下
              if (mine && m.groupId == null) _resendLine(m),
              // 这条是发给我的另一个 SSID 的：说清楚它不是发给本机 ID 的，
              // 并给出「用哪个 ID 回」的选择（选择条在输入栏上方）
              if (!mine &&
                  m.groupId == null &&
                  m.to.isNotEmpty &&
                  m.to.toUpperCase() !=
                      widget.state.myFullCall.toUpperCase())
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

  /// 气泡底下那行「重发」说明。
  ///
  /// 用户要的是「重发间隔、等待时间与重发次数写在消息底下」，三样都得看得见：
  ///   * 刚发出、还没到第一次重发：写计划（每 30 秒 · 最多 2 次）；
  ///   * 正等着：写还剩几秒 + 已重发几次；
  ///   * 次数用完仍未收到回执：写明这件事，不再一直转圈；
  ///   * 重发之后终于收到回执：也写一句，让人知道刚才那次重发起了作用。
  ///
  /// 重发关掉时这里什么都不画（除了历史上真重发过的那些）。
  Widget _resendLine(AprsMsg m) {
    final st = widget.state;
    final s = S.of(context);
    final task = st.msgResendOf(m.id);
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
      // 一直在倒计时：从发出去那一刻起就写「N 秒后重发 · 已重发 0/2 次」，
      // 用户要的就是这两样随时看得见（等待倒计时 + 已重发/总次数）。
      final left = st.msgResendInSec(m.id) ?? 0;
      text = s.msgResendWaiting('$left', '${m.tries}', '${st.msgResendTimes}');
      c = C.orange;
    } else if (st.msgResendCancelled(m)) {
      // 自己按停的那一轮：如实写「已取消重发」，并提示点一下能再发。
      text = '${s.msgResendStopped} · ${s.msgResendTapRetry}';
      c = C.grey;
    } else if (m.tries > 0) {
      // 上一轮重发已经用完：写明结果，并提示点一下能再发一轮。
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

  /// 群成员名字颜色：根据呼号哈希从一组颜色中选一个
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

  /// 解析文本中的 URL 与**台站呼号**，返回可点击的 RichText。
  ///
  /// 呼号做成链接的判据：
  ///   * 形如业余呼号（[AppState.isValidCallsign]：字母/数字前缀 + 后缀 + 可选 -SSID）；
  ///   * 左右不能紧挨其它字母/数字/连字符（避免切进单词或 `BG7LZQ-9` 中间）；
  ///   * **已经在台站列表里**（收得到信标）→ 实线下划线；仅是**格式合法**但暂时
  ///     没收到的 → 虚线下划线，点了照样打开台站面板（面板会显示「未收到报文」）。
  ///     这样「文本里明明写着呼号、却点不动」的情况不再出现。
  /// 点击行为与网址一致：跳去打开该台站的详细面板。
  Widget _urlRichText(String text, TextStyle baseStyle) {
    final urlRe = RegExp(
      r'(https?://[^\s<>"{}|\\^`\[\]]+|www\.[^\s<>"{}|\\^`\[\]]+)',
      caseSensitive: false,
    );
    // 与 [AppState._callRe] 同一形态：`前缀(字母/数字) + 后缀字母 (+ -SSID)`，
    // 放开到「1~2 位字母/数字」以覆盖 9M2XYZ、2E0ABC 这类数字开头的呼号。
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

    // 已知台站集合（大写）——只用来区分实线/虚线下划线，不再作为「是否可点」的闸门。
    final known = widget.state.stations
        .map((s) => s.call.toUpperCase())
        .toSet();

    for (final m in callRe.allMatches(text)) {
      if (!boundaryOk(m.start, m.end)) continue;
      final up = m.group(0)!.toUpperCase();
      if (!AppState.isValidCallsign(up)) continue;
      // 与 URL 重叠的跳过（URL 优先）
      if (hits.any((h) => h.$4 && m.start < h.$2 && m.end > h.$1)) {
        continue;
      }
      hits.add((m.start, m.end, m.group(0)!, false));
    }
    // 标记哪些是已知台站：借用第 4 位语义（URL=false 时另用一张集合记录）
    final knownSpans = <int>{};
    for (final h in hits) {
      if (!h.$4 && known.contains(h.$3.toUpperCase())) knownSpans.add(h.$1);
    }
    hits.sort((a, b) => a.$1.compareTo(b.$1));

    final spans = <TextSpan>[];
    int lastEnd = 0;
    for (final h in hits) {
      if (h.$1 < lastEnd) continue; // 与已处理区间重叠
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
              // 已知台站实线、未收到报文虚线，一眼能分辨。
              decorationStyle: isKnown
                  ? TextDecorationStyle.solid
                  : TextDecorationStyle.dotted,
              decorationColor: C.green,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => _openStation(widget.state, call),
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

  /// 确认并删除单个会话（管理模式中只选中一个时走此路径）。
  ///
  /// - 单聊（[group] 为 null）：删除与 [call] 的全部消息，会话从列表消失
  ///   （除非该呼号是收藏/手动联系人）。
  /// - 群聊：只清空该群的消息，**群组本身保留**（解散群组仍在群详情里，
  ///   是另一个更重的操作，不混在此处）。
  Future<void> _confirmDeleteConversation(
    AppState st,
    String call,
    ({String id, String name})? group,
  ) async {
    // 先把文案取好，避免 await 之后再碰 context（use_build_context_synchronously）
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
      st.clearGroupConversation(group.id);
    } else {
      st.deleteConversation(call);
    }

    if (!mounted) return;
    // 单聊被删后，若当前正停留在该会话上，退回会话列表，
    // 否则会停在一个已不存在的会话里（头部还挂着已删除的呼号）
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

  /// 新建会话对话框（手动添加联系人并打开会话）
  void _showAddConversationDialog(AppState st) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final q = ctrl.text.trim().toUpperCase();
          final suggestions = q.isEmpty
              ? <Station>[]
              : st.stations
                    .where(
                      (s) =>
                          s.call.toUpperCase().contains(q) &&
                          s.call != st.myFullCall,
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
                  // 「从收藏台站开始」：不想手打呼号时，直接从收藏里挑一个。
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () {
                        // 先关掉本对话框，再弹收藏选择（同一时刻只留一层弹层）。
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

  /// 开始新会话
  /// 「从收藏台站开始」：列出收藏台站，挑一个就直接开会话。
  ///
  /// 为什么要它：新建会话这条路要手打呼号，而收藏本来就是我们最常联系的那几个台站 ——
  /// 有了这个入口，常用的两三个就是"点两下"的事。
  Future<void> _pickFavoriteAndStart(AppState st) async {
    final favs = st.stations.where((s) => s.favorite).toList()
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
              // 没有收藏时不留空面板：直接说清怎么收藏（复用现有引导文案）。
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

  void _startConversation(AppState st, String callRaw,
      {bool closeDialog = true}) {
    final call = callRaw.trim().toUpperCase();
    if (call.isEmpty || call == st.myFullCall.toUpperCase()) return;
    // 添加到联系人（若不在列表）
    st.addManualStation(call);
    if (closeDialog && mounted) Navigator.pop(context);
    setState(() {
      _selectedGroupId = null;
      _selected = call;
      _showList = false;
    });
  }

  /// 群发消息对话框（选择多个联系人，批量发送同一条消息）
  /// 群发消息对话框：两步向导（第1步选人 → 第2步填内容）
  void _showBroadcastDialog(AppState st) {
    final selected = <String>{};
    final searchCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    bool onlyOnline = true;
    int step = 1; // 1=选人, 2=填内容
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          var list = st.stations.where((s) => s.call != st.myFullCall).toList();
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
                // 步骤指示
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
                  // ─── 步骤指示条 ───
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
                  // ─── 第1步：选择接收人 ───
                  if (step == 1) ...[
                    // 搜索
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
                    // 已选数量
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
                  // ─── 第2步：填写内容 ───
                  if (step == 2) ...[
                    // 已选接收人汇总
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
                            widget.state.sendMessage(call, text);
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

  /// 新建群聊对话框：两步向导（第1步填名称 → 第2步选成员）
  void _showCreateGroupDialog(AppState st) {
    final nameCtrl = TextEditingController();
    final selected = <String>{};
    bool onlyOnline = true;
    final searchCtrl = TextEditingController();
    int step = 1; // 1=填名称, 2=选成员
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          var list = st.stations.where((s) => s.call != st.myFullCall).toList();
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
                  // ─── 步骤指示条 ───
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
                  // ─── 第1步：填群名称 ───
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
                    if (st.usingRf) ...[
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
                  // ─── 第2步：选择成员 ───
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
                    // 已选数量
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
                          // 在这里就校验：群名非法/过长会让**每一个**邀请
                          // 报文都超限或结构被破坏，等创建完再失败更绕。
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
                          // 用户要求：建群会立刻向每位勾选的成员发一条 INVITE
                          // （一次操作发多条），先提示一次确认。
                          final ok = await _confirmAction(
                            S.of(context).invite,
                            S.of(context).confirmCreateGroup(selected.length),
                          );
                          if (!ok || !mounted) return;
                          final g = widget.state.createGroup(
                            nameCtrl.text.trim(),
                            selected,
                          );
                          // 向每个选中的成员发送 INVITE
                          for (final m in selected) {
                            widget.state.sendInvite(g.groupCall, m, g.name);
                          }
                          final inviteCount = selected.length;
                          Navigator.pop(ctx);
                          // 明确回执：否则「建完群不知道邀请发出去没有」，
                          // 而未连接时 sendInvite 只会记日志、不会报错。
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

  /// 群管理面板（底部弹出）
  void _showEditGroupDialog(AppState st, ChatGroup group) {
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
            // 收集所有相关成员：memberStatus 全部 + active
            final allMembers = <String>{...group.allMemberCalls};
            allMembers.removeWhere(
              (m) => m.toUpperCase() == st.myFullCall.toUpperCase(),
            );

            return Column(
              children: [
                // ─── 顶部拖拽手柄 + 标题 ───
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
                // ─── 成员列表 ───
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
                            final isOnline = st.stations.any(
                              (s) =>
                                  s.call.toUpperCase() == call.toUpperCase() &&
                                  s.status == St.online,
                            );

                            // 状态标签（优先显示群成员状态，其次在线状态）
                            String statusText;
                            Color statusColor;
                            final isOnlineStation = st.stations.any(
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
                                  // 在线状态点
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // 呼号 + 状态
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
                                  // 操作按钮
                                  GestureDetector(
                                    onTap: () {
                                      // 移除成员：从 memberStatus 和 activeMembers 删除
                                      setSheetState(() {
                                        group.memberStatus.remove(
                                          call.toUpperCase(),
                                        );
                                        group.activeMembers.remove(
                                          call.toUpperCase(),
                                        );
                                      });
                                      // 保存群聊变更（持久化 + 刷新）
                                      st.saveGroupNow();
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
                // ─── 底部操作栏 ───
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

  /// 删除群组确认
  void _showDeleteGroupConfirm(AppState st, ChatGroup group) {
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
              st.deleteGroup(group.id);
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

  /// 群成员列表底部面板
  void _showGroupMembersSheet(AppState st, ChatGroup group) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          // 所有成员：memberStatus 全部 + active
          final allMembers = <String>{...group.allMemberCalls};
          final members =
              allMembers
                  .where((m) => m.toUpperCase() != st.myFullCall.toUpperCase())
                  .toList()
                ..sort();
          final onlineCount = members
              .where(
                (m) => st.stations.any(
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
                        if (group.isOwner(st.myCall)) {
                          _showInviteMemberDialog(st, group);
                        }
                      },
                      child: Text(
                        group.isOwner(st.myCall)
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
                            final isOnline = st.stations.any(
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
                                _openStation(st, call);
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

  /// 成员退出群组确认
  void _showLeaveGroupConfirm(AppState st, ChatGroup group) {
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
              // 发送 LEAVE 给群主
              st.sendLeave(group.owner, group.groupCall);
              // 从本地移除
              st.deleteGroup(group.id);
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

  /// 邀请新成员对话框（群主使用）
  void _showInviteMemberDialog(AppState st, ChatGroup group) {
    final searchCtrl = TextEditingController();
    final manualCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          var list = st.stations
              .where(
                (s) =>
                    s.call != st.myFullCall &&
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
                  // 手动输入呼号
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
                          // 用户要求：邀请前提示一次确认。
                          final ok = await _confirmAction(
                            S.of(context).invite,
                            S.of(context).confirmInviteMember(call),
                          );
                          if (!ok || !mounted) return;
                          widget.state.sendInvite(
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
                                        // 用户要求：邀请前提示一次确认。
                                        final ok = await _confirmAction(
                                          S.of(context).invite,
                                          S.of(context)
                                              .confirmInviteMember(s.call),
                                        );
                                        if (!ok || !mounted) return;
                                        widget.state.sendInvite(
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

  void _showAddContactDialog(AppState st) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          // 输入时联想匹配的呼号
          final q = ctrl.text.trim().toUpperCase();
          final suggestions = q.isEmpty
              ? <Station>[]
              : st.stations
                    .where(
                      (s) =>
                          s.call.toUpperCase().contains(q) &&
                          s.call != st.myFullCall,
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
                  // 联想呼号列表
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
                    st.addManualStation(call);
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

  /// 群发 / 邀请前的通用确认弹窗。返回 true = 用户点了确认。
  ///
  /// 用户要求：群发与邀请各提示一次确认 —— 这两类动作都是**一次操作发多条**
  /// （群发 = 一条广播给全体成员；建群 = 一批 INVITE 私信），发出去不可撤回。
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

  /// 发送前的长度/可解析性预检。返回 true = 可以继续发送。
  ///
  /// 为什么必须在**发送前**问：APRS 消息发出去没有回滚（射频上更是如此），
  /// 而「太长」有两种后果完全不同：
  ///   * 超 67 字符（APRS101 规范上限）—— 多数客户端仍能读，属于
  ///     「可能解析不出来」，所以给用户一次确认，而不是硬拦；
  ///   * 整包超 512 字节（APRS-IS 单行上限）—— 服务器可能整包丢弃，
  ///     连报头都送不到对方，这种**直接拦下**才有意义。
  Future<bool> _confirmLength(AppState st, String to, String text) async {
    final l = S.of(context);
    if (st.dataSourceMsg == AppState.srcK10) return true;
    final r = MsgLimit.check(
      from: st.msgSendCall,
      path: st.txPathMsg,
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

  bool _checkMessageLink(AppState state) {
    if (state.msgLinkUp) return true;
    final s = S.of(context);
    _snack(state.dataSourceMsg == AppState.srcK10
        ? s.k10SmsSetupHint : s.chatNeedConnect, C.red);
    return false;
  }

  bool _submitPrivateMessage(AppState state, String to, String text,
      {String? sentAs}) {
    if (!_checkMessageLink(state)) return false;
    final error = state.sendMessage(to, text, sentAs: sentAs);
    if (error == null) return true;
    final s = S.of(context);
    _snack(switch (error) {
      'too-long' => state.dataSourceMsg == AppState.srcK10
          ? s.k10SmsBytesHint : s.msgBlockedTooLong,
      'bad-format' => s.k10SmsInvalid,
      'busy' => s.k10AprsWorking,
      'not-connected' => s.k10SmsSetupHint,
      _ => s.k10RfTxUnconfirmed,
    }, C.red);
    return false;
  }

  /// 常用文本条：输入框上方一行「点一下直接发送」的快捷句。
  ///
  /// 只在有会话时显示（群聊 / 单聊都行）。点按 = 直接发（APRS 上「73」这种
  /// 就是一拍的事），长按 = 填进输入框再改，右侧「管理」进编辑面板。
  Widget _quickTextsBar(AppState st) {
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

  /// 点一下快捷句 → 直接按当前会话发送（群聊 / 单聊走各自路径）。
  Future<void> _sendQuickText(String text) async {
    final st = widget.state;
    if (!_checkMessageLink(st)) return;
    final route = st.dataSourceMsg;
    final group = _selectedGroupId != null
        ? st.chatGroups.where((g) => g.id == _selectedGroupId).firstOrNull
        : null;
    if (_selectedGroupId != null && group == null) return;
    if (_selectedGroupId == null && _selected.isEmpty) return;
    if (group != null && route == AppState.srcK10) {
      _snack(S.of(context).tncGroupDisabled, C.orange);
      return;
    }
    final to = group?.groupCall ?? _selected;
    if (!await _confirmLength(st, to, text)) return;
    if (!mounted) return;
    if (group == null && _selected != to) return;
    if (route != st.dataSourceMsg) {
      _snack(S.of(context).k10SmsRouteChanged, C.orange);
      return;
    }
    if (group != null) {
      st.sendGroupMessage(group.groupCall, text, groupId: group.id);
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

  /// 「管理常用文本」：加一条 / 点一下删一条。
  ///
  /// 为什么放底部面板而不是新开设置页：用户是在聊天时想临时加一句，
  /// 跳去设置再回来会把当前会话和输入框状态都打断。
  Future<void> _editQuickTexts() async {
    final st = widget.state;
    final ctrl = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final s = S.of(ctx);
          void add() {
            if (st.addQuickText(ctrl.text)) {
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
                        maxLength: AppState.kQuickTextMaxLen,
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
                  if (st.quickTexts.isEmpty)
                    Text(s.quickTextsEmpty, style: ts(12, c: C.grey))
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // 复制一份再遍历：删除会改原表
                        for (final t in List<String>.from(st.quickTexts))
                          GestureDetector(
                            onTap: () {
                              st.removeQuickText(t);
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
    if (_input.text.isEmpty) return;
    final st = widget.state;
    // 发送前的连接自检（用户要求）：未连接服务器（发射来源不可用）时，
    // 发送只会本地记一笔、报文并不上天。直接拦下并直说，别让用户以为发出去了。
    if (!_checkMessageLink(st)) return;
    final route = st.dataSourceMsg;
    // 群聊发送
    if (_selectedGroupId != null) {
      if (route == AppState.srcK10) {
        _snack(S.of(context).tncGroupDisabled, C.orange);
        return;
      }
      final group = widget.state.chatGroups
          .where((g) => g.id == _selectedGroupId)
          .firstOrNull;
      if (group != null) {
        final text = _input.text.trim();
        if (!await _confirmLength(st, group.groupCall, text)) return;
        if (!mounted) return;
        if (route != st.dataSourceMsg) {
          _snack(S.of(context).k10SmsRouteChanged, C.orange);
          return;
        }
        // 用户要求：群聊发送不再弹「确定/取消」确认，直接发。
        widget.state.sendGroupMessage(group.groupCall, text, groupId: group.id);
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
      // 保持输入焦点：回车/发送后继续打字
      _inputFocus.requestFocus();
      return;
    }
    if (_selected.isEmpty) return;
    final recipient = _selected;
    final typed = _input.text.trim();
    // 发送内容：若当前预览正是这段原文，则发译文（用户已确认）；
    // 否则按「发送前翻译」开关决定是否即时翻译。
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
        return; // 译不了就不发原文 —— 否则会误发成对方看不懂的内容
      }
    }
    if (!mounted) return;
    // 校验用 **实际发出的正文**：译发时正文是译文，长度可能与原文差很多
    // （中文→英文常变长），拿原文校验会放过真正会超长的那一条。
    if (!await _confirmLength(st, recipient, sentAs ?? typed)) return;
    if (!mounted) return;
    if (_selected != recipient || _input.text.trim() != typed) return;
    if (route != st.dataSourceMsg) {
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
    // 保持输入焦点：回车/发送后继续打字
    _inputFocus.requestFocus();
  }
}

/// 气泡出现动画：淡入 + 轻微上浮 + 从 96% 放大回 100%。
///
/// 只做这一个动作，没有弹跳、没有回弹曲线 —— 聊天里每来一条消息就弹一下，
/// 看久了是噪音。`play == false` 时连控制器都不建，历史消息逐像素原样。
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
      // 0.10 是「自下往上挪一丁点」：按气泡自身高度算，长消息不会飘一大段。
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
