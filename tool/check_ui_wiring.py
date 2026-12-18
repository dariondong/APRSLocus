#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""交互接线检查：小按钮的命中区、跨页请求、未连接横幅。

为什么需要：这一组问题**全都能正常编译、也能通过 analyze**，只在真机上
（手指按下去的那一刻）才看得出来：

  1. **小按钮的命中区**：按钮底色来自 `BoxDecoration`，而它对应的
     `DecoratedBox`（`RenderDecoratedBox extends RenderProxyBox`）**不重写
     `hitTestSelf`** —— 也就是不吸收点击，命中全交给子节点。于是默认的
     `deferToChild` 把 38px 按钮的可点区域缩到中间那个 20px 图标上：
     按到边缘/圆角**完全没反应**。用户报的「地图图层选择面板打不开」就是
     这么来的（他按的是按钮，不是图标）。
     ⚠ 这条不是"风格偏好"：Flutter 自己的 IconButton/InkWell 都是 opaque，
     自绘按钮必须显式补上。

  2. **跨页请求**：「在地图查看」只改了状态（`focusOnMap`），**外壳还得把页签
     切回地图**。1.0 里这段在 `HomePage._onStateChanged`，2.0 外壳漏了 ——
     地图在背后飞过去了，用户却还停在台面，看着像「点了没反应」。

  3. **会话页要露出输入框**：2.0 的面板按最高档高度布局、只裁出可视区，
     半屏档下页面最底部的输入框正好在裁切线之下 → 必须请求展开。

  4. **未连接横幅**：只由一颗小胶囊表达「未连接」时，整屏看起来一切正常，
     而实际上发送/信标/消息全都发不出去。横幅还必须**算进地图顶部让位量**，
     否则它会压住地图自己的顶部浮层。

  5. **回调「只返回函数、不调用」**：`onTap: () => _showMapTypeMenu`（**漏了括号**）
     只是返回这个函数本身，从不调用 —— 点下去等于什么都不做。
     而 Dart 允许把 `void Function() Function()` 赋给 `VoidCallback`
     （返回值位置的 `void` 是顶类型），所以**编译与 analyze 都不会报**。
     用户报的「底图选择面板弹不出来」就是这么来的（一直坏到 v1.6.156）。
     判据落在**箭头函数体是裸标识符**这一形态上（`=>` 后面没有 `(`）。

