#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""2.0 横屏布局检查：竖条不再压住地图控件、工具列不被裁掉。

为什么需要它：这几条**全都能正常编译、也能通过 analyze**，只在真机横屏下才看得出来
（而且手机的横屏是「矮」的那一维，问题最明显）。本机既没有模拟器也没有 Android SDK，
所以把判据钉在这里 —— 与 check_frame_cost.py 同一套思路：守的是「不做某件事」。

守的是这几条（每条都对应一个真实缺陷）：

  1. **竖条/面板压住地图贴左控件**。
     横屏时 2.0 外壳把导航竖条（以及展开时的内容面板）摆在左边，而地图仍是整屏铺满的。
     地图的贴左控件（信息条、沉浸入口、上报横杠、底部比例尺/坐标条）如果不让开，
     就会**糊在那张半透明磨砂卡背后** —— 卡是 58% 透明的，所以不是「被挡住」这么干脆，
     而是控制条在卡片后面若隐若现，看着像渲染坏了。
     判据：`MapPage` 必须真的把 `leftInset` 用在贴左控件上，且 `HomeShell2` 的
     横屏布局必须把 `leftInset` 传下去。

     ⚠ 判据改过一次，记在这里：原来是**数 `14 + widget.leftInset` 的出现次数**
     （要求 ≥4），那是在数实现细节、不是在守意图 —— 把「信息条 + 沉浸入口」合并成
     同一个左上竖列之后，入口自己不再需要 `leftInset`（它跟着列走），计数掉到 3 就
     报了假失败。假失败比没有检查更坏（人会顺手把规则放宽）。现在改成按**结构**判：
     竖列本身要让开、**沉浸入口必须真的在那个竖列里**、上报横杠与底部条各自让开。

  2. **右侧工具列在矮屏被裁掉**。
     单列是 10 个按钮（4 颗工具 + 6 颗缩放）≈ 434px，而手机横放的可用高度常常
     只有 300px 出头；`Stack` 默认 `Clip.hardEdge`，于是**最下面那颗被剪掉且点不到**。
     历史上这里先是写死「单列 390」去判「要不要换两列」，加了「锁定中心」那颗之后
     阈值就不再等于真实高度 —— 手算出来的常数迟早会漂。
     判据：按钮尺寸与间距（`MapToolbar.btn` / `MapToolbar.gap`，在
     `lib/ui/scenes/map/map_toolbar.dart`）是唯一真相，列高由它们算，列数由「窗口尺寸 − 预留」
     （`MapToolbar.columns(room)`）算；多列必须 `Row(` + `start` 对齐，
     按钮之间的间距必须统一（否则 n-1 道 gap 的算式对不上），列高不许写死。

  3. **底部让位量把安全区算了两遍**。
     `MapPage` 的口径是「相对底部安全区」——它自己会加一次 `MediaQuery.padding.bottom`。
     竖屏那边是**减掉** `pad.bottom` 再传的；横屏曾经直接传 `_kGutter + pad.bottom`，
     于是横屏（尤其带手势条/刘海的机器）底部控件会凭空抬高一个安全区的高度。
     判据：横屏传给地图的必须是 `bottomInset: _kGutter,`（不含安全区）。

  4. **竖条「有两个位置」**（v1.6.176 换的判据，记下为什么换）。
     老判据是「`_railCard()` 里必须有 `IntrinsicHeight`」——那是为了修「收起时竖条卡
     被撑成通高空框、导航项挤在上沿」。当时的设计是：选「地图」时竖条**垂直居中飘着**、
     展开后变通高，所以需要 `IntrinsicHeight` 才能收缩。
     用户反馈「2.0 横屏没有 1.0 横屏好看」之后改成了「竖条**贴顶通高**」（与 1.0 的侧栏
     一样永远在同一个位置），于是旧判据守的东西**整个消失了**：它守的是「收缩得对」，
     而新设计要求「根本不该收缩」。判据也随之换成守新意图：
       * 竖条从 `barTop` 到 `paneBottom`（贴顶通高）；
       * 全文件不许再出现 `Align(alignment: Alignment.centerLeft`（那正是「飘着」）；
       * 竖条内容必须可滚（极矮横屏 5 个导航项会溢出成黄条纹）。
     ⚠ 换判据要**同时**改代码与判据，并在这里写清理由 —— 否则下一个人只会看到
     「检查器不认识 IntrinsicHeight 了」，顺手把它加回去。

  4b. **横屏要「借 1.0 的骨架」**（同上，v1.6.176 新增，五条）。
     用户的原话是「2.0 横屏没有 1.0 横屏好看」。复盘出的结构原因有三条，判据就按它们写：
       * 竖条太窄（70）且只有图标 → 宽度 ≥100、有品牌行、导航项**图标+文字横排**、
         未读角标与底部导航共用一颗；
       * 竖条形态会变 → 见上条 4；
       * 面板半透明、顶栏只剩右上角一簇 → 面板必须 `C.surfaceFillStrong` 实底、
         顶栏必须**横贯一条**（左端标题、右端原来那簇胶囊、下沿一条分隔线，
         `_barKey` 包整条以便量高）。

  5. **两个轴的安全区都要让**（横屏的刘海/挖孔在**左、右**两侧，不在顶部）。
     判据：横屏的竖条与顶栏用 `safeL` / `safeR`（= `pad.left/right + _kGutter`）而不是
     裸的 `_kGutter`。

  6. **面板内的宽度不许按屏幕宽度算**（v1.6.163）。
     2.0 横屏把消息页装进左侧面板（宽 ≤560，手机上常 200~280）。消息气泡原来取
     「屏幕宽 × 0.55」：桌面上屏幕 1920 时会算成 1056，而面板外面套着 `ClipRect`
     —— 超出的部分被默默裁掉，长消息读不全（编译、analyze、其它检查全绿）。
     判据：气泡宽度必须用消息区**实际宽度**（布局期记下的 `_availW`），
     且不许再出现屏幕宽度 × 0.55。

  7. **地图左上统计条在窄地图区不许撑爆**（v1.6.163；2026-11-22 改判据）。
     横屏 + 内容面板展开时，地图左上控件能拿到的宽度可能只剩 200 出头，而统计条
     三段计数原本都是**定宽子项**（一个图标一个 Text，没有弹性）—— 必然溢出
     （debug 下溢出条纹、release 下直接被截）。
     旧判据是「按可用宽度分档（`compact`）+ 每段 `Flexible` 兜底」，实际跑出来
     更糟：圆点与间隙定宽，三段文字按比例分剩下的宽度，窄屏上每段只剩「…」，
     读数全没了（用户报的「统计面板上的数据都挤没了」）。
     现判据：每段计数各自成组、外层用 `Wrap` **折行**（只让列变高，不让数字
     消失），段内才用 `Flexible` + ellipsis 给西语长文案兜底；列本身超出可用
     高度时必须限高 + 自己滚（`railBottom` / `ConstrainedBox` / 滚动），否则
     最下面那张小卡被 Stack 裁掉（用户报的「小面板溢出了也没滚动」）。

  8. **「矮横屏」要按地图框尺寸判断，**不能**按当帧让位量判**（v1.6.163 立规，
     2026-10-28 改判据）。
     立规时的理由：顶部让位量会被未连接横幅 / 公告横幅各顶掉一行（合计 +84），
     桌面上又常有「很宽但很矮」的窗口，按**裸屏高**判会漏判 —— 漏判的表现正是
     第 2 条要防的「工具列最下面的按钮被裁掉」。
     改成「当帧可用高度」后又出现另一个毛病（用户报的「地图控件排序被重排」）：
     `topInset` / `bottomInset` / 上报横杠都是一时一变的（横幅出现与收起、开始
     上报、内容面板开合各改一次），列数于是在 3↔4 之间跳，整排按钮跟着重排。
     判据现在是：
       * 分几列只看**窗口尺寸**减两个预留（`_kToolbarTopReserve` /
         `_kToolbarBottomReserve` 是下限，真正的预留取「两道横幅全挂着时的
         顶部锚点」与「上报横杠出现时的底部占用」的较大值）—— 同一块屏幕上
         永远同一个答案，只有旋转 / 改窗口大小才变；
       * 贴底控件让不让位看**当帧真实边缘**：工具列最后一颗的下沿 + 8 必须还在
         它们上面（以前拿「要几列」当替代，答不了「会不会压住」）；
       * `availH` 不许出现在 `_toolbarColumns(...)` 的参数里，也不许再写回
         `availH < _kToolbarColH + 54` 这类写死阈值。
      2026-11-01 修（用户报的「浮层工具挡在一起了」）：底部原来只预留 70，
      而上报横杠实际占到 62+38=100，再叠导航栏与安全区更多 —— 720 高的手机上
      工具列一列 478 长，正好压在上报横杠上。现在预留按真实占用算，列数同时
      封顶在 `_kToolbarMaxCols`（再矮也不无限加列，那会拉成一整排横贯地图的
      按钮），真装不下时由贴底控件让位。
      2026-10-29 又抓到一条：给矮窗口留的那条兜底支路（`roomNoBottom`）算的
     也是 `availH`，而它含 `bottomInset` —— 一开 2.0 内容面板可用高度骤减，
     兜底反过来要求更**多**的列，整排按钮又重排一遍（用户报的「地图页的控件
     不应受 UI 2.0 其他页面底层的影响」）。现在兜底支路删了，列数是 `size` 的
     纯函数；同时 2.0 竖屏传给地图的 `bottomInset` 也不含面板（面板只是盖在
     上面，地图控件的排列与位置一份不变）。

  9. **换栏／降级不许按「朝向」判**（v1.6.164，真实缺陷）。
     消息页原写作 `!landscape && maxWidth < 720` —— 等价于「只要是横屏就走双栏」，
     而 2.0 横屏把消息页装进**左侧面板**（≤560，手机常 200~280）：双栏里固定 280 的
     列表栏把会话区挤成负宽度，两栏一起溢出、右侧被裁 —— 用户报的「手机的消息面板
     显示不全」。此外单聊标题行（返回 + 头像 + 译发 + 星标 + 网格）与群聊标题行
     （5 个操作胶囊）在窄容器里也会撑爆 Row（release 下不报错，只是默默少东西）。
     判据：`narrow` 必须只看 `constraints.maxWidth`；窄容器要有 `_compactPane` 降级
     （呼号可省略 / 群聊操作换行 `Wrap`）。

 10. **关于页封面必须铺满整张卡**（v1.6.164）。
     早先超宽屏走 `BoxFit.contain`（怕裁掉主体），但卡片高度上限 300、容器宽到 600
     —— 「容器比例 2.0 > 图片比例 1.5」在**任何 ≥600 宽**的屏幕上都成立，于是每次
     都走 contain：照片缩成中间一条、两侧各空 75px，**Logo 那张玻璃卡坐在左边空白上**
     （用户报的「横屏 logo 背景没有完全填充」）。
     判据：封面必须 `BoxFit.cover` + `Alignment.center`（铺满整张卡；封面已换成
     BA4JLD 的飞机照，主体在正中，顶对齐会切掉起落架，被裁掉的是上下纯天空），
     且不得再出现 `tooWide` 这条 contain 分支。
