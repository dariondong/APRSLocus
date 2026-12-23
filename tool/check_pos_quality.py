#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""位置处理的接线与「不许回退」检查。

背景与口径（v1.6.147 定下，改动前先读这段）：

  代码里现在有**两件不同的事**，检查它们的方式完全相反 ——

  ① **自己的位置**（`SelfFixFilter` 静止防抖、精度显示、精度圈）—— **要守住**。
     它们是每天看得见的东西，漏接线就是「功能悄悄不生效」，编译与 analyze 都不报。

  ② **接收台站的位置质量层**（报文去重、位置时间戳判旧帧、速度门控、模糊位置的
     不确定圈、轨迹平滑、推测定位）—— **要拦住不许回来**。
     v1.6.145 加过，v1.6.147 按用户反馈（「不要给别人加防抖，浪费」）全部撤掉，
     因为它们的代价发生在**绘制期**：轨迹平滑每次重绘重建整条列表、推测定位每秒
     对每个可见台站算三角函数、那一层还每秒强制重绘，而它叠在磨砂面板的离屏模糊上
     （面板一展开就每帧重算）。收益却是「别人的点准不准」。

  所以本脚本对 ① 做「必须存在」断言，对 ② 做「必须不存在」断言。
  想把 ② 加回来，请先在 CHANGELOG 里回答「它能省下多少帧」——
  这条检查就是那道门槛，不是随手可以删掉的麻烦。