用法：python3 tool/check_ui_wiring.py
退出码 0 = 全在；1 = 有缺失。
"""
import io
import os

from needle_helpers import lib_text
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read(rel):
    return io.open(os.path.join(ROOT, rel), encoding='utf-8').read()


def code_only(text):
    """剥掉注释与字符串字面量，只留代码。

    做「代码里写了什么」的判断必须先用它：本仓库的注释会引用被检查的写法本身
    （例如解释「为什么 BA3RZL 要单独一行」时会写出那种被禁止的形式），
    按全文匹配就会把说明文字当成违规 —— 假失败比没有检查更坏。
    """
    out = []
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if c == '/' and text[i + 1:i + 2] == '/':
            j = text.find('\n', i)
            i = n if j < 0 else j
            continue
        if c == '/' and text[i + 1:i + 2] == '*':
            j = text.find('*/', i + 2)
            i = n if j < 0 else j + 2
            continue
        if c in '\'"':
            q = c
            i += 1
            while i < n:
                if text[i] == '\\':
                    i += 2
                    continue
                if text[i] == q:
                    break
                i += 1
            i += 1
            continue
        out.append(c)
        i += 1
    return ''.join(out)


def main() -> int:
    errors = []

    def need(rel, needle, why, count=1):
        if read(rel).count(needle) < count:
            errors.append(f'{rel} 里 `{needle}` 不足 {count} 处 —— {why}')

    # ── ① 自绘小按钮必须 opaque ──
    need('lib/ui/scenes/map/map_page.dart', 'behavior: HitTestBehavior.opaque',
         '地图工具钮没显式 opaque —— DecoratedBox 不吸收点击，'
         '38px 按钮只有中心 20px 图标能点（「面板打不开」的成因）', count=5)
    # _toolBtn 是这一组里最关键的一个（工具列 8 颗按钮都走它）
    mp = read('lib/ui/scenes/map/map_page.dart')
    i = mp.find('Widget _toolBtn(')
    if i < 0:
        errors.append('lib/ui/scenes/map/map_page.dart 找不到 `_toolBtn(` —— 工具列按钮的命中区无从确认')
    elif 'HitTestBehavior.opaque' not in mp[i:i + 900]:
        errors.append('lib/ui/scenes/map/map_page.dart 的 `_toolBtn` 没有 `HitTestBehavior.opaque` '
                      '—— 工具列按钮只有图标能点')
    iw = read('lib/ui/widgets/common_widgets.dart')
    j = iw.find('class RoundIconBtn')
    if j < 0:
        errors.append('lib/ui/widgets/common_widgets.dart 找不到 `class RoundIconBtn`')
    elif 'HitTestBehavior.opaque' not in iw[j:j + 900]:
        errors.append('lib/ui/widgets/common_widgets.dart 的 `RoundIconBtn` 没有 `HitTestBehavior.opaque` '
                      '—— 缩放/轨迹那一列按钮只有图标能点')

    # ── ② 跨页请求：外壳要接「在地图查看 / 在地图选点」 ──
    need('lib/ui/scenes/home/home_shell.dart', 'mapFocusSeq != _lastFocusSeq',
         '外壳没接「在地图查看」—— 点完还停在原来那页（用户报的「点了没反应」）')
    need('lib/ui/scenes/home/home_shell.dart', 'pickSeq != _lastPickSeq',
         '外壳没接「在地图选点」—— 选点后不会切回地图')
    need('lib/ui/scenes/home/home_shell.dart', '_select(0)',
         '外壳接是接了，但没有切回地图页')
    # 必须在「显示值没变就 return」之前处理：这些请求不改变外壳显示的值
    so = read('lib/ui/scenes/home/home_shell.dart')
    k = so.find('mapFocusSeq != _lastFocusSeq')
    k2 = so.find("if (key == _stateKey) return;")
    if k > 0 and k2 > 0 and k > k2:
        errors.append('lib/ui/scenes/home/home_shell.dart 的跨页请求处理写在了 '
                      '`if (key == _stateKey) return;` **之后** —— '
                      '它不改变外壳显示的值，会被那行提前返回吃掉，等于没写')

    # ── ③ 会话页请求展开 ──
    if 'void requestSheetExpand()' not in lib_text():
        errors.append('lib/ 下没有「请求展开面板」这个跨页请求（void requestSheetExpand()）')
    need('lib/ui/scenes/home/home_shell.dart', 'sheetExpandSeq != _lastExpandSeq',
         '外壳没接「展开面板」的请求 —— 会话页的输入框仍然藏在裁切线之下')
    need('lib/ui/scenes/messages/messages_page.dart', 'requestSheetExpand()',
         '会话页没有请求展开 —— 输入框在半屏档下看不见')

    # ── ④ 未连接横幅 ──
    need('lib/ui/scenes/home/home_shell.dart', '_showLinkBanner(', '没有未连接横幅的判定', count=3)
    need('lib/ui/scenes/home/home_shell.dart', '_linkBanner(', '未连接横幅没有接线', count=3)
    sl = read('lib/ui/scenes/home/home_shell.dart')
    b = sl.find('bool _showLinkBanner(')
    if b < 0:
        errors.append('lib/ui/scenes/home/home_shell.dart 找不到 `_showLinkBanner` 的定义')
    else:
        body = sl[b:b + 200]
        if 'readOnlyMode' not in body:
            errors.append('lib/ui/scenes/home/home_shell.dart 的 `_showLinkBanner` 没排除只读模式 —— '
                          '只启用只收来源时「没有发射链路」是正常的，'
                          '挂一条「未连接」会让人白去点连接（v1.6.109 的口径）')
    # 横幅要算进顶部让位量，否则压住地图自己的顶部浮层
    # 两个横幅（未连接 + 公告）都必须算进让位量 —— 断言的是**那一行表达式**，
    # 不是「变量名出现过」：只查名字的话，把某一项从求和里删掉仍然报绿。
    m_top = re.search(r'final topInset = ([^;]+);', sl)
    top_expr = m_top.group(1) if m_top else ''
    for term, what in (('linkBannerH', '未连接横幅'), ('noticeH', '公告横幅')):
        if term not in top_expr:
            errors.append(f'lib/ui/scenes/home/home_shell.dart 的顶部让位量没有算上{what}'
                          f'（`final topInset = {top_expr.strip()}` 里缺 `{term}`）—— '
                          '横幅会压住地图的信息条/图例/工具列')
    if '_kLinkBannerH' not in sl:
        errors.append('lib/ui/scenes/home/home_shell.dart 缺 `_kLinkBannerH`（固定高度）—— '
                      '让位量必须是确定的数，量出来的高度会抖一下')

    # ── ⑤ 「看得出这是个输入框」──
    #
    # 用户反馈「台站备注，用户都不知道那里是可以输入的」：那个字段默认是空的，
    # 而输入框原来是 `border: none` + 无背景 + **无占位符** —— 右边整片空白，
    # 和静态的「标签 + 值」行长得一样。
    #
    # 这条只能靠眼睛发现，编译/analyze/测试全绿，所以钉在这里。判据落在
    # **真正起作用的三行**上（与上面那两道闸同一个教训：别只断言参数名）。
    sw = read('lib/ui/widgets/settings_widgets.dart')
    i = sw.find('class SettingsInput')
    if i < 0:
        errors.append('lib/ui/widgets/settings_widgets.dart 找不到 `class SettingsInput`')
    else:
        body = sw[i:sw.find('\n}', i)]
        if 'hintText:' not in body:
            errors.append('SettingsInput 没有占位提示（hintText）—— 空字段那一行'
                          '会是整片空白，用户不知道能输入')
        if 'inputTapHint' not in body:
            errors.append('SettingsInput 的占位提示没有默认值（inputTapHint）'
                          '—— 没传 hint 的字段又会变回一片空白')
        if 'filled: true' not in body:
            errors.append('SettingsInput 的输入区没有底色（filled: true）—— '
                          '没有「框」就不像输入框')
    # 台站备注这一行要给更直白的提示（它默认就是空的，是用户点名的那一处）
    need('lib/ui/scenes/settings/settings_pages.dart', 'hint: S.of(context).callCommentEmpty',
         '「台站备注」没用专门的占位提示 —— 那正是用户说「不知道能输入」的那一行')

    # ── ⑥ 回调不能「只返回函数、不调用」──
    #
    # 形态很具体：`onXxx: () => someName`（或换行后的同一个东西），
    # `=>` 后面是**裸标识符**、紧接着 `,` 或 `)` —— 也就是没有调用。
    #
    # ⚠ 判据里的 `on[A-Za-z]+:` **不能省**（另一个会话的版本已经写对了，
    #   我最初的宽版本就是栽在这里）：放开成「`=>` 后面跟裸标识符」会误报
    #   `builder: (_, __) => icon`（builder 返回一个局部 widget 变量，完全合法）——
    #   实测在 settings_pages.dart 上就报了一次假失败。限定在 `on*` 回调参数上，
    #   既精确又不误伤。
    # 编译能过（`void` 在返回值位置是顶类型）、analyze 也不报，
    # 运行时表现是「点了完全没反应」，最难查。
    bare = re.compile(
        r'on[A-Za-z]+\s*:\s*\(\s*\)\s*=>\s*'
        r'([A-Za-z_][A-Za-z0-9_]*)\s*(?=[,)])', re.S)
    for base, _dirs, files in os.walk(os.path.join(ROOT, 'lib')):
        for fn in sorted(files):
            if not fn.endswith('.dart'):
                continue
            rel = os.path.relpath(os.path.join(base, fn), ROOT).replace(os.sep, '/')
            # 剔掉整行注释：注释里会**提到**这个坏写法来解释为什么不能这么写
            code = '\n'.join(l for l in read(rel).split('\n')
                             if not l.lstrip().startswith('//'))
            seen = set()
            for m in bare.finditer(code):
                name = m.group(1)
                if name in seen:
                    continue
                seen.add(name)
                line = code[:m.start()].count('\n') + 1
                errors.append(f'{rel}:{line} 的手势/按键回调写成 `() => {name}` —— '
                              '**漏了括号**（只是返回函数本身、从不调用），'
                              f'点了不会有反应；应写成 `() => {name}()` 或直接传 `{name}`')

    # ── ⑦ 外壳状态 key 的多行字符串拼接必须以 `;` 收尾 ──
    #
    # 真实事故（v1.6.157 的 CI）：给 `final key = 'a|b|' 'c|'` 这种多行拼接
    # 追加一项时，新那一行末尾漏了 `;` —— 括号是平衡的，所以本地那套
    # 「括号平衡」检查看不出问题，只有 analyze 报 `Expected to find ';'`。
    # 本机跑不了 analyze，于是又白等一轮 CI。
    #
    # 判据很窄但准确：定位 state key 那一行，往后扫到第一条「不是续行」的行，
    # 要求**上一行以 `;` 结尾**。（续行 = 注释，或以引号/括号/运算符开头的行。）
    lines = sl.split('\n')
    ki = next((i for i, l in enumerate(lines) if 'final key = ' in l), -1)
    if ki < 0:
        errors.append('lib/ui/scenes/home/home_shell.dart 里找不到 `final key = ` —— 外壳的状态 key 无从确认')
    else:
        ok_semi = False
        for j in range(ki, min(ki + 40, len(lines))):
            s = lines[j].strip()
            if j > ki:
                # 续行特征：注释 / 以引号 / 括号 / 运算符开头
                if not (s.startswith('//') or s[:1] in ("'", '"', '+', ')', '(', '[')
                        or s == ''):
                    ok_semi = lines[j - 1].rstrip().endswith(';')
                    break
            if s.endswith(';'):
                ok_semi = True
                break
        if not ok_semi:
            errors.append('lib/ui/scenes/home/home_shell.dart 的多行状态 key 拼接没有以 `;` 收尾 —— '
                          'analyze 会报 `Expected to find \';\'`（本机看不出，'
                          '括号是平衡的）')

    # ── 日志端口：LogRepository 必须在 app_root 注册 ──
    #
    # LogPage 通过 provider 读取 LogRepository（拿 logStore 与 clearLogs）；
    # 漏注册时页面打开就抛 ProviderNotFoundException，日志也无法清空/刷新设置页计数。
    need('lib/app/app_root.dart', 'ListenableProvider<LogRepository>.value(value: _state.logStore)',
         'LogPage 运行时读取 LogRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 日志无法清空')

    # ── 公告端口：NoticeRepository 必须在 app_root 注册 ──
    #
    # NoticeBanner 通过 provider 读取 NoticeRepository（公告开关、加载回调与关闭）；
    # 漏注册时公告横幅一构建就抛 ProviderNotFoundException，首页/地图页直接崩。
    need('lib/app/app_root.dart',
         'ListenableProvider<NoticeRepository>.value(value: _state.noticeRepository)',
         'NoticeBanner 运行时读取 NoticeRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 公告横幅打不开')

    # ── K10 端口：K10Repository 必须在 app_root 注册 ──
    #
    # K10HistoryPage 通过 provider 读取 K10Repository（K10Link 历史与配置）；
    # 漏注册时打开 K10 历史页就抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<K10Repository>.value(\n          value: _state.rfRelayAndIgateCoordinator)',
         'K10HistoryPage 运行时读取 K10Repository，app_root 漏注册会抛 '
         'ProviderNotFoundException / K10 历史页打不开')

    # ── 链路测试端口：LinkTestRepository 必须在 app_root 注册 ──
    #
    # LinkTestCard 通过 provider 读取 LinkTestRepository（音频/TNC 链路与测试帧发送）；
    # 漏注册时链路测试卡一构建就抛 ProviderNotFoundException，设备页与音频页直接崩。
    need('lib/app/app_root.dart',
         'ListenableProvider<LinkTestRepository>.value(value: _state.linkTestRepository)',
         'LinkTestCard 运行时读取 LinkTestRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 链路测试卡打不开')

    # ── 设备控制端口：DeviceControlRepository 必须在 app_root 注册 ──
    #
    # ExtGpsDevicePage 通过 provider 读取 DeviceControlRepository（连接冲突守卫、
    # 设备占用查询、链路状态回写与界面刷新）；漏注册时打开外接 GPS 页即抛
    # ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<DeviceControlRepository>.value(\n          value: _state.linkOrchestrator)',
         'ExtGpsDevicePage 运行时读取 DeviceControlRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 外接 GPS 页打不开')

    # ── 设备链路端口：DeviceLinksRepository 必须在 app_root 注册 ──
    #
    # deviceQuickChips 通过 provider 读取 DeviceLinksRepository（各链路开关与实例）；
    # 漏注册时地图页快捷胶囊一构建就抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<DeviceLinksRepository>.value(\n          value: _state.linkOrchestrator)',
         'deviceQuickChips 运行时读取 DeviceLinksRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 地图快捷胶囊打不开')

    # ── 台站详情端口：StationDetailRepository 必须在 app_root 注册 ──
    #
    # StationDetail 通过 provider 读取 StationDetailRepository（台站、包、遥测、消息、
    # 收藏/订阅/共享与地图聚焦）；漏注册时打开台站详情即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<StationDetailRepository>.value(\n          value: _state.stationCoordinator)',
         'StationDetail 运行时读取 StationDetailRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 台站详情打不开')

    # ── 信标与省电端口：BeaconRepository / PowerSaveRepository 必须在 app_root 注册 ──
    #
    # common_widgets 的 ReportActions / PowerSaveHint / showPowerSaveSheet 通过 provider
    # 或窄接口读取信标与省电状态；漏注册时首页/壳层状态栏构建即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<BeaconRepository>.value(\n          value: _state.beaconCoordinator)',
         'ReportActions/beaconBarText 运行时读取 BeaconRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 信标上报控件失效')
    need('lib/app/app_root.dart',
         'ListenableProvider<PowerSaveRepository>.value(value: _state.powerSaveRepository)',
         'PowerSaveHint/showPowerSaveSheet 运行时读取 PowerSaveRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 省电提示失效')

    # ── 运动排行端口：SportRankRepository 必须在 app_root 注册 ──
    #
    # SportRankPage 通过 provider 读取 SportRankRepository（步数、排行、台站与位置）；
    # 漏注册时打开运动排行页即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<SportRankRepository>.value(\n          value: _state.healthCoordinator)',
         'SportRankPage 运行时读取 SportRankRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 运动排行页打不开')

    # ── 心率告警端口：HrAlarmRepository 必须在 app_root 注册 ──
    #
    # HrAlarmWatcher 通过 provider 读取 HrAlarmRepository（告警序号、阈值、附近台站与
    # 消息发送）；漏注册时应用根组件挂载告警监听即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<HrAlarmRepository>.value(\n          value: _state.healthCoordinator)',
         'HrAlarmWatcher 运行时读取 HrAlarmRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 心率与跌倒告警弹窗失效')

    # ── K10 发射端口：K10TxRepository 必须在 app_root 注册 ──
    #
    # K10TxCard 与 K10InteropCard 通过 provider 读取 K10TxRepository（K10 链路、发射模式、
    # 自动信标与阻断项）；漏注册时打开 K10 主页发射卡即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<K10TxRepository>.value(\n          value: _state.rfRelayAndIgateCoordinator)',
         'K10TxCard/K10InteropCard 运行时读取 K10TxRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / K10 发射卡打不开')

    # ── APRS-IS 端口：AprsIsRepository 必须在 app_root 注册 ──
    #
    # AprsIsCards 与 AprsIsServerPage 通过 provider 读取 AprsIsRepository（服务器配置、
    # 连接、历史与来源开关）；漏注册时打开 APRS-IS 页面即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<AprsIsRepository>.value(\n          value: _state.linkOrchestrator)',
         'AprsIsCards/AprsIsServerPage 运行时读取 AprsIsRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / APRS-IS 页面打不开')

    # ── ACN 端口：AcnRepository 必须在 app_root 注册 ──
    #
    # AcnCards 与 AcnLinkPage 通过 provider 读取 AcnRepository（APRSNETCN 配置、
    # 连接与台站同步）；漏注册时打开 ACN 页面即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<AcnRepository>.value(value: _state.linkOrchestrator)',
         'AcnCards/AcnLinkPage 运行时读取 AcnRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / ACN 页面打不开')

    # ── 台站统计端口：StationStatsRepository 必须在 app_root 注册 ──
    #
    # StationStatsPanel 通过 provider 读取 StationStatsRepository（台站、收发包、
    # 位置与在线状态）；漏注册时台站页统计面板一构建即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<StationStatsRepository>.value(\n          value: _state.stationCoordinator)',
         'StationStatsPanel 运行时读取 StationStatsRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 台站统计面板打不开')

    # ── 小组件同步端口：WidgetSyncRepository 必须在 app_root 注册 ──
    #
    # AppWidgetSync 与 SysWidgetBridge 通过 provider 读取 WidgetSyncRepository（定位、
    # 台站、链路状态与收发包统计）；漏注册时应用根组件构建即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<WidgetSyncRepository>.value(\n          value: _state.notificationCoordinator)',
         'AppWidgetSync 运行时读取 WidgetSyncRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 桌面小组件同步失效')

    # ── 位置选择端口：LocationPickerRepository 必须在 app_root 注册 ──
    #
    # LocationPickerPage 与 StationPickerSheet 通过 provider 读取 LocationPickerRepository
    # （地图类型、坐标格式、缓存/离线开关、台站与当前位置）；漏注册即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<LocationPickerRepository>.value(\n          value: _state.beaconCoordinator)',
         'LocationPickerPage/StationPickerSheet 运行时读取 LocationPickerRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 位置选择页打不开')

    # ── K10 APRS 设置端口：K10AprsSettingsRepository 必须在 app_root 注册 ──
    #
    # K10AprsSettingsPage 通过 provider 读取 K10AprsSettingsRepository（K10 链路、
    # 设备接管与手机定位）；漏注册时打开 K10 APRS 设置页即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<K10AprsSettingsRepository>.value(\n          value: _state.rfRelayAndIgateCoordinator)',
         'K10AprsSettingsPage 运行时读取 K10AprsSettingsRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / K10 APRS 设置页打不开')

    # ── 音频设备端口：AudioDeviceRepository 必须在 app_root 注册 ──
    #
    # AudioSettingsPage 通过 provider 读取 AudioDeviceRepository（音频链路、呼号、
    # 数据源与连接状态）；漏注册时打开音频设置页即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<AudioDeviceRepository>.value(\n          value: _state.linkOrchestrator)',
         'AudioSettingsPage 运行时读取 AudioDeviceRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 音频设置页打不开')

    # ── TNC 设备端口：TncDeviceRepository 必须在 app_root 注册 ──
    #
    # TncDevicePage 通过 provider 读取 TncDeviceRepository（TNC 链路、呼号与路径、
    # RF 授权、设备控制与连接状态）；漏注册时打开 TNC 设备页即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<TncDeviceRepository>.value(\n          value: _state.linkOrchestrator)',
         'TncDevicePage 运行时读取 TncDeviceRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / TNC 设备页打不开')

    # ── IC-705 设备端口：Ic705DeviceRepository 必须在 app_root 注册 ──
    #
    # Ic705DevicePage 通过 provider 读取 Ic705DeviceRepository（音频链路、来源开关、
    # RF 授权与设备控制）；漏注册时打开 WLAN 电台直连页即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<Ic705DeviceRepository>.value(\n          value: _state.linkOrchestrator)',
         'Ic705DevicePage 运行时读取 Ic705DeviceRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / WLAN 电台直连页打不开')

    # ── BOX 设备端口：BoxDeviceRepository 必须在 app_root 注册 ──
    #
    # BoxDevicePage 通过 provider 读取 BoxDeviceRepository（BOX 链路、位置馈送与设备控制）；
    # 漏注册时打开 BOX 设备页即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<BoxDeviceRepository>.value(\n          value: _state.boxCoordinator)',
         'BoxDevicePage 运行时读取 BoxDeviceRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / BOX 设备页打不开')

    # ── K10 设备端口：K10DeviceRepository 必须在 app_root 注册 ──
    #
    # K10DevicePage 通过 provider 读取 K10DeviceRepository（K10 链路、模式、设备占用、
    # 连接守卫与界面刷新）；漏注册时打开 K10 设备页即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<K10DeviceRepository>.value(\n          value: _state.rfRelayAndIgateCoordinator)',
         'K10DevicePage 运行时读取 K10DeviceRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / K10 设备页打不开')

    # ── 设备控制端口扩展：PkwdwplDevicePage 复用 DeviceControlRepository 与 DeviceLinksRepository ──
    #
    # 页面通过 provider 读取设备控制与链路仓库（连接状态、设备接管、TNC 冲突与 PKWDWPL 链路）；
    # 漏注册时打开 PKWDWPL 设备页即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<DeviceLinksRepository>.value(\n          value: _state.linkOrchestrator)',
         'PkwdwplDevicePage 运行时读取 DeviceLinksRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / PKWDWPL 设备页打不开')

    # ── 功能设置端口：FeatureSettingsRepository 必须在 app_root 注册 ──
    #
    # FeaturePage 通过 provider 读取 FeatureSettingsRepository（界面模式、迷你浮层
    # 配置与功能模块开关）；漏注册时打开功能模式页即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<FeatureSettingsRepository>.value(\n          value: _state.uiSettingsRepository)',
         'FeaturePage 运行时读取 FeatureSettingsRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 功能模式页打不开')

    # ── 定位端口：LocationRepository 必须在 app_root 注册 ──
    #
    # 定位服务已从 AppState 剥离到 LocationRepositoryImpl；app_root 同时提供
    # PositionRepository/PositionSource 与 LocationRepository，漏注册会破坏定位读取。
    need('lib/app/app_root.dart',
         'ListenableProvider<LocationRepository>.value(\n          value: _state.locationRepository)',
         'LocationRepository 未在 app_root 注册，定位服务 provider 缺失')

    # ── 时钟模式端口：ClockModeRepository 必须在 app_root 注册 ──
    #
    # ClockModePage 通过 provider 读取 ClockModeRepository（时钟布局、呼号、网格、
    # 收包数、台站与 iGate 状态）；漏注册时打开时钟模式页即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<ClockModeRepository>.value(value: _state.clockModeRepository)',
         'ClockModePage 运行时读取 ClockModeRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 时钟模式页打不开')

    # ── K10 使用端口：K10UsageRepository 必须在 app_root 注册 ──
    #
    # K10GuidePage / K10TopologyPage 通过 provider 读取 K10UsageRepository（K10 链路、
    # 消息路由、iGate 与阻断项）；漏注册时打开 K10 指南/拓扑页即抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<K10UsageRepository>.value(\n          value: _state.rfRelayAndIgateCoordinator)',
         'K10GuidePage/K10TopologyPage 运行时读取 K10UsageRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / K10 指南与拓扑页打不开')

    # ── 跟踪组端口：TrackGroupRepository 必须在 app_root 注册 ──
    #
    # 跟踪组选择面板通过 provider 读取 TrackGroupRepository（群组、台站与呼号）；
    # 漏注册时点击地图跟踪组按钮即抛 ProviderNotFoundException，面板打不开。
    need('lib/app/app_root.dart',
         'ListenableProvider<TrackGroupRepository>.value(\n          value: _state.beaconCoordinator)',
         'showTrackGroupPicker 运行时读取 TrackGroupRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 跟踪组面板打不开')

    # ── ADIF 导出端口：AdifExportRepository 必须在 app_root 注册 ──
    #
    # ExportAdifPage 通过 provider 读取 AdifExportRepository（ADIF 导出选项、
    # 消息、群组与台站）；漏注册时打开导出页就抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<AdifExportRepository>.value(\n          value: _state.adifExportRepository)',
         'ExportAdifPage 运行时读取 AdifExportRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / ADIF 导出页打不开')

    # ── 云同步 / 备份端口：provider 必须在 app_root 注册 ──
    #
    # CloudSyncCards 与 BackupPage 通过 provider 读取 CloudSyncService / BackupRepository；
    # 漏注册时打开云同步卡片或备份页直接抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ChangeNotifierProvider<CloudSyncService>.value(value: _state.cloudSyncService)',
         'CloudSyncCards / BackupPage 运行时读取 CloudSyncService，app_root 漏注册会抛 '
         'ProviderNotFoundException / 云同步卡片与备份页打不开')
    need('lib/app/app_root.dart',
         'Provider<BackupRepository>.value(value: AppBackupRepository(_state))',
         'BackupPage 运行时读取 BackupRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 备份页打不开')

    # ── 订阅仓库：SubscriptionRepository 必须在 app_root 注册 ──
    #
    # SubscriptionsPage 通过 provider 读取 SubscriptionRepository（列表、开关、命中记录）；
    # 漏注册时页面打开就抛 ProviderNotFoundException，订阅页无法显示或编辑规则。
    need('lib/app/app_root.dart',
         'ChangeNotifierProvider<SubscriptionRepository>.value(value: _state.subscriptionRepository)',
         'SubscriptionsPage 运行时读取 SubscriptionRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 订阅页打不开')

    # ── 合规闸门：GateRepository 必须在 app_root 注册 ──
    #
    # 数据告知 / 同意 / 黑名单 / 最低版本 / 智能体告知与授权 6 个闸门页面
    # 都通过 provider 读取 GateRepository；漏注册时页面打开即抛
    # ProviderNotFoundException，用户会卡在启动或闸门页直接崩溃。
    need('lib/app/app_root.dart',
         'ListenableProvider<GateRepository>.value(value: _state.gateRepository)',
         '闸门页面运行时读取 GateRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 闸门页打不开')

    # ── 应用生命周期端口：AppLifecycleRepository 必须在 app_root 注册 ──
    #
    # DesktopTrayHost 与 GuideCenterPage 通过 provider 读取 AppLifecycleRepository
    # （托盘关闭行为/退出流程/重启向导）；漏注册时托盘宿主或引导中心一构建就抛
    # ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<AppLifecycleRepository>.value(value: _state.appLifecycleService)',
         'DesktopTrayHost / GuideCenterPage 运行时读取 AppLifecycleRepository，'
         'app_root 漏注册会抛 ProviderNotFoundException / 托盘与引导中心打不开')

    # ── 健康端口：HealthRepository 必须在 app_root 注册 ──
    #
    # LifeGuardPage 与 HrSettingsCard 通过 provider 读取 HealthRepository
    # （心率带/佳明状态、心率告警与碰撞检测开关）；漏注册时心率页或生命守护页
    # 一构建就抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'ListenableProvider<HealthRepository>.value(\n          value: _state.healthCoordinator)',
         'LifeGuardPage / HrSettingsCard 运行时读取 HealthRepository，'
         'app_root 漏注册会抛 ProviderNotFoundException / 心率页与生命守护页打不开')

    # ── 地图设置端口：MapSettingsRepository 必须在 app_root 注册 ──
    #
    # 轨迹历史 / 单日回放 / 多日叠加三页通过 provider 读取 MapSettingsRepository
    # （底图类型、瓦片缓存、仅离线、轨迹记录开关）；漏注册时打开轨迹页即抛
    # ProviderNotFoundException，页面直接白屏或崩溃。
    need('lib/app/app_root.dart',
         'ListenableProvider<MapSettingsRepository>.value(value: _state.mapSettings)',
         'TrackHistoryPage / TrackDayPage / TrackOverlayPage 运行时读取 '
         'MapSettingsRepository，app_root 漏注册会抛 ProviderNotFoundException / '
         '轨迹页打不开')

    # ── 定位端口：PositionRepository 必须在 app_root 注册 ──
    #
    # WeatherBadge 与天气面板通过 provider 读取 PositionRepository（定位是否有效、
    # 经纬度）；漏注册时顶栏天气组件一构建就抛 ProviderNotFoundException。
    need('lib/app/app_root.dart',
         'Provider<PositionRepository>.value(\n          value: AppPositionRepository(_state.locationRepository))',
         'WeatherBadge / 天气面板运行时读取 PositionRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 天气组件与面板打不开')

    # ── 主题端口：AppThemeRepository 必须在 app_root 注册 ──
    #
    # ThemePage 通过 provider 读取 AppThemeRepository（深色模式、应用与持久化主题）；
    # 漏注册时页面打开即抛 ProviderNotFoundException，主题页直接白屏或崩溃。
    need('lib/app/app_root.dart',
         'ListenableProvider<AppThemeRepository>.value(value: _state.appThemeRepository)',
         'ThemePage 运行时读取 AppThemeRepository，app_root 漏注册会抛 '
         'ProviderNotFoundException / 主题页打不开')

    # ── 更新下载器宿主端口：provider 必须在 app_root 注册 ──
    #
    # CheckUpdatePage 与 UpdateDownloader 通过 UpdateDownloaderHost 读取 l10n 文案、
    # 通知附加文案与安装包记录；漏注册时更新页打开即抛 ProviderNotFoundException，
    # 或下载器取不到宿主导致状态/通知文案崩溃。
    need('lib/app/app_root.dart',
         'Provider<UpdateDownloaderHost>.value(',
         'CheckUpdatePage / UpdateDownloader 运行时读取 UpdateDownloaderHost，'
         'app_root 漏注册会导致更新下载器取不到宿主/l10n 崩溃')
    need('lib/app/app_root.dart',
         'value: AppUpdateDownloaderHost(_state)',
         'CheckUpdatePage / UpdateDownloader 运行时读取 UpdateDownloaderHost，'
         'app_root 漏注册会导致更新下载器取不到宿主/l10n 崩溃')

    # ── 智能体宿主端口：AgentHost 必须在 app_root 注册 ──
    #
    # AgentOverlay 通过 provider 读取 AgentHost 来监听新消息、发送消息与执行工具；
    # 漏注册时智能体浮层初始化即抛 ProviderNotFoundException，工具执行全部失败。
    need('lib/app/app_root.dart',
         'Provider<AgentHost>.value(value: AppAgentHost(_state))',
         'AgentOverlay 运行时读取 AgentHost，app_root 漏注册会抛 '
         'ProviderNotFoundException / 智能体浮层与工具执行失败')

    # ── 关于页：BA3RZL 必须**单独一行** ──
    #
    # 用户明确要求过（原话「BA3RZL 单独一行 这很重要！」）。原来写成一整行
    # `'${t.aiSupport} · BA3RZL 养生'`：扫过去只看到那个「标签」，提供算力的人被
    # `·` 混在句子中间、一眼看不见。这类「排版意愿」没有任何编译期检查会拦，
    # 所以钉在这里（判据很窄：不许出现把二者写在同一行字符串里的写法）。
    about_raw = read('lib/ui/scenes/settings/about_page.dart')
    about_code = code_only(about_raw)
    # ① 不许把「标签 + BA3RZL」写进同一个字符串（那正是被要求拆开的样子）。
    #    这一步要**剥注释**：解释「为什么它要单独一行」的注释里会写出被禁止的形式。
    if '· BA3RZL' in about_code:
        errors.append('lib/ui/scenes/settings/about_page.dart 里 BA3RZL 又和别的文字挤在同一行了 —— '
                      '用户明确要求它单独成行（重要）')
    # ② 必须有「自己一个字符串」的那一行。这一步要**用原文** —— 要找的东西本身
    #    就是字符串字面量（先剥字符串就永远找不到，第一版就是这么自相矛盾的）。
    if "'BA3RZL" not in about_raw:
        errors.append('lib/ui/scenes/settings/about_page.dart 里找不到单独成行的 BA3RZL 文本')

    # ── 「数据来源」卡只允许出现在**设备页** ──
    #
    # 用户反馈「感觉乱套了」的根因就是它同时挂在三处（设备页 / 连接页 / 音频页），
    # 三份一样的勾选列表、改一处不知道看哪一处。现在约定：
    #   * 设备页 = 唯一的「来源（链路）选择」处；
    #   * 连接页 = 各链路的**参数**；音频页 = 音频参数；两页各留一句指路文案
    #     （sourceMovedHint），否则用户会以为「启用入口没了」。
    for _f, _n in (('lib/ui/scenes/settings/settings_pages.dart', '连接页'),
                   ('lib/ui/scenes/devices/audio_page.dart', '音频页')):
        if 'DataSourceCard(' in code_only(read(_f)):
            errors.append(f'{_f}（{_n}）又挂上了「数据来源」卡 —— '
                          '它只允许在设备页（用户反馈三处重复「乱套」）')
        if 'sourceMovedHint' not in read(_f):
            errors.append(f'{_f}（{_n}）没有指路文案（sourceMovedHint）—— '
                          '删掉来源卡后用户会以为启用入口没了')

    # ── 字体回退：#27「mac 端有些文本乱码」 ──
    #
    # 正文几乎全部走 `ts()`：它把「主字体」交给平台（Windows=Segoe UI、
    # macOS=系统默认、Linux=Noto Sans）。这些主字体**都不含中文字形** ——
    # 中文全靠 `fontFamilyFallback` 那张表挑字体。表里少一个平台的中文字体名，
    # 那个平台的中文就掉到「找不到字体」上，整屏变方块 / 乱码（用户报的 #27）。
    #
    # 判据都很窄，只钉「会真的坏掉」的写法：
    #   ① `_uiFont` 不许再写 macOS 私有字体名（以 `.` 开头的 CoreText 名）；
    #   ② 中文回退表必须同时含三平台的中文字体；
    #   ③ 散落的等宽样式（不走 `mono()`）也必须带中文回退。
    th = read('lib/ui/theme/theme.dart')

    def _strip_comments(src):
        """只去注释、**保留字符串字面量**。

        为什么不能直接用 code_only：`code_only` 会把字符串也剥掉，而我们要找的
        `.SF NS Text` 正好是个**字符串字面量** —— 用 code_only 查等于永远查不出来
        （判据自己失效）。也不能直接查原文：本文件的注释里就会解释「为什么不再用
        这个名字」，写进去就假失败（本仓库踩过好几次）。所以这里只去注释。
        """
        out, i, n = [], 0, len(src)
        while i < n:
            c = src[i]
            if c == '/' and src[i + 1:i + 2] == '/':
                j = src.find('\n', i)
                i = n if j < 0 else j
                continue
            if c == '/' and src[i + 1:i + 2] == '*':
                j = src.find('*/', i + 2)
                i = n if j < 0 else j + 2
                continue
            out.append(c)
            i += 1
        return ''.join(out)

    if '.SF NS Text' in _strip_comments(th):
        errors.append('lib/ui/theme/theme.dart 又用 macOS 私有字体名 .SF NS Text 了 —— '
                      '它解析不到时整屏中文没有可回退的字体（#27 乱码）')
    if 'kCjkFallback' not in th:
        errors.append('lib/ui/theme/theme.dart 没有共用的中文回退字体表（kCjkFallback）—— '
                      '各处样式会各自漏掉某个平台的中文，中文变方块')
    for _fam, _plat in (('PingFang SC', 'macOS'),
                        ('Microsoft YaHei', 'Windows'),
                        ('Noto Sans CJK SC', 'Linux')):
        if _fam not in th:
            errors.append(f'中文回退字体表里缺 {_plat} 的 `{_fam}` —— '
                          f'{_plat} 上的中文没有字体可回退（#27 乱码）')
    for _f in ('lib/ui/scenes/home/honor_wall_page.dart', 'lib/ui/scenes/home/honor_widgets.dart'):
        _src = read(_f)
        _n = _src.count("fontFamily: 'monospace'")
        if _n and _src.count('fontFamilyFallback') < _n:
            errors.append(f'{_f} 里有 {_n} 处等宽字体没写中文回退 —— '
                          '那边的中文在 macOS / Linux 上会变成方框')

    # ── 输入栏长度计数器必须**实时**（用户实测：「要失去焦点才更新」）──
    #
    # 实时性靠计数器**自己监听输入控制器**（`MsgLenCounter` 里的
    # `ListenableBuilder(listenable: controller)`）。如果又在页面里直接读
    # `_input.text` 拼一行，就退化回「只在页面因别的原因重建时才刷新」——
    # 用户看到的现象就是「数字不跟着打字变，要等输入框失去焦点才变」。
    #
    # 判据：页面里必须**用** MsgLenCounter，且不许再自己调那条文案。
    mp = read('lib/ui/scenes/messages/messages_page.dart')
    if 'MsgLenCounter(' not in mp:
        errors.append('lib/ui/scenes/messages/messages_page.dart 没有用 MsgLenCounter —— '
                      '长度计数器会退回「打字不更新、要失焦才更新」')
    if 'msgLenCounter(' in mp:
        errors.append('lib/ui/scenes/messages/messages_page.dart 又在页面里自己拼长度计数器了 —— '
                      '那样打字时不会实时刷新（用户实测上报）')

    if errors:
        print('交互接线检查失败：')
        for e in errors:
            print('  -', e)
        return 1
    print('交互接线 ok（自绘按钮整块可点、外壳接三种跨页请求、未连接横幅占让位量、'
          '回调都真的被调用、关于页 BA3RZL 单独成行）')
    return 0


if __name__ == '__main__':
    sys.exit(main())