"""
import io
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read(rel):
    return io.open(os.path.join(ROOT, rel), encoding='utf-8').read()


def imports_target(src_rel, text, target_rel):
    for m in re.finditer(r"^\s*(?:import|export)\s+['\"]([^'\"]+)['\"]", text, re.M):
        uri = m.group(1)
        if uri.startswith('package:aprslocus/'):
            resolved = os.path.normpath(
                os.path.join('lib', uri[len('package:aprslocus/'):]))
        elif uri.startswith('dart:') or uri.startswith('package:'):
            continue
        else:
            resolved = os.path.normpath(
                os.path.join(os.path.dirname(src_rel), uri))
        if resolved.replace(os.sep, '/') == target_rel:
            return True
    return False


def code_only(text):
    """剔掉整行注释 —— 注释里会**提到**这些名字来解释「为什么这么做」，
    直接搜全文件会把这些说明文字当成违规（check_frame_cost.py 踩过这个假失败）。"""
    return '\n'.join(l for l in text.split('\n')
                     if not l.lstrip().startswith('//'))


def main() -> int:
    errors = []
    shell = read('lib/ui/scenes/home/home_shell.dart')
    map_page = read('lib/ui/scenes/map/map_page.dart')
    toolbar = read('lib/ui/scenes/map/map_toolbar.dart')
    shell_code = code_only(shell)
    map_code = code_only(map_page)
    toolbar_code = code_only(toolbar)

    # ① 竖条/面板不许压住地图贴左控件
    if 'final double leftInset;' not in map_page:
        errors.append('MapPage 没有 leftInset 参数 —— 横屏时贴左控件会糊在竖条/面板背后')
    n_left = map_code.count('14 + widget.leftInset')
    if n_left < 3:
        errors.append(f'MapPage 里只有 {n_left} 处用了 `14 + widget.leftInset`（要 ≥3：'
                      '左上竖列（信息条 + 沉浸入口）/ 上报横杠 / 底部坐标条）—— '
                      '漏掉的那些在横屏会被竖条压住')
    # 左上竖列必须走定宽列（2026-11-22）：每行都是 `MapRailItem`，宽度由列宽统一。
    if 'child: MapRail(' not in map_code:
        errors.append('左上竖列没走 `MapRail` 定宽列 —— 各行会重新按内容伸缩、'
                      '宽度参差不齐（用户报的「好乱 难看」）')
    # 沉浸入口 2026-12-18 起收进右上角「堆叠工具卡」的展开面板（仍是右侧：
    # 用户要它归右，但常驻工具栏只留缩放/定位/锁定，显示类工具都进面板）。
    # 重构版用 ImmersiveMapPage()（无 state 参数），这里按新签名判。
    i_rt = map_code.find('Widget _rightToolbar()')
    seg_rt = map_code[i_rt:i_rt + 700] if i_rt >= 0 else ''
    if '_stackButton()' not in seg_rt or '_moveRail()' not in seg_rt:
        errors.append('右上角常驻工具栏不是「堆叠卡 + 移动控件」—— 显示类按钮会又摊回一列')
    i_tp = map_code.find('Widget _toolsPanel(')
    i_rt2 = map_code.find('Widget _rightToolbar()', i_tp + 1) if i_tp >= 0 else -1
    seg_tp = map_code[i_tp:i_rt2] if (i_tp >= 0 and i_rt2 > i_tp) else ''
    if 'ImmersiveMapPage()' not in seg_tp:
        errors.append('沉浸地图入口不在工具面板里 —— 它应该在右侧堆叠卡展开后可见')
    if '_immersiveEntry' in map_code:
        errors.append('左列还留着 `_immersiveEntry` —— 沉浸入口只能有一个位置'
                      '（右侧堆叠工具卡）')
    if 'left: widget.leftInset,' not in map_code:
        errors.append('搜索提示条没有按 leftInset 对齐 —— 横屏时它会偏向左侧、压到卡片边缘')
    if 'leftInset: mapLeftInset' not in shell:
        errors.append('横屏布局没有把 leftInset 传给地图 —— 竖条会重新压住地图左侧控件')
    # 竖条 + 面板都要算进去：面板展开时是**压在地图上**的卡片。
    # v1.6.176 横屏改版后公式变了（竖条加宽、顶栏与面板分成一列，中间有 _kColGap），
    # 判据跟着换成新公式 —— 但守的还是同一件事：**竖条与面板的宽度都必须算进去**。
    if ('safeL + railW + _kColGap + (showPane ? contentW + _kColGap : 0.0);' not in shell):
        errors.append('mapLeftInset 的公式变了/漏了项 —— 竖条与展开时的内容面板宽度都'
                      '必须算进去，否则地图贴左控件会糊在工作区卡背后')

    # ② 右上角（2026-12-18 重做）：堆叠工具卡 + 可动画展开的面板 + 常驻移动控件
    if 'child: _rightToolbar()' not in map_page:
        errors.append('右上角工具列没走 `_rightToolbar()` —— 面板与常驻控件的结构不对')
    if 'Widget _rightToolbar()' not in map_page:
        errors.append('_rightToolbar 没了')
    if 'Widget _toolsPanel(double maxHeight)' not in map_page:
        errors.append('_toolsPanel 没了（显示类工具的展开面板）')
    if 'Widget _stackButton()' not in map_page:
        errors.append('_stackButton 没了（右上角堆叠卡片入口）')
    else:
        i_tp = map_code.find('Widget _toolsPanel(')
        i_rt = map_code.find('Widget _rightToolbar()', i_tp + 1)
        seg_tp = map_code[i_tp:i_rt] if (i_tp >= 0 and i_rt > i_tp) else ''
        if 'AnimatedSwitcher(' not in seg_tp or 'ScaleTransition(' not in seg_tp:
            errors.append('工具面板没有展开/收起动画（AnimatedSwitcher + ScaleTransition）')
        if 'SingleChildScrollView(' not in seg_tp or 'maxHeight:' not in seg_tp:
            errors.append('工具面板没有限高/滚动 —— 矮横屏下面板会被裁掉')
        # 堆叠卡必须仍是可点的整块（opaque）并且切换 _toolsOpen
        i_stack = map_code.find('Widget _stackButton()')
        i_panel = map_code.find('Widget _toolsPanel(', i_stack + 1)
        seg_stack = map_code[i_stack:i_panel] if (i_stack >= 0 and i_panel > i_stack) else ''
        if 'HitTestBehavior.opaque' not in seg_stack or '_toolsOpen = !_toolsOpen' not in seg_stack:
            errors.append('堆叠卡没有整块可点 / 没切换展开状态')

    # ②b 列高与列数只在 `lib/ui/scenes/map/map_toolbar.dart` 里算（2026-11-12 抽出去的：
    # 同一套算式以前在 build 里出现两遍，裁剪线那份漏改就只剩眼睛能发现）
    if 'per * btn + (per - 1) * gap' not in toolbar_code:
        errors.append('工具列列高不是由按钮尺寸与间距（btn / gap）算出来的 —— '
                      '写死的高度只要加一颗钮就漏判，表现为最下面那颗被遮挡')
    if 'static int columns(double room)' not in toolbar_code:
        errors.append('map_toolbar.dart 里没有 columns(room) —— 分几列必须由'
                      '「窗口尺寸 - 预留」算出来')
    if 'MapToolbar.layout(' not in map_code:
        errors.append('MapPage 没走 MapToolbar.layout(...) —— 浮层几何自己算一遍，'
                      '就等于第二份真相（裁剪线那份以前就是这么漂的）')

    # ③ 底部让位量不许重复计入安全区
    if 'bottomInset: _kGutter,' not in shell:
        errors.append('横屏传给地图的 bottomInset 不是 `_kGutter` —— 若含 pad.bottom，'
                      '地图会再加一次安全区，底部控件凭空抬高')

    # ④ 竖条必须**贴顶通高**（v1.6.176 改了这条判据的意图，见文件头第 4 条）
    i = shell.find('child: _rail(railW, wideRail),')
    if i < 0:
        errors.append('横屏里找不到 `child: _rail(railW, wideRail),` —— 竖条的结构变了')
    else:
        seg = shell[max(0, i - 400):i + 40]
        if 'top: barTop,' not in seg or 'bottom: paneBottom,' not in seg:
            errors.append('竖条不是「贴顶通高」—— 它必须从顶栏上沿一直到底边距。'
                          '以前的版本在「地图」页把它垂直居中飘着、展开后变通高，'
                          '同一个导航两个位置（用户：不如 1.0 好看）')
    if 'Align(alignment: Alignment.centerLeft' in shell:
        errors.append('横屏里还有「垂直居中飘着」的收起草条 —— 导航不能有两个位置')
    # 竖条内容必须可滚（极矮横屏 5 个导航项会溢出成黄条纹）
    #
    # ⚠ 判「两个」而不是「有一个」：高窗口分支里那个（给「我的位置」面板用的）
    # 只要存在就能满足「有一个」—— 而矮横屏分支的导航列表才是最初要守的东西。
    # 回归样本（把短分支的 SingleChildScrollView 换成 Container）当场抓到这个假通过。
    i = shell.find('Widget _rail(double railW, bool tall)')
    j = shell.find('Widget _railBrand(', i + 1) if i >= 0 else -1
    if i < 0:
        errors.append('_rail() 没了')
    else:
        seg = shell[i:j] if j > i else shell[i:i + 3000]
        n_scroll = seg.count('SingleChildScrollView(')
        if n_scroll < 2:
            errors.append(f'_rail() 里只有 {n_scroll} 个 SingleChildScrollView，需要 2 个：'
                          '矮横屏的导航列表要可滚（否则 5 项溢出成黄条纹）、'
                          '高窗口的「我的位置」面板也要（否则矮窗口里它溢出）')

    # ④b v1.6.176：横屏要「借 1.0 的骨架」，五条不变量（每条都对应这次改版的一个理由）
    if '_kRailW = 108;' not in shell:
        errors.append('横屏竖条宽度不是 108 —— 70px 那一版只有图标、没有品牌行与文字'
                      '横排的余地，正是「不如 1.0」的一半原因')
    if '_kRailWide = 232;' not in shell:
        errors.append('少了宽档竖条宽度（232，与 1.0 的非紧凑侧栏同宽）—— '
                      '「我的位置」面板是按这个宽度排的版')
    # ⚠ 分成两条（而不是 `A not in x or B not in x`）：只把**调用**改名时，
    # 定义还在 → `or` 会让整个判断照样通过。回归样本当场抓到这个假通过。
    if 'Widget _railBrand(bool roomy)' not in shell:
        errors.append('_railBrand 没了 —— 竖条里没有品牌行（Logo + 应用名），'
                      '左上角空着就是「不像一个 app」')
    else:
        # ⚠ 判「两处」：品牌行在 _rail 的两条分支里各要出现一次（矮横屏 / 高窗口）。
        # 只判「存在」的话，把其中一处的调用改名仍会通过 —— 回归样本当场抓到。
        n_brand = shell.count('_railBrand(tall)')
        if n_brand < 2:
            errors.append(f'_rail() 里只调用了 {n_brand} 次 `_railBrand(tall)`，需要 2 次 ——'
                          '矮横屏与高窗口两条分支都要有品牌行（少一处就是一整档里左上角空着）')
    # ⚠ 必须连 `SingleChildScrollView(child: ` 一起匹配：`MyPanel(state: widget.state)`
    # 是个**子串**，自己写的 `_LocalMyPanel(state: widget.state)` 同样满足它 ——
    # 回归样本（把调用改名）当场抓到这个假通过。
    if not imports_target('lib/ui/scenes/home/home_shell.dart', shell,
                          'lib/ui/scenes/home/my_panel.dart'):
        errors.append("shell2 没有导入 my_panel.dart —— MyPanel 用不了"
                      '（这类漏 import 只在 analyze/编译时报 undefined，本机查不出来）')
    elif not re.search(r'SingleChildScrollView\(\s*(?:controller:\s*\w+,\s*)?child:\s*MyPanel\(\),?\s*\)', shell):
        errors.append('竖条底部没有用共用的 MyPanel（lib/ui/scenes/home/my_panel.dart）—— 自己再写一份'
                      '「我的位置」必然与 1.0 侧栏那份漂开')
    if 'Widget _navItem(int i, {bool rail = false})' not in shell:
        errors.append('_navItem 没了')
    else:
        seg = shell[shell.find('Widget _navItem(int i, {bool rail = false})'):]
        seg = seg[:seg.find('Widget _unreadBadge(')] if 'Widget _unreadBadge(' in seg else seg
        if '? Row(' not in seg or 'Expanded(child: label)' not in seg:
            errors.append('竖条的导航项不是「图标在左、文字在右」的一行 —— 竖排（图标在上）'
                          '是 70px 时代的形态，加宽后仍竖排就看不出「更像 1.0 的侧栏」')
    if 'Widget _unreadBadge(int unread)' not in shell:
        errors.append('未读角标没有共用（_unreadBadge）—— 底部导航与竖条各画一颗必然漂开')
    i = shell.find('Widget _topBarStrip()')
    if i < 0:
        errors.append('_topBarStrip() 没了 —— 横屏顶栏要**横贯一条**')
    else:
        seg = shell[i:i + 1800]
        if 'KeyedSubtree(' not in seg or '_barKey' not in seg:
            errors.append('_topBarStrip 没有把 _barKey 包在**整条**上 —— 地图的顶部让位量'
                          '依赖量出来的 _barH，量错会让地图控件压在顶栏下面')
        if '_labelOf(Tx.of(context)' not in seg:
            errors.append('_topBarStrip 里没有当前页标题 —— 顶栏整条空着就是「没有骨架」')
        if 'Border(bottom: BorderSide' not in seg:
            errors.append('_topBarStrip 没有下沿分隔线 —— 顶栏与内容面板是同一列的两块，'
                          '靠一条线分界才像一个框架')
    i = shell.find('Widget _pane()')
    if i < 0:
        errors.append('_pane() 没了')
    else:
        seg = code_only(shell[i:i + 900])
        if 'C.surfaceFillStrong' not in seg:
            errors.append('横屏内容面板不是实底（C.surfaceFillStrong）—— 半透明面板背后'
                          '就是地图瓦片，字和瓦片叠在一起发灰发脏')
        if 'C.sheetFill' in seg:
            errors.append('横屏内容面板又变回 C.sheetFill（半透明 + 磨砂）—— '
                          '「不如 1.0 好看」有一半出在这里')

    # ⑤ 横屏两个轴的安全区都要让（刘海在左右，不在顶部）
    for probe, why in (
        ('final safeL = pad.left + _kGutter;', '横屏没有让开左侧安全区（刘海/挖孔）'),
        ('final safeR = pad.right + _kGutter;', '横屏没有让开右侧安全区'),
    ):
        if probe not in shell:
            errors.append(f'{why} —— 少了 `{probe}`')
    # 工作区与顶栏都要用 safeL/safeR，而不是裸的 _kGutter
    n_safe = shell_code.count('safeL')
    if n_safe < 2:
        errors.append(f'只有 {n_safe} 处用了 safeL（顶栏与工作区都要用）')

    # ⑥ 面板内的宽度不许按屏幕宽度算（消息页在横屏是被装进 ≤560 的面板里的）
    msgs = code_only(read('lib/ui/scenes/messages/messages_page.dart'))
    if 'MediaQuery.of(context).size.width * 0.55' in msgs:
        errors.append('消息气泡仍按屏幕宽度取 0.55 —— 2.0 横屏下面板 ≤560'
                      '（手机常 200~280），桌面上会算成 1056 并被面板的 ClipRect '
                      '裁掉，长消息读不全')
    if 'double _availW = 0;' not in msgs:
        errors.append('消息页没有记下「消息区实际宽度」(_availW) —— 气泡宽度只能'
                      '退回按屏幕宽度算')
    if 'maxWidth: (_availW > 0' not in msgs:
        errors.append('消息气泡的最大宽度没有用 _availW 算')

    # ⑦ 地图左上信息卡（2026-12-18 起统计 + On-Air 合成一张卡）：
    # 统计一行在窄地图区必须整体缩放兜底，On-Air 行必须省略号/可点。
    i = map_code.find('Widget _mapSummaryCard(')
    j = map_code.find('Widget _mapTypeGroup(', i + 1) if i >= 0 else -1
    seg = map_code[i:j] if (i >= 0 and j > i) else ''
    if not seg:
        errors.append('_mapSummaryCard 没了（或检查器自己坏了：找不到它到 _mapTypeGroup 之间）')
    else:
        if 'FittedBox(' not in seg or 'BoxFit.scaleDown' not in seg:
            errors.append('统计那一行没用 FittedBox(scaleDown) —— 窄地图区会挤成省略号/溢出')
        if 'TextOverflow.ellipsis' not in seg:
            errors.append('On-Air 状态行没有省略号兜底 —— 长文案会撑破卡片')
        if 'onAirVisible' not in seg or 'onAirShowCard' not in seg:
            errors.append('信息卡里的 On-Air 行没有按「On-Air 可见 + 显示开关(onAirShowCard)」'
                          '判断 —— 关掉「显示 On-Air Friends」后地图仍会显示 On-Air 行')
        if 'OnAirPage()' not in seg:
            errors.append('信息卡里的 On-Air 行没有入口进 OnAirPage（重构版签名 OnAirPage()）')
    if 'railBottom' not in map_code:
        errors.append('地图左上那一列没有算出可用底边（railBottom）—— 溢出的高度没处判')
    if 'maxHeight: math.max(96.0, railBottom - topBase)' not in map_code:
        errors.append('地图左上那一列没有按可用高度限高 —— 小卡一多最下面那张会被裁掉')
    if 'physics: const ClampingScrollPhysics(),' not in map_code:
        errors.append('地图左上那一列限了高却没有滚动 —— 溢出的部分照样看不到'
                      '（用户报的「小面板溢出了也没滚动」）')

    # ⑧ 分几列只看窗口尺寸（最坏情况预留），贴底控件让位只看当帧真实几何
    #
    # 2026-11-01 改的判据（用户报的「浮层工具挡在一起了」）：列数仍然只跟窗口
    # 尺寸走，但预留改成「两道横幅全挂着时的顶部锚点」与「上报横杠出现时的
    # 底部占用」的较大值 —— 以前底部只预留 70，而它真的占到 62+38=100（再叠
    # 导航栏与安全区就更多），720 高的手机上工具列一列 478 长，正好压在上报
    # 横杠上。另外「贴底控件让不让位」不再用 `_toolbarColumns(roomWithBottom)
    # <= 3` 判（那只回答「要几列」，答不了「会不会压住」），改成直接比两个
    # 真实边缘：工具列最后一颗的下沿 + 8 必须还在贴底控件的上沿之上。
    if 'static const double topBasePad = 14;' not in toolbar_code:
        errors.append('map_toolbar.dart 里的顶部锚点没了（topBasePad）—— '
                      '工具列与贴底控件的几何都无从判断')
    # 2026-12-18：显示类工具收进堆叠面板后不再按列排，`tools.cols` 不再使用；
    # 但顶部锚点 / 贴底让位仍必须来自 MapToolbar.layout（下面两条继续守）。
    if 'final MapToolbarLayout tools = MapToolbar.layout(' not in map_code:
        errors.append('MapPage 没有那次 `MapToolbar.layout(` 调用')
    if 'roomNoBottom' in map_code:
        errors.append('又给矮窗口留了按当帧可用高度兜底的分栏支路 —— 那条里含 '
                      'bottomInset，一开 2.0 内容面板列数就变，整排按钮跟着重排')
    if 'bottomInset: navSpace - pad.bottom,' not in shell:
        errors.append('2.0 竖屏传给地图的 bottomInset 又含了内容面板 —— '
                      '一开面板地图自己的控件就被顶上去、重排（控件只该跟窗口尺寸走）')
    if ('static const double topReserve = 100;' not in toolbar_code
            or 'static const double bottomReserve = 70;' not in toolbar_code):
        errors.append('map_toolbar.dart 里的 topReserve / bottomReserve 没了 —— '
                      '分栏的预留必须有下限，否则同一块屏幕上答案会飘')
    for needle, why in (
        ('bottom: topBase + MapToolbar.height(cols),',
         '没算工具列最后一颗的下沿（bottom）—— 就不知道它压没压到贴底控件'),
        ('barsTop: height - (',
         '没算贴底控件的上沿（barsTop）—— 那才是「会不会真压住」的判据'),
        ('bool get roomForBottom => bottom + 8 <= barsTop;',
         '贴底控件让不让位不是比两个真实边缘，而是拿「要几列」当替代 —— '
         '矮屏上会叠在一起（用户报的「浮层工具挡在一起了」）'),
    ):
        if needle not in toolbar_code:
            errors.append(why)
    # 裁剪下边距只能从 tools 取：以前在 build 里另抄了一遍横杠/坐标条的高度
    if 'bottom: tools.clipBottom,' not in map_code:
        errors.append('地图浮层的裁剪下边距不是取 tools.clipBottom —— '
                      '另抄一份表达式，横杠高度一改就会落在横杠里面')
    if 'get clipBottom =>' not in toolbar_code:
        errors.append('map_toolbar.dart 里没有 clipBottom —— 贴底控件让位后'
                      '画上去的线会露在屏幕最底下')
    if '_toolbarColumns(availH' in map_code:
        errors.append('分栏又把 availH（当帧让位量）算进去了 —— 那几项一时一变，'
                      '列数会跟着横幅 / 上报横杠 / 面板重排')
    if 'roomWithBottom' in map_code:
        errors.append('又用 `_toolbarColumns(roomWithBottom)` 判贴底控件让位 —— '
                      '那只回答「要几列」，答不了「会不会压住」')
    for magic in ('availH < _kToolbarColH + 54', 'availH > 484', 'availH < 600'):
        if magic in map_code:
            errors.append(f'切回写死阈值了（{magic}）—— 加一颗钮就漏判，'
                          '贴底控件与工具列会叠在一起')

    # ⑧b 地图自己的贴右控件也要让开**右侧安全区**：横屏时系统导航栏 / 挖孔
    # 在屏幕右边（竖屏才在底部），只加 padding.bottom 会让工具列、上报横杠、
    # 底部坐标条被导航栏盖住（用户报的「横屏地图操作控件被遮挡」）。
    if 'final double padRight = MediaQuery.of(context).padding.right;' not in map_code:
        errors.append('MapPage 没有读右侧安全区（padding.right）—— 横屏时导航栏'
                      '在右侧，工具列 / 上报横杠 / 底部坐标条会被它盖住')
    for anchor, what in (
        ('right: 14 + padRight,', '工具列 / 贴底控件'),
        # 2026-11-22：左上竖列改成定宽的 `MapRail`（原来靠 `right:` 撑开、每行
        # 各自按内容伸缩，宽度参差）。列宽自己要把右侧工具列与安全区减掉，
        # 判据跟着换成那条算式。
        ('(rightGutter + padRight) -', '左上竖列'),
    ):
        if anchor not in map_code:
            errors.append(f'{what}没有让开右侧安全区（缺 `{anchor}`）—— '
                          '横屏时会被导航栏 / 挖孔遮挡')

    # ⑨ 换栏/降级不许按「朝向」判（2.0 横屏的面板只有 200~280 宽）
    if '!landscape && constraints.maxWidth < 720' in msgs:
        errors.append('消息页还在按「朝向」决定双栏 —— 2.0 横屏把消息页装进 ≤560 的'
                      '左侧面板（手机常 200~280），双栏里固定 280 的列表栏会把会话区'
                      '挤成负宽度，两栏一起溢出（「面板显示不全」）')
    if 'final narrow = constraints.maxWidth < 640;' not in msgs:
        errors.append('消息页的 narrow 没有按可用宽度判（应 `constraints.maxWidth < 640`）')
    if 'width: 280,' in msgs:
        errors.append('消息页双栏的列表栏又变回写死的 280 —— 窄容器里会挤掉会话区')
    if 'width: (constraints.maxWidth * 0.34)' not in msgs:
        errors.append('消息页列表栏宽度没有跟着容器走（应为 maxWidth * 0.34 clamp 240~280）')
    if '_compactPane = constraints.maxWidth < 520;' not in msgs:
        errors.append('消息页没有「窄容器行内降级」(_compactPane) —— 标题行那串固定宽度'
                      '的控件会撑爆 Row，右侧被裁')
    if 'child: _compactPane' not in msgs:
        errors.append('群聊标题行没按 _compactPane 拆两行 —— 5 个操作胶囊在窄面板里必然溢出')
    if 'WrapAlignment.end' not in msgs:
        errors.append('群聊操作胶囊没有换行容器（Wrap）—— 窄面板下会被裁掉')

    # ⑩ 关于页封面必须铺满（contain 会让 Logo 坐在空白上）
    about = read('lib/ui/scenes/settings/about_page.dart')
    if 'fit: tooWide ?' in about or 'final tooWide' in about:
        errors.append('关于页封面又走了 tooWide/contain 分支 —— 卡片高度上限 300、容器宽到'
                      '600，contain 会在任何 ≥600 宽的屏幕上成立：照片缩成中间一条，'
                      '两侧留空，Logo 卡坐在空白上（「logo 背景没有完全填充」）')
    i = about.find('child: Image.asset(')
    if i < 0:
        errors.append('关于页封面 Image.asset 没了')
    else:
        seg = about[i:i + 2000]
        if 'fit: BoxFit.cover,' not in seg:
            errors.append('关于页封面不是 BoxFit.cover —— 铺不满整张卡')
        if 'alignment: Alignment.center,' not in seg:
            errors.append('关于页封面没给 center 对齐 —— cover 后按顶对齐会把'
                          '主体（飞机起落架）切掉')
    # 分享弹层：标题与副标题之间必须有间隙（用户报的「APRSlocus 的下面太挤」）
    a = about.find('S.of(context).shareApp,')
    b = about.find("'APRSlocus \u00b7 v" + '$' + "{AppInfo.version}',")
    if a < 0 or b < 0 or b < a:
        errors.append('分享弹层的标题/副标题结构变了，检查器自己失效（请更新检查）')
    elif 'SizedBox(' not in about[a:b]:
        errors.append('分享弹层的标题与副标题之间没有间隙 —— 两行贴着，看着就是被挤在一起')

    if errors:
        print('横屏布局检查失败：')
        for e in errors:
            print('  -', e)
        return 1
    print(f'横屏布局 ok（贴左控件让开竖条与面板 {n_left} 处；竖条贴顶通高且可滚；'
          f'竖条宽度/品牌行/横排导航/共用角标与我的位置面板；顶栏横贯含标题与分隔线；'
          f'内容面板实底；工具列矮横屏分两列；'
          f'底部让位不含安全区；竖条卡可收缩；左右安全区都让；'
          f'面板内宽度按局部约束；统计条可降级；矮横屏按可用高度判；'
          f'消息页按宽度换栏+行内降级；关于页封面铺满）')
    return 0


if __name__ == '__main__':
    sys.exit(main())