"""
import io
import os
import re
import sys

from needle_helpers import lib_text

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read(rel):
    return io.open(os.path.join(ROOT, rel), encoding='utf-8').read()


def main() -> int:
    errors = []

    def need(rel, needle, why):
        hay = lib_text() if rel == 'lib/state.dart' else read(rel)
        if needle not in hay:
            where = 'lib/ 下（迁移期位置无关）' if rel == 'lib/state.dart' else rel
            errors.append(f'{where} 里找不到 `{needle}` —— {why}')

    def forbid(rel, needle, why):
        hay = lib_text() if rel == 'lib/state.dart' else read(rel)
        if needle in hay:
            where = 'lib/ 下（迁移期位置无关）' if rel == 'lib/state.dart' else rel
            errors.append(f'{where} 里出现了 `{needle}` —— {why}')

    state = lib_text()
    map_page = read('lib/ui/scenes/map/map_page.dart')

    # ═══════════ ① 自己的位置：必须接线完整 ═══════════

    # accuracy 从原生接回 Dart（以前原生算了、Dart 侧没读，等于白算）
    need('lib/data/platform/location_service.dart', "(event['accuracy'] as num?)?.toDouble()",
         '原生上报的 accuracy 没被解析（精度信息在传输途中丢掉了）')
    need('lib/data/platform/location_service.dart', 'String source,\n    int? satellites,\n  )?\n  onFix;',
         'onFix 回调签名缺 source / satellites 参数')
    need('lib/data/platform/location_service.dart', "(event['provider'] as String?) ?? ''",
         "原生发的 provider 没被解析 —— 上层就分不出「GPS 实测」和「基站/Wi-Fi "
         '粗定位」，用户报的「网络让定位飞来飞去」会原样回来')
    need('lib/state.dart', 'String source,\n',
         'AppState._onFix 没接收 source')
    need('lib/state.dart', 'myAccuracy = coarse',
         'myAccuracy 没有区分粗定位（会照抄系统那个过于乐观的 accuracy）')
    need('lib/state.dart', 'myFixCoarse = coarse;',
         'myFixCoarse 没落库 —— 界面无法区分粗定位与 GPS')

    # 卫星数（用户要求「定位上报里带上识别的卫星数」）：同样要**两条路都接回 Dart**，
    # 与 accuracy / source 是同一类漏接 —— 原生算了、模组发了，Dart 侧没读就白算。
    need('lib/data/platform/location_service.dart', "(event['satellites'] as num?)?.toInt()",
         '原生上报的 satellites 没被解析（卫星数在传输途中丢掉了）')
    need('android/app/src/main/kotlin/com/aprslocus/aprslocus/LocationService.kt',
         '"satellites" to',
         'Android 侧没有把卫星数发上来（机型 extras 缺失时还要回退 GnssStatus）')
    need('lib/state.dart', 'if (!lastKnown) _mySats = satellites;',
         '_onFix 没有接住原生给的卫星数（缓存点的颗数不算）')
    need('lib/state.dart', 'satellites: fix.satellites,',
         '外接 GPS 模组 GGA 的卫星数没有传给 _ingestExternalFix')
    need('lib/domain/beacon/beacon_coordinator.dart',
         'if (beaconIncludeSats && (sats ?? 0) > 0) {\n'
         '      parts.add(\'SAT=$sats\');',
         '信标里没有把卫星数带上 —— 或者写成了「发 SAT=0」（收端会读成「一颗星都没有」）')

    # 外置 GPS 接管手机定位：只能「待机」（切原生模式），**不能停服务**。
    #
    # 用户报的「断开外置 GPS 后自动上报停了、手动上报只有报文没有位置」：
    # `LocService.stop()` 会把前台服务、WakeLock 与定位事件订阅一起拆掉，退到后台
    # 之后系统随即冻结 Dart 隔离区 —— APRS-IS 连接静默死掉、信标定时器停摆，
    # 而界面上的「已连接」还亮着。这几条断言编译与 analyze 都过得去，错了只会
    # 表现成「后台悄悄不发了」，只能靠 CI 钉住。
    need('lib/state.dart', 'unawaited(_loc.pauseForExternal());',
         '外置 GPS 接管时没有用「待机」—— 停了前台服务就会丢掉后台生存能力')
    need('lib/state.dart', '? await _loc.resumeFromExternal()',
         '外置 GPS 失效后没有把手机采样接回来（服务一直在，不用重启）')
    need('lib/state.dart', 'await startTracking();',
         '外置 GPS 失效后没有兵分两路：服务已经不在了必须真的起一遍')
    need('lib/data/platform/location_service.dart', "'setLocationMode', {'mode': 'keepalive'}",
         'pauseForExternal 没把原生模式切成 keepalive（就停不了采样）')
    forbid('lib/state.dart', '_phoneGpsPaused = true;\n      loc.stop();',
           '外置 GPS 接管时还在停前台服务 —— 后台连接与信标定时器会静默失效')

    # 启动自动定位**不许**依赖一个固定延时：`_loadPrefs()` 慢过它就静默失效，
    # 界面永远停在「已保存位置」，只有手动切一次模拟位置再切回来才恢复。
    # 用户报的就是这个，而且它不报错、不告警 —— 只能钉在这里。
    need('lib/state.dart', 'await _waitInitialized();',
         '启动自动定位没有等初始化落地 —— 加载慢过固定延时就会整条失效')
    forbid('lib/state.dart', 'if (_disposed || !initialized) return;',
         '启动自动定位又退回「按固定延时判一次初始化」—— 加载慢就永远停在已保存位置')
    need('lib/state.dart', 'Future<void> _waitInitialized() async {',
         '缺少 _waitInitialized：没有「等初始化落地」的实现')

    # GPS 采样间隔（用户要求：「定位上报，用户可自调 GPS 采样率」）：
    # 这条链有三段 —— 偏好 → 定位服务 → 原生 requestLocationUpdates。
    # 少任何一段都变成「能选、但不生效」，而界面上完全看不出来。
    # 2026-11-01：省电模式会把间隔压到不低于 30 秒，所以这里落的是**生效值**
    # （`effectiveGpsIntervalSec`），不再是用户自己选的那一档。判据仍钉着「偏好
    # 里的采样间隔必须交给定位服务」这件事，只是现在多了一层省电换算。
    need('lib/state.dart', '_loc.samplingMs = effectiveGpsIntervalSec * 1000;',
         '偏好里的采样间隔没交给定位服务（启动时仍是默认 1 秒）')
    need('lib/state.dart', 'int get effectiveGpsIntervalSec =>',
         '没有 effectiveGpsIntervalSec —— 省电模式对采样间隔的换算没有单一口径')
    need('lib/state.dart', 'unawaited(_loc.setSampling(effectiveGpsIntervalSec * 1000));',
         '改采样档位时没有走生效值（省电模式下不生效）')
    need('lib/data/platform/location_service.dart', "'intervalMs': samplingMs",
         'startService 没把采样间隔带上 —— 原生侧会退回写死的 1 秒')
    need('lib/data/platform/location_service.dart', "'setSampling', {'intervalMs': ms}",
         '运行中改采样间隔没有通道入口（要重启定位才生效）')
    need('android/app/src/main/kotlin/com/aprslocus/aprslocus/LocationService.kt',
         'LocationManager.GPS_PROVIDER, gpsIntervalMs, 5f',
         '原生侧又用回写死的采样间隔 —— 用户选的那一档不生效')
    need('android/app/src/main/kotlin/com/aprslocus/aprslocus/LocationService.kt',
         'fun setSamplingStatic(ms: Int)',
         '原生侧没有运行中调采样间隔的入口')
    need('lib/ui/scenes/system/app_widget_sync.dart',
         'unawaited(_vm.ensureLocationRunning());',
         '回到前台没有补一次定位检查 —— 漏掉一次启动就再也恢复不了')
    # 外接 GPS 模块**启用着但早已断流**时，不准再拿它当挡粗点的理由：
    # 室内/纯网络模式下那等于永远没有位置（同一个用户报告的另一半）。
    forbid('lib/state.dart', 'if (coarse && nmeaGpsOn) return;',
           '模块只要启用就挡掉所有网络定位 —— 断流之后位置再也回不来')

    # 粗定位（网络/基站）的两道闸：缺任何一道，标记都会在 GPS 一闪一断时横跳。
    #
    # 闸的阈值在**策略层**（这两个常量），而原生 LocationService.kt 里的
    # NET_FALLBACK_GAP_MS=20s 只是**传输层**的「别刷屏」门槛 —— 两者是不同的事，
    # 不要为了「看起来一致」把它们对齐：20s 一断就用粗点顶上去，正是横跳的成因。
    need('lib/state.dart', 'final coarse = !lastKnown && '
         "(source == 'network' || source == 'passive');",
         '粗定位判定没了（网络/被动定位会被当成 GPS）')
    need('lib/state.dart', 'if (gapSec < _kCoarseHoldSec || jumpKm > _kCoarseJumpKm) {',
         '粗定位的两道闸（GPS 新鲜度 / 自身位移）没了 —— 「飞来飞去」会回来')
    need('lib/state.dart', 'static const int _kCoarseHoldSec = 300;',
         '粗定位的 GPS 新鲜度门槛没了/被改成了别的值（v1.6.163 定为 300s：'
         '粗点不再自动上报，只做「GPS 真没了」时的分钟级兜底）')
    need('lib/state.dart', 'static const double _kCoarseJumpKm = 3.0;',
         '粗定位的自身位移上限没了/被改了（v1.6.163 收到 3.0：基站/Wi-Fi 的'
         '单跳误差本来就在公里级，8km 等于不设防）')
    need('lib/state.dart', 'static const double _kCoarseAccuracyFloorM = 300.0;',
         '粗定位的精度显示下限没了/被改了 —— 精度圈会画得跟 GPS 一样小'
         '（比不画更骗人）')
    # 粗点绝不许：进防抖滑窗、推进跳变参照点、写轨迹/历史台账
    need('lib/state.dart', 'final out = (lastKnown || coarse)',
         '粗定位点进了静止防抖滑窗 —— 会把中位数拉跑')
    need('lib/state.dart', 'if (!coarse) {\n      _host.locationFilterPosition(outLat, outLng);',
         '粗定位点仍在推动 APRS-IS 过滤中心 —— 过滤串按 0.01° 取整，粗点漂移'
         '越过一条边界就会触发一次整链路 reconnect（见 _refreshFilter）')
    # 粗点绝不许自动上报（v1.6.163 用户明确要求「网络定位时不自动发定位包」）
    #
    # ⚠ v1.6.177 改过这条：用户要「信标上报页留一个按钮，可开启强制接受网络
    # 定位自动上报」。判据于是从「排除粗点」升级成「**默认**排除粗点，唯一的
    # 例外是那个用户显式开关」—— 守的还是同一件事：不许**代码**替用户默认把
    # 一个偏几百米的坐标发出去。
    need('lib/state.dart',
         "      (!_myFixCoarse() || beaconForceCoarse || _locationMode() == 'network') &&",
         'canAutoBeacon 不再默认排除粗定位 —— 网络定位下会自动发出一个偏几百米'
         '的坐标（收端看到的是一条乱跳的轨迹）。只允许两种**用户显式选择**的例外：'
         "beaconForceCoarse，或纯网络定位模式（locationMode == 'network'）")
    # 开关打开时**不能**退回普通的 counting：界面上会变成一个正常的绿色倒计时，
    # 用户再也看不出「现在发出去的是网络定位」（两者常差几百米）。
    #
    # 纯网络模式例外：位置本来就只能来自网络（用户显式选择），此时走普通倒计时
    # 才是诚实的 —— 它不是「粗点被放行」，而是「没有别的定位可用」。
    need('lib/state.dart',
         "    if (_myFixCoarse() && _locationMode() != 'network') {\n      return beaconForceCoarse\n          ? BeaconPhase.coarseForced\n          : BeaconPhase.coarseFix;\n    }",
         'beaconPhase 的粗定位分支没了/被拆散 —— 要么界面继续显示一个不会生效的'
         '倒计时（老毛病），要么强制档与普通倒计时混成一样（看不出发的是粗坐标）')
    need('lib/state.dart', 'coarseFix,', 'BeaconPhase 里没有 coarseFix 枚举项')
    need('lib/state.dart', 'coarseForced,',
         'BeaconPhase 里没有 coarseForced 枚举项 —— 强制接受网络定位时无法与正常'
         '倒计时区分（界面会显示成一切正常）')
    # 这个开关只放开「自动上报」，**绝不许顺手放宽位置质量闸**：
    # 否则地图/轨迹会重新「飞来飞去」（v1.6.163 修的就是它）。
    for probe, why in (
        ('if (coarse && _host.garminOn) return;',
         '粗定位点又允许覆盖佳明给的位置了 —— 会拿基站质心替换手表的位置'),
        ('if (gapSec < _kCoarseHoldSec || jumpKm > _kCoarseJumpKm) {',
         '粗定位的两道闸（GPS 新鲜度 / 自身位移）被绕过 —— 这个开关不该影响它们，'
         '「飞来飞去」会回来'),
        ('if (!coarse) {\n      _host.locationFilterPosition(outLat, outLng);',
         '强制开关放开了「粗点推动 APRS-IS 过滤中心」—— 过滤串按 0.01° 取整，'
         '粗点漂移越过一条边界就会触发一次整链路 reconnect'),
    ):
        need('lib/state.dart', probe, why)
    # 开关本身要落盘 + 进备份：丢了它，换机后自动上报会静默变回「一直不报」，
    # 而用户很可能正是因为设备没有 GPS 才需要它。
    need('lib/state.dart', "setBool('beaconForceCoarse', beaconForceCoarse);",
         'beaconForceCoarse 没落盘 —— 重启后开关回到默认关，用户以为设置没生效')
    need('lib/model/backup.dart', "'beaconForceCoarse'",
         'beaconForceCoarse 没进备份白名单 —— 换机后这个选择会丢')
    # ── 开关的**接线**：字段/逻辑对了，但控件没接上照样等于没做 ──
    # 编译、analyze、测试都不会因此失败，用户看到的只是「页面里没这个选项」
    # 或「拨了不动」—— 本仓库已有多次「功能写好了但没接上」的前科。
    need('lib/ui/scenes/settings/settings_pages.dart', 'SettingsSwitch(\n                  S.of(context).beaconForceCoarse,',
         '信标上报页上没有这个开关 —— 功能等于不存在')
    need('lib/ui/scenes/settings/settings_pages.dart', 'onChanged: _vm.setBeaconForceCoarse,',
         '开关没接上 setter —— 拨了不会生效（编译全绿，只是没用）')
    need('lib/ui/scenes/settings/settings_pages.dart',
         'if (st.beaconPhase == BeaconPhase.coarseForced)',
         '开着强制且当前就是粗点时没有如实提示 —— 页面上的倒计时与 GPS 正常时'
         '一模一样，用户看不出「正在发一个偏几百米的坐标」')
    need('lib/state.dart', 'if (!lastKnown && !coarse) {',
         '粗定位点会推进跳变守卫的参照点（GPS 回来时会被误判成跳变）')
    need('lib/state.dart', '    if (!lastKnown &&\n        !coarse &&\n        !still &&',
         '粗定位点能写进自己的轨迹与历史台账')
    if "coarse ? '网络定位（粗）'" not in state:
        errors.append('粗定位时没有如实的 locStatus —— 用户会以为 GPS 坏了')

    # ── 上报闸：只有**本轮重新拿到**的定位才允许上报（本次改动）──
    #
    # 背景（用户要求）：系统（GPS 或网络定位）**每次启动都会把上一次的位置
    # 默认交回来**，磁盘上还存着上次的 myLat/myLng —— 于是「定位根本没开」时
    # myHasFix 就已经是 true、坐标是旧的。拿它上报，等于在没有任何新定位的
    # 情况下向全网宣告一个错坐标（用户报的正是这个）。
    #
    # 所以必须有一个「本轮是否已重新拿到定位」的闸，**自动与手动上报都要过它**：
    # 只加在自动那条上是不够的 —— 用户点「立即上报」时那个旧坐标照样会发出去。
    need('lib/state.dart', 'bool get myPositionReportable =>',
         '没有「本轮已重新定位」的上报闸（myPositionReportable）—— '
         '会把上次保存的位置当成现在的位置发出去（用户报的正是这个）')
    need('lib/state.dart', 'bool _pendingSavedPos = false;',
         '「只是上次保存的位置」这一位没了（见 _pendingSavedPos）')
    need('lib/state.dart',
         "_pendingSavedPos = true;\n      _locStatus = '已保存位置';",
         '「已保存位置」没有标记为「本轮尚未定位」—— 上报闸会误开')
    # 模拟位置（手动定位）模式：保存的坐标**就是**用户选定的坐标，不是
    # 「上一次的实时定位」。启动时若照搬上面那套「先关着上报闸」，而 GPS 自动
    # 定位路径又会被 useSimLocation 挡掉，上报闸就永远开不了 —— 界面一直显示
    # 「等待定位」，用户必须再点一次「应用坐标」才恢复（用户报的正是这个）。
    need('lib/state.dart',
         'if (_useSimLocation && lat != null && lng != null) {\n'
         '      _pendingSavedPos = false;\n'
         "      _locStatus = '模拟位置';",
         '启动时没有为模拟位置放行保存的坐标 —— 手动定位必须再点一次'
         '「应用坐标」才会生效（用户报的正是这个）')
    need('lib/state.dart', 'if (!lastKnown) _pendingSavedPos = false;',
         '_onFix 没有在本轮真实定位时打开上报闸（lastKnown 缓存点不算）')
    need('lib/state.dart',
         'bool get canAutoBeacon =>\n      connected &&\n      beaconEnabled &&\n'
         '      myPositionReportable &&',
         'canAutoBeacon 没用 myPositionReportable —— '
         '「上次保存的位置」也会被自动发出')
    beacon = 'lib/domain/beacon/beacon_coordinator.dart'
    need(beacon,
         'BeaconSendResult _sendBeaconNow({bool force = false}) {\n'
         '    if (!myPositionReportable) {\n'
         '      return const BeaconSendResult(BeaconSendStatus.waitingFix);',
         '手动「立即上报」没有过 myPositionReportable —— 会发出一个错位置'
         '（这正是用户报的「定位没开却报出错误位置」）')
    need(beacon, 'if (!force && !beaconEnabled) {\n'
         '      return const BeaconSendResult(BeaconSendStatus.rejected);',
         '自动上报关闭时需要在组包前返回')
    need('lib/state.dart',
         'if (!myPositionReportable) return BeaconPhase.waitingFix;',
         'beaconPhase 没有把「还没本轮定位」报成等待定位 —— '
         '界面会显示一个照走的倒计时，到点却什么都不发')
    need('lib/state.dart', 'if (canAutoBeacon && myPositionReportable) {',
         'tick 里的自动上报没有再过一次 myPositionReportable')
    # 手动上报的老闸是 `myHasFix`，**不许**退回去（它就是漏洞本身）
    forbid('lib/state.dart', 'if (!myHasFix) return;\n    if (!force',
           '手动上报又退回按 myHasFix 放行 —— 上次保存的位置会被发出去')
    # UI 侧：按钮必须与上报闸同源，否则会弹一条假的「已发送」。
    need('lib/ui/scenes/home/my_panel.dart', 'final fix = st.myPositionReportable;',
         '主页按钮没有按上报闸显示 —— 只有保存位置时会显示「立即上报」'
         '并弹「已发送」，其实什么都没发')
    need('lib/ui/scenes/home/my_panel_view_model.dart',
         'myPositionReportable: _location.myPositionReportable,',
         '主页 VM 没有把上报闸同步进状态 —— 界面与上报闸会漂开')

    # ── 连接后手动确认才上报（本次改动）──
    #
    # 用户要求：无论用哪种方式定位，**连上服务器后不要自动上报**，必须由用户
    # 手动点一下正式的「开始上报」按钮、确认坐标有效之后才开始。否则一连上就
    # 抢在用户看清坐标之前把位置发出去。
    need('lib/state.dart', 'bool _beaconArmed = false;',
         '没有「本次连接已确认开始上报」的闸（beaconArmed）—— '
         '连上后会自动上报，用户要求手动确认后才开始')
    need('lib/state.dart', '  bool get canAutoBeacon =>\n      connected &&\n'
         '      beaconEnabled &&\n'
         '      myPositionReportable &&\n'
         '      beaconArmed &&',
         'canAutoBeacon 没有过 beaconArmed —— 连上后未确认就会自动上报')
    # 作废确认只认「计划内」的连接变动（用户自己的连接/断开/恢复出厂）；
    # **计划外**的掉线自愈必须保留确认 —— 用户 2026-10-14：
    # 「如果是计划外断开，可以直接重连」。
    need('lib/state.dart',
         'void plannedLinkChange({required bool disconnecting}) {\n'
         '    userDisconnected = disconnecting;\n'
         '    _onSetBeaconArmed?.call(false);',
         '没有 _plannedLinkChange —— 用户自己点连接/断开时不会作废上报确认，'
         '新连接会继承上一次的确认，又变成「连上就自动上报」')
    need('lib/state.dart', '    if (anyLinkUp) {\n'
         '      plannedLinkChange(disconnecting: true);\n'
         '      _reconnectAttempt = 0;',
         'toggleConnect 的断开分支没走 _plannedLinkChange —— 手动断开后确认还留着')
    need('lib/state.dart', '    plannedLinkChange(disconnecting: false);\n'
         '    await connectAll();',
         'toggleConnect 的连接分支没走 _plannedLinkChange —— 用户自己发起连接'
         '会继承上一次的确认，变成「连上就自动上报」')
    # 老写法：connected 一翻转就复位 —— 计划外的掉线自愈（链路抖动、自动重连、
    # 换发射来源）会抹掉用户已做的确认，界面与常驻通知于是反复跳回
    # 「待确认上报」（用户报的 bug）。不许回来。
    forbid('lib/state.dart', 'if (connected != wasConnected) {\n'
           '      beaconArmed = false;',
           '_setLinkUp 又在连接翻转时复位 beaconArmed —— 计划外断开会把用户'
           '已做的确认抹掉，「反复弹出待确认上报」会回来')
    need('lib/state.dart', 'if (!beaconArmed) return BeaconPhase.needConfirm;',
         'beaconPhase 没有把「还没点开始上报」报成 needConfirm —— '
         '界面会显示一个照走的倒计时，到点却什么都不发')
    need('lib/state.dart', 'void beginReporting() {',
         '没有 beginReporting —— 「开始上报」按钮没有入口')
    need('lib/state.dart', '  needConfirm,\n  coarseFix,',
         'BeaconPhase 少了 needConfirm 这一档')
    # UI 侧：正式按钮必须真的出现，且与 beaconArmed 同源。
    #
    # 2026-10-24 改：它不再整块取代模式开关（那样首页会有一段时间看不到
    # 自动/单次），而是与开关并排；判据改为一对（连着 + 本次还没确认 + 自动开着）。
    need('lib/ui/widgets/common_widgets.dart',
         'state.connected && !state.beaconArmed && state.beaconEnabled;',
         'ReportActions 没有「开始上报」按钮 —— 用户无处确认上报')
    need('lib/ui/widgets/common_widgets.dart',
         'children: [toggle, const SizedBox(width: 6), action],',
         'ReportActions 把模式开关从动作按钮旁边摘掉了 —— 首页又会只剩一个'
         '「立即上报」，想再开自动就得回设置页')
    need('lib/ui/widgets/common_widgets.dart', 'state.beginReporting();',
         '「开始上报」按钮没有调用 beginReporting')

    # 静止防抖
    need('lib/state.dart', '_selfFilter.feed(', '静止防抖滤波器没接上')
    need('lib/state.dart', 'final SelfFixFilter _selfFilter',
         '静止防抖滤波器实例没定义')
    need('lib/utils/pos_quality.dart', 'class SelfFixFilter {',
         'SelfFixFilter 没了（自己的静止防抖靠它）')

    # 轨迹抽稀：自己用自适应门限（固定 20m 在步行时太粗、高速时太细）
    need('lib/state.dart', 'PosQuality.trackMinDistM(', '自己轨迹没按速度自适应抽稀')

    # 弱信号下的轨迹（用户要求）：卫星少 / 精度差时把点放稀，差到没法用就不记，
    # 等下一次有效定位；开了「强制网络上报」则照记不误。
    need('lib/utils/pos_quality.dart',
         'static bool weakFix({int? sats, required double accuracyM})',
         '弱信号判据（PosQuality.weakFix）没了 —— 卫星弱时轨迹又会堆成一坨')
    need('lib/state.dart', 'final weakGate = weak && !_host.beaconForceCoarse;',
         '弱信号轨迹门限没接上，或者没尊重「强制网络上报」这个开关')
    need('lib/state.dart', 'PosQuality.weakSkipAccuracyM',
         '精度差到没法用时没有跳过落点（会画出方向都错的轨迹）')
    forbid('lib/state.dart', 'haversine(last.lat, last.lng, lat, lng) > 0.02',
           '自己轨迹的固定 20m 门限又回来了（应改为按速度自适应）')

    # 「还会不会跳回初始点」的两条闸门
    need('lib/state.dart', 'if (lastKnown && _hadLiveFix) {',
         '缓存位置闸门没了 —— 前台服务重启后，几分钟前的缓存点会把标记拉回旧位置')
    need('lib/state.dart', 'haversine(_lastFixLat!, _lastFixLng!, lat, lng)',
         '跳变守卫的参照点不是「上次可信位置」（静止久了会失效）')
    need('lib/state.dart', 'void _resetSelfFix() {', '定位状态复位方法没了')
    n_reset = state.count('_resetSelfFix();')
    if n_reset < 3:
        errors.append(f'_resetSelfFix() 只被调用 {n_reset} 次 —— 停止定位 / '
                      f'切模拟位置 / 清空数据三处都要复位（要 ≥3）')
    clear_ok = False
    _pos = 0
    while True:
        i = state.find('void clearAllData() {', _pos)
        if i < 0:
            break
        if 'myTrack.clear();' in state[i:i + 400]:
            clear_ok = True
            break
        _pos = i + 1
    if not clear_ok:
        errors.append('clearAllData() 没清 myTrack —— 清空数据后自己的轨迹会残留')

    # 自己的精度圈（只在数据变化时重绘，不按秒重绘）
    need('lib/ui/scenes/map/map_page.dart', 'class _MyAccuracyPainter', '自己的精度圈画笔没了')
    need('lib/ui/scenes/map/map_page.dart', 'painter: _MyAccuracyPainter(',
         'precision 圈没挂进地图 Stack')

    # locStatus 白名单：所有赋值过的状态串都必须已登记
    # ⚠ 不能只抓 `locStatus = 'xxx';` —— 三元表达式里的字面量会全漏掉
    #   （第一版就是这么写的，结果恰好漏掉了新加的 '静止'）
    # 2026-12-17：MapState 构造函数命名参数里的 `this.locStatus = '...'` 不是 locStatus 赋值，
    # 且 `=>` getter 也不该被当成赋值；限制为同一行、非 this./成员的 `locStatus = ...;`（`_locStatus` 私有字段仍照抓）。
    status_vals = set()
    for m in re.finditer(r'(?<![A-Za-z0-9.])locStatus\s*=(?!>)\s*([^;\n]+);', state):
        for lit in re.findall(r"'([^']+)'", m.group(1)):
            if lit:
                status_vals.add(lit)
    for probe in ('未定位', '已定位', '静止'):
        if probe not in status_vals:
            errors.append(f'检查器未能从代码里抽到状态串 {probe} —— '
                          '状态白名单检查已失效（它自己就是坏的）')
    widgets = read('lib/ui/widgets/common_widgets.dart')
    for v in sorted(status_vals):
        if f"value == '{v}'" not in widgets:
            errors.append(f"locStatus 新增了 '{v}' 但 widgets.dart 的 "
                          f'localizedLocationStatus 里没登记 —— 非中文界面会漏出中文')

    # ═══════════ ② 接收台站的质量层：必须不存在 ═══════════
    #
    # 这里拦的是「绘制期开销」那一类。每包只算一次的 O(1) 校验也在内 ——
    # 用户要的是接收侧整体回到朴素行为，不区分成本。
    RECEIVER_FORBIDDEN = [
        ('lib/state.dart', 'PosQuality.dedupe(', '接收侧报文去重'),
        ('lib/state.dart', 'PosQuality.bodyOf(', '接收侧报文指纹'),
        ('lib/state.dart', 'FixGate(', '接收侧速度门控'),
        ('lib/state.dart', 'FixVerdict.', '接收侧门控判定'),
        ('lib/utils/pos_quality.dart', 'class FixGate', '接收侧速度门控类'),
        ('lib/utils/pos_quality.dart', 'coastOf(', '接收侧推测定位'),
        ('lib/utils/pos_quality.dart', 'ambiguityRadiusM(', '接收侧模糊圈半径'),
        ('lib/utils/pos_quality.dart', 'smoothForDraw(', '轨迹平滑（每帧重建列表）'),
        ('lib/utils/pos_quality.dart', 'maxSpeedKmh(', '接收侧速度上限判据'),
        ('lib/ui/scenes/map/map_page.dart', 'smoothForDraw(', '地图上还在做轨迹平滑'),
        ('lib/ui/scenes/map/map_page.dart', 'coastOf(', '地图上还在算推测位置'),
        ('lib/ui/scenes/map/map_page.dart', 'ambiguityRadiusM(', '地图上还在画台站模糊圈'),
        ('lib/ui/scenes/map/vector_map.dart', 'smoothForDraw(', '矢量地图还在做轨迹平滑'),
    ]
    for rel, needle, what in RECEIVER_FORBIDDEN:
        forbid(rel, needle,
               f'{what}在 v1.6.147 已撤掉（绘制期开销换不来别人的点更准，'
               f'见 pos_quality.dart 顶部）。要加回来请先说明它能省下多少帧')
    # Station 也不许再挂这两个字段
    forbid('lib/model/station.dart', 'DateTime? fixTime;', 'Station.fixTime（接收侧时序）')
    forbid('lib/model/station.dart', 'int ambiguity;', 'Station.ambiguity（接收侧模糊度）')

    # 接收侧必须仍是「位移 > 20m 记一点」的朴素行为
    if ('p.lat, p.lng) > 0.02' not in state and
            'p.lat, p.lng) > 0.02' not in
            read('lib/domain/station/station_coordinator.dart')):
        errors.append('lib/domain/station/station_coordinator.dart 里找不到接收台站的朴素抽稀（位移 > 20m）—— '
                      '要么被改成别的判据了，要么这段被删了')

    if errors:
        print('位置处理检查失败：')
        for e in errors:
            print('  -', e)
        return 1
    print(f'位置处理 ok（自己侧接线完整；接收侧已回退为朴素行为；'
          f'{len(status_vals)} 个定位状态串已登记）')
    return 0


if __name__ == '__main__':
    sys.exit(main())
