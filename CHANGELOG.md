# 更新日志

## [2.3.11] - 2026-12-31

2.3.11 合入 #144：K10 一键配置方案改为本机保存，蓝牙回连后核对设备与参数再恢复短信、中继、ACK 与跟随信标；同时修复切换其他模式后重启仍回到卫星模式，新增红金「新年」主题与 2027 新年公告。

### 新增 / 改进

- **#144 K10 向导配置保存与回连恢复**：一键配置方案保存在本机，意外断线后回连时核对设备、固件与 APRS 参数，再恢复已启用的短信、中继、ACK 和跟随信标；冷启动遵循既有策略，主动连接重置退避；连接中可解绑，晚到的连接结果会作废；全局 iGate 设置与 K10 会话授权分开保存。旧版未保存完整方案的配置需重新应用一次向导（感谢 guanzi008）。
- **卫星模式持久化修复**：切换到精简、轻量、经典或 2.0 模式时，同步关闭并持久化卫星模式；重启后保持最后选择的模式，不再回到卫星模式。
- **新年主题**：主题预设新增深色红金「新年」限定主题，可在「设置 → 主题 → 预设」选择。
- **2027 新年公告**：公告与官网同步更新为「2027 新年好」及感谢语；App 内公告横幅与官网公告区均已生效。

### 已包含

- **2.3.10**：宝锋 BF_Writer K 头蓝牙写频器（#143）、PC 地图与持久化优化（#142）、桌面滚轮与设置页内边距（#141）、服务器断联重连修复、地图图层菜单避让状态栏、气压上报默认关闭。
- **2.3.9**：台站/轨迹/短信 SQLite 增量存储、APRS 后台解析、K10 与地图优化（#128、#130–#140）。
- **2.3.8**：奥维自定义地图与二维码导入（#129）、全离线模式、安卓气压计 `BARO`、移除下载安装包签名校验。
- **2.3.7 及更早**：GPS 调试记录、K10/地图 PR、传感器静止判定、音频与热力图修复。

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.11] - 2026-12-31 (English)

2.3.11 merges #144: K10 one-tap setup plans are now stored locally and, after a Bluetooth reconnect, the app checks the device and APRS settings before restoring SMS, relay, ACK and follow-beacon tasks. It also fixes switching away from satellite mode not persisting across restarts, and adds the red-and-gold New Year theme plus the 2027 New Year announcement.

### Added / Improved

- **#144 K10 setup persistence and reconnect restore**: one-tap setup plans are saved on device; after an unexpected drop the app checks device, firmware and APRS settings before restoring enabled SMS, relay, ACK and follow-beacon tasks. Cold start follows the existing startup policy; manual connects reset backoff; unbinding during connect cancels pending attempts and ignores late results; global iGate settings and K10 session grants are stored separately. Older installs without a saved full plan need to apply the wizard once again (thanks guanzi008).
- **Satellite mode persistence fix**: switching to Lite, Light, Classic or 2.0 now also turns off and persists satellite mode, so the last chosen mode survives a restart instead of reverting to satellite mode.
- **New Year theme**: a dark red-and-gold festive "New Year" preset under Settings → Theme → Presets.
- **2027 New Year announcement**: in-app notice and website announcement now read "Happy New Year 2027" with thanks.

### Included

- **2.3.10**: Baofeng BF_Writer K-head Bluetooth programmer (#143), PC map and persistence improvements (#142), desktop wheel and settings padding (#141), server reconnect fix, map layer menu safe area, pressure reporting off by default.
- **2.3.9**: incremental SQLite storage for stations/tracks/messages, background APRS parsing, K10 and map improvements (#128, #130–#140).
- **2.3.8**: Ovital custom maps and QR import (#129), full-offline mode, Android barometer `BARO`, removal of download-package signature verification.
- **2.3.7 and earlier**: GPS debug log, K10/map PRs, sensor-assisted stationary detection, audio and heatmap fixes.

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.3.10] - 2026-12-27

2.3.10 合入 3 个 PR（#141–#143），并修复服务器断联后重连卡住、地图图层菜单顶到状态栏，同时把安卓气压上报改为默认关闭（可手动开启）。另同步官网开屏动画与 APRS.CN 友链。

### 新增 / 改进

- **#143 宝锋 BF_Writer K 头蓝牙写频器**：支持 FF00 FF02/FF01 + AE10 波特率协议，可在 App 内直接写频（感谢 wyluk30）。
- **#142 PC 端地图渲染与持久化优化**：优化 PC 地图渲染、降低台站数据逐包写盘频率，并清理历史 Preference 配置体积膨胀（感谢 ju1c3rSH）。
- **#141 桌面端滚轮与设置页**：桌面端鼠标滚轮加入平滑插值，设置页内容增加内边距（感谢 ju1c3rSH）。
- **服务器断联重连修复**：修复重连定时器在连接尝试进行中被跳过导致永不重连的问题；服务器连接增加 12 秒超时并在结束/异常时复位连接中状态；APRS worker 异常退出后自动重新拉起并重连；补充断联自动重连、连接超时与 worker 断线测试。
- **地图图层面板避让状态栏**：图层筛选与底图菜单改为按地图实际屏幕位置定位，不再溢出到状态栏（经典/简洁布局下生效）。
- **气压上报默认关闭**：新装用户默认不附带 `BARO`；已安装 2.3.8/2.3.9 的用户升级后首次启动会一次性关闭旧默认值，之后手动开启会保持。没有气压计或有效读数时仍不会发送。
- **官网**：进入加载页改为全屏深蓝 Logo 开屏动画；官网友链加入 APRS.CN（方形图标）。

### 已包含

- **2.3.9**：台站/轨迹/短信 SQLite 增量存储、APRS 后台解析、K10 与地图优化（#128、#130–#140）。
- **2.3.8**：奥维自定义地图与二维码导入（#129）、全离线模式、安卓气压计 `BARO`、移除下载安装包签名校验。
- **2.3.7**：高级设置 GPS 调试详细记录与分享导出。
- **2.3.6**：K10/地图 PR #123、#124、#126、#127。
- **2.3.5 及更早**：传感器静止判定、音频修复、低速判静止与热力图重构。

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.10] - 2026-12-27 (English)

2.3.10 merges three PRs (#141–#143), fixes the server connection getting stuck while reconnecting, keeps the map layer menu below the status bar, and makes Android barometer reporting off by default (opt-in). The site splash and the APRS.CN friend link are also updated.

### Added / Improved

- **#143 Baofeng BF_Writer K-head Bluetooth programmer**: supports the FF00 FF02/FF01 + AE10 baud protocol so channels can be written from the app (thanks wyluk30).
- **#142 PC map rendering and persistence**: faster PC map rendering, fewer per-packet station writes, and cleanup of legacy preference bloat (thanks ju1c3rSH).
- **#141 Desktop wheel and settings spacing**: smooth mouse-wheel interpolation on desktop and extra content padding in settings (thanks ju1c3rSH).
- **Server reconnect fix**: reconnect timers are no longer skipped while a connection attempt is in progress; server connects have a 12-second timeout and reset the connecting state on completion/error; an APRS worker that exits unexpectedly is restarted and reconnected; tests cover auto reconnect, connect timeout and worker loss.
- **Map layer menu safe area**: layer filter and map type menus anchor to the map's actual on-screen position and stay below the status bar in classic/compact layouts.
- **Pressure off by default**: new installs omit `BARO`; existing 2.3.8/2.3.9 installs turn their old default off once on first launch and keep it off unless manually enabled. Without a sensor or valid reading nothing is sent.
- **Website**: the entry page now plays the full-screen deep-blue logo splash; APRS.CN joins the friend links with a square icon.

### Included

- **2.3.9**: incremental SQLite storage for stations/tracks/messages, background APRS parsing, K10 and map improvements (#128, #130–#140).
- **2.3.8**: Ovital custom maps and QR import (#129), full-offline mode, Android barometer `BARO`, removal of download-package signature verification.
- **2.3.7**: detailed GPS debugging and share export under Advanced.
- **2.3.6**: K10/map PRs #123, #124, #126 and #127.
- **2.3.5 and earlier**: sensor-assisted stationary detection, audio fixes, low-speed stationary detection and heatmap refactor.

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.3.9] - 2026-12-23

2.3.9 合入 #128、#130–#140 一批性能与存储改造：台站、轨迹、短信与群聊迁入 SQLite 增量存储，APRS 解析与备份/热力图等重活移到后台线程，地图台站索引和方向渲染继续优化，同时补齐 K10 向导/拓扑、信标实际结果与 K10 身份、K10 指引文案和无心率提示修复。

### 新增 / 改进

- **台站索引与渲染（#133、#128、#131）**：台站呼号索引与数据包环形缓冲，地图视口更新隔离、台站标记 canvas 渲染，多图源与二维码扫描优化。
- **SQLite 增量存储（#134、#137、#138）**：台站、轨迹、短信与群聊元数据迁入 SQLite 增量落库；保留原有备份/云同步契约与首启迁移，退出前统一刷盘。
- **后台线程（#136、#139、#128）**：APRS 拆行/解析与收包合批移出主线程，备份/云同步/ADIF 导出/大规模热力图后台执行；Android 通信与解析更顺滑。
- **K10（#130、#135、#140）**：完善使用向导、动态拓扑与手机短信布局；信标按实际发送结果显示，位置线路使用 K10 时按电台身份提交；移除固定机身按键指引，修正读取/写频排查文案。
- **信标与界面**：地图、消息、卫星页的手动信标提示区分实际结果；没有心率时不再显示「未附带心率」；#132 修复 DeviceDirectory 的 Provider 继承。
- **架构细节**：设备目录 Provider 修复、APRS 批量合入与通知合并、台站/消息/轨迹存储初始化与恢复顺序整理。

### 已包含

- **2.3.8**：奥维自定义地图与二维码导入（#129）、全离线模式、安卓气压计 `BARO=1013.2hPa`、移除下载安装包签名校验。
- **2.3.7**：高级设置 GPS 调试详细记录与分享导出。
- **2.3.6**：K10/地图 PR #123、#124、#126、#127。
- **2.3.5 及更早**：传感器静止判定、音频修复、低速判静止与热力图重构。

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.9] - 2026-12-23 (English)

2.3.9 merges #128 and #130–#140: stations, tracks, messages and chat metadata move to incremental SQLite storage; APRS parsing and heavy backup/heatmap work move off the main thread; station indexing and map rendering are further optimized; and K10 setup/topology, actual beacon results with K10 identity, K10 guidance text and the no-heart-rate prompt fix are included.

### Added / Improved

- **Station indexing and rendering (#133, #128, #131)**: call-sign index and packet ring buffer; isolated map viewport updates and canvas station markers; multiple map sources and lighter QR scanning.
- **Incremental SQLite storage (#134, #137, #138)**: stations, tracks, messages and chat metadata persist incrementally in SQLite, keeping backup/cloud-sync contracts and first-run migration, with a final flush on exit.
- **Background work (#136, #139, #128)**: APRS line splitting/parsing and batched ingest move off the main thread; backup, cloud sync, ADIF export and large heatmaps run in the background.
- **K10 (#130, #135, #140)**: setup wizard, live topology and phone SMS layout improvements; beacons report actual send outcomes and use the radio identity when the position link is K10; fixed key-sequence guidance removed and read/programming troubleshooting text corrected.
- **Beacon and UI**: manual beacon prompts distinguish actual results; no more "no heart rate" text when no heart rate device is present; #132 fixes DeviceDirectory provider inheritance.
- **Architecture**: provider fix, merged APRS batch notifications, station/message/track storage startup ordering.

### Included

- **2.3.8**: Ovital custom maps and QR import (#129), full-offline mode, Android barometer `BARO=1013.2hPa`, removal of download-package signature verification.
- **2.3.7**: detailed GPS debugging and share export under Advanced.
- **2.3.6**: K10/map PRs #123, #124, #126 and #127.
- **2.3.5 and earlier**: sensor-assisted stationary detection, audio fixes, low-speed stationary detection and heatmap refactor.

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.3.8] - 2026-12-22

2.3.8 合入奥维自定义地图与二维码导入（#129，感谢 guanzi008），支持关闭全部互联网来源进入全离线模式，移除下载安装包签名校验，并新增安卓气压计读取与信标 BARO 附带。

### 新增 / 改进

- **奥维自定义地图与二维码导入（#129，感谢 guanzi008）**：支持奥维自定义地图源与二维码导入，扩展地图图源能力。
- **全离线模式**：设置 → 连接 → 互联网链接里的 APRS-IS / APRSNETCN 可以全部关闭，不再强制至少保留一个数据来源；关闭后首页连接按钮、服务器连接横幅、“我的位置”面板的连接按钮和设置页连接卡都隐藏，状态显示离线；重启后保持零来源，不自动重新启用 APRS-IS。只保留射频来源时也不显示 APRS-IS 服务器连接横幅。
- **安卓气压计与信标附带**：读取 Android `TYPE_PRESSURE`（hPa）；设置 → 信标内容新增“气压”开关（默认开启），开启后位置信标备注追加 `BARO=1013.2hPa`。没有气压计或没有有效读数时不发，不写 `BARO=0`。
- **移除下载安装包签名校验**：更新页下载完成后不再校对本机签名，安装前也不再拦截；系统安装器自身的系统级签名校验仍然生效。更新页的签名状态、校验失败弹窗与相关安装前校验已移除。

### 已包含

- **2.3.7**：高级设置新增 GPS 调试详细记录与分享导出（仅本机内存、默认关闭、不上传）。
- **2.3.6**：合入 K10/地图 PR #123（一键配置向导与拓扑）、#124（历史报告补录）、#126（地图手势与台站回环）、#127（短信回执与发射超时）。
- **2.3.5**：传感器参与静止判定、低速漂移抑制与 MotionService 租约修复。
- **2.3.4 / 2.3.3 / 2.3.2 / 2.3.1**：低速判静止、音频采集与后台解调修复、设备连接竞态与热力图重构。

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.8] - 2026-12-22 (English)

2.3.8 adds Ovital custom map sources and QR import (#129, thanks guanzi008), allows turning off every internet source for a full-offline mode, removes download-package signature verification, and adds Android barometer readings plus BARO in beacons.

### Added / Improved

- **Ovital custom maps and QR import (#129, thanks guanzi008)**: supports Ovital custom map sources and QR import for map sources.
- **Full-offline mode**: APRS-IS and APRSNETCN under Settings → Connection → Internet links can now all be disabled; no data source is forced to stay on. With no sources, the home connect button, server link banner, My Position panel connect button and settings connection card are hidden, and the status shows offline. Zero sources persist across restart instead of re-enabling APRS-IS. With only RF sources enabled, the APRS-IS server banner is also hidden.
- **Android barometer and beacon field**: reads Android `TYPE_PRESSURE` (hPa); Settings → Beacon content gains a Pressure switch (on by default) that appends `BARO=1013.2hPa` to position beacons. Without a sensor or a valid reading nothing is sent, never `BARO=0`.
- **Removed download-package signature verification**: after download the update page no longer compares the local signing certificate, and installation is not blocked by that check; the system installer's own signature check still applies. The update page signature status, mismatch dialog and pre-install checks are removed.

### Included

- **2.3.7**: detailed GPS debugging and share export under Advanced (in-memory only, off by default, never uploaded).
- **2.3.6**: K10/map PRs #123 (setup wizard/topology), #124 (history report backfill), #126 (map gestures/station wrapping) and #127 (SMS ACK/TX timeout).
- **2.3.5**: sensor-assisted stationary detection, low-speed drift suppression and MotionService lease fixes.
- **2.3.4 / 2.3.3 / 2.3.2 / 2.3.1**: low-speed stationary detection, audio capture/background demodulation fixes, device-connect races and heatmap refactor.

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.3.7] - 2026-12-22

2.3.7 在高级设置加入 GPS 调试详细记录：开启后记录原始定位、状态变化与筛选判定，支持复制和系统分享导出，用于排查定位漂移、无定位、粗定位与跳变问题。记录仅保存在本机内存、默认关闭、不上传，并明确提示隐私风险。

### 新增

- **GPS 调试详细记录（设置 → 高级 → GPS 调试）**：记录每条原始定位（来源、经纬度、精度、卫星数、速度、航向、海拔、缓存标记）、定位服务状态与启动/停止、粗定位忽略、跳变待确认/确认、静止/移动筛选结果、轨迹写入等；显示当前定位状态、最近定位时间、累计原始/采用/忽略/轨迹数量，并可手动检查定位服务。
- **导出与分享**：记录页支持复制全部、分享到系统（文本文件，可用于发送给开发者分析）；导出内容包含应用版本、当时定位状态和全部记录。
- **隐私**：记录只存本机内存，不上传、不写入数据库；关闭开关停止记录，清空记录或退出应用后清除。页面、高级设置与隐私影响评估均声明记录包含精确位置，复制或分享前需确认接收方。开关默认关闭，且不进入备份。
- **公告**：撤下旧的强提醒公告，公告改为冬至问候。

### 已包含

- **2.3.6**：合入 K10/地图 PR #123（一键配置向导与拓扑）、#124（历史报告补录）、#126（地图手势与台站回环）、#127（短信回执与发射超时）。
- **2.3.5**：传感器参与静止判定、低速漂移抑制与 MotionService 租约修复。
- **2.3.4 / 2.3.3 / 2.3.2 / 2.3.1**：低速判静止、音频采集与后台解调修复、设备连接竞态与热力图重构。

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.7] - 2026-12-22 (English)

2.3.7 adds detailed GPS debugging under Advanced: when enabled, it records raw fixes, status changes and filter decisions, with copy and system-share export for diagnosing drift, missing fixes, coarse fixes and jumps. Records stay in device memory only, are off by default, are never uploaded, and carry an explicit privacy notice.

### Added

- **Detailed GPS debugging (Settings → Advanced → GPS debugging)**: records every raw fix (source, latitude/longitude, accuracy, satellites, speed, course, altitude, cached flag), location service status and start/stop, coarse-fix skips, jump pending/confirmation, stationary/moving filter results and track writes; shows current status, last fix time, raw/accepted/ignored/track counts, and lets you check the location service.
- **Export and sharing**: copy all entries or share a text file to the system share sheet for analysis; the export includes app version, current status and all entries.
- **Privacy**: records live only in device memory; they are never uploaded or written to a database. Turning the switch off stops recording; clearing the log or quitting the app removes them. The page, Advanced settings and the privacy impact assessment state that entries contain precise location data and that the recipient should be checked before copying or sharing. The switch is off by default and is excluded from backups.
- **Announcement**: the old strong notice was removed and the notice now shows a winter solstice greeting.

### Included

- **2.3.6**: K10 and map PRs #123 (setup wizard/topology), #124 (history report backfill), #126 (map gestures/station wrapping) and #127 (SMS ACK/TX timeout).
- **2.3.5**: sensor-assisted stationary detection, low-speed drift suppression and MotionService lease fixes.
- **2.3.4 / 2.3.3 / 2.3.2 / 2.3.1**: low-speed stationary detection, audio capture/background demodulation fixes, device-connect races and heatmap refactor.

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.3.6] - 2026-12-22

2.3.6 合入 K10 与地图修复 PR #123/#124/#126/#127，并包含 2.3.5 的传感器静止判定与音频修复。

### 新增 / 修复

- **K10 一键配置向导与运行拓扑（#123，感谢 guanzi008）**：新增一键配置向导和运行拓扑视图，补齐 K10 设置与工作模式的联动。
- **K10 历史报告补录（#124，感谢 guanzi008）**：将 K10 历史报告补录到地图和数据包。
- **K10 短信回执与发射超时（#127，感谢 guanzi008）**：保留短信回执，并恢复发射超时状态机。
- **地图手势与台站回环（#126，感谢 ju1c3rSH）**：修复在台站 Widget 处拖动地图手势被忽略、台站在地图回环不可见的问题，并收紧缓存键、矢量可见性过滤与热力图请求匹配。

### 已包含

- **2.3.5**：传感器真正参与静止判定，静态 GPS 抖动不再写入历史轨迹；MotionService 租约修复。
- **2.3.4**：低速直接判静止；「我的位置」面板在模拟位置/网络粗定位时显示「开启 GPS 定位」按钮。
- **2.3.3**：音频采集不再随发射启停、后台 AFSK 解调、音频重启/卡顿修复。
- **2.3.2 / 2.3.1**：音频/TNC 等设备经协调器连接、重启竞态修复；台站热力图重构（#122）。

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.6] - 2026-12-22 (English)

2.3.6 includes the K10 and map PRs #123/#124/#126/#127, along with the 2.3.5 sensor-based stationary detection and audio fixes.

### Added / Fixed

- **K10 setup wizard and runtime topology (#123, thanks guanzi008)**: adds a one-click setup wizard and runtime topology view, with K10 settings/work-mode wiring.
- **K10 history report backfill (#124, thanks guanzi008)**: backfills K10 history reports into the map and packets.
- **K10 SMS ACK and TX timeout (#127, thanks guanzi008)**: keeps SMS receipts and restores the TX timeout state machine.
- **Map gestures and station wrapping (#126, thanks ju1c3rSH)**: fixes map dragging at station widgets and invisible station map copies, and tightens cache keys, vector visibility filtering and heatmap request matching.

### Included

- **2.3.5**: the accelerometer now participates in stationary detection and static GPS jitter no longer writes history points; MotionService lease fix.
- **2.3.4**: low speed enters the stationary state directly; the My Position panel shows a "Start GPS" button for simulated location or network coarse location.
- **2.3.3**: capture no longer stops/restarts on TX, background AFSK demodulation, audio restart/lag fixes.
- **2.3.2 / 2.3.1**: orchestrator-driven audio/TNC connections and restart race fixes; station heatmap refactor (#122).

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.3.5] - 2026-12-22

2.3.5 让加速度计真正参与静止判定：传感器明确把设备判为静止时，即使 GPS 位置/速度抖动，也进入并保持静止，不再记录漂移轨迹；并合入 PR #125 的 K10 原厂 APRS 发射信道 A/B 适配。

### 修复

- **传感器算法为什么没生效**：此前加速度计只在「退出静止」时使用（传感器说在动就退出），**进入/保持静止仍然只看 GPS 速度和 5 点窗口漂移**。静态时 GPS 抖动大，窗口漂移一直超标，于是永远进不了静止；传感器说「没动」根本没有机会参与。
- **现在传感器参与静止判定**：传感器明确静止时，GPS 速度低于 20 km/h 即可进入静止，低于 40 km/h 保持静止；速度达到 40 km/h 或传感器说在动立即退出；传感器不可用或关闭「传感器辅助定位」时，回退到低速与漂移判定，不会把 unknown 当静止。静止期间输出窗口位置中位数、不写历史轨迹、不累计里程。
- **传感器监听租约修复**：定位改用 MotionService 的 acquire/release 租约；打开卫星罗盘等页面再退出时，不会把定位依赖的加速度计监听一起停掉。停止定位/切模拟位置会释放租约，碰撞检测仍保持监听。
- 已写入的历史轨迹不会自动消失，可在「历史轨迹」里删除今天/昨天卡片后重新记录。

### 新增 / 改进

- **K10 原厂 APRS 发射信道 A/B（#125，感谢 guanzi008）**：USB 写频的「存储信道 APRS」增加对应信道 A、B。中文版原厂 8.01.53 起、英文版原厂 8.02.18 起启用，设备编码分别为 9 和 10；8.01.49 保持现有信道选择映射；保存复用原有信道整组读回校验与重启流程。

### 已包含

- **2.3.4**：低速（<1.5 km/h）直接判静止；「我的位置」面板在模拟位置/网络粗定位时显示「开启 GPS 定位」按钮。
- **2.3.3**：音频采集不再随发射启停、后台 AFSK 解调、音频重启/卡顿修复。
- **2.3.2 / 2.3.1**：音频/TNC 等设备经协调器连接、重启竞态修复；台站热力图重构（#122）。

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.5] - 2026-12-22 (English)

2.3.5 makes the accelerometer actually participate in stationary detection: when the sensor clearly reports the device as stationary, the app enters/keeps the stationary state even if GPS position/speed jitters, and stops recording drifting track points; it also includes PR #125's K10 stock APRS TX channel A/B support.

### Fixed

- **Why the sensor algorithm had no effect**: previously the accelerometer was only used to leave the stationary state (sensor says moving → leave); entering/keeping the stationary state still depended only on GPS speed and 5-point window drift. With large static GPS jitter the drift never fell below the limit, so the stationary state was never entered and the sensor's "not moving" report had no chance to matter.
- **Sensor now participates in stationary detection**: when the sensor explicitly reports stationary, GPS speed below 20 km/h can enter the stationary state and below 40 km/h keeps it; speed reaching 40 km/h or the sensor reporting movement leaves immediately; when the sensor is unavailable or Sensor-assisted positioning is off, the filter falls back to low-speed and drift checks and does not treat unknown as stationary. While stationary, the window median is output and no history points or mileage are written.
- **Motion listener lease fix**: location now uses MotionService acquire/release leases, so leaving pages such as the satellite compass no longer stops the accelerometer listener that location relies on. Stopping location/switching to simulated location releases the lease; crash detection keeps listening.
- Existing history points are not removed automatically; delete today's/yesterday's card in History Tracks and record again.

### Added / Improved

- **K10 stock APRS TX channel A/B (#125, thanks guanzi008)**: USB programming's "Stored channel APRS" now supports channels A and B. Enabled for stock Chinese firmware 8.01.53+ and English firmware 8.02.18+, with device codes 9 and 10; 8.01.49 keeps the existing channel-selection mapping; saving reuses the existing channel read-back verification and reboot flow.

### Included

- **2.3.4**: low speed (<1.5 km/h) enters the stationary state directly; the My Position panel shows a "Start GPS" button for simulated location or network coarse location.
- **2.3.3**: capture no longer stops/restarts on TX, background AFSK demodulation, audio restart/lag fixes.
- **2.3.2 / 2.3.1**: orchestrator-driven audio/TNC connections and restart race fixes; station heatmap refactor (#122).

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.3.4] - 2026-12-22

2.3.4 修复静止时定位打点漂移导致的历史轨迹暴增、假里程与假最高速度，并在「我的位置」面板补上切回 GPS 的按钮；同时包含 2.3.3 的音频修复与 2.3.x 全部更新。

### 修复

- **静止定位疯狂漂移**：静止判定此前除了要求 GPS 速度低于 1.5 km/h，还要求 5 点窗口内漂移足够小；静态时 GPS 位置抖动几十到几百米，窗口漂移会一直超标，于是界面一直显示「已定位」并持续写历史轨迹、累计里程，出现一天几千个轨迹点、几百公里假里程和 200~300 km/h 的假最高速度。现在只要 GPS 速度低于 1.5 km/h（保持静止 2.5 km/h）就直接进入/保持静止，输出窗口位置中位数，不写历史轨迹也不累计里程；速度达到 5 km/h 或加速度计判定在移动时立即退出静止。
- **「我的位置」面板缺少切回 GPS 的按钮**：在模拟位置或网络粗定位（±300m）时，面板现在显示「开启 GPS 定位」按钮；点击后退出模拟位置、把定位模式切到 GPS 并启动定位。
- 已经写入的历史轨迹不会自动消失；可在「历史轨迹」里删除今天/昨天那张卡片后重新记录。

### 已包含

- **2.3.3 音频修复**：音频采集不再随发射 pause/resume 启停，瞬时读取错误不再直接断链；实时 AFSK 解调移至后台 isolate，降低音频连接时 UI 线程负载。
- **2.3.2/2.3.1 修复**：音频/TNC/航点/外接 GPS/盒子经协调器的连接恢复正常；音频重启竞态、诊断测试遗留连接等问题已修复；包含台站热力图重构（#122）。

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.4] - 2026-12-22 (English)

2.3.4 fixes stationary location tracking drift that caused runaway history tracks, fake mileage and fake max speeds, and adds a "Start GPS" button to the My Position panel. It also includes the 2.3.3 audio fixes and all 2.3.x updates.

### Fixed

- **Runaway drift while stationary**: the stationary check previously required both GPS speed below 1.5 km/h and small drift across a 5-point window; static GPS position jitter of tens to hundreds of metres kept the drift above the limit, so the app stayed "located" and kept writing history points and mileage, producing thousands of points, hundreds of fake kilometres and fake 200–300 km/h max speeds in a day. It now enters/keeps the stationary state whenever GPS speed is below 1.5 km/h (2.5 km/h to keep it), outputs the window median and writes no history points or mileage; speed reaching 5 km/h or the accelerometer reporting movement immediately leaves the stationary state.
- **Missing GPS switch in the My Position panel**: when in simulated location or network coarse location (±300 m), the panel now shows a "Start GPS" button; tapping it exits simulated location, switches the location mode to GPS and starts locating.
- History points already written are not removed automatically; delete today's/yesterday's card in History Tracks and record again.

### Included

- **2.3.3 audio fixes**: capture no longer stops/restarts on TX pause, transient read errors no longer drop the link, and live AFSK demodulation runs in a background isolate to reduce UI-thread load while audio is connected.
- **2.3.2 / 2.3.1 fixes**: orchestrator-driven audio/TNC/PKWDWPL/external GPS/box connections work again; audio restart race and diagnostics test leftovers are fixed; includes the station heatmap refactor (#122).

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.3.3] - 2026-12-21

2.3.3 修复音频链路连接后的时断时续与卡顿：采集不再在发射时反复 stop/start，瞬时读取错误不再直接判定断线；实时 AFSK 解调移出 UI 线程。并完整包含 2.3.2 的连接修复、2.3.1 的音频稳定修复与热力图重构。

### 修复

- **音频时断时续**：发射暂停不再对 AudioRecord 做 stop/start（有些机型 stop/start 之间会返回一次负数 read，旧逻辑会把它当成采集故障并触发整条链路断开重连），改为读线程持续读取并丢弃发射期间的采样；恢复后丢弃 80ms 发射尾音。`AudioRecord.read` 返回负数或抛异常时改为累积重试，只有持续失败才上报断线。
- **音频卡顿**：实时 AFSK 解调移入后台 isolate，主线程只做 PCM 接收、帧解析和状态分发；后台 isolate 启动失败或 Web 平台自动回退到主线程。解调器复用 PCM 转换缓冲，减少每块 GC；后台结果按代际丢弃发射前/断线后的旧数据。

### 已包含

- **2.3.2 连接修复**：LinkOrchestrator 的音频/TNC/航点/外接 GPS/盒子适配器改用真实链路字段，修复点击连接「音频链路打开失败」且无错误详情的问题；原生音频错误消息进入状态日志。
- **2.3.1 音频稳定修复**：采集/播放线程按会话代数收尾，避免重启音频并发释放导致闪退；旧线程不再误清 running 或补发 captureClosed；诊断音频测试临时连接会恢复；停止发射立即结束等待。
- **2.3.1 热力图重构（#122）**：热力图改为热扩散密度场。

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.3] - 2026-12-21 (English)

2.3.3 fixes intermittent audio-link drops and lag after connecting: capture no longer repeatedly stops/starts during TX, transient read errors no longer drop the link immediately, and live AFSK demodulation now runs off the UI thread. It includes all 2.3.2 connection fixes, 2.3.1 audio stability fixes and the heatmap refactor.

### Fixed

- **Intermittent audio link**: TX pause no longer stop()/start()s AudioRecord (on some devices a stop/start cycle produces one negative read, which the old logic treated as a capture failure and dropped/reconnected the whole link); the read thread now keeps reading and discards samples during TX, and discards 80 ms of TX tail after resuming. Negative reads or read exceptions are retried cumulatively and only reported as a closed capture when they persist.
- **Audio lag**: live AFSK demodulation runs in a background isolate; the UI thread only receives PCM, decodes frames and dispatches state. If the isolate fails to start or on Web it falls back to the UI thread. The demodulator reuses its PCM conversion buffer to reduce GC churn; stale background results from before TX or after disconnect are dropped by generation.

### Included

- **2.3.2 connection fix**: LinkOrchestrator audio/TNC/PKWDWPL/external GPS/box adapters now use the real link fields instead of nulled constructor parameters, fixing "audio link failed" with no error detail; native audio error messages now reach the status log.
- **2.3.1 audio stability fixes**: capture/playback threads finalize per session generation; old threads no longer clear running or emit stale captureClosed; diagnostics audio tests restore connection state; stop-TX completes immediately.
- **2.3.1 station heatmap refactor (#122)**: heatmap is now a heat-diffusion density field.

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.3.2] - 2026-12-21

2.3.2 修复了 2.3.1 仍无法连接音频的根因（设备适配器拿到 null，连接必失败且无错误详情），并完整包含 2.3.1 的音频重启/卡顿修复与热力图重构。2.2.45 以来的更新继续列在下方。

### 修复

- **点击连接仍失败 / 无错误详情**：`LinkOrchestrator` 构造体内 `_AudioDeviceAdapter(audio)`、`_TncDeviceAdapter(tnc)` 等误用了同名的可空构造参数（被 null 遮蔽，而不是初始化后的真实字段）；默认构造时适配器里的链路为 null，`AudioLinkService.connect()` 恒返回失败且 `lastError` 为空，界面只显示「音频链路打开失败 · 16s 后重试…」。现全部改用 `this.audio` / `this.tnc` / `this.pkwdwpl` / `this.nmeaGps` / `this.box`；首页/设置底部「连接」、自动重连、链路配置加载以及 TNC / 航点 / 外接 GPS / 盒子经协调器的连接都恢复正常。
- **原生音频错误透传**：Android 原生采集/播放错误消息会进入状态日志，不再只显示 `error`。
- **包含 2.3.1 的音频修复**：采集/播放线程按会话代数收尾，避免重启音频并发释放导致闪退；旧线程不再误清 `running` 或补发 `captureClosed`；诊断音频测试临时连接会恢复；`AudioRecord.read` 返回 0 不再空转；停止发射立即结束等待。

### 新增 / 改进

- **包含 2.3.1 的台站热力图重构（#122）**：热力图改为热扩散密度场，热力分布更平滑。

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.2] - 2026-12-21 (English)

2.3.2 fixes the root cause behind the remaining audio connection failure in 2.3.1 (device adapters held null, so connecting always failed without error details), and includes all 2.3.1 audio restart/lag fixes and the heatmap refactor. The full list of updates since 2.2.45 remains below.

### Fixed

- **Connect still failed / no error detail**: inside the `LinkOrchestrator` constructor body, `_AudioDeviceAdapter(audio)` and `_TncDeviceAdapter(tnc)` etc. accidentally used the same-named nullable constructor parameters (shadowed by null) instead of the initialized fields; with default construction the adapter links were null, so `AudioLinkService.connect()` always failed with an empty `lastError` and the UI only showed "audio link failed, retrying in 16s". They now use `this.audio` / `this.tnc` / `this.pkwdwpl` / `this.nmeaGps` / `this.box`; connect from the home/settings banner, auto-reconnect, config loading and orchestrator-driven TNC / PKWDWPL / external GPS / box links work again.
- **Native audio errors surfaced**: Android capture/playback error messages now reach the status log instead of only `error`.
- **Includes the 2.3.1 audio fixes**: capture/playback threads finalize per session generation to avoid native crashes during restart; old threads no longer clear `running` or emit stale `captureClosed`; diagnostics audio tests restore connection state; zero-length `AudioRecord.read` no longer spins; stop-TX completes immediately.

### Added / Improved

- **Includes the 2.3.1 station heatmap refactor (#122)**: heatmap is now a heat-diffusion density field with smoother aggregated display.

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.3.1] - 2026-12-21

2.3.1 是 2.3.0 的修复版：集中修复音频测试/连接后的卡顿、重启音频闪退或连不上，并合入台站热力图重构。2.2.45 以来的完整更新也继续列在下方，方便从旧版本直接升级。

### 修复

- **音频重启闪退 / 连不上**：原生采集与播放线程改为按会话代数收尾；停止/重启时先等待旧线程退出，由线程自身释放 AudioRecord / AudioTrack，避免主线程与 read()/write() 并发释放导致原生崩溃；旧采集线程不会再误清新链路的 running，也不会补发 captureClosed 让新连接被误判为断开。
- **音频卡顿**：诊断里的音频采集测试若临时连上采集，结束后自动断开恢复原状态，不再留下隐藏采集；播放初始化失败会恢复采集与音量；AudioRecord.read 返回 0 时休眠防止 CPU 空转；PCM 状态通知只在解出帧时触发；停止发射立即结束等待。
- **音频发射停止**：停止发射时完成播放等待并清理队列，避免停止后仍卡在等待。

### 新增 / 改进

- **台站热力图重构（#122）**：热力图改为热扩散密度场，重写密度计算、热力控制器与矢量底图绘制，聚合热力分布更平滑。

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.1] - 2026-12-21 (English)

2.3.1 is a bug-fix release for 2.3.0: it fixes audio lag after tests/connections, crashes or failures when restarting audio, and includes the station heatmap refactor. The full list of updates since 2.2.45 is kept below for users upgrading directly from older versions.

### Fixed

- **Audio restart crashes / connection failures**: native capture and playback threads are now finalized per session generation; stop/restart waits for the old thread to exit and lets it release its own AudioRecord / AudioTrack, avoiding native crashes from releasing while read()/write() is still running; an old capture thread can no longer clear the new link's running flag or emit a stale captureClosed that disconnects the new session.
- **Audio lag**: the diagnostics audio-capture test now disconnects a capture it connected temporarily instead of leaving a hidden capture behind; failed playback initialization restores capture and volume; a zero-length AudioRecord.read no longer spins the CPU; PCM state notifications only fire when frames are decoded; stop-TX no longer waits for a stale playback.
- **Stop TX**: stop now completes the playback wait and clears the queue, so transmission is not left hanging.

### Added / Improved

- **Station heatmap refactor (#122)**: the heatmap is now a heat-diffusion density field with rewritten density calculation, heat controller and vector-map rendering for smoother aggregated heat display.

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.3.0] - 2026-12-20

2.3.0 汇总了自 2.2.45 以来的更新，更新内容不少：合入社区重构与底层性能优化，新增传播预测弹出图层、台站筛选增强、状态包间隔等，集中重做了地图/台站/数据包/身份页 UI，并修复了 TNC 强制联网、APRS-IS 状态与地图焦点等问题。**特别感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。**

### 自 2.2.45 以来的主要更新

- **底层重构与性能优化**：合入社区 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分）与底层代码优化，显著提升性能；架构迁移同时补齐了大量测试与 CI 约束（感谢 ju1c3rSH、BA7KSM）。
- **K10 Pro**：支持原厂 8.01.49+ 及 8.02.x 英文固件；新增 USB CDC 写频/信道/接收记录、机身 APRS 历史与自动补录、工作模式预设（蓝牙 TNC / 离线中继 / 短信 ACK / 单向与双向 iGate）、统一射频发射调度与 ACK、使用向导与实时链路拓扑、奥维插件外接 GPS/KISS；连续修复蓝牙初始化、连接无数据、写入超时、历史长信标、重连循环、中继/网关调度、FCS 与前导保护等问题。
- **APRSlocusBOX**：支持 BLE NUS 串口（FoloToy AI Passport 等无需 USB/SPP）、AI Passport 卡片模式与通用模式、BOX 协议文档入口，并完善盒子相关状态/设置。
- **地图与界面**：地图 UI 重做（堆叠工具卡、紧凑统计与 On-Air Friends 合并卡、On-Air Friends 显示开关）；新增轻便模式、独立的传播预测弹出图层、台站来源/时间范围筛选、标准状态包发送间隔；重做上报状态条与按钮、数据包筛选面板、台站详情面板、电台身份页与传播预测弹出层；新增 APRS.tv / 外部地图入口与「我的位置」面板入口。
- **连接与状态**：手动连接 TNC/音频等设备不再触发全局自动重连、不再强制连上 APRS-IS；关闭 APRS-IS 立即取消进行中的连接并清在线状态；当前发射/消息来源不在线时由手动连接的可发射链路自动接管；回到自身焦点会清除他人台站焦点；PHG 设置页提示会覆盖速度/航向字段。
- **其它修复**：固定信标海拔与定位高度、外部地图 POI 名称、地图选择面板底色、K10 历史/固件识别/蓝牙超时与重连、K10 中继与网关排队、消息发送线路判断等。

### 新增

- **独立的传播预测弹出图层（#102）**：地图图层面板打开「传播预测」后以独立弹出面板显示，可拖动/缩放地图，不污染主地图；内置 0–24 小时时间条、播放/暂停、波段选择、昼夜质量与灰线图例、无数据刷新和来源说明；按太阳高度角计算昼夜/灰线，并结合 hamqsl 波段昼夜条件估算传播质量。
- **台站筛选增强（#115）**：台站页筛选面板支持数据来源（APRS-IS / TNC / 音频 / ACN / K10 / PKWDWPL）与时间范围（全部 / 10m / 30m / 1h / 3h），可与状态、类型、设备、收藏组合使用。
- **标准状态包发送间隔（#104）**：电台页高级设置可选择状态包周期上报间隔（0 / 30 / 60 / 300 / 600 秒；0 为停止周期上报），不影响启动时的注册状态包。
- **BOX 协议文档入口（#103）**：设备页新增「BOX 协议文档」卡片，可直接打开 `docs/box-protocol.md`。
- **界面升级**：新增台站页紧凑筛选面板；重做上报状态条与上报操作按钮、数据包筛选面板、台站详情面板、电台身份页（身份预览头部与高级设置卡片）、传播预测弹出层；台站详情恢复舒展的卡片、信息格与操作区。

### 修复

- **连 TNC 不再强制上网**：手动连接 TNC/音频等设备链路成功后不再触发全局自动重连，避免自动连上 APRS-IS；当前发射/消息来源不在线时，手动连上的可发射链路会自动接管，断开时回落在线的来源。
- **关闭 APRS-IS 后正确离线**：关闭来源会取消进行中的连接、清掉在线状态且不再排重连；关闭来源产生的断开事件不再显示成意外掉线或自动重连。
- **回到自身焦点**：点「定位到我」或切到跟随自身时，清除他人台站的焦点标记和选中态。
- **PHG 设置提示**：PHG 设置区明确提示设置后会替代位置报文中的速度、航向（方位角）字段。
- **合并架构重构**：合入 ju1c3rSH 的 2.3.0 分层架构（services / wiring / adapters、MVVM / coordinator / repository 拆分），并补齐对应测试与 CI。

### 致谢

- **BA7KSM**：感谢 BA7KSM 的底层代码优化，大幅提升了应用性能。

## [2.3.0] - 2026-12-20 (English)

2.3.0 collects all updates since 2.2.45 and there are plenty of changes: it merges the community refactor and low-level performance work, adds the propagation forecast popup layer, enhanced station filters, status packet interval and more; it also refreshes the map/stations/packets/identity UIs and fixes TNC forced networking, APRS-IS state and map focus issues. **Special thanks to BA7KSM for the low-level code optimizations that significantly improve performance.**

### Highlights since 2.2.45

- **Architecture refactor and performance**: merged the community 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) and low-level optimizations that significantly improve performance; the migration also added extensive tests and CI gates (thanks ju1c3rSH and BA7KSM).
- **K10 Pro**: support for stock 8.01.49+ and 8.02.x English firmware; USB CDC programming/channels/receive history, on-radio APRS history and automatic backfill, work-mode presets (Bluetooth TNC / offline digipeater / message ACK / one- and two-way iGate), unified RF TX scheduling and ACK, setup guide and live link topology, Ovital-plugin external GPS/KISS; many BLE init, connected-but-no-data, write timeout, long-history beacon, reconnect-loop, relay/gateway scheduling, FCS and preamble fixes.
- **APRSlocusBOX**: BLE NUS serial support (FoloToy AI Passport and similar, no USB/SPP needed), AI Passport card mode and generic mode, a BOX protocol docs entry, and related box status/settings improvements.
- **Maps and UI**: map UI redesign (stacked tools card, compact stats + On-Air Friends card, On-Air Friends visibility switch); lightweight mode; standalone propagation forecast popup layer; station source/time-range filters; status packet interval; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page and propagation popup; APRS.tv / external map entries and "My location" panel entries.
- **Connection and state**: manually connecting TNC/audio links no longer triggers a global auto-reconnect or forces APRS-IS; turning off APRS-IS cancels an in-flight connection and clears online state; when the current position/message source is offline, a manually connected transmittable link takes over; going back to self focus clears another station's focus; the PHG page notes that PHG replaces speed/course fields.
- **Other fixes**: fixed-beacon altitude and GPS altitude, external map POI label, map chooser background, K10 history/firmware detection/BLE timeout and reconnect, K10 relay and gateway queueing, message route checks, and more.

### Added

- **Standalone propagation forecast popup layer (#102)**: open "Propagation forecast" from the map layers panel to show a draggable/zoomable forecast map in its own popup without tinting the main map; includes a 0–24 h time bar, play/pause, band picker, day/night quality and grayline legends, refresh-on-no-data and data-source note; day/night and grayline are derived from solar elevation and combined with hamqsl day/night band conditions.
- **Station filters (#115)**: the stations filter panel now supports source (APRS-IS / TNC / audio / ACN / K10 / PKWDWPL) and time range (all / 10m / 30m / 1h / 3h), combinable with status, type, device and favorites.
- **Status packet interval (#104)**: the radio advanced settings can choose the periodic status packet interval (0 / 30 / 60 / 300 / 600 s; 0 stops periodic status uploads) without affecting the startup registration status packet.
- **BOX protocol docs entry (#103)**: a "BOX protocol docs" card on the device page opens `docs/box-protocol.md`.
- **UI refresh**: new compact stations filter panel; redesigned report status bar/actions, packets filter panel, station detail panel, radio identity page (identity preview header and advanced-settings card), and propagation popup; station details regain roomier cards, info tiles and action grid.

### Fixed

- **TNC no longer forces an internet connection**: manually connecting TNC/audio device links no longer triggers a global auto-reconnect that also connects APRS-IS; when the current position/message source is offline, the manually connected transmittable link takes over, and falls back to an online source on disconnect.
- **Turning off APRS-IS now goes offline correctly**: disabling the source cancels an in-flight connection, clears the online state and stops scheduling reconnects; disconnect events from disabling the source are no longer shown as accidental drops or auto-retries.
- **Back to self focus**: locating to self or switching to self-follow clears another station's focus marker and selection.
- **PHG hint**: the PHG section now notes that setting PHG replaces speed and course (bearing) fields in position packets.
- **Architecture merge**: merged ju1c3rSH's 2.3.0 layered architecture (services / wiring / adapters, MVVM / coordinator / repository split) with matching tests and CI.

### Acknowledgements

- **BA7KSM**: thanks to BA7KSM for the low-level code optimizations that significantly improve app performance.

## [2.2.62] - 2026-12-18

### 新增

- **地图界面重做**：右上角显示类工具（图层 / 底图 / 轨迹 / 跟踪组 / 热力 / 中心经纬度 / 沉浸 / 策略）收进「堆叠工具卡」，点开以缩放 + 淡入动画展开；右侧常驻只留缩放 / 定位 / 锁定；左上统计与 On-Air Friends 合并成一张紧凑卡。
- **On-Air Friends 显示开关**：设置 → 显示 → 地图新增「显示 On-Air Friends」（默认开）；关闭只隐藏地图上的 On-Air 行，守听与发送设置不变。
- **APRSlocusBOX 页面模式**：支持「AI Passport 卡片模式 / 通用模式」（可自动识别）；卡片专项设置含屏幕亮度、自动变暗 / 息屏、提示音、附近页 / 事件页、蓝牙与雷达量程（`0` 自动、`1–500` km，固件 v0.1.10+）。

### 修复

- **K10 APRS 历史长信标**：跨块记录改用 128 字节 CPS 整块请求复核首块；读取期间首块变化时跳过该记录并继续读取后面的报告。
- **K10 蓝牙自动补录重连循环**：通知订阅完成后等 300ms 再开放 CPS 写入；整帧收到 GATT 确认后才计算回包超时；写入失败保留实时接收；补录中断只暂停同一蓝牙设备的补录，手动读取成功后恢复；短暂恢复共用两分钟重连窗口，稳定连接与保存后的电台重启会重置退避。

## [2.2.62] - 2026-12-18 (English)

### Added

- **Map UI redesign**: display tools (layers / map type / tracks / track groups / heatmap / center coordinates / immersive / strategy) moved into a stacked tools card at the top-right that expands with a scale + fade animation; the right rail keeps only zoom / locate / lock; station stats and On-Air Friends are merged into one compact card at the top-left.
- **On-Air Friends visibility switch**: Settings → Display → Map now has "Show On-Air Friends" (on by default); turning it off only hides the On-Air row on the map and leaves listening/transmission settings unchanged.
- **APRSlocusBOX page modes**: "AI Passport card mode / generic mode" (auto-detected); card settings cover screen brightness, auto-dim / screen-off, beeps, nearby / events pages, Bluetooth and radar range (`0` auto, `1–500` km, firmware v0.1.10+).

### Fixed

- **K10 APRS history long beacons**: cross-block records re-read the first block with a full 128-byte CPS request; if the first block changes while reading, the record is skipped and later reports continue.
- **K10 BLE auto-backfill reconnect loop**: wait 300 ms after notification subscription before allowing CPS writes; start the reply timeout only after full GATT confirmation; keep live reception when a write fails; pause only the same device's backfill after an interruption and resume after a successful manual read; short recoveries share the same two-minute reconnect window, while stable connections and a post-save radio reboot reset the backoff.

## [2.2.61] - 2026-12-18

### 修复

- **固定信标海拔**：用 App 当前位置填写固定信标时同时预览并填写经纬度与海拔（优先手填信标海拔，其次定位高度）；定位缺高度时保持缺失并清除上一来源的高度；预览显示「暂无数据」，可手填。
- **K10 固件识别**：移除 `K10V7` 兼容分支；中文固件识别为 `8.01.xx`（从 8.01.49 起支持），英文固件识别为 `8.02.xx`，同步更新说明与六语言提示。
- **K10 历史读取**：单块应答超时后重试一次（重试前复查会话与发射队列）；失败时保留已读记录；异常坐标的历史显示原始报文；设备页日志记录分类与失败类型。
- **K10 蓝牙写入超时**：写入超时后清理待发分片并报告本次失败，保留 FFF3 上的 APRS 接收，不再主动断开 GATT；等待回调期间拒绝新写入；迟到回调只解除等待；断开后的旧 GATT 回调继续丢弃；设备页记录失败原因与 GATT 状态。

## [2.2.61] - 2026-12-18 (English)

### Fixed

- **Fixed-beacon altitude**: filling a fixed beacon from the app position now previews and fills latitude, longitude and altitude (manual beacon altitude first, then GPS altitude); a missing altitude stays missing and clears the previous source's altitude; the preview shows "no data" and allows manual entry.
- **K10 firmware recognition**: removed the `K10V7` compatibility branch; Chinese firmware is recognised as `8.01.xx` (supported from 8.01.49), English firmware as `8.02.xx`; docs and six-language hints updated.
- **K10 history reads**: a timed-out block is retried once (session and TX queue rechecked first); already-read records are kept on failure; history with malformed coordinates shows the raw frame; device-page logs now record ring and failure type.
- **K10 BLE write timeout**: clears pending fragments and reports the failed write, keeping APRS reception on FFF3 instead of disconnecting GATT; new writes are refused while a callback is pending; late callbacks only clear the wait; stale GATT callbacks after disconnect stay dropped; device page logs the failure reason and GATT status.

## [2.2.60] - 2026-12-16

### 新增

- **K10 Pro 奥维插件支持（Android）**：外接 GPS 与通用 TNC 可复用 K10 的 BLE GATT（FF12/FFF3）；GPS 接收 NMEA，KISS 仅接收位置报文、跳过初始化串并禁止下发参数/发送数据；扫描按 FF12 服务或 K8/K10 广播识别并校验 GATT 特征，绑定按通道类型与地址保存。步骤见 [K10-PLUGIN.md](K10-PLUGIN.md)。
- **K10 固件支持范围调整为原厂 8.01.49 及以上**：8.02.16 等新版本与 8.01.49 同样开放配置读写、重启、蓝牙发射、机身历史与信道设置。

### 说明

- 奥维插件外接 GPS / 只读 KISS 仍需 Android 真机 + 对应固件端到端验证。

## [2.2.60] - 2026-12-16 (English)

### Added

- **K10 Pro Ovital-plugin support (Android)**: external GPS and generic TNC can reuse the K10 BLE GATT (FF12/FFF3); GPS receives NMEA, KISS only receives position frames, skips init strings and forbids parameter writes / data TX; scanning recognises FF12 or K8/K10 advertising and validates GATT characteristics, with bindings saved per channel type and address. See [K10-PLUGIN.md](K10-PLUGIN.md).
- **K10 firmware support raised to stock 8.01.49 and later**: newer versions such as 8.02.16 get the same config read/write, reboot, BLE TX, on-radio history and channel settings as 8.01.49.

### Note

- Ovital-plugin external GPS / read-only KISS still need end-to-end Android device + matching firmware testing.

## [2.2.59] - 2026-12-14

### 新增

- **APRSlocusBOX 支持 BLE 串口（NUS）**：只有 BLE、没有经典蓝牙 SPP 的盒子（首款 FoloToy AI Passport / ESP32-C3）可不用 USB 线直接连手机。
- Android 新增盒子专用 BLE 扫描（广播名含 `APRSlocusBOX` 或带 NUS 服务 UUID 优先）、NUS 写/通知特征、MTU 517 与独立 `com.aprslocus/blebox` 通道，不影响 TNC / K10 蓝牙。
- 设备列表合并 BLE 扫描结果；盒子行协议不变。iOS 本次仍只有 USB / SPP。

## [2.2.59] - 2026-12-14 (English)

### Added

- **APRSlocusBOX BLE serial (NUS)**: boxes with BLE but no classic SPP (first: FoloToy AI Passport / ESP32-C3) can connect to the phone without a USB cable.
- Android adds box-only BLE scanning (prefer advertised name containing `APRSlocusBOX` or the NUS service UUID), NUS write/notify characteristics, MTU 517 and an isolated `com.aprslocus/blebox` channel; TNC and K10 BLE are unaffected.
- Device list merges BLE scan results; the box line protocol is unchanged. iOS still uses USB / SPP only.

## [2.2.58] - 2026-12-14

### 新增

- **K10 使用向导**：设备页按「连接电台 → 读取设置 → 启用射频短信 → 试发消息」推进，原有高级发射、中继与网关入口收起。
- **实时链路拓扑**：显示蓝牙 / USB、原生收包、待发队列、电台接受的发射和最近短信回执；启用网关时在 App 节点旁显示 APRS-IS。
- **消息发送线路判断**：消息页按实际线路判断能否发送；启用 K10 短信时保留原位置线路，超长或入队失败保留草稿。

### 修复

- 发射记录改为电台接受后再记，气泡区分排队 / 未确认 / 已回执；
- K10 短信编号避开本机已有编号，回执同时核对发送者与收件呼号。

### 文档

- 六语言向导与诊断文案补齐。

## [2.2.58] - 2026-12-14 (English)

### Added

- **K10 setup guide**: the device page walks through connect → read settings → enable RF messaging → try a message; advanced TX, relay and gateway entries are collapsed.
- **Live link topology**: shows BLE / USB, native receive, pending queue, radio-accepted transmissions and recent message receipts; APRS-IS appears next to the app node when the gateway is enabled.
- **Message route check**: the messages page decides sendability from the actual route; K10 messaging keeps the position route, and overlong or enqueue failures keep the draft.

### Fixed

- Transmission records are written after the radio accepts, with bubbles distinguishing queued / unconfirmed / acknowledged;
- K10 message IDs avoid existing local IDs, and receipts check both sender and recipient callsigns.

### Docs

- Guide and diagnostic text added in all six languages.

## [2.2.57] - 2026-12-14

### 修复

- **K10 蓝牙初始化顺序**：按 GATT 建链 → 发现服务 → MTU 协商 → 订阅通知的顺序初始化；有 CCCD 时以描述符写入成功回调作为连接就绪条件，避免历史补录/读设置的首条 CPS 写入撞上 GATT 忙。
- MTU 被拒或 2 秒无回调时沿用默认分片继续；连接失败返回阶段与 GATT 状态；重连只处理当前 GATT 实例的回调。
- **统一自动重连**：意外掉线与保存 APRS 设置触发的重启进入同一流程，8s / 16s / 之后每 32s 尝试，两分钟窗口内连回即恢复接收；USB 重启后可重新进入写频模式并扫描端口。

## [2.2.57] - 2026-12-14 (English)

### Fixed

- **K10 BLE init order**: bring-up now follows GATT connect → service discovery → MTU negotiation → notification subscription; when a CCCD exists, the descriptor-write success callback is the readiness condition, so the first CPS write from history backfill or settings no longer hits a busy GATT.
- If MTU is rejected or silent for 2 s, the default chunking continues; failures report the stage and GATT status; reconnect only handles callbacks from the current GATT instance.
- **Unified auto-reconnect**: unexpected drops and the restart after saving APRS settings share one flow — 8 s / 16 s / then every 32 s, stopping after a two-minute window; USB can re-enter programming mode and rescan ports after a restart.

## [2.2.56] - 2026-12-14

### 调整

- **回滚 2.2.54 的 K10 蓝牙链路改动**，恢复 2.2.53 的 BLE 实现（不等待 CCCD、单通知回调、无无数据看门狗与重连延迟），蓝牙链路行为与 2.2.53 一致。

### 文档

- 新增 [APRSlocusBOX 行协议](docs/box-protocol.md)：传输、命令、事件、单位、时序与固件检查清单。

## [2.2.56] - 2026-12-14 (English)

### Changed

- **Reverted the 2.2.54 K10 BLE link changes**, restoring the 2.2.53 BLE implementation (no CCCD wait, single notification callback, no no-data watchdog or reconnect delay); BLE behaviour matches 2.2.53.

### Docs

- Added the [APRSlocusBOX line protocol](docs/box-protocol.md): transport, commands, events, units, timing and a firmware checklist.

## [2.2.55] - 2026-12-14

### 新增

- **轻便模式**：与精简模式并列，但保留地图。地图常驻 + 底部细页签（地图 / 台站 / 消息 / 报文 / 设置），去掉标准模式的可拖拽面板、浮层顶栏与悬浮导航。
- 设置 → 功能 → 模式中可选；卫星模式切换面板同步加入。
- 轻便模式同样隐藏附加模块，切回标准 / 经典后恢复；选择会保存并进入备份。

### 修复

- K10 Pro 蓝牙「连上但没数据」（随 2.2.54 已发）：等 CCCD 订阅完成再判连接、兼容 Android 13+ 通知回调、8 秒无数据自动重订阅并重连。

## [2.2.55] - 2026-12-14 (English)

### Added

- **Lightweight mode**: sits next to lite mode but keeps the map. Map stays on screen with a slim bottom tab bar (map / stations / messages / packets / settings); no draggable sheet, floating top bar or floating navigation from standard mode.
- Selectable in Settings → Features → Modes; also added to the satellite mode switcher.
- Modules are hidden in lightweight mode too and come back when switching to standard / classic; the choice is persisted and included in backups.

### Fixed

- K10 Pro BLE "connected but no data" (shipped in 2.2.54): wait for CCCD subscription, support Android 13+ notification callbacks, re-subscribe and reconnect after 8 s of silence.

## [2.2.54] - 2026-12-14

### 修复

- **K10 Pro 蓝牙「连上但没数据」**：连接流程改为等 CCCD 通知订阅写入成功后才判定已连接；Android 13+ 同时接收新签名通知回调；连上 8 秒无任何字节时自动重订阅一次，仍无数据则断开交给自动重连。
- 重连前旧 GATT 关闭后延迟 150ms 再发起连接，减少 GATT 133 失败。

## [2.2.54] - 2026-12-14 (English)

### Fixed

- **K10 Pro BLE "connected but no data"**: the link is now marked connected only after the CCCD notification subscription write succeeds; Android 13+ notification callbacks are handled; if no byte arrives within 8 s the app re-subscribes once and disconnects for auto-reconnect if still silent.
- After closing an old GATT, reconnects wait 150 ms before connecting again, reducing GATT 133 failures.

## [2.2.53] - 2026-12-14

### 新增

- **K10 机身 APRS 历史**：原厂 8.01.49 可通过 BLE 或 USB CDC 读取机身收件箱、发件箱与接收信标；桌面宽屏使用列表 + 详情双栏。
- **自动补录**：默认关闭，可选最近 15 分钟 / 1 小时 / 6 小时 / 24 小时；手动读取机身仍保留的记录，去重后保存在本机，断线后仍可查看。

### 修复 / 完善

- 缓存满时优先保留本次手动读取的记录；中途掉线仍保存已读内容。
- 下发历史读取命令前检查发射队列，有待发任务时让出 CPS 通道。

### 文档

- README 三语补全许可证、第三方组件、地图/数据来源、用户协议与商标免责。
- 公告加入 SK BH6RJD；智能体授权名单加入 BG7PGW。

## [2.2.53] - 2026-12-14 (English)

### Added

- **K10 on-radio APRS history**: on stock 8.01.49, read the radio's inbox, outbox and received beacons over BLE or USB CDC; desktop widescreen uses a list + detail two-column layout.
- **Automatic backfill**: off by default; choose the last 15 minutes / 1 hour / 6 hours / 24 hours. Manually read whatever the radio still keeps, deduplicate and store locally so it remains viewable after disconnecting.

### Fixed / Improved

- When the cache is full, records read manually this time are kept first; a mid-way disconnect still saves what was already read.
- Before issuing a history-read command the transmit queue is checked; pending tasks get the CPS channel first.

### Docs

- All three READMEs now list the license, third-party components, map/data sources, terms and trademark disclaimers.
- Notice adds SK BH6RJD; agent authorization adds BG7PGW.

## [2.2.52] - 2026-12-11

### 修复

- **其他地图标记名**：外部地图里显示的是传入的呼号；此前误把按钮文案「在其他地图上查看」当成 POI 名传给高德/百度/Google。
- **地图选择面板**：恢复实体底色，不再透明。
- **「我的位置」面板**：补上「在 APRS.tv 上查看」与「在其他地图上查看」两个入口。

## [2.2.52] - 2026-12-11 (English)

### Fixed

- **External map marker name**: the callsign is now used as the POI label; previously the button text "View on other maps" was passed to AMap/Baidu/Google.
- **Map chooser sheet**: restored a solid background instead of a transparent one.
- **My location panel**: added "View on APRS.tv" and "View on other maps".

## [2.2.51] - 2026-12-11

### 修复

- **K10 转发收发切换与队列调度**：自动数字中继、回执和网关下行在最近一次原生收包后至少等待 2 秒；真正下发 0x02DD 前再次检查，握手中收到新帧时保留原任务与有效期。
- **调度器按优先级从可发任务中选择**：手动短信可在共享发射间隔允许时先发，自动回执保持排队。
- 可能截断的 128 字节原生通知也会重置等待时间，截断内容继续丢弃。

### 说明

- 2 秒是供实机验证的起始值，尚未做双机空口验证。

## [2.2.51] - 2026-12-11 (English)

### Fixed

- **K10 relay RX/TX switching and queue scheduling**: the auto digipeater, ACKs and gateway downlink wait at least 2 s after the latest native receive; the check runs again right before 0x02DD, and a frame arriving during the handshake keeps the pending task and its expiry.
- **The scheduler now picks by priority among currently sendable tasks**: a manual message may go first when the shared TX gap allows it, while automatic ACKs stay queued.
- A possibly truncated 128-byte native notification also resets the wait; truncated content is still dropped.

### Note

- 2 s is a starting value for on-air validation; no two-radio RF test has been done yet.

## [2.2.50] - 2026-12-11

### 新增

- **K10 Pro USB CDC 写频**：Android OTG、Linux、Windows 可经 USB 读写 APRS 配置；8.01.49 支持存储信道的 APRS 字段（接收/PTT/频率预设）读回校验后保存。
- **USB 接收记录**：USB 连接时可查看机身已存的接收记录；实时 APRS 上报仍由蓝牙负责。
- **K10 与通用 TNC 通道隔离**：K10 使用独立蓝牙/ USB 通道，主页与 iGate 状态按实际接收能力显示；Android 可单独扫描 USB 设备。
- 修正 Linux tty 写端打开方式；Windows 通过硬件 ID 识别 K10 端口，普通串口保留回退。

### 说明

- USB 只做写频、信道和接收记录，不参与 APRS 发射；信道写入前会读回校验，空信道与失败均有提示。
- 真机 USB、双 USB 设备与 Windows 端口识别仍需实测。

## [2.2.50] - 2026-12-11 (English)

### Added

- **K10 Pro USB CDC programming**: APRS config can be read/written over USB on Android OTG, Linux and Windows; on 8.01.49 storage-channel APRS fields (receive/PTT/preset) are read back and verified before saving.
- **USB receive history**: stored reports can be viewed while connected over USB; real-time APRS still goes through Bluetooth.
- **K10 and generic TNC channel isolation**: K10 has its own BLE/USB channels; the home screen and iGate status follow the actual receive capability, and Android can scan USB separately.
- Fixed the Linux tty write-end open mode; Windows identifies the K10 port by hardware ID while generic serial ports keep the fallback.

### Note

- USB is only used for programming, channels and receive history — it does not transmit APRS; channel writes are read back and verified, with explicit messages for empty channels and failures.
- Real USB hardware, dual USB devices and Windows port detection still need testing.

## [2.2.49] - 2026-12-10

### 新增

- **「我的位置」面板**：新增「在 APRS.tv 上查看」与「在其他地图上查看」两个按钮（未定位时禁用）。
- **台站详情快捷操作**：新增「在其他地图上查看」，与 APRS.tv、aprs.fi、奥维地图并列。

### 说明

- 外部地图支持 Google 地图、OpenStreetMap、高德地图、百度地图；坐标按 WGS-84 显式声明，避免国内地图偏移。
- 「在 APRS.tv 上查看」使用完整呼号（含 SSID），打开 APRS.tv 地图定位。

## [2.2.49] - 2026-12-10 (English)

### Added

- **My location panel**: two new buttons — “View on APRS.tv” and “View on other maps” (disabled until a fix exists).
- **Station detail quick actions**: a new “View on other maps” entry alongside APRS.tv, aprs.fi and OvitalMap.

### Note

- The external map sheet offers Google Maps, OpenStreetMap, AMap and Baidu Maps; coordinates are declared as WGS-84 so domestic maps do not shift them.
- “View on APRS.tv” uses the full callsign (including SSID) and opens the APRS.tv map.

## [2.2.48] - 2026-12-10

### 新增 / 调整

- **K10 工作模式预设**：电台原生、蓝牙 TNC（实验）、离线数字中继、离线短信 ACK、单向 iGate、双向 iGate、自定义；应用前需确认，不自动写电台配置、不自动联网、不立即发射。
- **K10 蓝牙 TNC 接入 App 全局链路（实验）**：普通消息、位置、状态与链路测试报文可按电台配置的呼号/路径发射；统一裸 AX.25 126 字节、加 FCS 128 字节；前导、配置快照、呼号/SSID 与固件版本都会校验。
- **统一射频发射调度器**：ACK / 手动 / 消息 / 数字中继 / iGate / 信标按优先级排队，去重与有效期；电台原生自动回复开启时不重复 App ACK。
- **离线数字中继与双向网关完善**：直接处理原始 AX.25 帧，0x02E1 截断帧不参与中继/ACK/网关；修复数字中继抢占本机消息 ACK。

### 说明

- K10 蓝牙 TNC 仍是实验功能，默认不开启会话授权，断线/重连后不自动恢复；建议先小范围验证。

## [2.2.48] - 2026-12-10 (English)

### Added / Changed

- **K10 work-mode presets**: radio-native, Bluetooth TNC (experimental), offline digipeater, offline message ACK, one-way iGate, two-way iGate and custom. Applying a preset asks for confirmation and never writes radio config, opens the network or transmits by itself.
- **K10 Bluetooth TNC as a global app link (experimental)**: messages, positions, status and link-test frames use the radio's callsign/path; raw AX.25 is capped at 126 bytes (128 with FCS); preamble, config snapshot, callsign/SSID and firmware version are validated.
- **Unified RF transmit scheduler**: ACK / manual / message / digipeater / iGate / beacon priorities with dedupe and expiry; when the radio's native auto-reply is on, the app skips its own ACK.
- **Offline digipeater and two-way gateway**: works on raw AX.25 frames; truncated 0x02E1 frames no longer enter relay/ACK/gateway; fixes digipeater traffic stealing the local message ACK.

### Note

- K10 Bluetooth TNC is still experimental: per-session authorization is off by default and is not restored after reconnect; test in a small setup first.

## [2.2.47] - 2026-12-09

### 修复

- **K10 射频帧补 FCS**：原厂组帧在帧尾追加 CRC；0x02DD 下游是同一射频路径。此前 APP 发裸 AX.25，对端 CRC 必失败、能听到载波却解不出。现在发射前补 FCS。
- **K10 回归原生边界**：原厂 CPS 没有 App 代发短信/读收发件箱命令，0x02DD 载荷格式未公开；撤销把 K10 当位置/消息/发射一等链路的接入，0x02DD 仅保留为设备页实验发射。
- 前导 <100ms 拒绝发射、<300ms 提示。

### 文档

- 新增 `docs/k10-compat.md`：APP × K10 Pro 能力矩阵、配置字段对照、消息边界与未验证风险。

### 说明

- 这版仍未做空口实测；K10 日常请用原生信标/短信，实验发射先小范围验证。

## [2.2.47] - 2026-12-09 (English)

### Fixed

- **K10 RF frames now carry FCS**: the stock firmware appends CRC before modulation and 0x02DD feeds the same RF path. The app used to send bare AX.25, so the remote CRC check always failed — carrier audible, frame undecodable. FCS is now appended before transmission.
- **K10 returned to its native boundary**: the stock CPS has no command to send messages or read the radio inbox/outbox, and 0x02DD's payload format is undocumented. K10 is no longer treated as a first-class position/message/TX link; raw 0x02DD stays as an experimental transmit card.
- Transmissions are refused below 100 ms preamble and warned below 300 ms.

### Docs

- Added `docs/k10-compat.md`: capability matrix, config field mapping, message boundary and open risks for APP × K10 Pro.

### Note

- Still not verified over the air; use the radio's native beacon/messages for daily use and test the experimental TX in a small setup first.

## [2.2.46] - 2026-12-09

### 调整 / 新增

- **K10 整理成可发射的一等链路**：连接后进入数据来源，位置/消息链路都能选它；
- **App 消息可走 K10**：消息、群聊、位置点、ACK 都按电台配置的呼号/路径组帧发射，受 67 字符限制；
- **防重复发射**：K10 被选为 App 位置/消息链路后，它自己的独立定时器与跟随发射暂停，避免同一帧发两次；发射卡会提示；
- **链路摘要**：K10 不再固定显示「只读」，按是否参与发射显示；
- **前导保护**：电台前导低于 100ms 拒绝发射，低于 300ms 提示；避免发出能听到载波却解不出的信号；
- 原生消息的自动回复、消息编号、回复文本仍在「电台 APRS 设置 → 消息」配置。

### 说明

- K10 发射前提不变：App 计时模式、原厂 8.01.49、已读取配置、射频授权；
- 这版没有真机验证，建议先小范围试：前导 300ms → 消息链路选 K10 发一条 → 看对端 ACK → 再试信标。

## [2.2.46] - 2026-12-09 (English)

### Changed / Added

- **K10 is now a first-class transmitting link**: once connected it joins the data sources and can be picked for position or message traffic.
- **App messages over K10**: messages, group chat, location points and ACKs are framed with the radio's callsign/path and sent from the app side, limited to 67 characters.
- **No double transmission**: when K10 is the app's position/message link, its own timer and follow-beacon pause so the same frame is not sent twice; the transmit card says so.
- **Link summary**: K10 is no longer always marked read-only; it shows TX when it participates.
- **Preamble guard**: transmissions are refused below 100 ms and warned below 300 ms, to avoid signals that carry a tone but never decode.
- Native message auto-reply, message ID and reply text remain under "Radio APRS settings → Messages".

### Note

- K10 TX still requires app-timer mode, stock 8.01.49, a read config and RF consent.
- Not verified on hardware; test small first: preamble 300 ms → set messages to K10 → send one and check the remote ACK → then try beacons.

## [2.2.45] - 2026-12-08

### 修复

- **数据包历史不显示**：历史库启动最初几秒的包会因数据库还没打开被丢掉；现在先入队、init 完成后统一写盘。目录不存在会先创建；打开失败不再静默吞掉，日志会写「数据包历史 · 打开失败：原因」。
- 同时包含 2.2.44：时钟字号加大、标准/竞赛/传播三种仪表盘模式。

### 说明

- 如果更新后历史仍为空，请到 设置 → 日志 里搜「数据包历史」，把那一行发我，就能确定是数据库打开失败还是写入被拒。

## [2.2.45] - 2026-12-08 (English)

### Fixed

- **Packet history not showing**: packets arriving in the first seconds after launch were dropped because the database was not open yet. They are now queued and written once `init` completes; the directory is created if missing; open failures are no longer swallowed — the log records "data packet history · open failed: reason".
- Includes 2.2.44: larger clock text and the standard/contest/propagation dashboard modes.

### Note

- If history is still empty after updating, search the log page for "数据包历史" and send that line — it will tell whether the database failed to open or writes were rejected.

## [2.2.44] - 2026-12-08

### 调整

- **时钟字号整体加大**：HamClock 布局字号乘 1.22，UTC、本地时间与四项指数都大一号。
- **三种仪表盘模式**（页内「仪表盘模式」切换）：
  - **标准**：SFI / Sunspots / K / A 四项指数；
  - **竞赛**：SFI / K + 收包数 / 台站数，一眼看现在忙不忙；
  - **传播**：八项 —— SFI、Sunspots、K、A、X-Ray、太阳风速、地磁、底噪。
- 同时包含 2.2.43 修复：时钟页不再写死 `DARION`，只显示呼号与网格；以及 2.2.42 的 G 布局、规范国旗、每秒刷新。

## [2.2.44] - 2026-12-08 (English)

### Changed

- **Larger text on the clock board**: the HamClock layout is scaled by 1.22, so UTC, local time and the index values are all one size up.
- **Three dashboard modes** (switch inside the page):
  - **Standard**: SFI / Sunspots / K / A;
  - **Contest**: SFI / K plus packets received / stations, showing how busy it is at a glance;
  - **Propagation**: eight rows — SFI, Sunspots, K, A, X-Ray, solar wind, geomagnetic state, noise floor.
- Includes the 2.2.43 fix (no hardcoded `DARION`; callsign and grid only) and 2.2.42's G layout, proper flag and per-second refresh.

## [2.2.43] - 2026-12-08

### 修复

- **时钟页不再写死名字**：此前头部把开发者名字 `DARION` 固定写在所有人界面上，现在只显示呼号与 Maidenhead 网格。
- 同时包含 2.2.42 的全部内容：G 布局（左时钟 / 右指数 / 底部波段）、规范国旗（一大四小）、时钟每秒自动刷新、AX.25 自检误报修复。

## [2.2.43] - 2026-12-08 (English)

### Fixed

- **No more hardcoded name on the clock board**: the header used to print the developer name `DARION` for every user; it now shows only the callsign and Maidenhead grid.
- Includes everything from 2.2.42: the G layout (clocks left / indices right / band rail at the bottom), the properly drawn flag (one large star, four small), per-second clock refresh, and the AX.25 self-test false-failure fix.

## [2.2.42] - 2026-12-08

### 调整

- **时钟模式按 G 方案重做**：左 UTC 大号 + 本地强调色，右 SFI / Sunspots / K / A 四行细分隔指数，底部 40m–10m 波段细色条；去掉发光、艳色卡片、七日日出日落。
- **国旗修正**：规范比例绘制，大星 + 四颗小星，各有一角朝向大星中心。

### 修复

- **时钟不自动走时**：页面此前只监听传播数据版本，时间要等点击触发重绘才变；现在每秒自动刷新，与点击无关。
- **AX.25 链路自检误报**：自检报文的中继没有 `*`，编解码按真实 H 位走之后旧断言仍期待 `WIDE1-1*,WIDE2-1*`，导致协议回路必失败；断言已与报文对齐，链路本身未改。

## [2.2.42] - 2026-12-08 (English)

### Changed

- **Clock board redesigned (option G)**: large UTC with an accented local clock on the left, four hairline-separated indices (SFI / Sunspots / K / A) on the right, and a thin 40m–10m band rail at the bottom; the glow, loud colour cards and seven-day sunrise/sunset strip are gone.
- **Flag drawing fixed**: proper proportions — one large star and four smaller stars, each pointing a corner at the large star.

### Fixed

- **Clock did not tick by itself**: the page only listened to the propagation notifier, so the time only changed after a tap-triggered rebuild; it now updates every second, independent of taps.
- **AX.25 link self-test false failure**: the test frame's digipeaters carry no `*`, but the codec follows real H bits now while the old assertion still expected `WIDE1-1*,WIDE2-1*`; the assertion matches the frame again and the link itself was never changed.

## [2.2.41] - 2026-12-08

### 新增 / 调整

- **时钟模式入口移到主界面**：经典布局与 2.0 顶栏各加一颗时钟按钮，不再藏在「设置 → 显示」。
- **HamClock 仪表盘布局（默认）**：国旗 + 呼号 + 网格、UTC 青色 / 本地洋红双大钟、SFI / Sunspots / K / A 指数卡、40m–10m 波段色块；按 V1 方案去掉七天日出日落，时钟与指数卡放大，波段压成底部一条色带。
- 经典双栏 / 极简大字 / 复古指针面板与深空黑 / 琥珀风格保留。

### 修复

- **AX.25 链路自检误报**：自检报文的中继本没有 `*`，而 2.2.37 起编解码按真实 H 位走、不再补 `*`，旧断言仍期待 `WIDE1-1*,WIDE2-1*`，导致「协议回路」必失败。现已与报文对齐，链路本身没有被改动。

## [2.2.41] - 2026-12-08 (English)

### Added / Changed

- **Clock mode entry moved to the main screen**: a clock button in both the classic and 2.0 top bars, instead of hiding under Settings → Display.
- **HamClock-style layout (default)**: flag + callsign + grid; cyan UTC and magenta local clocks; SFI / Sunspots / K / A cards; 40m–10m band chips. The seven-day sunrise/sunset strip is gone (V1): clocks and cards are larger and the bands become a bottom rail.
- Classic columns, minimal and retro layouts plus deep-space/amber styles remain available.

### Fixed

- **AX.25 link self-test false failure**: the test frame's digipeaters have no `*`, but since 2.2.37 the codec follows real H bits and no longer adds `*`; the old assertion still expected `WIDE1-1*,WIDE2-1*`, so the protocol loopback always failed. The assertion now matches the frame; the link itself was never changed.

## [2.2.40] - 2026-12-08

### 新增 / 调整

- **时钟模式入口移到主界面**：不再藏在「设置 → 显示」。经典布局与 2.0 顶栏各加一颗时钟按钮，直接进横屏信息板。
- **新增 HamClock 仪表盘布局（默认）**：国旗 + 呼号 + Maidenhead 网格；UTC 青色 / 本地洋红双大钟（带 UTC 偏移）；SFI / Sunspots / K / A 四枚指数卡；40m–10m 波段条件色块（Good/Fair/Poor·Closed）；底部七日星期、日期与本地计算的日出/日落。
- 原有的经典双栏 / 极简大字 / 复古指针面板布局与深空黑 / 琥珀风格全部保留，页内可切。

## [2.2.40] - 2026-12-08 (English)

### Added / Changed

- **Clock mode entry moved to the main screen**: no longer buried under Settings → Display. Both the classic and 2.0 top bars get a clock button that opens the landscape board directly.
- **New HamClock-style layout (default)**: flag + callsign + Maidenhead grid; large cyan UTC and magenta local clocks with UTC offset; SFI / Sunspots / K / A index cards; 40m–10m band-condition chips (Good/Fair/Poor·Closed); a seven-day strip with weekday, date and locally computed sunrise/sunset.
- The classic columns, minimal large and retro gauge layouts plus the deep-space/amber styles are all still available in the page settings.

## [2.2.39] - 2026-12-07

### 新增

- **横屏时钟模式**：设置 → 显示 → 时钟模式。锁横屏 + 沉浸式，显示呼号、UTC/本地时间、日期、网格与 hamqsl 传播（SFI/A/K、波段昼/夜条件）。三套布局（经典双栏 / 极简大字 / 复古指针面板）× 两套风格（深空黑 / 琥珀），可在页内开关字段与调字号；配置随备份走。
- **数据包历史用 SQLite 落盘**：重启不再清零。移动端 sqflite、桌面 FFI、Web 降级内存；启动接回最近 300 条，写入按 1 秒/200 条批量提交，默认保留 30 天或 5 万条。

### 修复

- **K10 固定坐标读回**：原厂 8.01.49 的 NOR 半球字段是数字 0/1，两个值都按北纬/东经读回（与机身实际信标一致）；写回仍用 N/S/E/W。
- K10 页面可一键把 App 当前定位填进固定信标草稿（只改草稿，不保存、不发射）。
- K10「参与公共中继与网关」开关不再无故灰色：不满足条件时逐条显示缺哪一项，并可直接点开关补授权。

### 文档

- 新增「设备与中继」手册页（TNC/声卡/K10 共用中继、双向网关、ACK、反馈、K10 两种互联模式），手册 14 页 × 三语。

## [2.2.39] - 2026-12-07 (English)

### Added

- **Landscape clock mode**: Settings → Display → Clock mode. Locks landscape and goes immersive, showing callsign, UTC/local time, date, grid and hamqsl propagation (SFI/A/K, day/night band conditions). Three layouts (classic columns / minimal large / retro gauges) × two styles (deep space / amber), with per-field toggles and font scale; the config follows backups.
- **Packet history in SQLite**: packets survive a restart. sqflite on mobile, FFI on desktop, in-memory fallback on web; the last 300 packets are loaded at startup, writes are batched every 1 s / 200 rows, and the default retention is 30 days or 50k rows.

### Fixed

- **K10 fixed-coordinate readback**: the stock 8.01.49 NOR stores the hemisphere as numeric 0/1 and both read back as N/E (matching what the radio actually transmits); writes still use N/S/E/W.
- The K10 page can fill the fixed-beacon draft with the app's current position (draft only — no save, no transmit).
- The K10 "join public relay and gateway" switch is no longer greyed out without explanation: when a condition is missing it lists exactly what is missing, and tapping it can request the missing consent.

### Docs

- New "Devices & relay" manual page (shared relay for TNC/audio/K10, two-way gateway, ACK, feedback, K10 interop modes); the manual is now 14 pages in three languages.

## [2.2.38] - 2026-12-07

### 修复

- **K10「参与公共中继与网关」开关不再无故灰色**：现在只要电台已连接、处于 App 计时模式就能点；不满足条件时，开关下方会逐条列出缺的那一项（先读配置 / 射频发射授权 / 原厂 8.01.49 / 配置过期 / 电台定时信标需为 0 / 呼号不一致 / 上次发射不确定），并可直接点开关去补授权。

## [2.2.38] - 2026-12-07 (English)

### Fixed

- **The K10 "join public relay and gateway for this connection" switch is no longer greyed out for no visible reason**: it is tappable whenever the radio is connected in app-timer mode, and when a condition is missing it lists exactly what is missing (read the config, RF consent, stock 8.01.49, stale config, radio beacon interval must be 0, callsign mismatch, uncertain last TX) so tapping the switch can request the missing consent.

## [2.2.37] - 2026-12-07

### 新增（实验）

- **射频中继与反馈**：设置 → 设备 → 「射频中继与反馈」，TNC / 声卡（含 IC-705 局域网）/ K10 共用一套策略。
  - **RF→RF 中继**：按 WIDEn-N 消费第一跳、校验 H 位、限频去重，默认只 WIDE1-1；保留原始 AX.25 地址与信息字节，不重新编码文本。
  - **APRS-IS→RF 下行**：复用双向 iGate 的开关与授权；消息按所选链路近期听到的台站放行，位置信标只走白名单。
  - **ACK 沿原路回**：射频收到的消息从原接收链路回 ACK，支持 1–5 位消息编号；K10 的 ACK 同样要求本次连接的转发授权。
  - **传播反馈**：发射后区分「链路接受 / 远端回执 / 未观察到反馈」，不承诺空中送达。
  - 以上默认全关、仅本次连接有效；开启 RF→RF 中继前会先确认。K10 另要求 App 主导模式、原厂 8.01.49、与 App 相同呼号、电台定时信标为 0。

### 说明

- 该功能涉及真实射频转发，建议先小范围实测（TNC / 声卡 / K10 各一条），确认半双工与法规边界后再长期开启。

## [2.2.37] - 2026-12-07 (English)

### Added (experimental)

- **RF relay and feedback**: Settings → Devices → "RF relay & feedback"; TNC, audio (including IC-705 over LAN) and K10 share one policy.
  - **RF→RF digipeating**: consumes the first unused WIDEn-N hop, validates H bits, rate-limits and dedupes; WIDE1-1 by default. Keeps the original AX.25 addresses and information bytes instead of re-encoding text.
  - **APRS-IS→RF downlink**: reuses the existing two-way iGate switch and consent; messages are limited to stations recently heard on the selected link, position beacons only to an allowlist.
  - **ACKs return on the same link**: RF messages are acked on the receiving link, supporting 1–5 character message IDs; K10 ACKs also require the per-connection forwarding grant.
  - **Propagation feedback**: after TX it distinguishes link accepted / remote ack / no feedback observed, without promising on-air delivery.
  - Everything is off by default and applies to the current connection only; enabling RF→RF asks for confirmation first. K10 additionally requires app-led mode, stock 8.01.49, the same callsign, and the radio's own beacon interval set to 0.

### Note

- This involves real RF relaying. Test it in a small setup first (one path each for TNC / audio / K10) and check half-duplex and regulatory limits before leaving it on.

## [2.2.36] - 2026-12-07

### 修复 / 调整

- **手动上报也跟随 K10 发射**：跟随模式下点主页「立即上报」，K10 现在也会同步发一帧（原来只有自动信标才跟随）。
- **发射与喂位置提到 K10 主页**：手动发信标 / 短信、自动发射设置、手机位置→电台，都从「电台 APRS 设置」子页挪到 K10 设备页；APRS 设置子页只留电台参数。
- **链路快捷面板**：加上 K10 与 APRSlocus 盒子入口，直达设备页。

- **K10 主页发射卡与双模式互联**：手动发信标/短信、自动发射设置、手机位置→电台都挪到 K10 设备页；新增「电台主导（自动喂位置，电台自己发）/ App 主导（实验，App 计时、K10 当射频输出）」两种互联模式，设备页可切换。

## [2.2.36] - 2026-12-07 (English)

### Fixed / Changed

- **Manual report now follows K10 transmission too**: with follow mode on, tapping "Report now" on the home page also sends a K10 frame (previously only automatic beacons did).
- **Transmit and feed-position moved to the K10 main page**: manual beacon/message, automatic transmit settings and phone-position-to-radio now live on the K10 device page; the APRS settings subpage keeps radio parameters only.
- **Link quick panel**: added K10 and APRSlocus box entries that open their device pages directly.

- **K10 main-page transmit card and dual interop modes**: manual beacon/message, automatic transmit settings and phone-position-to-radio moved to the K10 device page; added "radio-led" (auto-feed position, the radio beacons itself) and "app-led" (experimental: the app owns timing and the K10 acts as RF output) modes, switchable on that page.

## [2.2.35] - 2026-12-07

### 新增

- **主界面「已连接设备」快捷卡**：连上 TNC / 音频（含 IC-705 局域网）/ 泉盛 K10 Pro / 航点 / 外接 GPS / APRSlocus 盒子后，地图页左上浮层列会自动出现一张卡片（与 On-Air Friends 卡片同一套样式），点一下直接进对应设备页。没连的链路不出现，不占位置。

## [2.2.35] - 2026-12-07 (English)

### Added

- **Connected-device shortcuts on the main screen**: once a TNC, audio link (including IC-705 over LAN), Quansheng K10 Pro, waypoint link, external GPS or APRSlocus box is connected, a card appears in the map page's left rail (same style as the On-Air Friends card) and opens the matching device page in one tap. Disconnected links are not shown.

## [2.2.34] - 2026-12-07

### 新增

- **泉盛 UV-K10 Pro 蓝牙 APRS 发射**（原厂中文 `8.01.49`，由 @guanzi008 贡献）：电台 APRS 设置里可手动发信标 / 短信，也能开自动发射。计时方式可选「跟随应用计时」（应用发自动信标时 K10 同步发 RF）或「独立计时」（自己的间隔）；发射前授权与预览确认，失败不重试。
- **K10 APRS 图标选择**：按原厂 148 项图标表编号映射，选中即预览实际符号；设置分组默认收起，扫描结果再多也挡不住入口。
- **On-Air Friends 筛选范围**：可自己设时间范围（最近 N 分钟）和距离范围（N 公里），没坐标的友台不参与距离过滤。
- **GPS 自适应采样**：静止时降到 15 秒、慢走 5 秒，移动后恢复你选的间隔；省电也降发热，可在定位设置里关掉。
- **自动性能模式**：按真实帧耗时判断，持续掉帧时自动关磨砂玻璃与脉冲动画，帧率恢复后还原；显示设置可关。

### 优化

- 默认界面**不再启用磨砂玻璃**：只有主动开「界面材质」才插 BackdropFilter，低端机不再每帧离屏采样。
- 设置项改为 100ms 合并落盘，退出前强制 flush；台站满员淘汰不再全量排序。
- 设置页与各处的文案全面收短（去掉加粗、长破折号与重复解释），并清理历史叙述型无用注释。

### 修复

- 修复 l10n 生成物里历史遗留的未转义换行与 `$` 插值问题。

## [2.2.34] - 2026-12-07 (English)

### Added

- **Bluetooth APRS transmission on the Quansheng UV-K10 Pro** (stock Chinese firmware `8.01.49`, contributed by @guanzi008): send a beacon or message manually from the radio's APRS settings, or enable automatic transmission. The timer can follow the app timer (K10 sends on RF whenever the app sends an automatic beacon) or run independently; RF consent and a preview are required, and failures are not retried.
- **K10 APRS symbol picker**: mapped to the stock 148-entry symbol table, with a live preview of the actual symbol; settings groups collapse by default and the entry stays above long scan lists.
- **On-Air Friends range filter**: set a time window (last N minutes) and a distance range (N km); friends without coordinates are not filtered by distance.
- **Adaptive GPS sampling**: backs off to 15 s when still and 5 s when walking slowly, returning to your interval when moving. Saves power and heat; can be turned off in location settings.
- **Automatic performance mode**: measures real frame timings, turns off frosted glass and pulse animations when frames keep dropping, and restores them when the frame rate recovers. Can be disabled in display settings.

### Improved

- Frosted glass is **off by default**: BackdropFilter is only inserted when you explicitly enable UI material, so low-end devices no longer pay for an offscreen sample every frame.
- Settings are now persisted in 100 ms batches with a forced flush on exit; station eviction no longer sorts the whole table.
- Shorter, plainer copy across settings and the rest of the app (no bold markers, long dashes or repeated explanations), plus removal of obsolete historical comments.

### Fixed

- Fixed legacy unescaped newlines and `$` interpolation in generated l10n files.

## [2.2.33] - 2026-12-06

### 新增

- **直读电台文本输出（不是 TNC）**：设备页的「链路帧格式」新增「电台文本输出（直读）」——电台 PC / GPS 口输出 `数据头行 + 信息体` 两行文本时，App **直接读取并解析**，不组 AX.25、不封 KISS，也不需要外部 ser2kiss 转换脚本。支持 `<UI>` / `<UI R>` / `<UI C>`、时间戳、信息体里的冒号（消息）与中文；只收不发，收到的真实报文照常上图、发消息，网关开启时也照常走 RF→IS。

## [2.2.33] - 2026-12-06 (English)

### Added

- **Read the radio's text output directly (this is not a TNC)**: the TNC page's "link framing" now offers "Radio text output (read directly)" — when the radio's PC / GPS port emits two text lines (`header + info body`), the app reads and parses them as-is, without building AX.25, without KISS and without the external ser2kiss bridge. `<UI>` / `<UI R>` / `<UI C>`, timestamps, colons in the info field (messages) and Chinese text are all supported. Receive-only; received packets still appear on the map, support messaging, and are gated to APRS-IS when the gateway is enabled.

## [2.2.32] - 2026-12-06

### 新增

- **航点走与 TNC 相同的网关路径**：航点链路（Kenwood `$PKWDWPL` / Yaesu `$GPWPL`）解析出位置后，进入 RF→IS 网关上传 —— 跟 TNC/音频同一套规则（自动补 `qAr`/`qAR` 与本机呼号、30s 去重、本机呼号规则、网关未开或 APRS-IS 不在线时不上传）。
- 上传的报文**只包含原始坐标与符号**（`!lat/lon符号`），不追加任何网关备注，避免看起来改过对方内容；同一呼号 + 同一坐标只上传一次；K10 收到的报文同样计入射频来源。

## [2.2.32] - 2026-12-06 (English)

### Added

- **Waypoints now take the same gateway path as TNC**: after the waypoint link (Kenwood `$PKWDWPL` / Yaesu `$GPWPL`) parses a position, it goes through the RF→IS gateway with the same rules as TNC / audio (automatic `qAr`/`qAR` and your callsign, 30 s dedupe, own-callsign rule, and no upload while the gateway is off or APRS-IS is offline).
- The uploaded report contains **only the original coordinates and symbol** (`!lat/lon<symbol>`), with no gateway note appended, so it does not look like the station's content was altered; each callsign + position pair is uploaded only once. Packets received via K10 still count as an RF source too.

## [2.2.31] - 2026-12-06

### 修复

- **撤回「航点上传到 APRS-IS」**：航点是电台 GPS/PC 口输出的 NMEA 位置，不是该台站发出的 APRS 报文；把它拼成 TNC2 报文、以对方呼号上传，等于替别人发报文、篡改了内容。网关现在只转**真正在射频上收到的 AX.25 报文**（TNC / 音频 / K10）；航点与 K10 的解析仍保留，航点只在本机显示、不上传。
- 说明：2.2.29 / 2.2.30 期间由本机网关合成的报文已经进入 APRS-IS，**无法撤回**；2.2.31 起不会再产生。

## [2.2.31] - 2026-12-06 (English)

### Fixed

- **Reverted "waypoint upload to APRS-IS"**: waypoints are NMEA positions emitted by the radio's GPS/PC port, not APRS packets sent by that station. Turning them into TNC2 packets and uploading them under the other station's callsign effectively transmits on their behalf and alters the content. The gateway now only relays **AX.25 packets actually received on RF** (TNC / audio / K10); waypoints and K10 parsing remain, but waypoints are shown locally only and are never uploaded.
- Note: packets synthesized by this gateway during 2.2.29 / 2.2.30 are already on APRS-IS and **cannot be recalled**; 2.2.31 no longer creates any.

## [2.2.30] - 2026-12-06

### 修复

- **只有网关打开才会上传**：网关关闭时，航点与 K10 收到的报文**不构造、不记账、不上传**；开启网关且 APRS-IS 在线后才转递。顺带修正一个隐患：以前航点会在网关关闭时先记「已传」，导致之后再开网关同一位置反而漏传；现在只有真正转递成功才记为已传，APRS-IS 断线期间收到、重连后仍会补传。同一呼号 + 同一坐标依旧只上传一次。

## [2.2.30] - 2026-12-06 (English)

### Fixed

- **Uploads only happen while the gateway is enabled**: with the gateway off, waypoints and K10 packets are not built, not recorded and not uploaded; they are relayed only when the gateway is enabled and APRS-IS is online. This also fixes a subtle bug where a waypoint received while the gateway was off was still marked as "already gated", so the same position was skipped after the gateway was enabled. A position is now marked only after a successful relay, so positions received while APRS-IS was down are still uploaded once it reconnects. Each callsign + position pair is still uploaded only once.

## [2.2.29] - 2026-12-06

### 新增

- **网关可以把航点与 K10 的报文上传到 APRS-IS**：航点链路（Kenwood `$PKWDWPL` / Yaesu `$GPWPL`）解析出位置后，会拼成标准 APRS 位置报文（目标 `APRS`，网关自动补 `qAr`/`qAR` 与本机呼号）走 RF→IS；同一呼号 + 同一坐标只上传一次，不会被电台反复重发的 WPL 刷屏。K10 收到的报文也计入网关的射频来源（以前只有 TNC / 音频会转）。

### 优化

- 网关说明里可用的射频来源补全为 TNC / 音频 / K10 / 航点（6 语言同步）。

## [2.2.29] - 2026-12-06 (English)

### Added

- **The gateway can now upload waypoints and K10 packets to APRS-IS**: after the waypoint link (Kenwood `$PKWDWPL` / Yaesu `$GPWPL`) parses a position, it is turned into a standard APRS position report (destination `APRS`; the gateway appends `qAr`/`qAR` and your callsign) and sent through RF→IS. Each callsign + position pair is uploaded only once, so radios that repeat the same WPL do not flood APRS-IS. Packets received via K10 now also count as an RF source for the gateway (previously only TNC / audio were relayed).

### Improved

- The gateway hint now lists the available RF sources as TNC / audio / K10 / waypoints (all six languages).

## [2.2.28] - 2026-12-05

广东怎么那么热🤔我要和奶茶！！！！

### 修复

- 公告与连接横幅浮在页面之上时不再压住内容：地图页把浮层高度作为 `topInset` / `bottomInset` 传给地图（工具列、图例、坐标条整体让开），台站 / 消息 / 数据包 / 设置页留出同样的上下内边距。

## [2.2.28] - 2026-12-05 (English)

### Fixed

- The floating announcement and connection banners no longer cover page content: the map page receives their heights as `topInset` / `bottomInset` (tool column, legend and coordinate bar move out of the way), and the stations / messages / packets / settings pages reserve matching top and bottom padding.

## [2.2.27] - 2026-12-05

### 修复

- **2.0 主页浮层不再是实心白块**：公告条、顶栏胶囊、地图工具钮、左上信息卡、底部连接横幅这些压在地图上的组件，默认改为半透明 + 磨砂，能看到后面的地图；材质关闭时也给它们 12px 模糊，保证文字可读。
- **公告与连接横幅改为浮层**：不再占用布局高度，浮在地图与各个页面之上（1.0 / 2.0 都改了），页面内容能一直延伸到底部导航。
- **航点链路兼容 Yaesu / NMEA 标准 `$GPWPL`**：以前只认 Kenwood `$PKWDWPL`，Yaesu 等电台输出的 `$GPWPL` 会被忽略；现在两种都收（缺的时间/图标字段用收到时刻与默认符号补），并容忍串口抓包里的 NUL 填充字节。界面名字统一改为「航点（Kenwood / Yaesu）」，短标签用 `WPL`。

## [2.2.27] - 2026-12-05 (English)

### Fixed

- **UI 2.0 map overlays are no longer solid white blocks**: the announcement strip, top-bar pills, map tool buttons, the info card at the top-left and the bottom connection banner are now translucent and frosted by default, so the map shows through; with material presets off they still get a 12px blur to keep text readable.
- **Announcement and connection banners now float**: they no longer take layout height and float above the map and every page (both UI 1.0 and 2.0), so page content extends down to the bottom navigation.
- **Waypoint link now accepts Yaesu / NMEA `$GPWPL`**: previously only Kenwood `$PKWDWPL` was parsed and `$GPWPL` from Yaesu radios was ignored; both are accepted now (missing time/icon fields are filled from the receive time and the default symbol), and NUL padding bytes from serial captures are tolerated. The UI name is now "Waypoints (Kenwood / Yaesu)" with the short tag `WPL`.

## [2.2.26] - 2026-12-05

### 优化

- **设了背景图时，组件不再是一块块白底**：卡片默认不透明度 0.85 → 0.55，顶栏/侧栏/底栏上限 0.97 → 0.88，公告条与工具钮这类小浮层 0.72 → 0.50，搜索框/统计胶囊等控件底 0.50 → 0.38；输入框也改用更透的控件底。背景图能透出来更多，仍可用主题里的「不透明度」滑杆继续微调。材质（磨砂玻璃 / 云母）档位的基准不变。
- **关于页「开源与许可」不再只提高德地图**：原来那一格写死「高德地图」，实际图源不止一家；现在改成「地图图源」，说明里列全 高德 · 腾讯 · 百度 · 天地图 · OpenStreetMap · CARTO · Esri · OpenTopoMap（上一节「地图数据来源」仍是逐家带官网链接的列表）。

## [2.2.26] - 2026-12-05 (English)

### Improved

- **With a background image, surfaces are no longer solid white blocks**: card opacity 0.85 → 0.55, top bar / sidebar / bottom nav capped at 0.88 instead of 0.97, small floating surfaces such as the announcement strip and tool buttons 0.72 → 0.50, control fills (search box, stats pill) 0.50 → 0.38, and input fields now use the more translucent control fill. The background image shows through much more, and the theme's opacity slider still fine-tunes it. Material presets (frosted glass / mica) keep their original baselines.
- **The About page "Open source & licenses" section no longer mentions only Amap**: that cell used to say "AMap / Map tile service", but more than one map source is used; it is now "Map sources", listing Amap · Tencent · Baidu · Tianditu · OpenStreetMap · CARTO · Esri · OpenTopoMap (the "Map data sources" section above still lists each provider with its own link).

## [2.2.25] - 2026-12-05

### 新增

- **关于页名片卡**左侧加上作者头像（随包资源，加载失败退回首字母），与「代码贡献」头像榜同一套离线优先做法。
- **关于页新增「地图数据来源」**：原来只提了高德，实际图源还有腾讯、百度、天地图、OpenStreetMap、CARTO、Esri、OpenTopoMap —— 现在逐个列出并附官网链接与版权声明。

### 优化

- **数据包页精简**：头部四个彩色胶囊 + 三颗按钮收成「标题 + 一行灰字状态 + 三颗图标按钮」；来源筛选从七个平铺 chip 改成下拉胶囊（右侧显示筛选后/总数）；暂停提示从整条黄底改成一行文字；搜索框与手动注入框跟随主题表面色。
- **主页面透明化**：顶部公告条、底部连接横幅、顶栏搜索框与统计胶囊在设了背景图或开启材质后改为半透明（公告/工具钮这类小浮层还会模糊），不再是一块盖住背景的实色。
- **On-Air Friends 人多不再卡**：好友列表原来是逐行塞进 Column 的全量构建（每行还各有一个横向滚动 Ticker），在线几百位时打开/停留都会掉帧；现在超过 8 位改用固定高度的懒加载列表，只构建可见行。

### 修复

- 只设了背景图、没开材质的用户，公告条与工具钮等小浮层此前仍是实心白块（`chipFill` 的判据只看材质，没看背景图）。
- **Windows 串口连上了却收不到数据**：打开端口后置位 DTR / RTS —— 不少 USB 串口 TNC（CH340 / CP2102 / FTDI 等）不置 DTR 就不会输出数据；同时加上接收诊断（打开成功、首批数据、串口参数/信号失败都会写进「设备页 → 调试日志」），下次能直接分清「字节没到」还是「到了但解析不上」。更进一步，Windows 串口改为**自己配置 DCB**（`SetCommState`：波特率 + 8N1 + 无流控 + DTR/RTS）—— 蓝牙 SPP 等虚拟 COM 口的默认 DCB 在部分驱动上是无效的，`ReadFile` 会直接报错、一个字节都读不到；`mode` 命令在 SPP 口上又经常失败。

## [2.2.25] - 2026-12-05 (English)

### Added

- The About page profile card now shows the author's avatar (bundled asset, falls back to the initial letter), matching the offline-first approach used by the contributors list.
- **New "Map data sources" section on the About page**: it used to credit only Amap, but the app also relies on Tencent, Baidu, Tianditu, OpenStreetMap, CARTO, Esri and OpenTopoMap — each is now listed with a link and attribution notice.

### Improved

- **Packets page cleanup**: the header's four coloured pills and three buttons became a title + one grey status line + three icon buttons; the seven source-filter chips became a dropdown pill (with the filtered/total count on the right); the paused notice became a single line; the search and manual-inject fields now follow the theme surface colour.
- **Home page transparency**: the announcement strip, the bottom connection banner and the top-bar search/stats controls are now translucent when a background image or material is enabled, instead of solid blocks covering the backdrop.
- **On-Air Friends no longer stutters with many stations**: the friend list was built eagerly into a Column (with one auto-scrolling ticker per row), which dropped frames with hundreds of stations online; lists longer than 8 entries now use a fixed-height lazy list that only builds visible rows.

### Fixed

- Users who set a background image without enabling glass material still saw solid white pills for small floating surfaces (announcement strip, tool buttons) — `chipFill` only checked the material setting, not the background image.
- **Windows serial connected but received no data**: DTR / RTS are now asserted after opening the port (many USB-serial TNCs such as CH340 / CP2102 / FTDI stay silent until DTR is set), and receive diagnostics were added (open success, first bytes, port-parameter/signal failures are written to the debug log under Devices), so "bytes never arrived" and "bytes arrived but were not parsed" can be told apart next time. Windows serial ports now also configure the DCB themselves (`SetCommState`: baud rate + 8N1 + no flow control + DTR/RTS) — virtual COM ports such as Bluetooth SPP may come up with an invalid default DCB on some drivers, where `ReadFile` fails immediately and not a single byte is delivered (and the `mode` command often fails on SPP ports).

## [2.2.24] - 2026-12-05

### 修复

- **Windows 串口连不上**：旧实现用 `dart:io` 的 `File` 开读写两个句柄，而通信资源要求 `OPEN_EXISTING` + 共享模式 0（`FileMode.append/write` 用的是 `OPEN_ALWAYS/CREATE_ALWAYS`），写句柄必然打不开 —— 表现是「COM 口能列出来，但一点连接就失败」，TNC / 蓝牙 SPP / 外接 GPS 等所有串口链路都中招。现在改用 `dart:ffi` 直调 kernel32：`CreateFileW` 单句柄读写、`SetCommTimeouts` 读超时 + `PurgeComm`、读在独立 isolate、写留在主 isolate；失败时给出具体 Win32 原因（被占用 / 设备未连接 / 找不到端口）。
- **Windows 串口枚举**：PowerShell 不可用时，`mode` 输出里的 `Status for device COM3:` 现在也能识别（之前会得到空列表，看起来像「一个串口都没有」）。

## [2.2.24] - 2026-12-05 (English)

### Fixed

- **Windows serial ports could not connect**: the old code opened two `dart:io` `File` handles (read + append), but a communications resource requires `OPEN_EXISTING` with `dwShareMode = 0` — `FileMode.append/write` use `OPEN_ALWAYS`/`CREATE_ALWAYS`, so the write handle could never open. The symptom was "the COM port is listed, but connecting always fails", affecting every serial link (TNC, Bluetooth SPP, external GPS). Windows now uses `dart:ffi` against kernel32 directly: a single `CreateFileW` handle for both directions, `SetCommTimeouts` + `PurgeComm`, blocking reads in a dedicated isolate and writes on the main isolate, with concrete Win32 error reasons on failure.
- **Windows serial enumeration**: when PowerShell is unavailable, `Status for device COM3:` lines from `mode` are now recognised as well (previously the device list came back empty, as if no serial port existed).

## [2.2.23] - 2026-12-05

### 新增

- **泉盛 UV-K10 Pro「电台 APRS 设置」**（设备 → 泉盛 UV-K10 Pro）：通过 BLE 读写电台自己的 APRS 配置 —— 普通 APRS / Mic-E 格式，电台 GPS / 固定坐标 / 手机位置三种位置来源，呼号、SSID、目的呼号、中继路径、信标间隔、图标、备注、接收过滤、短信自动回复，以及八组预设频率与发射参数（带宽 / 功率 / 前导 / 亚音）。保存前会重新读取并按字段合并、检查同一字段的并发变更；只写变化的 128 字节块并逐块读回校验。手机位置需单独点一次「同步当前位置」。支持中文固件 8.01.49 读写，英文 8.02.16 仅读取。（实现：guanzi008，PR #51）

### 优化

- 「电台 APRS 设置」页版式统一到设置页现有风格：顶部「连接」卡（状态 / 固件版本 / 阻塞提示 + 读取、保存按钮）、标签 + 全宽框式输入、下拉改用设置页统一的选项行、提示与 toast 颜色统一；长表单滚到底部再给一次保存入口。

### 修复

- BLE 连接在切换电台 / 重新连接时忽略旧的 GATT 回调，发送时带目标地址校验，避免把写频数据发到上一台设备；断开时清空待写队列与 MTU 缓存。

## [2.2.23] - 2026-12-05 (English)

### Added

- **Quansheng UV-K10 Pro "Radio APRS settings"** (Devices → Quansheng UV-K10 Pro): read and write the radio's own APRS configuration over BLE — normal APRS / Mic-E formats, radio GPS / fixed coordinates / phone position for the beacon source, callsign, SSID, destination, digipeater path, beacon interval, symbol, comment, receive filter, SMS auto-reply, plus eight preset frequencies with transmit parameters (bandwidth / power / preamble / tone). Before saving it re-reads the config, merges per-field changes and detects concurrent modifications; only changed 128-byte blocks are written and verified by reading back. Phone position is pushed by a separate "sync current position" action. Chinese firmware 8.01.49 support read and write; English 8.02.16 supports read only. (Implemented by guanzi008, PR #51)

### Improved

- The "Radio APRS settings" page now follows the app's existing settings style: a "Connection" card on top (status / firmware version / blocking hints + Read and Save buttons), labelled full-width input boxes, the shared option rows instead of plain dropdowns, consistent hint and toast colours, and a second save button at the bottom of the long form.

### Fixed

- BLE now ignores stale GATT callbacks when switching or reconnecting the radio, and validates the target address on every write so CPS data can no longer be sent to the previously connected device; the write queue and MTU cache are cleared on disconnect.

## [2.2.22] - 2026-12-05

### 新增

- **悬浮小窗**（Android）不再只服务卫星：非卫星模式下可显示 速度 / 航向（方位角）/ 高度 / 网格 / 电量 / 心率 / **发射倒计时**（默认速度 + 倒计时）；显示内容可自由勾选，样式支持 标准 / 紧凑 / 大号 三档，改动即时生效。卫星模式下仍显示过境倒计时与方位/仰角。
- **聊天常用文本**：输入栏上方一行快捷句，点一下直接发送、长按填进输入框再改；右侧「管理」可加/删。默认 `73`，最多 12 条、单条按 APRS101 的 67 字符截断；群聊 / 单聊都支持，随备份走。
- **数据包页**：新增**来源筛选**（APRS-IS / TNC / 音频 / PKWDWPL / K10 / APRSNETCN / 本地）与类型、搜索叠加；新增**暂停实时刷新**（翻旧包时列表不再被新包顶走，暂停期间显示新包数，一键恢复）；新增**复制当前筛选结果**；筛选行右侧显示「当前结果 / 总数」。

### 优化

- **音频 AFSK 解调**按 Dire Wolf 1.7 的 profile A 重写：前端带通 FIR、两路混频 + RRC 低通、双路峰值/谷值 AGC、归一化判决量 + DPLL。本地基准：白噪声 SNR 3dB 解出率 92% → 100%，0dB 4% → 59%，900Hz 带外强干扰 0/100 → 100/100；干净信号 / 极端电平 / 直流 / 时钟偏差保持 100%。
- **关于页「代码贡献」**改为 GitHub 头像榜：每行显示 GitHub 头像、呼号与贡献内容；名单在打开页面时从 GitHub 仓库获取（6 小时缓存，离线/被墙回退内置快照），机器人、`web-flow` 与作者本人自动过滤。
- **关于页封面**换成 BA4JLD 提供的照片（西部航空 A320）；页脚原有的摄影署名同步更新为「封面摄影 · BA4JLD」。

## [2.2.22] - 2026-12-05 (English)

### Added

- **Floating mini window** (Android) is no longer satellite-only: in normal mode it can show speed, course (azimuth), altitude, grid, battery, heart rate and the **TX countdown** (speed + countdown by default). The readings are individually selectable, and the window supports Standard / Compact / Large styles applied immediately. Satellite mode still shows the pass countdown, azimuth and elevation.
- **Chat quick texts**: a row of canned messages above the input — tap to send immediately, long-press to put it into the input field for editing; the Manage sheet adds/removes entries. Ships with `73`, up to 12 entries, each truncated to the APRS101 67-character limit; works in both 1:1 and group chats and is included in backups.
- **Packet console**: new **source filter** (APRS-IS / TNC / audio / PKWDWPL / K10 / APRSNETCN / local) combined with type filter and search; new **pause live updates** (the list no longer shifts while reading older packets — the paused banner counts new packets and offers one-tap resume); new **copy filtered results**; the filter row also shows "shown / total".

### Improved

- **Audio AFSK demodulator** rewritten following Dire Wolf 1.7 "profile A": front-end bandpass FIR, two-tone mixing + RRC low-pass, per-tone peak/valley AGC, normalized decision and DPLL. Local benchmark: AWGN SNR 3dB decode rate 92% → 100%, 0dB 4% → 59%, a 900 Hz out-of-band interferer 0/100 → 100/100; clean / extreme levels / DC offset / clock skew stay at 100%.
- **About page "Code contributions"** is now a GitHub avatar wall: each row shows the GitHub avatar, callsign and contribution; the list is fetched from the GitHub repository when the page opens (6-hour cache, built-in snapshot fallback offline), with bots, `web-flow` and the author filtered out.
- **About page hero** now uses a photo by BA4JLD (West Air A320); the existing footer photo credit is updated to "封面摄影 · BA4JLD".

## [2.2.21] - 2026-12-05

### 修复

- 设备绑定：TNC / PKWDWPL 断开后可以直接改绑同一台设备，不再需要先「解除绑定」（issue #42）。判据从「有没有被绑定」改为「有没有正在被使用」——对方还连着时仍然不抢（两条链路同时读同一台设备会瓜分接收字节流，表现是「能发不能收」）。
- 泉盛 UV-K10 Pro：修复 BLE 订阅特征选错（写到通用的 Service Changed）导致「显示已连接、接收字节一直是 0 B」的问题，并按原生 `0x02E1` 上报的内部有效长度解包（PR #41，感谢 guanzi008）。

### 优化

- 关于页「代码贡献」列出全部贡献者，名单改为打开页面时从 GitHub 仓库获取：拉到就用 GitHub 的（新 PR 合并后自动出现），拉不到（离线 / 被墙 / 限流）回退内置快照；缓存 6 小时、失败不写缓存。机器人 / `web-flow` / 作者本人不会出现在名单里。

## [2.2.21] - 2026-12-05 (English)

### Fixed

- Device binding: after TNC / PKWDWPL is disconnected, the same device can be bound to the other link directly — no need to unbind first (issue #42). The rule changed from "is it bound" to "is it in use": while the other link is still connected we still refuse (two links reading one device split the receive byte stream, which looks like "can transmit but cannot receive").
- Quansheng UV-K10 Pro: fixed the BLE subscription characteristic (the app wrote to the generic Service Changed instead of `FF12` / `FFF3`), which made the app show "connected" while received bytes stayed at 0 B; native `0x02E1` reports are now unwrapped using their internal length (PR #41, thanks guanzi008).

### Improved

- The About page "Code contributions" section now lists every contributor and fetches the list from GitHub when the page opens: when reachable, GitHub's list is used (new merged PRs show up automatically); otherwise it falls back to a built-in snapshot. Cached for 6 hours and never overwritten on failure. Bots / `web-flow` / the author are filtered out.

## [2.2.20] - 2026-12-03

### 新增

- 新增独立的「泉盛 UV-K10 Pro」设备页（设置 → 设备）：扫描并连接 BLE 后读取电台收到的 APRS，解析其自定义帧（`AB CD … DC BA`，CRC-16/X.25）并显示到地图；只读、不做发送，也不是 TNC。
- 台站面板新增「在奥维地图打开」快捷操作：通过奥维的 Web 第三方接口（默认 `127.0.0.1:57699`）定位并加临时标签；连接失败时自动复制坐标，便于粘贴到奥维搜索框。
- TNC、音频与 Icom WLAN 的射频报文可设置 ToCall（目的呼号），默认 APALOC；可按外部 TNC/电台要求改为 APRS、APDW15 等。APRS-IS 仍使用 APALOC,TCPIP*。

### 修复

- 本机 rigctld 的 TCP 端口已被占用时不再直接报错：可以复用已运行的 rigctld，不再启动第二个进程去抢同一个串口。
- 区分「TCP 端口被占」与「串口被其他程序占用」两种错误。后者会明确提示 Windows 的 COM 口是独占设备，应关闭 WSJT-X / flrig / HRD 等占用者，或让所有程序统一连接本机 rigctld 的 TCP 端口共享 CAT。
- 音频页电平表改为直接订阅采集电平（约 15Hz），不再受桌面端 800ms UI 刷新节流影响，实时跟随音频流。

### 优化

- Hamlib 卡片新增「复用已运行的 rigctld」开关与「运行中（复用已有）」状态，方便多程序共用同一个电台串口。

## [2.2.20] - 2026-12-03 (English)

### Added

- Added a dedicated Quansheng UV-K10 Pro device page (Settings -> Devices): scan and connect over BLE to read the APRS the radio receives, parse its custom frames (`AB CD … DC BA`, CRC-16/X.25) and show stations on the map. Receive-only, never transmits, and is not a TNC.
- The station panel gained an "Open in OvitalMap" shortcut: it locates the station and adds a temporary label via OvitalMap's Web third-party interface (default `127.0.0.1:57699`); if that fails, the coordinates are copied for pasting into OvitalMap's search box.
- TNC, audio and Icom WLAN links can set the RF packet ToCall (destination callsign), defaulting to APALOC; use APRS, APDW15, etc. as required by the external TNC/radio. APRS-IS still uses APALOC,TCPIP*.

### Fixed

- When the local rigctld TCP port is already in use, the app no longer fails immediately: it can reuse the running rigctld instead of starting a second process that fights over the same serial port.
- "TCP port busy" and "serial port held by another program" are now distinct errors. The latter explains that Windows COM ports are exclusive and suggests closing WSJT-X / flrig / HRD, or pointing every program at the local rigctld TCP port to share CAT.
- The audio page level meter now subscribes directly to the capture level (about 15 Hz) instead of the 800 ms desktop UI throttle, so it follows the audio stream in real time.

### Improved

- The Hamlib card gained a "Reuse a running rigctld" switch and a "Running (reused)" state, making it easier for several programs to share one radio serial port.

## [2.2.19] - 2026-12-02

### 新增

- Windows 音频新增 WASAPI 后端：优先 WASAPI，失败自动回退 winmm；采集设备支持格式自动转换（22050 / 44100 / 48000），并可直接采集系统播放（回环），不再需要虚拟声卡。设置里可选自动 / WASAPI / winmm，并显示实际使用的后端。
- TNC 新增 AX.25 HDLC 原始帧格式：兼容八重洲 DATA/PACKET 等输出 0x7E 原始帧的设备，自动识别带位填充和已去填充两种输出；原始帧模式下不再下发 KISS 参数。

### 优化

- TNC 设备页与音频页把初始化串、KISS 参数、调制参数和 WAV 工具收进可折叠的高级设置，缩短页面、减少误触。

### 修复

- 关于页与 APRS-IS 上报的版本号与当前版本同步（此前停在 2.2.15）。

## [2.2.19] - 2026-12-02 (English)

### Added

- Windows audio gained a WASAPI backend: WASAPI is preferred, with automatic fallback to winmm. Capture uses the device's native format with automatic conversion to 22050 / 44100 / 48000, and system playback (loopback) can be captured without a virtual cable. Settings let you choose Auto / WASAPI / winmm and show the backend actually in use.
- TNC gained a raw AX.25 HDLC framing mode for radios that output 0x7E frames (e.g. Yaesu DATA/PACKET). It detects both bit-stuffed and already-destuffed streams, and KISS parameters are not sent in raw mode.

### Improved

- The TNC device page and audio page now fold the init string, KISS parameters, modulation settings and WAV tools into collapsible advanced sections, making the pages shorter and less error-prone.

### Fixed

- The version shown on the About page and reported to APRS-IS now matches the current release (it had been stuck at 2.2.15).

## [2.2.18] - 2026-12-01

### 新增

- 识别 APRS 遥测：支持 `T#` 采样、`PARM` / `UNIT` / `EQNS` / `BITS` 定义、二次换算与数字位有效状态；台站详情新增遥测卡。
- 地图首次使用新增「开始使用」三步清单：设置呼号、选择数据源并连接、收到第一个台站；每步可直接点进对应页面。
- 设置 → 功能引导新增「常用操作」，集中说明地图/会话/消息手势、长按复制原始报文、设置搜索与目录等；会话空状态也补了下一步提示。

### 修复

- 修复冷启动地图空白、必须切到其他页面再切回来才显示的问题。原因是 1.0 外壳的页面缓存只比较 tab 与搜索词，地图延后创建后仍返回「没有地图」的旧缓存；现在缓存键包含地图就绪状态，首帧后会自动重建并显示地图。

## [2.2.18] - 2026-12-01 (English)

### Added

- APRS telemetry: `T#` samples plus `PARM` / `UNIT` / `EQNS` / `BITS` definitions, quadratic scaling and digital bit states, shown in a new station telemetry card.
- A three-step "Get started" checklist on the map: callsign, data source and connection, first station received; each step opens the relevant page.
- Settings → Feature guide gained a "Quick actions" block covering map/chat/message gestures, long-press to copy raw frames, settings search and contents; empty chat states now suggest the next step.

### Fixed

- Fixed a blank map on cold start that only appeared after switching to another tab and back. The 1.0 shell cached its page tree using only the tab and search query, so after the deferred map became ready it kept returning the old "no map" cache; the cache key now includes the map-ready flag and rebuilds once after the first frame.

## [2.2.17] - 2026-12-01

### 新增

- 会话列表支持搜索：按群名或呼号即时过滤，没有结果时给出提示。
- 会话行与群聊行右侧显示最后一条消息的时间（今天显示时刻，今年显示月/日，跨年带年份）。

### 优化

- 会话列表顶部不再摆「新建会话 / 广播 / 新建群聊」三颗按钮，统一收进一个「＋」菜单；头部只保留搜索、管理和新建。
- 去掉没有实际意义的「消息总数」胶囊，列表更清爽。

### 修复

- 首次引导不再按呼号自动生成或填充 APRS-IS passcode。passcode 必须由用户自己填写，留空仍表示 `-1` 只接收；APRSdroid 导入仍使用配置文件里原有的 passcode。

## [2.2.17] - 2026-12-01 (English)

### Added

- Conversation search: filter by group name or callsign, with an empty-result hint.
- Conversation and group rows now show the last message time (time for today, month/day this year, full date across years).

### Improved

- The three buttons for new conversation / broadcast / new group are now one "+" menu; the list header keeps only search, manage and new.
- Removed the meaningless total-message count pill.

### Fixed

- OOBE no longer generates or fills an APRS-IS passcode from the callsign. The passcode must be entered by the user, and leaving it empty still means `-1` receive-only. APRSdroid import still uses the passcode from the profile.

## [2.2.16] - 2026-11-30

### 新增

- 首次引导支持从 APRSdroid 导入：呼号、SSID、passcode、符号与 APRS-IS 服务器一次带过来，导入后仍可在呼号页确认。
- Hamlib（电脑专用）重做：型号从 rigctld 列表搜索选择、串口扫描、PTT 方式、rigctld 日志；型号与串口填齐后自动启动，不再要求先点“启动”。
- 电台控制支持 PKTFM / PKTUSB / PKTLSB 发射模式；发完（含 PTT 失败）恢复原接收频率与模式；rigctld 掉线每 8 秒重试。
- 设置中心重做：五个分组目录 + 搜索（覆盖子页区块），支持列表 / 经典双列卡片两种布局；子页顶栏改为极简标题 + 目录弹层。
- 设备页多链路时新增“消息发送路径”，明确私聊、群发、位置查询与回执走哪条链路；位置/状态仍默认发往所有已连接链路。
- 卫星：小窗在 1.0 / 2.0 / 精简模式也能用；罗盘星位标注仰角，并显示手机实时俯仰；小地图只画射频收到的台站。
- On-Air 增加旧版 OAF 备注兼容开关，旧客户端仍能读到频率、模式、音调与偏移。
- 更新：Release 增加通用 APK，并在签名不一致时引导“备份 → 卸载旧版 → 安装新包”。

### 优化

- Windows 性能：强制 Skia；地图默认只画最近 6 小时台站（上限 900，收藏/手动/自己保留）；台站解析移到后台 isolate；桌面接收刷新降到约 1.25Hz，关闭移动台站扩散动画。
- 桌面设置页关闭逐卡进场动画，卡片独立重绘；设置数据变更合并刷新；桌面不再为每个区块创建动画控制器。
- 设置子页统一按钮样式（主操作实心 / 次操作描边 / 危险操作红色）；数据页清理改为行内操作；定位上报页拆成“自动上报 / 上报频率 / 上报内容 / 运行状态”四段。
- Hamlib 页收起未启用时的型号、串口、波特率、PTT 等高级项，减少滚动；手机只显示远程 rigctld 说明。

### 修复

- TNC 发送写失败按链路断开处理并自动重连（部分蓝牙 SPP 不回调 closed 的机型也能恢复）。
- 小窗在非卫星模式不再显示卫星过境/频率信息。
- iOS 启动时申请通知权限，前台也能显示横幅（#40）。

### 变更

- 移除中国大陆操作证认证入口；APRS-IS passcode 由软件按呼号生成，手填或清空为 -1 后不再覆盖。

## [2.2.16] - 2026-11-30 (English)

### Added

- OOBE can import an APRSdroid profile: callsign, SSID, passcode, symbol and APRS-IS server in one go, then confirm on the callsign screen.
- Hamlib (desktop) rebuilt: pick a model from the real rigctld list, scan serial ports, choose the PTT method and read the rigctld log. Once model and port are set, the daemon starts automatically.
- Rig control supports PKTFM / PKTUSB / PKTLSB transmit modes, restores the previous receive frequency and mode after unkeying (including PTT failures), and retries rigctld every 8 seconds.
- Settings centre rebuilt: five groups plus search covering subpage sections, with list and classic two-column layouts; subpages use a minimal title bar with a contents sheet.
- A Message path selector appears when several links can transmit, so direct messages, bulletins, position requests and acks use the chosen link. Position/status beacons still go to every connected link by default.
- Satellite: the mini window works in 1.0 / 2.0 / Lite modes; compass labels show elevation and the phone's live pitch; the mini map draws RF-received stations only.
- On-Air gains a legacy OAF note compatibility switch, so older clients can still read frequency, mode, tone and offset.
- Releases now include a universal APK, and a signature mismatch guides the user through backup → uninstall → install.

### Improved

- Windows performance: Skia is forced; the map draws only stations heard in the last 6 hours by default (900 marker cap, favourites/manual/self always kept); station parsing runs in a background isolate; desktop receive refresh drops to about 1.25 Hz and the moving-station pulse animation is disabled.
- Desktop settings no longer run per-card entrance animations; cards get their own repaint boundary; state changes are coalesced, and desktop no longer creates an animation controller for every section.
- Settings subpages share one button style (filled primary / outlined secondary / red danger); destructive actions on the Data page became inline actions; the Beacon page is split into “Beacon switches / Beacon rate / Beacon content / Status”.
- The Hamlib page collapses advanced fields until the local daemon is enabled, and phones show only the remote rigctld hint.

### Fixed

- A failed TNC write is treated as a dropped link and triggers automatic reconnect (this also recovers some Bluetooth SPP modules that never call `closed`).
- The mini window no longer shows satellite passes/frequencies outside satellite mode.
- iOS requests notification permission on launch and shows banners in the foreground (#40).

### Changed

- The mainland China licence-check entry has been removed; the APRS-IS passcode is generated from the callsign, and a manually entered or cleared (-1) value is left alone.

## [2.2.15] - 2026-11-26

### 新增

- APRS 卫星模式成为与 1.0 / 2.0 / 精简并列的顶层模式：大罗盘指向、过境倒计时、多普勒修正的上/下行、亚音与一键发信标。
- 卫星目录与收藏；过境列表汇总收藏星未来 24/48/72 小时的过境，点一条即可切星并切到那次过境。
- 内置常用卫星频点/转发器（APRS、FM、线性倒置），点一下填入上/下行与亚音。
- 自动多普勒：过境中把修正后的下行持续写进已连接的电台；也可手动一键调谐。
- 卫星悬浮小窗：切到其他应用时仍显示倒计时、方位/仰角、频率，并可直接发信标。
- 罗盘经过线：整条过境轨迹、AOS/LOS、TCA 与每分钟点；罗盘上实时显示方位、仰角、航向、高度、距离。
- 地图卫星层：星下点、足迹、前后 45 分钟地面轨迹（栅格地图）。
- 守听频率改用 AFRS 标准备注（频率/模式/音调/偏移），台站详情显示频率卡；收到 QSY 请求可一键跟随，消息里可直接发 QSY 邀请。
- iGate 可放行自己的报文（开关 + 计数）。
- 新增 BLE TNC（RT-950 Pro，KISS over BLE）；支持导入自定义 TLE。

### 修复

- 一次过境不再被算成多个 0 秒条目（LOS 穿越点计算方向）；过境进行中从真实 AOS 起算。
- 取消重发后点消息气泡无法再次发送。
- BLE TNC 只能收不能发、部分机型写完成不回调导致发送队列卡住。
- 卫星界面在窄屏/深色模式下的排版与文案细节。

## [2.2.15] - 2026-11-26 (English)

### Added

- APRS satellite mode is now a top-level mode alongside 1.0 / 2.0 / Lite: large compass, pass countdown, Doppler-corrected uplink/downlink, tone and one-tap beacon.
- Satellite catalog with favorites; the pass list combines the next 24/48/72 hours for favorited satellites, and tapping a pass switches both satellite and pass.
- Built-in satellite frequencies/transponders (APRS, FM, inverting linear); one tap fills uplink/downlink and tone.
- Auto Doppler keeps writing the corrected downlink to the connected radio during a pass; manual one-tap tuning is also available.
- Satellite mini window: while using other apps it still shows the countdown, azimuth/elevation, frequencies, and can send a beacon.
- Pass trail on the compass: full track, AOS/LOS, TCA and minute ticks; the compass also shows live azimuth, elevation, heading, altitude and range.
- Satellite map layer: subpoint, footprint and ±45 minute ground track (raster map).
- Listening frequency now uses the AFRS note format (frequency/mode/tone/offset); station details show a frequency card; incoming QSY requests can be followed in one tap, and QSY invites can be sent from messages.
- iGate can pass its own packets (switch + counter).
- BLE TNC (RT-950 Pro, KISS over BLE); custom TLE import.

### Fixed

- A single pass is no longer split into many zero-length entries (LOS crossing direction); an in-progress pass starts at the real AOS.
- After cancelling a resend, tapping the message bubble sends again.
- BLE TNC could receive but not send; on some devices a missing write callback stalled the send queue.
- Satellite layout and wording details on narrow screens / dark mode.

## [2.2.14] - 2026-11-22

### 修复

- 地图左上那一列浮层太高时自己滚，矮屏不再把最下面那一行裁掉。
- 图层面板也限高可滚，最后几行不再够不着。
- 地图顶部的统计改成折行，窄屏不再把数字挤成省略号。
- 地图上的 On-Air 卡，频率那一行放不下就横向滚，不再变省略号。

### 新增

- 友台那一行补上台站备注，太长横向滚。

## [2.2.14] - 2026-11-22 (English)

### Fixed

- The left-hand column of map overlays scrolls when it is taller than the screen, so the last row is no longer cut off on a short screen.
- The layer panel is height-limited and scrolls the same way.
- The stats at the top of the map wrap onto a second line instead of squeezing the numbers into an ellipsis.
- On the On-Air card in the map, the frequency line scrolls sideways when it does not fit.

### Added

- Each friend row now carries the station's beacon comment, scrolling sideways when it is long.

## [2.2.13] - 2026-11-22

### 新增

- On-Air Friends 页多一张「卫星 QSO」卡：同步星历后选一颗星，在三天内的过境里挑一个。
- 信标里带上星名和这个过境的时间，台站面板与友台列表都读得出来。
- 友台那一行多了他的网格和离你多远。
- 地图的图层筛选多了「只看 On-Air 友台」。
- 星历里没有的星可以自己贴三行 TLE 加进去，模式也可以自己填。

### 调整

- 点一位友台打开的是他的台站面板，聊约通联改走右侧那枚图标。

## [2.2.13] - 2026-11-22 (English)

### Added

- A Satellite QSO card on the On-Air Friends page. Sync the ephemeris, pick a satellite, then choose one of the passes in the next three days.
- Your beacon carries the satellite name and that pass time; the station panel and the friend list both read it back.
- Each friend row now shows their grid and how far away they are.
- The map layer filter has an On-Air friends only switch.
- You can paste a three-line TLE for a satellite the ephemeris does not carry, and type your own mode.

### Changed

- Tapping a friend opens their station panel. The chat icon on the right starts the QSO message.

## [2.2.12] - 2026-11-21

### 新增

- 主页地图上多一张 On-Air Friends 卡片：开着它，守听频率就写进信标备注。
- 点卡片进设置：填守听频率、模式、附加参数，保存后立刻随信标发出去。
- 同一页列出在线友台：呼号、模式、频率、附加参数、最后听到的时间。
- 点某一位友台，写一句约通联的话，走 APRS 消息发给他。

### 调整

- 卡片关着时置灰写「未开启」，没连服务器时写「需连接 APRS 服务器」。

## [2.2.12] - 2026-11-21 (English)

### Added

- A new On-Air Friends card on the home map. With it on, your listening frequency rides in the beacon comment.
- Tap the card to open the settings: frequency, mode and an optional extra line. Saving sends a beacon right away.
- The same page lists the friends on air: callsign, mode, frequency, extra line and when they were last heard.
- Tap a friend to write a line and send it to them as an APRS message.

### Changed

- The card turns grey and reads "Off" when the feature is off, and asks you to connect an APRS server when none is up.

## [2.2.11] - 2026-11-21

### 新增

- 设备 → 电台控制 多一张「本机 rigctld」卡：填型号编号、串口、波特率，由应用自己起停。
- Windows 安装包自带 Hamlib 的 rigctld，不用另外装。
- 关于页的「开源与许可」写明随包分发的 Hamlib，也能翻到每个依赖包的许可原文。

## [2.2.11] - 2026-11-21 (English)

### Added

- The rig control page under Devices has a new "rigctld on this computer" card. Fill in the model number, serial port and baud rate, and the app starts and stops rigctld for you.
- The Windows installer ships Hamlib's rigctld, so nothing else has to be installed.
- The about page names the bundled Hamlib and opens the licence page for every dependency.

## [2.2.10] - 2026-11-13

### 新增

- 消息底下走着倒计时的时候，点一下这条消息就取消重发。
- 第一次连上服务器时，单独发一帧注册帧，正文是本机安装标识。

### 调整

- 更新包下载后只看本地签名，不再联网核对摘要。
- 公告里嵌的 APRSNETCN OA 小件按一条横排放。

## [2.2.10] - 2026-11-13 (English)

### Added

- While the countdown under a message is running, tapping that message cancels the resend.
- The first time the app connects to a server, a separate registration frame carries this device's install mark.

### Changed

- A downloaded update package is checked against the local signature only, with no online digest lookup.
- The APRSNETCN OA card inside the announcement is laid out as one horizontal band.

## [2.2.9] - 2026-11-13

### 新增

- 开着省电模式时，顶栏有一小条写着它，点开就能关掉省电。
- 设置 → 自动上报的省电模式里，可以把这一小条提示关掉。
- 电量低时问「要不要开省电」这一句也能关掉。
- 消息发出去没收到回执时，会按设定的间隔重发，最多重发设定的次数。
- 设置 → 服务器里能开关消息重发，也能改间隔与次数。
- 每条自己发出的消息底下走着倒计时，写着已重发几次、最多几次。
- 重发次数用完仍没收到回执，点一下那条消息就再发一轮。

## [2.2.9] - 2026-11-13 (English)

### Added

- While power saver is on, a small chip in the top bar says so, and tapping it turns power saver off.
- In Settings → Automatic reporting, that chip can be switched off on its own.
- The low-battery question about turning power saver on can be switched off too.
- A message with no receipt is resent at the interval you set, up to the number of times you set.
- Settings → Server can switch resending on or off and change the interval and the count.
- Under each message you send, a countdown runs with how many resends ran and how many are allowed.
- Once the resends run out with no receipt, tapping that message starts another round.

## [2.2.8] - 2026-11-13

### 修复

- 联网校验不再只看当前渠道：镜像或 OSS 渠道没有摘要时，会去官方仓库查，不再一律说无法校验。
- 发布说明里带上了每个安装包的 SHA-256，镜像渠道也能照着核对。
- 摘要对不上时，那一行把本地与仓库两个摘要的前几位都写出来。
- 读不出安装包时写明读不出这个安装包，不再说「读不出签名」。
- 校验结果写进日志，卡在哪一步能自己看。

## [2.2.8] - 2026-11-13 (English)

### Fixed

- The online check no longer looks only at the selected channel: when a mirror or OSS channel has
  no digest, the official repository is asked, so it no longer always says it cannot verify.
- Release notes now list the SHA-256 of every package, so mirror channels can be checked too.
- On a digest mismatch the row shows the first characters of both digests.
- When the package cannot be read at all, the row says so instead of blaming the signature.
- The result is written to the log so you can see which step failed.

## [2.2.7] - 2026-11-13

### 调整

- 强提醒的正文有了小标题与条目，证书指纹用等宽字排，能一个字符一个字符对着核。

### 修复

- 强提醒每次打开应用都重新去官网拉一次，内容改了下一次打开就生效（以前要等六小时）。
- 同一条改了文字会重新弹一次，不会因为「弹过」就再也看不到新内容。

## [2.2.7] - 2026-11-13 (English)

### Changed

- A strong notice body now has headings and list rows, and certificate fingerprints are set in a
  monospaced block so they can be checked character by character.

### Fixed

- The notice is fetched again on every launch, so an edited file takes effect next time the app
  opens instead of after six hours.
- Editing the text of a notice makes it pop once more instead of being suppressed as seen.

## [2.2.6] - 2026-11-13

### 修复

- 强提醒每次打开只弹一次，关掉以后不会再跳出来。
- 从后台切回应用时也会补拉一次强提醒（以前只有冷启动才拉）。

## [2.2.6] - 2026-11-13 (English)

### Fixed

- A strong notice shows once per app launch and no longer pops back right after you close it.
- The notice is also fetched when the app returns from the background, not only on a cold start.

## [2.2.5] - 2026-11-13

### 新增

- 打开应用时可能整页弹出一条强提醒，内容由官网下发，改一句话不用等新版。
- 设置 → 服务器 的过滤范围多了一个按钮，点一下就把过滤中心设成你现在的位置。

### 调整

- 数据上限搬到 设置 → 数据 的最上面。
- 装上新版的第一屏会列出这一版改了什么。
- 欢迎与「安装包要不要留」分成两步问，各自只问一次。

### 修复

- 更新页会联网核对安装包：版本号、仓库里那份的摘要、签名，三道都对上才算通过。
- 没联网时更新页写「没有联网，无法校验版本号是否一致」。
- 这条渠道本来就没有摘要可查时，更新页说的是查不到，不再当成没联网。
- 无法校验（没联网或查不到摘要）时，安装前要你再确认一次。

## [2.2.5] - 2026-11-13 (English)

### Added

- A strong notice can fill the screen when you open the app; its text comes from the official
  site, so a wording change needs no new version.
- The receive range on Settings → Server has a button that puts the filter centre on where you
  are now.

### Changed

- Data limits now sit at the top of Settings → Data.
- The first screen after an update lists what changed in this version.
- The welcome step and the "keep the installer?" question are separate, each asked once.

### Fixed

- The update page checks the package online: version, the digest published with the release, and
  the signature — all three must match.
- Offline, the update page says it cannot verify the version.
- When the channel has no digest at all, the page says it cannot find it instead of blaming the
  network.
- When the package cannot be verified, installing asks you to confirm first.

## [2.2.3] - 2026-11-12

### 更新

- 更新页会显示这个安装包的签名到底校没校：正在校验 / 已校验 / 与本机不一致。
- 更新渠道的那份清单改由官网下发，渠道地址变了不用等新版。

## [2.2.3] - 2026-11-12 (English)

### Update

- The update page says whether this package's signature was checked: checking, verified,
  or not matching this device.
- The list of update channels now comes from the official site, so an address change does
  not wait for a new version.

## [2.2.2] - 2026-11-12

### 更新

- 下载的安装包放在手机的「下载」文件夹里，文件管理器里能直接找到。
- 下载完会核对安装包的签名，对不上的包不会留下来。
- 装上新版第一次打开时问一句要不要删掉安装包，勾过「以后也这样」就不再问。

## [2.2.2] - 2026-11-12 (English)

### Update

- The downloaded update package goes into the phone's Downloads folder, where the file
  manager can find it.
- The package signature is checked after the download; a package that does not match is
  removed.
- The first start after updating asks whether to delete the package. Tick "do this from
  now on" and it stops asking.

## [2.2.1] - 2026-11-12

### 服务器

- 「设置 → 服务器 → APRSNETCN」多了 HTTP 端口一格，默认 8899。
- 24 小时台站与云同步按这一格连，服务器把 HTTP 开在别的端口上也能用。

### 同步

- 云端把历史轨迹全部留下，不再只留一年。
- 换一台机器登录后，云端每一天的轨迹都会拉回来。
- 本机有、云端缺的那几天，同步时补传上去。

### 引导

- 首次引导第 3 步的「从备份恢复」按钮点不动，现在能用了。

## [2.2.1] - 2026-11-12 (English)

### Server

- Settings → Server → APRSNETCN has an HTTP port field, 8899 by default.
- The 24-hour station list and cloud sync connect on that port, so a server that runs HTTP
  somewhere else works too.

### Sync

- The cloud keeps every day of track history, not just the last year.
- After signing in on another device, every cloud day of track history is pulled back.
- Days the cloud is missing are uploaded on the next sync.

### Setup

- The "restore from backup" button on step 3 of the first-run guide was dead; it works now.

## [2.2.0] - 2026-11-12

### 安全

- 供应链事件已审计完成：注入的构建流程一次也没有执行过，构建阶段注入的密钥没有被读取。
- 已更换 Android 签名证书并重新构建，旧签名作废。
- **签名换了，旧版本不能覆盖安装，需要先卸载再装这一版。** 卸载前请先导出备份。

### 构建

- 构建流程锁定 Flutter 3.47.9，不再跟随 stable 自动漂移（Flutter 3.50.0 要求 Gradle 插件 9.1.1，会直接构建失败）。

## [2.2.0] - 2026-11-12 (English)

### Security

- The supply-chain incident has been fully audited: the injected build pipeline never executed, and
  no build-time secret was ever read.
- The Android signing certificate has been replaced and the app rebuilt; the old signature is
  retired.
- **Because the signing key changed, this build cannot be installed over an older one. Uninstall the
  old version first - export a backup before you do.**

### Build

- The build pipeline is pinned to Flutter 3.47.9 instead of floating on the stable channel
  (Flutter 3.50.0 requires Android Gradle Plugin 9.1.1 and fails the build outright).

## [2.1.43] - 2026-11-06

### 云同步

- 云同步的地址跟着「APRSNETCN SERVER」那条链路走，地址填了才连。
- 服务器地址空着时，同步卡那一行写「未填」，不再自己找一台服务器。
- 没填地址就点同步，会提示先在上面填 APRSNETCN 服务器地址。
- 别人发给你的、你发给别人的消息，服务器看到了都记一份。
- 第一次同步把云端的消息整份拉回来，重装以后记录还在。

## [2.1.43] - 2026-11-06 (English)

### Cloud sync

- Cloud sync uses the address of the APRSNETCN SERVER link and only calls it once an address is
  filled in.
- With the address blank, the sync card shows Empty in that row instead of falling back to a server
  of its own.
- Tapping sync without an address asks you to fill in the APRSNETCN server address above first.
- Messages others send you and messages you send others are both kept on the server.
- The first sync pulls the whole message history back, so it survives a reinstall.

## [2.1.42] - 2026-11-06

### 云同步

- 云同步搬到「设置 → 服务器 → APRSNETCN SERVER」那一页，跟那条链路在一起配。
- 「设置 → 功能」里多了一个云同步开关。关掉之后不再联网，两条链路照旧收发。
- 同步内容可以分开选：消息、历史轨迹各一个开关。
- 自动同步的间隔可以选五分钟、十五分钟或一小时。
- 云端数据里多了云端备份的份数，「登录的设备」里能看到哪几台设备登录过，别的设备可以移出。

## [2.1.42] - 2026-11-06 (English)

### Cloud sync

- Cloud sync moved to Settings -> Server -> APRSNETCN SERVER, so it is configured on the page of
  the server that holds the data.
- Settings -> Features gained a cloud sync switch. Turn it off and the app makes no cloud
  requests; both links keep working.
- What syncs is now a choice: messages and track history each have their own switch.
- Auto sync can run every five minutes, fifteen minutes or an hour.
- On the server figures gained the number of cloud backups, and Signed-in devices shows which
  devices have logged in, with the others removable.

## [2.1.41] - 2026-11-06

### 云同步

- 登录 APRSNETCN 名单账号之后，收发的消息一条条存到服务器上，历史轨迹按天存上去。
- 换一台设备登录同一个呼号，消息和轨迹都拉回来。
- 两台设备同一天都记了轨迹，相距五十米以内、相隔三秒以内的点算同一个点，地图上只有一条线。
- 备份页可以把勾选的几组存到云端，也可以从云端取回。云端留最新三份，取回先出预览。
- 云同步在「设置 → 服务器」里，跟两条互联网链路挨着。那里写着云端有多少条消息、多少天轨迹，
  有「立即同步」和「清空云端数据」。
- 服务器地址跟着 APRSNETCN 链路走，没有第二个地址要填。
- 同步方式三档：关闭 / 手动 / 自动。自动是每五分钟一轮。
- 连接是明文 HTTP，页面上写着这一句。
- 没有登录的机器照旧只用本机数据。

## [2.1.41] - 2026-11-06 (English)

### Cloud sync

- Sign in with an APRSNETCN account and messages are stored on the server one at a time, with
  each day of track history uploaded on its own.
- Sign in with the same callsign on another device and both come back.
- When two devices record the same day, points within fifty metres and three seconds of each
  other count as one, so the map shows a single line.
- The backup page can upload the selected groups to the cloud and restore them from there. The
  three newest are kept, and a restore shows a preview first.
- Cloud sync lives in Settings -> Server, next to the two internet links. It shows how many
  messages and track days the cloud holds, with Sync now and Clear cloud data.
- The server address follows the APRSNETCN link. There is no second address to fill in.
- Three modes: off / manual / auto. Auto runs every five minutes.
- The connection is plain HTTP, and the page says so.
- Without a sign-in the app keeps everything on the device as before.

## [2.1.40] - 2026-11-05

### 历史轨迹

- **历史轨迹叠层**：历史轨迹页多了一个入口，把台账里每一天画在同一张底图上。一天一条线、
  一个颜色，底部一排日期片点一下就能藏起或放回那一天，视野一次套到所有选中的点上。
  导出一张 PNG：Android 存到下载目录或直接拉起分享面板，桌面写进下载目录。

### 地图

- **浮层不再互相压住**：工具列的底部预留改成「两道横幅都挂着时的顶部锚点」与「上报横杠
  出现时的底部占用」两者取大，列数仍然只跟窗口尺寸走并封顶三列，真装不下时由贴底控件
  让位。顶端那两条一次性提示（选点提示、搜索命中）并进左上那一列，宽度让开工具列，
  不再糊在信息条上。

### 省电

- **省电模式**（设置 → 定位）：GPS 采样压到不低于 30 秒，自己选的那一档不被改掉，关掉
  省电模式就回来；地图上移动台站的脉冲动画也停下，它是地图唯一的每帧重绘来源。
- **低电量提醒**：20% / 10% / 5% 三档各提一次，充电中不提，已经开着省电模式也不提，
  电量回到 25% 以上重新计数。提醒上带一个直接开启省电模式的按钮。

### 更新

- **更新渠道页去掉付费提示**：顶部那条「阿里云 OSS 由开发团队付费」整条删掉，两条阿里云
  渠道的副标题换成它们真正的地址，与 GitCode 那一行同一个口径。

---

## [2.1.40] - 2026-11-05 (English)

### Track history

- **Track overlay**: the history page has a new entry that draws every day from the log on one
  map. One line and one colour per day, a row of date chips at the bottom to hide or bring back
  a single day, and one tap fits the view to everything still shown. It exports a PNG: on
  Android it goes to the download folder or straight into the share sheet, on desktop into the
  download folder.

### Map

- **Overlays no longer sit on top of each other**: the toolbar reserves the larger of the top
  anchor with both banners up and the bottom space once the report bar appears, the column count
  still follows the window size only and is capped at three, and the bottom controls step aside
  when it really does not fit. The two one-off hints at the top (pick hint, search hit) are now
  the first rows of the top-left column and stop at the toolbar's edge instead of covering the
  info line.

### Power

- **Power saving** (Settings → Location): GPS sampling is clamped to at least 30 seconds without
  overwriting your own choice, and your interval comes back as soon as the mode is off; the pulse
  animation on moving stations stops too, which was the map's only per-frame repaint.
- **Low battery reminder**: one reminder at 20% / 10% / 5%, skipped while charging or when power
  saving is already on, and the count restarts once the battery is back above 25%. The reminder
  carries a button that switches power saving on.

### Update

- **The update channel page drops the paid-usage note**: the "Aliyun OSS is paid for by the
  developer team" line at the top is gone, and the two Aliyun channels show their real addresses
  in the subtitle, the same way the GitCode row does.

---

## [2.1.39] - 2026-10-31

### 音频与上报

- **音频输出跟随耳机 / Type-C / 蓝牙**：本 App 的播放原来被标成「提示音」内容类型，部分
  ROM 会把它当 UI 提示音直送扬声器 —— 于是别的 App 插上耳机就转耳机，只有本 App 还在外放。
  现在按媒体内容处理，并按系统当前已连接的输出设备（有线 / USB / 蓝牙）显式绑定；没有外接
  时仍走系统默认。
- **「位置上报」按钮更可靠**：加大命中区，并由按钮自己吃掉手势 —— 地图底部横杠不再抢点击
  （长按也不会误弹身份面板）。还没拿到本轮定位时不再是一个「点了完全没反应」的禁用态，
  而是给出「等待定位」提示；未连接时会明确说没发出去，不再显示「已发送」。
- **顶栏与上报条的按钮尺寸统一**：天气、连接状态、连接按钮、快捷按钮、上报动作组统一为
  30px 高、同一圆角与字号 —— 并排时不再高低不齐。
- **横屏地图操作控件不再被导航栏遮挡**：横屏时系统导航栏 / 挖孔在屏幕**右**侧，而地图
  原来只让了底部安全区 —— 贴右的工具列、上报横杠、底部坐标条会被盖住。现在右侧安全区
  一并计算，搜索提示与选点提示也相对可见地图区居中。

---

## [2.1.39] - 2026-10-31 (English)

### Audio and reporting

- **Audio output follows a plugged-in headset / Type-C / Bluetooth**: playback was tagged as
  "sonification", and some ROMs send that straight to the speaker - other apps switch to the
  headset but this one stayed on the loudspeaker. It is treated as media now and bound
  explicitly to the currently connected output device (wired / USB / Bluetooth). With nothing
  plugged in, the system default is kept.
- **More reliable "report now" button**: bigger hit targets, and the button claims its own
  gesture so the map's bottom bar no longer steals the tap (a long press no longer opens the
  identity sheet by mistake). Before a current fix exists the button stays tappable and says
  "waiting for a fix" instead of being silently disabled; when disconnected it says so instead
  of claiming the position was sent.
- **Top bar and report bar controls share one size**: weather, link status, connect, quick panel
  and the report actions are all 30px high with the same corner radius and text size, so they no
  longer sit at different heights.
- **Landscape map controls are no longer hidden behind the navigation bar**: in landscape the
  system bar / notch sits on the right, while the map only respected the bottom inset - the
  right-hand toolbar, beacon bar and bottom coordinate bar were covered. The right inset is now
  applied too, and the search/pick hints centre inside the visible map area.

---

## [2.1.38] - 2026-10-29

### 地图

- 右侧工具列的排列只跟窗口尺寸走。拉开内容面板不会再让它换列或换位置。

### 数据来源

- 启用一条通道，这条通道的位置发射也跟着打开。切到高级模式时勾选与通道开关一致。
- 设备页去掉重复的小字：数据来源卡只留每条链路的名字和通没通，细节在各自的子页里。

### 音频

- 声卡在收报文时，地图的上报横条和精简模式的状态条底下多一条声压条。

### 经纬度

- 度分、度分秒的分与秒补到两位，读数位数不再跳。
- 消息里的位置气泡、策略点的信息卡也按设置里的格式显示。

### 首次引导

- 加一步「要哪些功能」：天气和七个模块在这里就能选，关掉的不出现在设置里。
- 向导里留着历史轨迹就一起打开记录。

### 关于

- 代码贡献里加上 BG7PFE 的中文编码兼容。

---

## [2.1.38] - 2026-10-29 (English)

### Map

- The right-hand toolbar lays itself out from the window size alone. Opening a content pane no longer re-columns or moves it.

### Sources

- Turning a channel on also turns on its position transmit. The advanced per-link ticks now match the channel switches.
- The device page lost its repeated small print: the source card keeps each link's name and whether it is up, the rest lives on that link's own page.

### Audio

- While the sound card is receiving, the map's beacon bar and the lite status bar carry a level strip.

### Coordinates

- Minutes and seconds in the degree-minute and degree-minute-second formats are padded to two digits, so the readout stops changing width.
- Position bubbles in messages and the strategy point card follow the format chosen in settings.

### Onboarding

- New "Which extras do you want" step: weather and the seven modules can be picked here, and a module you turn off leaves the settings page.
- Keeping the track history module during onboarding also turns its recording on.

### About

- BG7PFE added to the code contributions for the Chinese text encoding.

---

## [2.1.37] - 2026-10-28

### 链路

- 位置报文同时发往射频和互联网时，两条链路各用各的报头。射频那份不再带 TCPIP*，中继路径保住了。互联网那份也不会带上 WIDE。
- 消息按它自己那条链路算报头，与位置报文无关。

### 设备面板

- 新增「高级连接通道设置」，默认关。关着时位置与状态报文发给所有已连上的链路。
- 消息照旧按上次勾的那条发，这个开关不影响它。
- 打开开关就回到逐条挑：位置可以多选，消息单选。

### 地图

- 右侧那排按钮的分栏不再跟屏幕上的临时占位走。横幅出现、开始上报、拉开面板都不会让它重排。
- 中心经纬度读数默认关。想看在右侧工具列点那颗准星，设置里那一行照旧能用。

### 报文

- 收到的报文自动识别 UTF-8 和 GBK，中文不再变成乱码。感谢 zhwb187。

### 首次引导

- 服务器那一步加了一个大按钮，可以直接跳过，稍后在设置里填。点它会清空已填的地址。

---

## [2.1.37] - 2026-10-28 (English)

### Links

- When a position packet goes out on radio and on the internet at once, each link uses its own header. The radio copy no longer carries TCPIP*, so its digipeater path survives. The internet copy no longer carries WIDE.
- A message computes its header from the link it is sent on, independent of the position packet.

### Device panel

- New "Per-link sending" switch, off by default. While it is off, position and status packets go out on every connected link.
- Messages keep going on the link you picked last. The switch does not touch them.
- Turn it on to pick per link again: position can be several links, messages one.

### Map

- The button column on the right no longer re-flows with whatever is temporarily on screen. A banner appearing, reporting starting or the panel opening no longer rearranges it.
- The centre coordinate readout is off by default now. Tap the crosshair in the tool column to see it; the settings row still works.

### Packets

- Incoming packets are detected as UTF-8 or GBK, so Chinese no longer turns into mojibake. Thanks to zhwb187.

### First-run wizard

- The server step has a large button to skip it and fill the address later in settings. Tapping it clears whatever was typed.

---

## [2.1.36] - 2026-10-27

### 地图

- 往一个方向一直拖，经度不再越滚越大，拖回来还是原地。
- 屏幕正中多了一个中心标记和读数牌，写着这里的经纬度。手机没有悬停，靠它看地图中心落在哪。设置 → 显示 → 地图 可以关掉。
- 右侧按钮按当帧剩下的高度分列，最下面那颗不再被上报条压住。窄屏横屏、分屏下都能点全。

### 坐标格式

- 经纬度可以按度分、度分秒显示。地图底部读数、我的位置、台站详情、选点的提示都跟着变。设置 → 显示 里选。
- 只改显示。报文、存储和地图计算仍是十进制，换格式不影响发出去了什么。

### 订阅

- 订阅命中弹一条系统通知，标题是订阅值，正文是呼号和报文内容。同一条规则 30 秒内只计数，不刷屏。
- 设置 → 订阅 顶部可以关掉通知，命中记录照记。

### 设置

- 打开设置页时，卡片逐条淡入上移。

---

## [2.1.36] - 2026-10-27 (English)

### Map

- Dragging one way no longer makes the longitude climb without end; drag back and you land where you started.
- A centre mark and a coordinate readout now sit in the middle of the map. A phone has no hover, so this is where the centre is. Settings → Display → Map can hide it.
- The buttons on the right split into columns by the height actually left on screen, so the bottom one is no longer buried under the report bar. Narrow landscape and split-screen get every button.

### Coordinate format

- Latitude and longitude can read as degrees-minutes or degrees-minutes-seconds. The map readout, my position, station details and the pick prompt follow it. Choose it in Settings → Display.
- Display only. Packets, storage and map maths stay decimal, so what goes on air does not change.

### Subscriptions

- A match raises a system notification titled with the watched value, carrying the callsign and the packet text. The same rule counts once per 30 seconds instead of flooding.
- Settings → Subscriptions can turn the notification off and still keep the match record.

### Settings

- Cards fade in and rise one by one when the settings page opens.

---

## [2.1.35] - 2026-10-26

### 地图看得清楚了

- 沉浸地图不再用青色圆点，改用台站自己的 APRS 符号。图标反向转回来，转地图时不会歪着头。离线台站去饱和。
- 单击台站后那条小条重排：头行是呼号、状态和距离，第二行只写在的速度 / 高度 / 网格，备注最多两行，状态报文单独一行。
- 小条按屏幕边缘夹紧，靠近底边时翻到标记上方。
- 缩放时不再整片闪一下：瓦片进了一层内存缓存，磁盘都不用等。

### 订阅

- 设置 → 订阅：盯住一个台站、一个中继，或者报文里的一个词。命中记在一页里，可点开看原文。
- 台站面板的菜单里也能直接订阅这一台。

### 消息

- 发给我其他 SSID 的消息也收下了，气泡上会标出来。输入栏上方多一条「发送 ID」，可以选用哪个 ID 回。
- 设置 → 连接 可关掉这一档，只收发给本机 ID 的消息。

### 快捷面板

- 设备快捷面板多了一组「我的其他 SSID」，列出同呼号下的其他设备。
- 装 APRSlocus 的那几台可以远程激活、发一次信标、停止上报。别的设备点开看信息。
- 远程指令只认同一呼号发来的报文。

### 轨迹与上报

- 卫星弱又没开强制网络上报时，轨迹点放稀，精度差到没法用就不记，等下一次有效定位。
- 电脑端可随位置报文带上 CPU 与内存占用率。设置 → 自动上报 里打开，默认关。

---

## [2.1.35] - 2026-10-26 (English)

### The map reads better

- The immersive map draws each station's own APRS symbol instead of a cyan dot. Icons counter-rotate so they stay upright while the map turns; offline stations are desaturated.
- The chip that follows a tapped station was re-laid out: callsign, status and distance on the head line, speed, altitude and grid on the second, up to two lines of comment, and the status frame on its own line.
- The chip is clamped to the screen and flips above the marker near the bottom edge.
- Zooming no longer flashes the whole map: tiles now sit in a memory cache, so even the disk is not on the path.

### Subscriptions

- Settings → Subscriptions: watch a station, a digipeater, or a word inside a packet. Matches collect on one page with the raw line.
- The station panel's menu can watch that station directly.

### Messages

- Messages addressed to another SSID of your callsign are accepted and marked in the bubble. A Send as row above the input lets you answer from either ID.
- Settings → Connection can turn that off and keep only messages for this device's ID.

### Quick panel

- The device quick panel gained My other SSIDs, listing the other devices under your callsign.
- The ones running APRSlocus can be woken, told to send one beacon, or told to stop reporting. Other devices open their info panel.
- Remote commands are only accepted from the same callsign.

### Track and reporting

- With a weak satellite fix and no forced network reporting, track points thin out; a fix too poor to trust is skipped until the next valid one.
- Desktop builds can carry CPU and memory load in the position packet. It is a switch under Settings → Auto reporting, off by default.

---

## [2.1.34] - 2026-10-24

### 位置可以模糊

- 设置 → 自动上报 新增「定位模糊」：关、约 200 米、约 2 公里、约 20 公里。默认关。
- 走 APRS101 的位置模糊：只把最低位的几个数字换成空格，对方看到的是一片方格而不是一个点。
- 只改发出去的那一包。本机地图、轨迹与网格仍按真实坐标算。

### 首页的上报开关不再被挤掉

- 连着但还没点「开始上报」时，首页那枚自动/单次开关以前整块让位给按钮，只剩一个「立即上报」。现在两枚并排，两个方向随时切。
- 地图状态栏、我的面板、沉浸页与精简模式状态条一起改。

---

## [2.1.34] - 2026-10-24 (English)

### Your position can be fuzzed

- Settings → Auto reporting gained Location fuzz: off, about 200 m, 2 km, 20 km. Off by default.
- It follows APRS101 position ambiguity: the lowest digits become spaces, so a receiver sees a square instead of a point.
- Only the packet that goes out changes. The local map, the track and the grid still use the real coordinates.

### The auto/single switch no longer gives way

- While a link is up but reporting has not been confirmed yet, the auto/single switch used to give way to the start button, leaving only Send once. The two now sit side by side and switch both ways at any time.
- The map bar, my panel, the immersive page and the lite status bar change together.

---

## [2.1.33] - 2026-10-23

### 桌面上多了一枚托盘图标

- **关闭窗口不再直接退出**。窗口收进系统托盘，报文照收，链路不断。
- 托盘菜单有三条：显示主窗口、隐藏到托盘、退出 APRSLocus。左键点图标在显示与隐藏之间切换。
- 设置 → 显示 里多了一档「关闭窗口时最小化到托盘」，默认开着。关掉它，关窗口就恢复成退出。
- 托盘建不起来时不拦关闭。窗口关掉之后找不回来，比不做这个功能更糟。

### 台站备注与详情面板不再截断

- 台站备注以前在数据层就被砍到 60 字，多出来的换成省略号。现在整条保留，台站列表、详情面板、地图浮窗都是全文。
- 台站详情面板里「最近报文」的每一行改为整条折行，长报文的尾巴不再被省略号吃掉。

### 1.0 界面收拾了一遍

- 侧栏 Logo 与导航图标对齐到同一条左基线。
- 顶栏一排控件同高同间距，三项统计收成一只胶囊。
- 窄屏底栏与侧栏共用同一套选中态，未读角标合并成一个。
- 未连接与验证码两条横幅统一成同一个形状。

---

## [2.1.33] - 2026-10-23 (English)

### A tray icon on the desktop

- **Closing the window no longer quits.** The window goes to the system tray, packets keep arriving, and the links stay up.
- The tray menu has three rows: show the window, hide to tray, quit APRSlocus. A left click on the icon toggles the window.
- Settings → Display gained Minimize to tray on close, on by default. Turn it off and closing the window quits again.
- When the tray cannot be created, closing is not intercepted. A window that vanishes with no way back is worse than not shipping this.

### Station notes and the detail panel are no longer cut off

- A station note used to be cut to 60 characters in the data layer, the rest replaced by an ellipsis. The whole note is kept now, and the station list, the detail panel and the map popup all show it in full.
- Each row under Recent packets in the station detail panel now wraps in full, so the tail of a long packet is no longer swallowed by an ellipsis.

### A pass over the 1.0 shell

- The sidebar logo and the navigation icons now share one left baseline.
- The top bar controls share one height and one gap, and the three counts collapse into a single capsule.
- The narrow-screen bottom bar uses the same selected state as the sidebar, and the unread badges are one badge.
- The disconnected banner and the passcode banner now share one shape.

---

## [2.1.32] - 2026-10-22

### 新手引导重做

- **引导现在是八步**：语言、用户协议、欢迎、呼号、符号、接收筛选、服务器、配置完成。每一步只问一件事。
- 呼号按软件里同一套规则校验，形状不对就停在原地提示。把 `-SSID` 直接写在呼号框里也行，会自动拆到后缀，下面实时显示完整呼号。
- 服务器的最后一步跟着地址走。地址留空时按钮只写「完成」，软件不会替你连到任何地方。
- 新增的最后一页回读你的呼号、符号和服务器，再指出接下来三处地方：看台站、发位置、使用手册。
- 欢迎页多了一个「从备份恢复」。换机或重装的人在这里整份导入备份，不用先走完七步再进设置，呼号、符号、筛选和服务器跟着一起回来。

---

## [2.1.32] - 2026-10-22 (English)

### Setup wizard rework

- **The wizard now has eight steps**: language, terms, welcome, callsign, symbol, receive filter, server, done. Each step asks one thing.
- The callsign is checked with the same rules the app uses, and a wrong shape stops you there. You can also type `-SSID` straight into the callsign box; it is split into the suffix, and the full callsign shows below as you type.
- The last step follows the address. With the address empty the button reads Finish only, and the app connects nowhere on your behalf.
- A new final page reads back your callsign, symbol and server, then points at three places: stations, sending a position, the manual.
- The welcome page gained Restore from a backup. On a new phone or after a reinstall you import the whole backup here instead of walking seven steps first, and the callsign, symbol, filter and server come back with it.

---

## [2.1.31] - 2026-10-22

### 电台页可以验证操作证

- **电台页多了一块「操作证验证」**：点进去是单独一页，先把说明读完、点「我同意」，才出现表单。
- 填姓名和证书编号，程序向 CRAC 的验证接口查一次。没有人工审核，结果只回本机，只保留是否通过和证书类别。
- 验证自愿，不验证也能照常用。只有内地的呼号显示这一块。

---

## [2.1.31] - 2026-10-22 (English)

### Licence check on the station page

- **The station page gained a licence check block**: tapping it opens a page of its own, and the form only appears after you read the notes and tap "I agree".
- Type your name and licence number; the app asks the CRAC check endpoint once. No human review, the result comes back to this device only and keeps just the pass and the licence class.
- Verification is voluntary, the app works the same without it, and only mainland China callsigns see the block.

---

## [2.1.30] - 2026-10-22

### 历史轨迹默认不记录

- **历史轨迹以前是一直在记的**：定位一动就往按天的文件里写，谁翻过账看得一清二楚。现在默认关，要记就在设置 → 历史轨迹页顶部把开关打开。
- 关着时那一页会直接说记录没开。已经记下的那些天照旧能看、能删、能导出 GPX。

### 精简模式补回上报状态条

- **精简模式的页签下面多了一行**：左边是现在这一发是什么（未连接、距下次上报 42s、待确认上报这一类），右边是「自动 / 单次」与「立即上报」。
- 以前在精简模式里想手动发一包，得绕到设置页去。这一行与地图页那条横杠用的是同一份文案。

---

## [2.1.30] - 2026-10-22 (English)

### Track history is off by default

- **Track history used to record all the time**: every fix went into that day's file. It is off by default now; turn it on at the top of the track history page.
- While it is off, that page says so plainly. Days you already recorded stay viewable, deletable and exportable as GPX.

### The reporting bar is back in lite mode

- **Lite mode has one more row under the tabs**: what this beacon is on the left (not connected, 42s to the next beacon, waiting for confirmation), auto or single plus send now on the right.
- A manual beacon in lite mode used to mean a trip to settings. The row shares its wording with the bar on the map page.

---

## [2.1.29] - 2026-10-22

### GPS 模式下不再停在「已保存位置」

- **GPS 模式下偶发不定位，界面一直停在「已保存位置」，切到模拟位置再切回来才恢复**：启动后自动起定位那一步只等 900 毫秒就判断加载完成，真机上配置加载更慢，这一步被跳过，之后再没有东西去起 GPS。
- 现在等配置加载真的完成后才起定位。回到前台还会补一次检查，前台服务被系统掐掉就重起。

### GPS 采样间隔可调

- 设置 → 定位上报 → 定位模式里多一行「GPS 采样间隔」，1 / 2 / 3 / 5 / 10 / 30 秒六档，默认 1 秒。
- 嫌耗电就往大调。只作用于 GPS，网络定位仍固定 10 秒；只在 Android 且不是纯网络模式时出现。

---

## [2.1.29] - 2026-10-22 (English)

### No more sitting on a saved position in GPS mode

- **In GPS mode the app sometimes stopped locating and stayed on "saved position"; switching to simulated location and back brought it round**: the start-up step that begins locating waited a fixed 900 ms for the settings to load, real devices load slower, that step was skipped, and nothing started GPS afterwards.
- Locating now waits until the load has really finished. Coming back to the foreground checks once more and restarts the foreground service if the system killed it.

### GPS sampling interval

- Settings → Beaconing → Location mode gained a GPS sampling row: 1 / 2 / 3 / 5 / 10 / 30 seconds, 1 second by default.
- Raise it to save battery. It affects GPS only, network locating stays at 10 seconds, and the row shows on Android outside network-only mode.

---

## [2.1.28] - 2026-10-21

### 报尾不会再被切掉

- **IC-705 走 WLAN 发射时，报文末尾常被切掉**：音频还在电台的缓冲里，PTT 已经松了，对方收到的是缺尾的帧，校验不过。
- 现在音频发完后再按住 PTT 一段时间，默认 200 ms。IC-705 页新增「发射后置延迟」，0 到 2000 都能填。
- 手动按住 PTT 把整条报文发完就通的那种情况，这条设置就是它。

### iPhone 上的灵动岛

- **灵动岛和锁屏上能看当前状态**：呼号、正在发生的事、距下次上报的倒计时。
- 与 Android 16 的状态栏胶囊读同一份内容，显示什么在「通知显示样式 → 实时更新」里选。
- 需要 iOS 16.2 及以上。

---

## [2.1.28] - 2026-10-21 (English)

### The tail is no longer cut off

- **Sending over WLAN on an IC-705 often lost the end of a packet**: audio was still sitting in the radio buffer while PTT had already dropped, so the far end got a frame with no tail and failed the check.
- The app now holds PTT for a while after the audio ends. The default is 200 ms; the IC-705 page has a new post-TX delay field that takes 0 to 2000.
- This is the same thing you did by holding PTT by hand until the whole packet went out.

### Dynamic Island on iPhone

- **The Dynamic Island and the lock screen show the current state**: callsign, what is happening, and the countdown to the next beacon.
- It reads the same content as the Android 16 status bar pill. Pick what it shows under Notification style, live updates.
- Needs iOS 16.2 or later.

---

## [2.1.27] - 2026-10-20

### 自选模块

- **设置里新增「功能」页**，把排行榜、荣誉墙、赞助、生命守护、翻译、轨迹、ADIF、天气分成一个个开关。
- 关掉只是收起入口。数据与偏好原样留着，重新打开就回来。
- 默认全部打开，第一次装上这一版的人什么都不用做。

### 精简模式

- **精简模式把外壳换成极简布局**：上面一行状态，下面四个页签，台站、消息、报文、设置。
- 精简模式下模块全部关着，但不会改写你自己关过的那几个。关掉精简模式，原来的选择原样回来。

### 使用手册

- **设置里新增「使用手册」**，在应用内直接打开官网手册，跟着系统语言走。
- 内嵌页面打不开时，交给浏览器。

### 后缀可以填字母

- **呼号后缀支持自定义输入**，1-2 位数字或字母都行，留空就是不填后缀。
- 字母后缀只有自家的 APRSNETCN 服务器收，公共 APRS-IS 可能拒绝登录。

### 小字少了一些

- 设置页去掉了大半解释性小字，只留会让人做错的那几条。

---

## [2.1.27] - 2026-10-20 (English)

### Modules you pick

- **Settings gained a "Features" page** that turns the leaderboard, honours, sponsors, life guard, translation, tracks, ADIF and weather into separate switches.
- Turning one off only hides its entry. Data and preferences stay where they are, and come back when you switch it on.
- Everything starts on, so a first install needs nothing.

### Lite mode

- **Lite mode swaps the shell for a minimal layout**: one status line, then four tabs: stations, messages, packets, settings.
- In lite mode every module is off, but the ones you switched off yourself are left alone. Leave lite mode and your choices return unchanged.

### Manual

- **Settings gained "Manual"**, opening the official manual inside the app, following the system language.
- If the embedded page will not open, the browser takes over.

### Letters in the SSID

- **The SSID field takes custom input**: one or two digits or letters, empty for no suffix.
- Only our own APRSNETCN server accepts a letter suffix; a public APRS-IS server may refuse the login.

### Fewer hints

- Settings dropped most of the small print that explained what a switch does, keeping only the lines that keep you from doing something wrong.

---

## [2.1.26] - 2026-10-20

### 版本太旧时先更新

- **低于官网要求的最低版本时，软件只显示更新页**，返回键直接退出应用。
- 最低版本从 aprslocus.theez.top 读取。拉不到、文件坏了、下限没填，一律放行。
- 更新到下限以上之后，闸门自己消失，不用再点任何按钮。

---

## [2.1.26] - 2026-10-20 (English)

### Update first when this build is too old

- **When your version is below the minimum the official site asks for, the app shows only the
  update page**; the back key quits the app.
- The minimum is read from aprslocus.theez.top. Failing to fetch it, a broken file, or an empty
  floor all let you through.
- Once you are on the floor or above, the gate disappears on its own; there is nothing to tap.

---

## [2.1.25] - 2026-10-20

### 地图双击放大

- **在瓦片地图上双击就放大一级**，围绕你点的那一点，动画与右下角的「+」同一档。
- 没有用系统的双击识别：那会让每次单击都要等一个判断窗口，点台站会变慢。

### 打开软件时

- **上报设置里新增「打开软件时」三档**：不做操作、自动连接服务器、直接进入上报。
- 默认不做操作。换到后两档之前先弹确认框，把后果写清楚。
- 自动连接只连接，上报仍要你自己点。直接进入上报也会先过上传发射的单独同意。

### 待确认上报只发一次

- **自动上报没有开启时，点「待确认上报」只发报一次**，不再顺手把自动上报打开。
- 那枚按钮在总开关没开时写的就是「立即上报」。

---

## [2.1.25] - 2026-10-20 (English)

### Double-tap to zoom the map

- **Double-tapping a tile map zooms in one level** around the point you tapped, with the same
  animation as the "+" button.
- The system double-tap detector is not used: it makes every single tap wait for a decision
  window, which slowed down tapping a station.

### When the app opens

- **Beacon settings gained a "When I open the app" row with three choices**: do nothing, connect
  to the server, or go straight into reporting.
- The default is do nothing. Choosing either of the other two asks for confirmation first and
  says what will happen.
- Auto connect only connects; reporting still waits for your tap. Going straight into reporting
  still asks for the separate upload/transmit consent first.

### One beacon when auto-report is off

- **With auto-report off, tapping the pending-confirmation button now sends one beacon** instead
  of turning auto-report on along the way.
- That button reads "Send now" while the master switch is off.

---

## [2.1.24] - 2026-10-20

### 用户协议升到 V2.0

- **三语正文整体换成 V2.0，条款从 46 条到 59 条。** 新增第五章「信标上传与发射：
  须经单独同意」和附件一「上传/发射信标单独同意书」。
- 位置信标与它形成的连续轨迹，按《个人信息保护法》写清了「敏感个人信息」的
  性质、处理目的与必要性。
- 「关于」页与首次启动显示的版本号一并改成 V2.0。

### 第一次上传或发射前要单独签一次

- **新增一页单独同意书**：三项告知逐条写清，下面是三个功能项，按项勾选
  （APRS-IS 信标上传 / 射频信标发射 / iGate 转发），默认全不勾。
- 五个入口都会先弹这一页：自动上报开关、开始上报、一键开射频信标、网关开关、
  设置里的单独同意卡。签完回到原处，把你点的那个开关真的打开。
- 故意漏勾的那一项不会被打开。

### 撤回与同意日志

- **设置 → 信标上报下面新增「单独同意」卡**，三个功能项各一个开关，关掉就是
  撤回。撤回即时停止发送，并把这次连接的上报确认一起作废，界面退回「待确认
  上报」。
- 日志记下同意时间、所同意的功能项与告知文本的版本。可以单独清除日志，清日志
  不影响已经作出的同意。
- 同意只存在本机，不进备份，恢复出厂时一起清掉。
- 智能体的「立即上报」与「开关自动上报」也检查这一项，没签就如实报错。

---

## [2.1.24] - 2026-10-20 (English)

### Terms of Use raised to V2.0

- **The three-language text is replaced with V2.0, going from 46 clauses to 59.** Chapter 5
  (separate consent for beacon upload and transmission) and Appendix 1 (the consent form
  itself) are new.
- Position beacons and the continuous track they form are now described as sensitive
  personal information under the Personal Information Protection Law, with the purpose and
  the necessity stated in the document.
- The version shown on the About page and in the first-run guide follows to V2.0.

### A separate consent before the first upload or transmit

- **A new consent page**: the three points are spelled out, followed by three features you
  tick one by one (APRS-IS beacon upload, RF beacon transmit, iGate forwarding), all
  unticked by default.
- Five entry points open it first: the auto-report switch, Start reporting, the one-tap RF
  beacon, the iGate switch, and the consent card in settings. After signing, the switch you
  tapped actually turns on.
- A feature you deliberately left unticked is not turned on.

### Withdrawal and the consent log

- **A new "Separate consent" card under beaconing in settings**: one switch per feature, and
  turning one off is a withdrawal. Withdrawal stops sending at once and voids this
  connection's reporting confirmation, so the bar goes back to "waiting for confirmation".
- The log records the time of consent, the features consented to, and the version of the
  notice text. You can clear the log on its own; clearing it does not affect consents
  already given.
- Consent stays on this device only, is not part of a backup, and is cleared by a factory
  reset.
- The agent's "report now" and "toggle auto-report" check it too, and report an error
  instead of claiming success.

---

## [2.1.23] - 2026-10-19

### 设备快捷面板两个入口

- **顶栏点一下就能换链路**：新版外壳（2.0）右上角原来那颗「定位」换成设备快捷面板，
  1.0 顶栏也加了一颗同样的入口。面板里就是数据来源那一张，APRS-IS、APRSNETCN SERVER、
  TNC、音频、PKWDWPL 一屏切换，每一行还能点进它自己的设置页。
- 定位没丢，地图页右侧工具列那颗还在。

### 聊天气泡出现动画

- **来一条消息气泡淡入，往上挪一点点，从 96% 放大回原尺寸**，220 毫秒。
- 同一条消息只播一次，往回翻记录不会重播。

### 长按上报状态条改电台身份

- **地图页那条「距下次上报」横杠，长按弹出电台身份面板**：呼号、SSID、默认徽章、
  台站备注，改完即存，不用离开地图。
- 面板和设置里的电台身份是同一张卡，高级设置与发射按钮留在设置页里。

---

## [2.1.23] - 2026-10-19 (English)

### Two new entries to the device quick panel

- **One tap in the top bar switches links.** The 2.0 shell's last top-bar button is now the
  device quick panel instead of locate, and the 1.0 top bar gained the same button. The panel is
  the data-source card: APRS-IS, APRSNETCN SERVER, TNC, audio and PKWDWPL on one sheet, and each
  row still opens its own settings page.
- Locate is untouched: the map page's right toolbar keeps it.

### Chat bubbles animate in

- **A new bubble fades in, rises a little and scales from 96% to full size** in 220 ms.
- Each message animates once; scrolling back through the history does not replay it.

### Long-press the beacon bar to edit your identity

- **Long-press the "next beacon" bar on the map page to get the station identity panel**:
  callsign, SSID, default badge and station note, saved as you type, without leaving the map.
- It is the same card as in the settings page; the advanced fields and the transmit button stay
  in settings.

---

## [2.1.22] - 2026-10-18

### 通知图标

- **通知栏里的小图标与大图标都用 APP 的 logo**，实时更新的胶囊里也是它 ——
  以前那里是系统那个定位图钉，连接前后还会换成两个样子。
- 消息通知与生命守护告警一并换掉，不再各用各的系统图标。

### 服务器地址能存住了

- APRS-IS 那页的地址、端口、passcode、WebSocket 地址，改完就落盘（防抖 400ms）。
  以前只改了内存里那份配置，退出页面再进来又变回空。

### 去掉小米焦点通知那一档

- 「通知显示样式」回到两档：普通常驻通知、实时更新。小米焦点通知要厂商白名单，
  没有授权时那串参数只会被系统忽略，留着反而让人以为能用。

---

## [2.1.22] - 2026-10-18 (English)

### Notification icon

- **Both the notification's small and large icon are the app's logo now**, including the
  live-update pill. It used to be the system location pin, and changed shape once the
  link connected.
- Message notifications and the life-safety alarm use the same icon now.

### The server address is saved

- Address, port, passcode and WebSocket URL on the APRS-IS page are written to preferences
  as you edit them (400 ms debounce). Before this, only the in-memory config changed, so
  they came back empty after leaving the page.

### The Xiaomi focus option is gone

- Notification style is back to two options: a normal ongoing notification, or live
  updates. Xiaomi focus notifications need a vendor whitelist; without it the system just
  ignores the parameters, and offering it only misleads.

---


## [2.1.21] - 2026-10-18

### 实时更新真的接上了

- 2.1.20 里那两个方法还是走反射调的，release 包经过 R8 时把没人引用的库方法裁掉了，
  所以运行时候找不到。现在改成直接调用，R8 会把它当成真实用到的方法留下。
- 顺带把只给反射用的那几个小函数删了。

---

## [2.1.21] - 2026-10-18 (English)

### Live updates actually hooked up

- In 2.1.20 the two methods were still called through reflection, and R8 strips library
  members nothing references, so they were gone at runtime. They are called directly now,
  which keeps them.
- The little reflection helpers only used for that are gone.

---


## [2.1.20] - 2026-10-18

### 实时更新修好了

- 「实时更新」一直没反应的原因找到了：申请提升的两个方法是 androidx 兼容层
  （NotificationCompat，1.17.0 起）上的，平台的 Notification.Builder 上没有。
  现在先问兼容层，兼容层没有才算这台设备不支持。
- 「通知诊断」多两行：兼容层的 setRequestPromotedOngoing / setShortCriticalText
  有没有。

---

## [2.1.20] - 2026-10-18 (English)

### Live updates fixed

- Why live updates never took effect: the two request methods live on the androidx
  compatibility layer (NotificationCompat, since 1.17.0), not on the platform
  Notification.Builder. The app now asks the compatibility layer first.
- The notification check lists two more lines: whether the compatibility layer has
  setRequestPromotedOngoing and setShortCriticalText.

---


## [2.1.19] - 2026-10-18

### 通知

- **通知显示样式多一档「小米焦点通知」**：小米、Redmi、POCO 上试焦点通知
  （超级岛）；没有厂商许可时照样退回实时更新或普通通知。
- **显示页多一个「通知诊断」**：把本机的系统版本、机型、实时更新与焦点通知
  相关的那几个系统方法有没有、允不允许，一次列出来，可以复制。
- 实时更新不再被「能力查询」一票否决：以前那个查询方法本身也可能不存在，
  缺它就把所有设备都挡住了。现在只要求设置提升的方法存在，提不提由系统决定。

---

## [2.1.19] - 2026-10-18 (English)

### Notifications

- **A third notification style, the Xiaomi focus notification**, tries the super island on
  Xiaomi, Redmi and POCO, falling back to live updates or a normal notification when the
  vendor has not granted permission.
- **The display page has a notification check**: it lists the system version, the model,
  and which of the live-update and focus-notification system methods exist and are
  allowed. The result can be copied.
- Live updates no longer depend on the capability query, which itself may be missing and
  used to block every device. Only the request call has to exist; the system decides.

---


## [2.1.18] - 2026-10-18

### 通知显示样式

- **显示页里能选常驻通知的样式**：普通常驻通知，或者申请 Android 16 的实时更新。
- 选了实时更新，状态栏那一小条里会显示距下次上报的倒计时；提不上去（系统
  低于 16、系统没允许、通知不满足条件）就自动退回普通通知，不会少一条通知。
- 小米、Redmi、POCO 上顺带注入焦点通知参数，系统不认就是普通通知。

---

## [2.1.18] - 2026-10-18 (English)

### Notification style

- **The display page now picks the style of the ongoing notification**: a normal
  ongoing notification, or Android 16 live updates.
- With live updates the status bar pill shows the countdown to the next beacon. Where
  the system lacks it, the app is not allowed, or the notification does not qualify, it
  falls back to the normal ongoing notification. One notification either way.
- On Xiaomi, Redmi and POCO devices the focus-notification parameters are also injected;
  if the system ignores them, it is a normal notification.

---


## [2.1.17] - 2026-10-18

### 发射来源分两类

- **位置与状态报文一条链路，消息另一条**。常见用法是位置走射频、消息走网络，
  现在可以分开选；两条选同一条也照样工作。
- 快捷面板每行两颗圆点，一颗定位图标是位置与状态报文，一颗气泡图标是消息。
  链路自己的设置页上是两行带文字的勾选。
- **位置与状态报文可以勾好多条链路同时发**，射频与网络各一份；最后一条取消不了。
  消息仍是一条。
- 消息按**自己那条**链路的通断判断发没发出去，另一条在线也不顶替。

### 过滤规则共用

- **APRSNETCN 不再有自己的半径与呼号**，两条链路用「服务器」页上同一套过滤
  规则；改完过滤，两条在线的链路都会用新规则重连。
- 群呼号改用 `b/` 前缀，APRS-IS 与 APRSNETCN SERVER 都认。

### 台站面板

- **台站备注与状态报文**从呼号下面挪出来，单独一张卡，一种报文一行。

### 快捷面板

- APRS-IS 那一行点进去就是它自己的设置页，与 APRSNETCN 同一口径。

---

## [2.1.17] - 2026-10-18 (English)

### Two transmit sources

- **Position and status packets pick one link, messages pick another.** The usual
  setup is position over radio, messages over the network; picking the same link for
  both still works.
- Each row in the quick panel carries two dots: the pin icon is position and status,
  the bubble icon is messages. A link's own settings page has the same two choices as
  labelled rows.
- **Position and status packets can tick several links and go out on all of them**, radio
  and network at once; the last one cannot be unticked. Messages stay on one link.
- A message is judged sent by **its own** link; the other link being online never takes
  over.

### One set of filters

- **APRSNETCN no longer has its own radius and callsigns.** Both links follow the filter
  on the Servers page, and both reconnect with the new rule once it changes.
- Group callsigns now use the `b/` prefix, which both APRS-IS and the APRSNETCN SERVER
  accept.

### Station panel

- **Station comment and status packet** moved out of the line under the callsign into
  their own card, one packet kind per row.

### Quick panel

- Tapping the APRS-IS row opens its own settings page, the same as APRSNETCN.

---

## [2.1.16] - 2026-10-18

### 服务器页

- **设置里的「连接设置」叫「服务器」**。一级列出两条互联网链路：APRS-IS 与 APRSNETCN
  SERVER，各有自己的开关、连接状态与发射圆点，点进去才填地址和端口。
- 过滤范围仍在一级。电台链路（TNC、WLAN 电台、声卡）留在设备页，一行一条。

### 地址不预填

- **任何服务器地址都不预填**。两条链路的地址框一开始都是空的，恢复出厂也清空。
- 地址空着时不会去试一台默认服务器，24 小时台站同步直接跳过。
- 首次运行的向导里两条链路都空着，重新跑向导才回填你自己存过的值。

### 向导

- 服务器那一步可以先选 APRS-IS 或 APRSNETCN SERVER，不再放 passcode 查询的引导。

---

## [2.1.16] - 2026-10-18 (English)

### Server page

- **Settings now calls the page “Servers”** instead of connection settings. It lists the
  two internet links, APRS-IS and APRSNETCN SERVER, each with its own switch, status and
  transmit dot. The address and port live on that link's own page.
- The filter range stays on the same level. Radio links (TNC, WLAN radio, sound card)
  stay on the device page, one row each.

### No prefilled addresses

- **No server address is prefilled.** Both links start empty, and a factory reset clears
  them again.
- With an empty address the app does not try a default server, and the 24 hour station
  sync is skipped.
- The first-run wizard leaves both links empty. Re-running it fills in the values you
  saved yourself.

### Wizard

- The server step now lets you pick APRS-IS or APRSNETCN SERVER first. The passcode
  lookup guide is gone.

---

## [2.1.15] - 2026-10-18

### 两条互联网链路摆平

- **APRSNETCN 和 APRS-IS 是两条并列的链路**。可以只连它，不连 APRS-IS；也可以选它
  作为发送链路。选中它发送时不会改从 APRS-IS 发。
- **发送来源改成每张链路卡上的一个圆点**，原来那张「发送渠道」卡删掉了。
- **这条链路有自己的 passcode**。留空就沿用 APRS-IS 那一格。
- 设备页的链路行、系统面板、数据包页都把它列出来，设备页显示它自己收了多少条。

### 台站详情

- **状态报文单独一块**，写明「状态报文」。台站备注仍在呼号那一列。位置包里的备注
  和 DTI `>` 的状态报文是两种报文，不再混在一起。

---

## [2.1.15] - 2026-10-18 (English)

### The two internet links now sit level

- **APRSNETCN and APRS-IS are two links of equal standing.** You can connect only
  APRSNETCN, without APRS-IS, and you can make it the send link. Packets picked for it
  never go out over APRS-IS instead.
- **The send source is a dot on each link card.** The old send channel card is gone.
- **This link has its own passcode.** Leave it empty to use the APRS-IS one.
- The device page, the system panel and the packet page list it. The device page shows
  how many packets this link has received.

### Station detail

- **The status packet gets a block of its own**, labelled as such. The station note stays
  beside the callsign. A note inside a position packet and a `>` status packet are two
  different packets, so they no longer share a spot.

---

## [2.1.14] - 2026-10-18

### 三处按实测反馈改回来

- **状态报文回到呼号右侧**。上一版把备注与状态报文挪到发送消息下面，滚屏才看得到。
  现在与备注同一列，位置和 2.1.12 一样。
- **设备页的 APRSNETCN 勾选放回去**。那张数据来源卡里两条互联网链路并排，一眼
  看到各自在不在线。
- **连接设置页两条链路各一张卡**。APRSNETCN 不再是「互联网链路」卡里的一行：
  它和「APRS-IS 连接」一样有自己的卡，地址、端口、账号、口令、筛选都在卡里。
  发送渠道单独一张卡，报文只从选中的那条发。

---

## [2.1.14] - 2026-10-18 (English)

### Three things put back after trying the build

- **The status packet is back beside the callsign** on the station detail page. The
  previous build put the note and the status in a card under the message box, where it
  scrolled out of sight.
- **The APRSNETCN switch is back on the device page.** Both internet links sit in that
  data source card again, so you can see at a glance which of them is online.
- **Each link has its own card on the connection settings page.** APRSNETCN is no longer
  a row inside an "internet links" card: it has a card shaped like the APRS-IS one, with
  its address, port, account, password and filter inside. The send channel is its own
  card, and packets leave on the link picked there.

---

## [2.1.13] - 2026-10-18

### 两条互联网链路摆在一起，发报文只走一条

- **连接设置页同时显示两条互联网链路**。APRS-IS 与 APRSNETCN SERVER 各一行开关、
  连接状态和登录结果，地址与账号在各自的子页里填。设备页那一格删了，这两条都是
  服务器链接。
- **发送渠道只选一条**。下拉里选 APRS-IS 或 APRSNETCN SERVER，报文只从选中的那条
  走。选中的副链路没在线时退回主链路，日志说一次。
- **APRSNETCN 有自己的筛选**。半径默认一千公里，可以另外加呼号，不再沿用主链路
  那套范围与群呼号。
- **翻译接口多了 B 站 Index-Translate**。免密钥，免费，自动模式里排第一站。地址与
  模型两格都能改，自己部署也能用。
- **APRSNETCN 的台站同步翻页拉完**，不再只拿前两千台。
- **台站详情的备注与状态报文**挪到呼号下面，各占一整行；来源标签跟着台站一起存。

---

## [2.1.13] - 2026-10-18 (English)

### Two internet links side by side, and packets leave on one of them

- **The connection settings page lists both internet links.** APRS-IS and APRSNETCN
  SERVER each get a switch, their state and the login result; address and account stay
  on their own pages. The tile on the device page is gone, both of these are servers.
- **The send channel is a single choice.** Pick APRS-IS or APRSNETCN SERVER from the
  dropdown and packets leave on that one link. When the picked secondary link is not
  online they fall back to the main link, said once in the log.
- **APRSNETCN has its own filter.** A radius of one thousand kilometres by default, plus
  any callsigns you add; it no longer reuses the main link's range and group calls.
- **A new translation provider: Bilibili Index-Translate.** No key, no cost, and it sits
  first in auto mode. Both the endpoint and the model are editable, so a self-hosted
  deployment works too.
- **APRSNETCN station sync pages through the whole list** instead of the first two
  thousand stations.
- **The station detail page** puts the note and the status packet under the callsign, one
  full row each; the source badge is saved with the station.

---

## [2.1.12] - 2026-10-18

### 两台服务器各发一份，台站标出走的是哪条

- **APRSNETCN SERVER 就是另一台 APRS-IS 服务器**。那一页的说明改成直说：基于
  APRSNETCN SERVER 协议的服务器，地址填进连接设置，收发都走它；在这一页打开，
  是让它与主链路同时在线，各收各的。
- **第二条链路也发报文**。两条链路都在线时，发出去的每一帧两台服务器各收一份；
  主链路指的就是同一台机器时只发一次。
- **台站详情页标出来源**。呼号旁边一枚标签：APRS-IS、APRSNETCN、TNC、声卡、
  PKWDWPL，服务器 24 小时台站接口补进来的也标 APRSNETCN。看的是最后一条报文
  从哪条链路进来，跟着台站一起存，重启还在。

---

## [2.1.12] - 2026-10-18 (English)

### Two servers, one copy each, and every station says which link it came from

- **APRSNETCN SERVER is simply another APRS-IS server.** Its page now says so straight:
  a server built on the APRSNETCN SERVER protocol, put its address in the connection
  settings and it carries traffic both ways; switched on there, it runs alongside the main
  link and each keeps its own feed.
- **The second link sends too.** With both links online, every packet goes out once per
  server; when the main link already points at the same machine it goes out once.
- **The station detail page says where the station came from.** A badge next to the
  callsign: APRS-IS, APRSNETCN, TNC, sound card, PKWDWPL, and APRSNETCN for stations the
  24-hour station API brought in. It follows the last packet heard and is saved with the
  station, so it survives a restart.

---

## [2.1.11] - 2026-10-17

### 副链路自己一页，服务器地址可以自己填

- **APRSNETCN SERVER 从连接设置里搬出来，单独一页**。地址、端口、账号口令、登录结果、
  重新连接，排法与 APRS-IS 那一页一致。原来它挤在主连接卡下面，两件事混成一件看。
- **服务器地址和端口不再写死在代码里**。默认还是预置的那一台，换机器、走反代、
  自己搭一台试，都只改这两格，填完给一个「重新连接」。地址留空就不连。
- **数据来源卡分了两组**。「互联网链接」里 APRS-IS 与 APRSNETCN SERVER 并排，
  TNC、WLAN 电台、声卡归到「电台链路」。
- **24 小时台站改成只有按下「立即同步」才拉**。连上链路不再自己发那次 HTTP 请求，
  也就不会再悄悄送一遍账号口令。说明写在按钮左边，上次结果在按钮下面。

---

## [2.1.11] - 2026-10-17 (English)

### The secondary link gets its own page, and its address is yours to fill

- **APRSNETCN SERVER moved out of the connection settings into a page of its own.**
  Address, port, account and password, login result, reconnect: the same arrangement the
  APRS-IS page uses. It used to sit under the main connection card and read as one thing.
- **The server address and port are no longer hard-coded.** The preset machine is still the
  default; swapping machines, going through a proxy or trying one you run yourself is a matter
  of editing those two fields and tapping reconnect. An empty address does not connect.
- **The data source card is split into groups.** APRS-IS and APRSNETCN SERVER sit side by side
  under "Internet links"; TNC, WLAN radio and the sound card fall under "Radio links".
- **The 24-hour station list is pulled only when you tap "Sync now".** Connecting no longer
  fires that HTTP request, so the account and password are not sent behind your back either.
  The hint sits left of the button, the last result below it.

---

## [2.1.10] - 2026-10-17

### 多开一条只听的链路，网络那头也能跟着收

- **连接设置里多了「APRSNETCN 副链路」**。打开之后它和主链路同时在线，只收不发：
  发出去的报文永远还是走主链路那一台服务器，两条链路各收各的台站，互不顶替。
- **名单账号和口令填在副链路自己那一格里**。有些服务器给白名单呼号发了账号，
  登录时带上才认；这两个值只写进副链路的登录行，主链路的登录一个词都不多。
  口令填错时链路照样显示已连接，卡片里会多一行说清原因。
- **服务器那 24 小时里的台站可以拉一份进来**。点「立即同步」，服务器替我们听到的
  那一大片就并进列表，只补空，已经收到的呼号一个都不动。来源会标成服务器。
  这件事只有你按下按钮才做，连上链路不会自己去请求。
- **两条链路收到同一帧只记一次**。同一句报文从两边都进来时，列表里不会出现两个
  一样的行。

---

## [2.1.10] - 2026-10-17 (English)

### A second link that only listens

- **The connection settings have their own APRSNETCN section now.** Switch it on and it runs
  alongside the main link, receive only: every packet you send still goes out through the main
  server, and the two links collect their stations independently.
- **The account and password live in that section.** Some servers issue an account to whitelisted
  callsigns and only accept a login that carries it. Those two values go into the secondary
  link's login line only; the main link's login gains no extra word. A wrong password still
  leaves the link looking connected, so the card adds a line that says why.
- **The stations the server heard in the last 24 hours can be pulled in.** Tap "Sync now" and its
  wide list is merged into yours: it only fills the gaps, a callsign you already have is left
  alone, and the rows are marked as coming from the server. This happens only when you tap the
  button, never on connect.
- **The same frame arriving on both links is recorded once.** A packet that comes in twice no
  longer shows up as two identical rows.

---

## [2.1.9] - 2026-10-17

### 常用的输入留下来，公告里的视频铺满了

- **数据包页的搜索框有了「最近搜过的」**。搜过几次之后，搜索框右边会多一个小历史按钮，
  点开挑一条就填回去，挑错的也能当场删掉。最多留八条，刚用过的排最前。
- **连接设置里的服务器地址也记**。`rotate.aprs2.net` 这种地址敲起来不轻松，连过的几台
  都留在面板里，点一下换回来。
- **公告里的内嵌视频按屏幕宽度铺开**。以前高度写死，手机竖着看时 16:9 的画面被撑出一道
  黑边；网易云那种横条又会在公告里留下一大片空白。现在它跟着宽度等比缩放，横屏和平板上
  也不会变成一块巨幕。

---

## [2.1.9] - 2026-10-17 (English)

### The values you reuse are kept, and embeds fill the width

- **The packet page's search box now remembers recent searches.** After a few searches a small
  history button appears on the right of the field: pick an entry to fill it back in, or delete
  the ones you got wrong. Eight entries at most, most recent first.
- **The server address in the connection settings is remembered the same way.**
  `rotate.aprs2.net` is not pleasant to type; the servers you have used stay in a small panel and
  come back with one tap.
- **Inline videos in the announcement fill the screen width.** The height used to be fixed, so a
  16:9 player carried a black bar on a portrait phone, while a 330×86 audio strip left a large
  empty gap. Both now scale with the width, and on a tablet or in landscape they stop growing at
  a sensible size.

---

## [2.1.8] - 2026-10-17

### 外接 GPS 走了之后，定位和上报都能自己回来

- **模块供位时，手机定位只是待机**。以前它会把后台服务一起停掉，应用退到后台就被系统冻住：
  连接悄悄断掉、信标定时器停摆，界面上却还写着已连接。现在后台服务一直在，只是不开 GPS。
- **模块断流或被拔掉，手机定位会自己接回来**。接回失败隔十秒再试一次，不会一次失败就再也
  没有位置。
- **模块只是开着、其实没在供位时，网络定位不再被它挡住**。室内或者只用网络定位的时候也能
  重新拿到位置，上报闸跟着打开，手动发送不再只剩一帧状态报文。

---

## [2.1.8] - 2026-10-17 (English)

### Position and reporting recover on their own once the external GPS is gone

- **While the module supplies fixes, the phone GPS only stands by.** It used to stop the
  background service as well, so once the app was sent to the background the system froze it:
  the connection died silently, the beacon timer stopped, and the screen still said connected.
  The service now stays up, only the GPS sampling is off.
- **When the module goes quiet or is unplugged, the phone GPS comes back by itself.** If that
  hand-over fails, it retries ten seconds later instead of leaving the app without a position.
- **A module that is only switched on no longer blocks network fixes.** Indoors, or in a
  network-only setup, the app can pick a position again, which reopens the reporting gate, and a
  manual send no longer carries just a status frame.

---

## [2.1.7] - 2026-10-17

### 选过的东西留到下次

- **台站页的筛选会记住**：状态、类型、同款软件、设备、只看收藏，退出应用再打开还是上次那一套。
  以前每次进来都得在几个筛选按钮之间重新点一遍。
- **地图的图层筛选也会记住**：图层面板里关掉的台站类型，以及那颗「套用台站面板筛选」开关，
  重启后照样生效。
- **锁定地图中心记住上次选的那一档**：关、锁定中心·正北朝上、锁定中心·航向朝上，启动就按
  上次那一档。拖地图或者点台站聚焦过去，锁定仍会自动解开。
- 这三项都跟着备份走，换机导入后照旧。

---

## [2.1.7] - 2026-10-17 (English)

### What you picked stays picked

- **The stations page remembers its filter**: status, type, same app, device and favourites-only
  are still in place the next time the app opens. Before, every visit meant tapping the filter
  chips again.
- **The map's layer filter is remembered too**: the station types switched off in the layer panel,
  and the "apply the station filter to the map" switch, both come back the same way after a
  restart.
- **The map centre lock remembers its last state**: off, locked with north up, or locked with
  heading up starts where you left it. Dragging the map or focusing a station still releases the
  lock.
- All three travel with the backup, so a restore on a new phone keeps them.

---

## [2.1.6] - 2026-10-16

### 轨迹能导出，跟随有三态，横屏不再缺东西

- **历史轨迹可以导出成 GPX**：今天、最近 7 天、30 天、1 年，或者自己挑一段起止时间。导出的
  文件落在系统的「下载」目录里，导完可以直接分享出去，用别的软件打开就是一条条带时间的
  轨迹点。挑的那段时间里没有轨迹的天会整条跳过，不写进文件。
- **地图右侧的「跟随」改成三态**：关、锁定中心·正北朝上、锁定中心·航向朝上。要正北还是跟着
  车头转，点一下就能换，不用进设置。
- 台站页横屏下，**排序入口不再跟着统计行一起消失**。按哪个字段排也会记住，下次打开还是上次
  选的那个，跟着备份一起走。
- 自动上报那条横条开「详细档」时，**最左边会显示这一发真正要发出去的信标符号**。智能档按
  速度换符号、纯网络定位单独指定的那一枚，都会跟着变，看到的就是地图上会出现的那个图标。
- 启动时体检一次权限，**只说「本来有、现在被关掉」的那几项**，不去念一遍你从来没给过的权限。
  定位权限被系统关掉时，前台服务声明失败也不会再把进程带走。
- 横屏下地图画的那几层（轨迹、信标点、精度圈、热力图）**不再画到左侧卡片和底部横条底下**。
  以前它们铺满整屏，卡片是磨砂的，蓝线就从卡片里透出来，看着像轨迹压住了卡片。

---

## [2.1.6] - 2026-10-16 (English)

### Export the track, pick how the map follows, and landscape stops missing pieces

- **History can be exported as GPX**: today, the last 7 days, 30 days, a year, or a range you
  pick. The file lands in the system Downloads folder and can be shared straight away; any other
  app that opens it gets the track as timestamped points. Days with no track inside the chosen
  range are skipped whole.
- **The map's follow button has three states**: off, locked centre with north up, and locked
  centre with heading up. One tap switches between north and heading, no trip to settings.
- On the stations page the sort entry no longer disappears with the statistics row in landscape,
  and **the sort field is remembered** across launches, travelling with the backup.
- With the reporting bar in detailed mode, **the leftmost item is the APRS symbol this beacon will
  actually send**. Smart tiers change the symbol by speed and a network-only fix can have its own,
  so what you see is the icon that shows up on the map.
- **Permissions are checked once at startup**, naming only the ones that were there before and are
  now off, never reciting permissions you never granted. A location permission switched off by the
  system no longer takes the process down when the foreground service fails to start.
- **In landscape the drawn layers** (track, beacon marks, accuracy ring, heat map) no longer paint
  under the left card or the bottom bar. They used to fill the whole screen, and since the cards
  are frosted the blue line showed through them, looking like the track was on top of the card.

---

## [2.1.5] - 2026-10-15

### 地图跟着你走，连不上会告诉你为什么

- 地图右侧多了一颗「锁定地图中心」。点开以后你走动时地图一直把你的位置摆在中间，不用每次
  手动回中。缩放还是你自己掌握，锁定只管位置。开始拖地图，或者点了某个台站要聚焦过去，
  锁定就自动解开，不会把人拽回去。
- 关于页新增「伙伴」一节，收录 APRSNET.CN。
- 服务器地址没填时点「连接」，不再只是转圈等超时。设置页的服务器一栏会标出「未配置」并写明
  原因，点连接则弹一句提示，附一个直达连接设置的入口。

---

## [2.1.5] - 2026-10-15 (English)

### The map follows you, and a link that cannot work says so

- A new "lock map centre" button on the map toolbar. While it is on, the map keeps your position
  in the middle as you move, so there is no need to recentre by hand. Zoom stays yours; the lock
  only holds the position. Dragging the map, or focusing a station, releases it instead of pulling
  the view back.
- The About page gained a "Partners" section listing APRSNET.CN.
- With no server address set, tapping Connect no longer just spins until it times out: the server
  field carries an "unset" badge with the reason, and Connect pops a note with a one-tap way into
  the connection settings.

---

## [2.1.4] - 2026-10-14

### 「待确认上报」不再反复弹

- 常驻通知以前可能一秒重发一次：定位、台站、电量、倒计时……任何一点变化都会把通知文字
  重设一遍，系统于是当成新通知再弹一回。现在**这句话没变就不去碰系统**，只在真的换了一句时
  才更新；通知本身也标成「只提醒一次」，不再震动或抬头。
- 更要紧的是根上那一处：链路抖一下（掉线后自动重连、被服务器踢、换发射来源），本次连接里
  你已经点过的「开始上报」会被抹掉 —— 上报停住，界面与通知又跳回「待确认上报」，看起来
  就是反复要你确认。现在只有**你自己点的**连接 / 断开 / 恢复出厂才作废这次确认；计划外
  掉线、自己又连回来的，确认留着，接着上报，不用再点一遍。
- 打开 App 仍然是未确认：这次确认不写盘，重开应用（或重装）一样要先点一次「开始上报」。
  确认入口还是那颗实心按钮，不是弹窗。

---

## [2.1.4] - 2026-10-14 (English)

### The "waiting for confirmation" prompt no longer keeps popping up

- The persistent notification could be re-sent once a second: a fix, a station, the battery, the
  countdown -- any change reset the notification text, and the system treated every rewrite as a
  new notification and popped it again. It now **stays quiet while the text is unchanged**, and
  the notification is flagged as alert-once, so it no longer buzzes or pops up.
- More importantly, the root of it: a jitter in the link (an automatic reconnect after a drop, a
  server-side disconnect, a switch of transmit source) used to wipe the "start reporting" tap you
  had already made for the current connection -- reporting stopped and the UI and the notification
  jumped back to "waiting for confirmation", which looked like the app asking over and over.
  Now only **your own** connect / disconnect / factory reset voids that confirmation; a link that
  dropped on its own and came back keeps it and carries on reporting, with no second tap.
- Opening the app still counts as unconfirmed: the confirmation is not written to disk, so
  restarting the app (or reinstalling it) asks for that one tap again. It is still a real button,
  not a dialog.

---

## [2.1.3] - 2026-10-14

### 修好「安卓取不到卫星数」

- 有人的安卓手机上，信标设置页的「当前卫星数」一直是一个「—」，于是 `SAT=nn` 也永远发不出去
  —— 不是应用坏了，是**取数这条路只铺了一半**：新机型普遍不再往定位结果里塞卫星数；作为退路的
  系统 GNSS 状态里，「哪几颗参与了定轨」这一位又并非所有 ROM 都填（有些机型上它恒为否）。
  现在按三级取数：定位自带的数 → 参与定轨的颗数 → **在视颗数**（也就是「现在看到几颗星」），
  能拿到哪一级就用哪一级。宁可给出「看到几颗」，也不假装平台什么都没说。
- 另一处静默的坑：卫星监听注册失败（权限比服务晚一步授予、GPS 引擎刚启动、个别 ROM 拒绝）
  之后**不会再试一次**，卫星数就永远停在「不知道」。现在只要拿到实时 GPS 定位，就会按
  30 秒退避重新注册，让它自己长回来。
- 设置页那个「—」也终于有了说法：直接写清「当前来源未提供卫星数 —— 网络定位没有卫星，
  部分机型 / 系统也不返回该数据」，不再是一个没人解释的破折号。

---

## [2.1.3] - 2026-10-14 (English)

### "Android cannot get the satellite count", fixed

- On some Android phones the beacon settings page kept showing a dash for "Satellites now",
  so `SAT=nn` was never sent either. The app was not broken so much as **only half the road
  was paved**: newer devices no longer put a satellite count into the location object, and in
  the GNSS status used as the fallback, the "used in fix" flag is not filled in by every ROM
  (on some it is always false). The count is now taken in three steps: the number attached to
  the fix -> the satellites used in the fix -> **satellites in view** (i.e. how many are being
  seen right now), using whichever level is available. Better to report how many are visible
  than to pretend the platform said nothing.
- A second silent trap: once the GNSS listener failed to register (permission granted a beat
  after the service started, the GPS engine just coming up, the odd ROM refusing), **it was
  never tried again**, so the count stayed at "unknown" forever. It is now re-registered with a
  30-second backoff whenever a live GPS fix arrives, so it heals itself.
- The dash on the settings page finally has a caption: it says plainly that the current source
  does not provide a satellite count -- network positioning has no satellites, and some devices
  or ROMs do not report the data -- instead of leaving an unexplained dash.

---

## [2.1.2] - 2026-10-14

- 信标备注可选带上卫星数（`SAT=nn`）：来源为手机 GPS（Android 读 GNSS 状态里参与定位的颗数）或外接 GPS 模组的 `GGA` 语句；默认关，来源不提供这个值时不发
- 外接 GPS 设备页新增「当前定位」卡：坐标 / 海拔 / 速度 / 航向 / 卫星数 / 精度（含 HDOP）/ 定位类型（`GSA` 的 2D · 3D）/ 模组时间（UTC）/ 触发语句与最近一条原始语句，龄期每秒刷新
- 外接 GPS 与 PKWDWPL 设备页不再沿用 TNC 的「连接 TNC」文案，改为按设备说话（扫描设备 / 连接设备 / 已绑定设备…）

---

## [2.1.2] - 2026-10-14 (English)

- The beacon comment can optionally carry the satellite count (`SAT=nn`): the source is phone GPS (Android reads the satellites used in the fix from the GNSS status) or the external GPS module (the `GGA` sentence); off by default, and nothing is sent when the source does not provide it
- A new "Current fix" card on the external GPS device page: position / altitude / speed / course / satellites / accuracy (with HDOP) / fix type (`GSA` 2D · 3D) / module time (UTC) / trigger sentence and the latest raw sentence, with the age refreshed every second
- The external GPS and PKWDWPL device pages no longer borrow the TNC wording ("Connect TNC") and now speak in terms of the device (Scan devices / Connect device / Bound device …)

---

## [2.1.1] - 2026-10-14

- 新增外接 GPS 定位来源：蓝牙 SPP 或 USB 串口接入 NMEA 0183 模组（`RMC` / `GGA` / `GLL` / `ZDA` / `GSA` / `VTG`），作为本机位置，只收不发
- 位置优先级：模拟位置 ＞ 外接模块 ＞ 佳明手表 ＞ 手机 GPS；模组断流 30 秒自动交回手机 GPS
- 数据来源卡：「位置来源」列出手机 GPS / 外接模块 / 佳明，并写明上述优先级
- 新增设备页「外接 GPS」子页：扫描 / 绑定 / 连接 / 断开 / 重启，以及定位接收统计（定位条数、待定位、校验不符、忽略的语句）
- 信标横杠显示位置来源，如「外接 GPS 上报 · 45s」
- 自动重连与严格校验和（默认开启，可针对模组关闭）

---

## [2.1.1] - 2026-10-14 (English)

- New external GPS position source: an NMEA 0183 module (`RMC` / `GGA` / `GLL` / `ZDA` / `GSA` / `VTG`) over Bluetooth SPP or a USB serial port, used for this device's own position and receive-only
- Position priority: simulated > external module > Garmin watch > phone GPS; the phone takes over 30 s after the module stops sending
- Data source card: the position-source section lists phone GPS / external module / Garmin with that priority
- New "External GPS" device sub-page: scan / bind / connect / disconnect / restart, plus reception stats (fixes, waiting for a fix, checksum failures, ignored sentences)
- Beacon bar shows the position source, e.g. "External GPS · 45s"
- Auto-reconnect and strict checksums (on by default, can be turned off per module)

---

## [2.1.0] - 2026-10-14

### 封面彩蛋：不再等那五秒 —— 点一下，它就带你去看那一页故事

- 关于页封面那颗蛋，以前是「点一下，抖一下，然后对着一张不动的封面等五秒」。
  那五秒里谁也分不清这是彩蛋还是卡住了 —— **现在点下去就是一次激活**：抖动、
  翻面、粒子一起发生，翻牌动画刚走完，那一页故事就递到眼前。反悔随时可以：
  再点一下，它翻回正面，故事也不再打开。
- 故事在哪儿打开：**能内嵌的平台（Android / iOS / macOS）直接在应用内整屏翻开**
  —— 那一页本来就是给一块屏幕看的；Windows / Linux / Web 没有可用的内嵌后端，
  才交给系统浏览器。应用内那一页右上角另留了「在浏览器打开」。
- 这一页自带背景音乐，所以退出时得把声音收干净：**返回或切到后台，音乐跟着停**。
  Android 的 WebView 拆掉之后，页面里的 `<audio>` 并不会自己安静 —— 人回到关于页，
  音乐还在。现在退出前先让页面按停、退场动画里再把整页腾空；切到后台也按停
  （回来时音乐不会自动续上，页面上那个 BGM 开关可以重新点）。

---

## [2.1.0] - 2026-10-14 (English)

### The cover easter egg no longer counts to five — one tap, and it takes you to that page

- The egg on the About cover used to be "tap, shudder, then watch a motionless cover
  for five seconds". Nobody can tell an easter egg from a freeze in five seconds.
  **A tap is the activation now**: the shudder, the flip and the particles happen
  together, and the moment the flip lands, the story is handed over. Changed your mind?
  One more tap turns the cover back, and the story stays closed.
- Where it opens: **platforms with an embedder (Android / iOS / macOS) open it
  full-screen inside the app** — that page was written for a screen; only Windows /
  Linux / Web, which have no embedder available, hand it to the system browser. The
  in-app copy keeps an "open in browser" action in its top bar.
- That page plays its own background music, so leaving it now takes the sound with it:
  **going back or switching the app away stops the music**. An Android WebView does not
  silence the `<audio>` inside it when it is torn down — you went back to About and the
  music stayed. The page is now silenced before the route pops and unloaded during the
  exit animation, and switching the app away silences it too (the music does not resume
  by itself; the page's own BGM switch starts it again).

---

## [2.0.68] - 2026-10-13

### 修复：智能体「回复过慢」的根子 —— 流式请求漏了 `stream:true`

- 2.0.67 的「逐字回复」名义上走流式，实际请求体里**没有 `stream:true`**：后端按
  普通请求回一整段 JSON，流里一个 `data:` 分片都没有，应用只能判定「没拿到流」，
  **于是把一模一样的请求再发第二遍**。每轮白等一倍时间、白花一倍 token，而屏幕上
  的「逐字」其实只是打字机兜底补的那层动画。现在流式请求真的带 `stream:true`：
  一次请求、边收边显示；后端不认这个字段时照旧自动退回整段式，不会少一句回复。

### 修复：智能体「调用下工具就断掉了」

- **单个工具出错不再带走整轮对话。** 以前工具里抛的异常（参数畸形、偶发 bug）会
  一路冒到最外层，用户看到的就是「调完工具突然没了下文」。现在异常变成**这次
  调用的结果**（`ERROR: …`）回给模型：既保住 `tool_calls` ↔ `tool` 消息的配对，
  也让模型有机会解释或换个做法。
- **轮次用尽不再干停在最后一个工具气泡上。** 一轮对话最多 6 次工具往返，以前用完
  就直接结束（看起来就是「断了」）。现在会补一次**不带工具、只准说话**的收尾请求，
  把结论说出来；连这次都没有内容，才补一句提示：「已达到本轮的连续操作次数上限…
  再发一句『继续』让它接着做。」（6 语言）
- 模型偶尔回空正文时，不再往对话里塞一个空气泡，交由收尾请求补齐。

### 优化：台站备注独立成行、完整不截断，并识别网址

- 台站备注从「符号名 · 备注」挤在同一行、`maxLines: 1` 的写法里拆出来：**单独
  一行、可换行、默认不限行数**，长备注不再被省略号吃掉。
- 备注里的 `https://…` 与裸 `www.…` 自动识别成**可点链接**（尾部的中英文标点先
  剔除，不会被一起带走），台站列表 / 台站详情 / 地图信息浮窗三处一致。

### 优化：智能体更快 —— 系统提示与工具说明瘦身

- 默认系统提示从 5.3KB 砍到 2KB（-62%）：里面原本把 57 个工具挨个复述了一遍，
  而每个工具的用法本来就写在它的 schema 里、随请求一起发。现在系统提示只留
  行为规则（回复语言 / 主动调工具 / 改设置先读状态 / 副作用要确认 / 权限 /
  后台任务 / 记忆）。
- 57 个工具的说明文字整体精简（**名字、参数、取值都不变**，只把描述写短）。
  系统提示 + 工具 schema 是**每一轮请求都要重发**的固定开销，两者合计小了约
  四分之一，回复更快。

### 优化：台站状态报文更省 —— 保活只发一帧，不再来回闪

- APRS-IS 保活以前每 15 秒**先发一帧** `>APRSlocus CONNECT …` 身份帧、紧跟一帧
  用户自定义状态：等于白占一帧，还会让 aprs.fi 上的「台站状态」在 CONNECT 与
  自定义文本之间反复闪。现在**谁有内容发谁、保活只发一帧**：填了自定义就发
  自定义，没填才发内置默认帧。CONNECT 身份帧只在**连上那一瞬间**发一次。
- 自定义帧写失败（socket 抖动）时仍会记下来，下个周期无视发报门槛立刻补发，
  直到写成功 —— 不会再出现「设了状态却被 CONNECT 顶掉」。

---

## [2.0.68] - 2026-10-13 (English)

### Fixed: why agent replies felt slow — the streaming request was missing `stream:true`

- The "stream replies" feature of 2.0.67 claimed to use streaming, but the request
  body **never contained `stream:true`**: the backend answered with one plain JSON
  blob, the stream parser saw not a single `data:` fragment, decided there was no
  stream, and **sent the very same request a second time**. Every round waited
  twice as long and paid twice the tokens, while the character-by-character effect
  on screen was only the typewriter fallback. The streaming request now really
  sends `stream:true`: one request, shown as it arrives. If a backend does not
  accept the flag, the app still falls back to the whole-answer request — you never
  lose a reply.

### Fixed: the agent "stopping right after a tool call"

- **One failing tool no longer takes down the whole turn.** An exception thrown
  inside a tool (malformed arguments, an occasional bug) used to bubble all the way
  out, which looks like "it called a tool and then went silent". It is now turned
  into **the result of that call** (`ERROR: …`) and handed back to the model: the
  `tool_calls` ↔ `tool` message pairing stays valid, and the model gets a chance to
  explain or try another way.
- **Running out of rounds no longer stops dead on the last tool bubble.** A turn
  allows up to 6 tool round-trips; when they ran out, the turn simply ended (which
  looks like "it broke"). The app now makes one more request with **no tools at
  all**, so the model has to put its conclusion into words; only if that request
  returns nothing either does it add a notice: "Reached the per-turn limit for tool
  actions… Send 'continue' to let it carry on." (6 languages)
- An occasional empty assistant message is no longer added as an empty bubble; the
  closing request fills it in.

### Improved: station comments on their own line, never truncated, with tappable URLs

- Station comments are no longer squeezed into the same line as "symbol name ·
  comment" with `maxLines: 1`: they get **their own line, wrap, and default to
  unlimited lines**, so long comments are no longer eaten by an ellipsis.
- `https://…` and bare `www.…` inside a comment are recognised as **tappable
  links** (trailing Chinese/English punctuation is trimmed off first), consistently
  in the station list, the station detail page, and the map info window.

### Improved: a faster agent — slimmer prompt and tool descriptions

- The default system prompt went from 5.3KB to 2KB (-62%): it used to restate all
  57 tools one by one, even though each tool's usage already lives in its own
  schema, sent with every request. It now keeps only the behavioural rules (reply
  language, be proactive with tools, read state before changing it, confirm side
  effects, permissions, background tasks, memory).
- The 57 tool descriptions were shortened as well (**names, parameters and value
  ranges unchanged**, only the prose is terser). The prompt plus the tool schemas
  are re-sent on every request, and the two together are now roughly a quarter
  smaller, so replies come faster.

### Improved: leaner status reports — the keep-alive sends a single frame

- The APRS-IS keep-alive used to send an `>APRSlocus CONNECT …` identity frame
  **every 15 seconds** and then a second frame with the user's custom status: a
  wasted frame that also made the "station status" on aprs.fi flip back and forth
  between the CONNECT text and the custom one. Now **one frame is sent, whichever
  has content**: the custom text if set, otherwise the built-in default. The
  CONNECT identity frame is sent once, at the moment of connecting.
- A custom frame that fails to write (a flaky socket) is still remembered and
  re-sent as soon as the send threshold allows, until it goes through — a status
  you set is no longer overwritten by CONNECT.

---

## [2.0.67] - 2026-10-13

### 新功能：智能体「逐字回复」（流式优先，打字机兜底）

- 智能体回复不再是「转半天 → 整段蹦出来」，而是**边生成边逐字显示**，长回答
  尤其明显。设置页「接口」折里新增「逐字回复」开关，默认开，旧配置按开兜底。
- 真流式优先：请求带 `stream:true`，后端按 SSE 增量推 token 就即时上屏；
  `tool_calls` 是**分片**下发的（id / name 在首片、arguments 是逐段拼的 JSON
  片段），按 `index` 归并，重复带 name 的后端不会拼成 `xxx_xxx`。
- 后端不支持时不会少一句回复：忽略了 `stream:true`（回一整段普通 JSON）、或
  平台不支持流式（Web）时，自动退回整段式请求，再用打字机效果补上逐字观感
  （总时长压在 ~1.2 秒内，不按字符线性累加）。
- 流式期间隐藏「思考中」转圈、列表直接跳到最新（原来的平滑滚动动画会被每
  60ms 的新内容不断打断重启，长回答会「在屏幕外写」）；正在生成、尚未定稿的
  文字用独立气泡显示，**不并入对话历史** —— 免得模型读到自己的半截话。
- 新增单测 `test/agent_stream_test.dart`（并挂进 CI）：分片拼装、交错 index、
  心跳 / 空行 / `[DONE]`、流内 error、非 SSE 响应识别为空流。

### 新功能：智能体「工具操作历史」+ 工作状态冒泡

- 聊天框标题栏新增「工具操作历史」按钮：记下智能体**每一次**工具调用 ——
  工具、参数摘要、结果摘要、时间、成功 / 被拒 / 失败，最新在前、可一键清空，
  按钮上带数字角标，一眼看出它这一轮动过多少次手。
- 有活儿时按钮旁边冒一个**状态气泡**：「正在操作：xxx」（当前正在跑的工具）
  或「思考中…」。不用盯着对话猜它在干嘛。
- 记录随对话落盘，与「任务执行历史」同类 —— 可再生的诊断日志，**不随备份**
  搬走（换机后带上旧记录只会误导）。

### 优化：台站详情 PHG 显示更明显更清晰

- PHG（功率 / 天线高度 / 增益 / 方向）从原来的一行灰字（`4W · 6.1m · 2dB · omni`）
  改成一张橙色小卡片，四项各自带标签与单位，一眼可读。
- 方位为全向时显示「全向」，不再露出 `360°` 这种半英半数的写法。

### 优化：数据包查看页更清晰

- 每条的「呼号 → 目标」**单独成行** —— 原来和类型 / 来源徽标、时间挤在同一行，
  窄屏上会被省略号截掉，反而看不清「谁发给谁」。
- 「原始模式」不再把报文截到两行加省略号：**完整显示**、可换行、长按复制。
  报文的尾巴（中继路径 / 数据扩展 / 备注）正是排障要看的地方，不能被吃掉。

---

## [2.0.67] - 2026-10-13 (English)

### New: the agent now replies character-by-character (streaming first, typewriter fallback)

- Agent replies are no longer "wait, then the whole block appears" but are shown
  **as the model writes them**, which matters most for long answers. A new
  "Stream replies" switch lives in the Settings → Interface section (on by
  default; older configs fall back to on).
- Real streaming first: the request sends `stream:true`, and SSE tokens are put on
  screen as they arrive. `tool_calls` come down **in fragments** (id / name in the
  first piece, arguments as concatenated JSON fragments) and are merged by
  `index`, so backends that repeat the name do not produce `xxx_xxx`.
- When the backend cannot stream, you still never lose a reply: if it ignores
  `stream:true` (returns one plain JSON blob) or the platform has no streaming
  (Web), the app falls back to the whole-answer request and adds a typewriter
  effect for the same character-by-character feel (capped at ~1.2s total, not
  linear in length).
- While streaming, the "thinking" spinner is hidden and the list jumps straight
  to the newest line (the old smooth-scroll animation kept being restarted by the
  60ms updates, so long answers "wrote off-screen"); the in-progress, not-yet-final
  text shows in its own bubble and is **kept out of the conversation history**, so
  the model never reads its own half-finished sentence.
- New unit test `test/agent_stream_test.dart` (wired into CI): fragment assembly,
  interleaved indexes, heartbeat / blank lines / `[DONE]`, in-stream errors, and
  non-SSE responses recognised as an empty stream.

### New: agent "tool activity" history + a live working bubble

- A new "Tool activity" button in the chat header records **every** tool call the
  agent makes — tool, argument summary, result summary, time, and whether it
  succeeded, was denied, or failed — newest first and clearable with one tap. A
  numeric badge on the button shows how many actions it has taken.
- While it works, a status bubble appears next to the button: "Working: xxx" (the
  tool currently running) or "Thinking…", so you never have to guess what it is
  doing.
- The history is persisted with the conversation and, like the task-run history,
  is a regenerable diagnostic log that is **kept out of backups** (restoring old
  records on a new device would only mislead).

### Improved: clearer PHG display in station details

- PHG (power / antenna height / gain / direction) was one grey line
  (`4W · 6.1m · 2dB · omni`); it is now an orange card with each of the four
  values labelled and unit-tagged, readable at a glance.
- An omnidirectional pattern now reads "Omni" instead of the half-English `360°`.

### Improved: clearer packet-viewer page

- Each row's "call → target" now sits **on its own line** — it used to be crammed
  in with the type/source badges and the time, so on narrow screens it was
  ellipsised away and you could not tell who sent to whom.
- "Raw mode" no longer clips the packet to two lines with an ellipsis: it shows
  the **full** frame, wraps, and copies on long-press. The tail mattering most
  for debugging (digipeater path / data extensions / comment) is no longer cut.

---

## [2.0.66] - 2026-10-13

### 新功能：智能体可操作「策略地图」（与队友共享标点 / 划线 / 圈 / 集合点）

- 新增 9 个工具：`list_strategy` 列出某群的图层元素；`strategy_add_point` /
  `strategy_add_rally` / `strategy_add_circle` / `strategy_add_line` 各添加一个
  元素并广播给群；`strategy_update` / `strategy_delete` 按 id 改 / 删；
  `strategy_clear` 清空整群图层；`strategy_request_snapshot` 请成员重播自己的
  元素（新入群补齐图层用）。
- 读写分离：`list_strategy` 只读、免确认；其余会往群里发 APRS 帧，受「允许
  发送 / 允许修改设置」权限与聊天框内逐次确认约束（与 `send_group_message`
  同一套闸门）。
- 参数校验：经纬度范围、圈半径上限、颜色下标 0..5、划线点数上限都会拦；
  线路径接受 `"lat,lng;lat,lng"` 字符串或坐标数组，越界即整条拒绝，不会静默
  落一半、也不会把超长元素硬塞进帧。
- 群一律接受**群呼号或群名**；元素用短 id 引用，先 `list_strategy` 拿 id 再改删。
- 附带修复：智能体代用户操作期间不再往「日志页」灌普通运行日志（只保留警告 /
  错误），避免确认条与工具结果之外再刷一遍「发送到群…」，把真正的链路日志淹掉。

---

## [2.0.66] - 2026-10-13 (English)

### New: the agent can now drive the shared strategy map (markers, lines, circles, rally points)

- 9 new tools: `list_strategy` lists a group's elements; `strategy_add_point` /
  `strategy_add_rally` / `strategy_add_circle` / `strategy_add_line` each add an
  element and broadcast it to the group; `strategy_update` / `strategy_delete`
  edit or remove one by id; `strategy_clear` wipes the layer; and
  `strategy_request_snapshot` asks the members to re-send their elements (use it
  after joining a group to fill in the layer).
- Read/write split: `list_strategy` is read-only and needs no confirmation; the
  rest send APRS frames and are gated by the "allow sending"/"allow settings"
  permissions plus a per-action confirmation in the chat (the same gate as
  `send_group_message`).
- Validation: latitude/longitude range, circle radius cap, colour index 0..5 and
  a line point cap are all enforced; a line path is given as a
  `"lat,lng;lat,lng"` string or an array of coordinates — an out-of-range point
  rejects the whole line rather than silently keeping half, and oversized
  elements are never forced into a frame.
- A group is addressed by **call or name**; elements are referred to by a short
  id — call `list_strategy` first to get it.
- Also fixed: while the agent acts on the user's behalf, ordinary run logs no
  longer flood the Log page (only warnings/errors are kept), so the "sending to
  group…" lines no longer drown the link logs the user actually debugs with.

---

## [2.0.65] - 2026-10-12

### 修复：WLAN 电台直连无法更改射频中继路径（#35）

- 现象：「WLAN 电台直连」（IC-705 / IC-9700 / IC-7610 / IC-905）子页里没有
  「射频中继路径」入口，用户想改中继（如 `WIDE1-1,WIDE2-1`）无处可填，
  反馈「wlan 链接无法更改射频路线」。
- 原因：WLAN 直连走的就是音频来源那条射频通道（`audio.config.path`），
  但此前只有 TNC 页 / 音频页暴露了这个输入框，WLAN 页漏了。
- 修法：在 WLAN 电台页的「CI-V 控制与发射设置」里补上「射频中继路径」输入框，
  与 TNC / 音频页同一个键、同一个语义（留空 = 不指定中继）；改完立即生效。
- 说明书「WLAN 电台直连」一节同步补上该设置项与说明（简 / 繁 / 英）。

---

## [2.0.65] - 2026-10-12 (English)

### Fix: the WLAN radio link could not change its RF digipeater path (#35)

- Symptom: the “WLAN radio direct” sub-page (IC-705 / IC-9700 / IC-7610 / IC-905)
  had no “RF digipeater path” field, so users had nowhere to set the relay path
  (e.g. `WIDE1-1,WIDE2-1`) — reported as “the WLAN link cannot change its RF route”.
- Cause: the WLAN link uses the same RF channel as the audio source
  (`audio.config.path`), but only the TNC and audio pages exposed that field;
  the WLAN page was missing it.
- Fix: added the “RF digipeater path” input to the WLAN page's CI-V control section,
  sharing the same key and semantics as the TNC/audio pages (empty = no digipeater);
  changes take effect immediately.
- The manual's “WLAN radio direct” section now documents this setting too (zh/zh-TW/en).

---

## [2.0.64] - 2026-10-11

### 修复：连接电台热点后移动数据被「抢走」、APRS-IS 断线（#35）

- 现象：手机连上 IC-705 等电台发出的 Wi-Fi 热点后，系统把这条**没有外网的**
  Wi-Fi 当成默认上网通道，于是暂停移动数据 —— 可电台热点上不了 APRS-IS，
  表现为「一连电台，APRS-IS 就掉线」。
- 修法：Android 10+ 改为向系统申请一条**不含 INTERNET 能力**的本地 Wi-Fi 网络
  （`WifiNetworkRequest` 思路），系统便不再为它让出默认路由，移动数据仍是上网
  通道；同时把电台的 UDP 套接字**按这条 Wi-Fi 的 IPv4 绑定**，电台流量走 Wi-Fi、
  APRS-IS 走移动数据，两条路各走各的。个别机型仍抢默认时，兜底把本进程绑到
  有外网的网络上，保证 APRS-IS 可用。
- 低版本（Android 7–9）没有这套语义，退回「从已连接网络里挑 Wi-Fi」，套接字绑定
  仍然生效；电台设置页新增一条路由说明提示。

---

## [2.0.64] - 2026-10-11 (English)

### Fix: mobile data hijacked after joining the radio hotspot, APRS-IS drops (#35)

- Symptom: after the phone joins the Wi-Fi hotspot hosted by an IC-705 (or similar),
  the system treats this **internet-less** Wi-Fi as the default route and pauses
  mobile data — but the hotspot has no APRS-IS, so "connect the radio, APRS-IS drops".
- Fix: on Android 10+ we now request a **non-INTERNET local Wi-Fi network** (the
  `WifiNetworkRequest` idea), so the system no longer hands over the default route
  and mobile data stays the internet path; the radio's UDP sockets are then **bound
  to that Wi-Fi's IPv4**, sending radio traffic over Wi-Fi and APRS-IS over mobile
  data. If a particular device still steals the default, we bind the process to an
  internet-capable network as a fallback so APRS-IS keeps working.
- Older Android (7–9) lacks this mechanism and falls back to picking the connected
  Wi-Fi; socket binding still applies. The radio settings page now shows a routing hint.

---

## [2.0.63] - 2026-10-11

### 新增：智能体改为「需授权」才能使用

- 智能体不再对普通用户开放：签署「智能体使用告知」后，还需本机呼号在官网
  **授权名单**（`assets/agent_allow.json`）内才能启用 —— 与远程封禁名单同一套
  架构（从官网拉取、本地缓存、6 小时节流），方向相反：封禁名单「命中就拦」，
  授权名单「命中才放」。
- 未授权时会弹出授权页：下载并填写**承诺书**，发送到 mc081208@163.com，
  审核通过后点「重新检查授权」即可启用；名单里的呼号可在呼号粒度上授权
  （写裸呼号 = 授权该呼号及其所有 SSID）。
- 授权名单拉不到时按「未授权」处理（与封禁名单的「失败放行」方向相反）：
  锁没拿到钥匙就不开；但只要**曾经**拉到过名单，离线仍按缓存判定，授权用户
  断网也能用。已随备份/旧版本开启的智能体，一旦确认未授权会被强制关闭。
- 初始授权名单已加入 `BG7LZQ`。

---

## [2.0.63] - 2026-10-11 (English)

### New: the Agent now requires authorization

- The Agent is no longer open to ordinary users: after signing the agent notice,
  this device's call sign must be on the official **authorization list**
  (`assets/agent_allow.json`) to enable it — the same architecture as the remote
  blocklist (pulled from the official site, cached locally, 6-hour throttle), but
  reversed: the blocklist blocks on a hit, the allowlist allows only on a hit.
- When unauthorized, an authorization page opens: download and fill in the
  **letter of commitment**, send it to mc081208@163.com, and once approved tap
  "Check authorization again". Entries grant at call-sign granularity (a bare
  call sign covers it and all its SSIDs).
- If the list cannot be fetched it counts as **unauthorized** (the opposite of the
  blocklist's fail-open): no key, no unlock. But once a list has ever been fetched,
  offline is judged from the cache, so authorized users keep working offline. An
  Agent enabled via a backup or an older version is force-disabled once confirmed
  unauthorized.
- The initial authorization list includes `BG7LZQ`.

---

## [2.0.62] - 2026-10-11

### 新增：智能体长期记忆与对话压缩

- **长期记忆**：智能体会记住你的呼号、偏好、常用地点等持久信息，跨对话保留；
  可用 `save_memory` / `list_memories` / `forget_memory` 增删，设置页新增「记忆」
  标签页可查看与清空。换机备份会一并带上（不会「失忆」）。
- **对话压缩**：历史变长时自动把旧对话折叠成摘要，长对话不再撑爆上下文；
  设置页可手动压缩、可开关。

### 新增：智能体联网能力（实验，默认关闭）

- 新增 `http_request` 工具，可发起任意方法（GET / POST / PUT / PATCH / DELETE / HEAD）
  的 HTTP 请求，用于「帮我调一下这个接口」这类需求。
- 属**单独权限**，默认关闭；开启后每次请求仍会先弹确认，双重把关。

### 修复：消息触发型任务不再静默失效

- 此前「收到新消息时触发」的任务被错误地挂在**自动回复**开关上，默认关闭的
  用户会遇到任务永不触发（`last_run` 一直为空）。现已解耦：消息任务只要智能体
  开启且配置就绪即可运行，自动回复仍走各自开关。
- 顺带修复冷启动竞态：消息比本地配置更早到达时，先等配置/任务读完再判断，
  不再因「读到空列表」而漏跑。
- 消息任务的 `last_run` 现在会正常更新，执行记录也会记下失败原因，便于排查。
- 另修一处更隐蔽的失效：顶部气泡通知与消息任务**共用同一个回调槽**，外壳
  重建（换布局/主题/语言）时会把消息任务的回调顶掉。现改为多监听者，两者
  互不干扰。

### 变更：封面彩蛋改为「点一下抖一下」

- 关于页封面彩蛋由长按触发改为点击触发，每点一次抖动一次；连点 5 秒后翻面。

### 其它

- 智能体最小化气泡支持拖动，位置会记住（吸附到屏幕边缘）。
- 天气开始变凉了 记得加点被子

---

## [2.0.62] - 2026-10-11 (English)

### New: agent long-term memory & conversation compression

- **Long-term memory**: the agent remembers durable facts (callsign, preferences,
  favourite places) across conversations, managed via `save_memory` /
  `list_memories` / `forget_memory` and a new Memory tab in settings. Carried over
  in backups so it doesn't "lose its memory" on a new device.
- **Conversation compression**: long histories are folded into a summary
  automatically, with manual compress and on/off toggles in settings.

### New: agent network access (experimental, off by default)

- New `http_request` tool for any method (GET / POST / PUT / PATCH / DELETE / HEAD).
- A separate permission, off by default; every request still asks for confirmation.

### Fix: message-triggered tasks no longer fail silently

- Message-triggered tasks were mistakenly gated behind the auto-reply switch, so
  users with auto-reply off saw them never fire (`last_run` stayed null). Now
  decoupled; auto-reply keeps its own gates.
- Fixed a cold-start race where a message arriving before local config was loaded
  caused tasks to be skipped.
- `last_run` now updates for message tasks, and run history records failures.
- Also fixed a subtler failure: the top message-bubble handler and the
  message-task handler shared a single callback slot, so a shell rebuild
  (layout/theme/locale) clobbered the task handler. Now multiple listeners
  coexist.

### Change: hero easter egg now tap instead of long-press

- Tap the About hero to shake once per tap; repeated taps still flip it after 5s.

### Other

- The agent's minimized bubble is now draggable and remembers its position.
- The weather is turning cold — remember to add a blanket.

---

## [2.0.61] - 2026-10-11

### 其它

- 优化了一些功能。

---

## [2.0.61] - 2026-10-11 (English)

### Other

- Optimized some features.

---

## [2.0.60] - 2026-10-11

### 新增：智能体工具路线图补全（工具 25 → 44）

按能力审计路线图把缺口一次性补上，智能体现在能读、能改的更多了：

- **群运维**：`list_groups` 带出成员（呼号、状态、是否被屏蔽）；
  `update_group`（改名 / 加人 / 踢人）、`join_group`、`leave_group`、
  `dismiss_group`；
- **消息**：`read_messages` 支持关键词与时间段过滤（`query` / `since` /
  `until`），并如实报告是否标记已读；新增 `broadcast_message`，一次发给多个呼号；
- **任务**：`update_task`（改内容 / 触发方式 / 间隔 / 绝对时刻 `run_at`）、
  `list_task_runs`、`clear_task_runs`，任务执行记录落盘；
- **台站与数据**：`list_contacts`、`set_favorite`、`set_station_ignored`、
  `get_station_packets`（原始帧 + 转发路径）、`get_track`、
  `export_track_gpx`、`distance_between`；
- **传感器**：`get_sensors`（心率 / 步数 / 电量 / 速度 / 航向 / 里程，
  并带「多久前」）；`set_my_position` / `clear_my_position`（模拟定位）、
  `set_status_text`。

### 变更：读消息不再「顺手」清未读

`read_messages` 只在**完整读完某个会话**时才顺带标记已读；带关键词或时间过滤时
只返回结果，不再误清未读小红点。

### 其他

- `broadcast_message` 纳入「允许发送」权限闸门。
- 系统提示补全新工具的说明与权限边界。
- 版本号提升至 2.0.60。

---

## [2.0.60] - 2026-10-11 (English)

### New: the agent tooling roadmap is filled in (25 → 44 tools)

The capability-audit gaps are closed in one pass — the agent can now read and
change much more:

- **Group ops**: `list_groups` now returns members (call sign, status, whether
  blocked); `update_group` (rename / add / remove), `join_group`, `leave_group`,
  `dismiss_group`;
- **Messages**: `read_messages` supports keyword and time filters (`query` /
  `since` / `until`) and honestly reports whether it marked read; new
  `broadcast_message` sends one message to several call signs;
- **Tasks**: `update_task` (prompt / trigger / interval / absolute `run_at`),
  `list_task_runs`, `clear_task_runs`, with run history persisted;
- **Stations & data**: `list_contacts`, `set_favorite`, `set_station_ignored`,
  `get_station_packets` (raw frames + digipeater path), `get_track`,
  `export_track_gpx`, `distance_between`;
- **Sensors**: `get_sensors` (heart rate / steps / battery / speed / course /
  mileage, with "how long ago"); `set_my_position` / `clear_my_position`
  (simulated position), `set_status_text`.

### Changed: reading messages no longer clears unread by accident

`read_messages` only marks a conversation read when the **whole conversation** is
read; with a keyword or time filter it just returns results and no longer clears
the unread badge.

### Other

- `broadcast_message` is now gated by the "allow sending" permission.
- The system prompt documents the new tools and their permission boundaries.
- Version bumped to 2.0.60.

---

## [2.0.59] - 2026-10-11

### 新增：智能体可自行建群、群发与回复

- `create_group`：按名称与成员呼号建群（群主自动加入，其余待确认）；
- `send_group_message`：向指定群发消息；
- `reply_message`：回复某会话的最后一位发信人；
- `nearby_stations`：按当前位置列出附近台站；
- `set_task_enabled`：暂停 / 恢复定时任务。

除只读的 `nearby_stations` 外，以上都属敏感操作：需「允许改设置 / 允许发送」
权限，并在聊天框内联确认；工具名一律经本地化标签显示，不再出现下划线标识符。

### 变更：取消「允许定时任务」总开关

- 移除定时任务权限开关及其文案。任务只是「到点自动跑一句指令」，真正能不能
  做仍由发送 / 改设置权限与确认决定，没有理由再单独设一道卡。
- `create_task` 间隔校验放宽：循环任务最短 1 分钟（原为 5 分钟）。
- 修正安全隐患：`reply_message` 此前绕过了「允许发送」闸门，现与 `send_*`
  一并受其约束。

### 优化：触发点与提示词

- 系统提示词补充建群 / 群发 / 回复 / 附近台站等新能力与用法。
- 收到新消息触发自动回复时，允许智能体调用只读工具查证事实，再输出**单条**
  回复（不会在后台执行发送或改动设置的写操作）。

### 其他

- 版本号提升至 2.0.59。

---

## [2.0.59] - 2026-10-11 (English)

### New: the agent can create groups, send to groups and reply

- `create_group`: create a group from a name and member call signs (the owner
  joins automatically, the rest are pending);
- `send_group_message`: send a message to a specific group;
- `reply_message`: reply to the sender of the last message in a conversation;
- `nearby_stations`: list stations near the current position;
- `set_task_enabled`: pause / resume a scheduled task.

Except for the read-only `nearby_stations`, these are sensitive: they require the
"allow settings" / "allow sending" permission and an inline confirmation in the
chat box, and their names are shown through localized labels — no raw underscore
identifiers.

### Changed: the "allow scheduled tasks" master switch is gone

- Removed the scheduled-task permission switch and its strings. A task is just
  "run one instruction later"; whether it is allowed still follows the
  sending / settings permissions and confirmation, so a separate gate was
  pointless.
- `create_task` interval validation relaxed: repeating tasks may be as short as
  1 minute (was 5).
- Security fix: `reply_message` used to bypass the "allow sending" gate; it is now
  gated together with `send_*`.

### Improved: triggers and prompt

- The system prompt now documents the new group / reply / nearby-station abilities.
- When an incoming message triggers an auto reply, the agent may call read-only
  tools for facts, then output a **single** reply (no background writes).

### Other

- Version bumped to 2.0.59.

---

## [2.0.58] - 2026-10-11

### 新增：智能体可以自己连接服务器 / 建立电台连接

智能体新增一组连接工具：`set_connection_server`（改 APRS-IS 服务器地址与端口）、
`set_connection_source`（启用/停用某条链路：APRS-IS / TNC / 音频 / PKWDWPL）、
`connect`（按当前启用来源拉起连接）与 `disconnect`（断开）。现在可以直接对智能体说
「连上服务器」「断开电台」，它会先读状态、按需改配置，再发起连接。为安全起见：

- 这些操作和其他改设置的工具有副作用的操作一样，执行前会在聊天框内联弹出确认条；
- 未签署「数据与网络使用告知」时 `connect` 会被拒绝，并提示你先在应用里手动同意；
- 服务器地址只使用你明确给出的值，智能体不会自行编造或推荐任何服务器。

`get_app_state` 也新增了 `connections` 字段（连接状态、当前服务器、各来源开关、
是否已签署告知），方便智能体判断。

### 修复：智能体页面聊天消息下方的「下划线」

聊天里的工具气泡、确认条与「始终允许」列表此前直接显示 `send_beacon_now` 这类
**带下划线的原始标识符**；同时在窄屏或长译文下，确认条/清空条那一排按钮会横向溢出，
画出 Flutter 的**黄黑条纹溢出报错标志**（就是那堆「下划线」）。现在：

- 工具名统一走本地化标签（6 种语言），不再把下划线标识符怼到用户脸上；
- 确认条 / 清空条的按钮改为 `Wrap` 自动换行，杜绝溢出条纹。

### 其他

- 版本号提升至 2.0.58。

---

## [2.0.58] - 2026-10-11 (English)

### New: the agent can connect to the server / establish a radio connection itself

The agent gained a set of connection tools: `set_connection_server` (change the
APRS-IS server host/port), `set_connection_source` (enable/disable a link:
APRS-IS / TNC / audio / PKWDWPL), `connect` (bring up the currently enabled
sources) and `disconnect` (tear the link down). You can now just tell the agent
"connect to the server" or "disconnect the radio" and it will read state, adjust
config as needed, then connect. For safety:

- Like other mutating tools, these require an inline confirmation in the chat
  box before they run;
- `connect` is refused if the data & network usage notice has not been accepted,
  and the agent will ask you to accept it in the app first;
- The agent only uses a server address you explicitly gave it -- it will not
  invent or recommend any server.

`get_app_state` also gained a `connections` field (link status, current server,
per-source switches, whether the notice is accepted) to help the agent decide.

### Fix: the "underlines" under agent chat messages

Tool bubbles, the confirmation bar and the "always allow" list displayed raw
**underscore identifiers** such as `send_beacon_now`; and on narrow screens or
with long translations the confirm/clear button rows overflowed horizontally,
painting Flutter's **yellow-black striped overflow error marker** (the "piles of
underlines"). Now:

- Tool names go through localized labels (six languages) instead of raw
  underscore identifiers;
- The confirm / clear button rows use `Wrap` so they wrap instead of overflowing.

### Other

- Version bumped to 2.0.58.

---

## [2.0.57] - 2026-10-10

### 新增实验功能：内置智能体（自带 OpenAI 兼容 API Key）

「设置 → 实验功能」新增**智能体模式**。开启后屏幕上出现一个悬浮聊天框，填入自己的
OpenAI 兼容 API Key（支持 OpenAI / DeepSeek / Moonshot / 智谱 GLM / 通义千问 /
Ollama / LM Studio 等预设，也可手填 baseUrl 与模型名），即可用自然语言让智能体
**读取并修改你的设置**、查台站、切页签等。带副作用的操作执行前会在聊天框内联弹出
确认条，由你决定是否执行；可分别限制「允许发信」与「允许改设置」。

### 修复：WLAN 电台页面部分文案未国际化

IC-705 / IC-9700 / IC-7610 / IC-905 局域网直连页面里，**链路阶段**（连接中 /
接收中 / 重连中……）、**型号描述**、CI-V 与配网指引等文案此前是写死的中文，
切到英 / 日 / 西 / 印尼语时仍是中文。现已全部接入本地化（6 种语言齐备）。

### 修复：更新页顶栏在暗色模式下仍是白条

`check_update` 页顶栏用了 `surfaceTint(Colors.white)` —— 材质关闭时它原样返回
白色常量，暗色下顶栏始终是一条白板。改为走主题 token `C.surfaceFillStrong`，
随深浅色模式切换。同时给 `tool/check_dark_mode.py` 增加两条判据（写死的常量底色、
`surfaceTint(常量)`），钉住这条不变量。

---

## [2.0.57] - 2026-10-10 (English)

### New experimental feature: built-in agent (bring your own OpenAI-compatible API key)

"Settings → Experimental Features" now has an **Agent mode**. Turn it on and a
floating chat box appears on screen. Enter your own OpenAI-compatible API key
(presets for OpenAI / DeepSeek / Moonshot / Zhipu GLM / Qwen / Ollama / LM Studio,
or type a custom baseUrl and model) and you can ask the agent in natural language
to **read and change your settings**, look up stations, switch tabs, and more.
Any action with side effects shows an inline confirmation bar in the chat box
before it runs; "allow sending" and "allow settings changes" can be limited
separately.

### Fix: some WLAN radio page text was not localized

On the IC-705 / IC-9700 / IC-7610 / IC-905 LAN direct page, the **link phase**
(connecting / receiving / reconnecting...), the **model descriptions**, the CI-V
section and the setup guide were hard-coded Chinese, so they stayed Chinese even
when the UI was switched to English / Japanese / Spanish / Indonesian. All of
them are now localized (six languages).

### Fix: the update page's app bar stayed a white bar in dark mode

The `check_update` page app bar used `surfaceTint(Colors.white)` -- when the
material is disabled `surfaceTint` returns the constant as-is, so the bar stayed
a white slab in dark mode. It now uses the theme token `C.surfaceFillStrong` and
follows light/dark mode. Two new invariants were added to
`tool/check_dark_mode.py` (hard-coded literal fills, `surfaceTint(constant)`) to
pin this down.

---

## [2.0.56] - 2026-10-10

### 修复暗色模式：更新页与聊天 / 台站等页面的「白板」弹窗

**问题**：切到暗色模式后，更新页的下载 / 安装确认弹窗、安装权限弹窗、
「全部更新日志」底部面板，以及聊天的「新建会话 / 新建群组 / 群管理 / 邀请成员 /
退出群组」等弹窗、荣誉墙与早期成员卡片，还是一块**刺眼的白板**。

**根因**：这些表面用的是写死的 `Colors.white`（Flutter 编译期常量），而本应用的
暗色模式是**运行时换调色板** —— 只有走 `C.white` 的地方才会跟着变深色。
当初几处图省事写了 `Colors.white`，浅色模式下完全正常，所以一直没被发现。

**修复**：把这些弹窗 / 底部面板 / 卡片的表面色统一改回 `C.white`，随主题走
（即随深浅色模式自动切换）。同时新增一条静态检查（`tool/check_dark_mode.py`）钉住
这条不变量，防止以后再顺手写回 `Colors.white` —— 这类问题本机跑 analyze 查不出来，
只有切到深色模式肉眼才能发现。

---

## [2.0.56] - 2026-10-10 (English)

### Dark-mode fix: "white slab" dialogs on the update page and chat / station pages

**Problem**: after switching to dark mode, the update page's download / install
confirmation dialog, the install-permission dialog, the "all changelogs" bottom
sheet, plus chat dialogs (new conversation / new group / group management /
invite members / leave group), the honor wall and early-member cards still showed
as a **glaring white slab**.

**Root cause**: these surfaces used a hard-coded `Colors.white` (a Flutter
compile-time constant), while this app's dark mode works by **swapping the palette
at runtime** -- only surfaces using `C.white` follow the theme. A few places took
the shortcut of `Colors.white`; they look perfect in light mode, so the bug went
unnoticed.

**Fix**: these dialog / bottom-sheet / card surface colors now all use `C.white`,
so they follow the theme (and thus switch automatically with light/dark mode). A
new static check (`tool/check_dark_mode.py`) pins this invariant down so nobody
writes `Colors.white` back by habit -- analyze cannot catch this locally; only
switching to dark mode reveals it to the eye.

---

## [2.0.55] - 2026-10-10

### 新增香港节点：阿里云 OSS（香港）更新通道

**新增一条更新渠道**：更新页多出「Aliyun OSS（香港）」，与「Aliyun OSS（广州）」
并列。两者都是团队承担的 CDN 分发节点，区别只是**所在的阿里云区域**：广州节点
国内可达性好，香港节点在**跨境 / 境外网络**下通常更稳。两条渠道费用都由开发团队
承担，因此都会显示「请少量使用 🙏」的提示，按你所在网络挑一条即可。

**发版流水线现在同时推两个节点**：每个版本的安装包与更新索引会**同时**上传到
广州（`aprslocus`）与香港（`aprslocushk`）两个 bucket，任一边读取不到都会让发布
失败并告警。香港节点走自定义域 `aprslocushk.oss.theez.top`（公开 CA，无需证书
钉扎），客户端读取的就是这个地址。

---

## [2.0.55] - 2026-10-10 (English)

### New Hong Kong node: "Aliyun OSS (Hong Kong)" update channel

**A new update channel** appears on the update page: "Aliyun OSS (Hong Kong)",
alongside "Aliyun OSS (Guangzhou)". Both are team-funded CDN distribution nodes;
the only difference is the **Aliyun region** -- Guangzhou is fast inside mainland
China, while Hong Kong tends to be more reliable over **cross-border / overseas**
networks. Both are paid for by the dev team, so both show the "please use
sparingly 🙏" hint -- just pick whichever suits your network.

**The release pipeline now publishes to both nodes**: every version's installers
and update index are uploaded to both the Guangzhou (`aprslocus`) and Hong Kong
(`aprslocushk`) buckets, and the release fails loudly if either node cannot be
read back. The Hong Kong node is served over the custom domain
`aprslocushk.oss.theez.top` (public CA, no certificate pinning needed), which is
exactly what the client reads.

---

## [2.0.54] - 2026-10-10

### 地图交互与卫星底图可读性

**改地图交互**：单击台站标记不再把地图动画平移到该台站并放大（fly-to），
而是**选中标记、显示呼号标签 / 信息窗** —— 想连着看几个相邻台站时，地图
不再跳来跳去。台站详情仍可**双击标记**或点信息窗进入；长按仍呼出快速消息面板。

**提升卫星影像上的可读性**：卫星底图偏暗、纹理杂，普通彩绘符号和白底小标签
容易「糊」进背景。现在：

- **符号加可读性光晕**：给台站图标描一圈柔和深色边，压在明亮航拍纹理上也能分辨；
- **呼号标签反色**：卫星图上，主地图与策略地图的呼号小标签一律改为「深底白字」，
  街道图保持「白底 + 台站色字」不变。

---

## [2.0.54] - 2026-10-10 (English)

### Map interaction & satellite-basemap readability

**Reworked map interaction**: tapping a station marker no longer animates the map
to fly to that station and zoom in -- it now **selects the marker and shows its
label / info popup**, so the map stays put while you inspect several nearby
stations in a row. Station details remain on **double-tap** (or the info popup);
long-press still opens the quick-message panel.

**Better readability on satellite imagery**: satellite basemaps are darker and
busier, so plain colored symbols and white-on-light labels used to blur into the
background. Now:

- **Symbol halo**: station icons get a soft dark outline so they stay legible over
  bright aerial textures;
- **Inverted callsign chips**: on satellite basemaps, the callsign chips on both
  the main map and the strategy map switch to **dark background with white text**;
  street basemaps keep the white-on-station-color chips unchanged.

---

## [2.0.53] - 2026-10-10

### 修复：阿里云 OSS 渠道下载 `.apk` / `.ipa` 返回 400

**现象**：切到「阿里云 OSS」渠道，更新页能查到新版本，点「下载」却失败（HTTP 400）。

**原因**：阿里云 OSS 对**默认域名**（`*.aliyuncs.com`）下的 `.apk` / `.ipa`
下载一律返回 `400 ApkDownloadForbidden`（防盗版 / 防滥用策略）。`.exe` 不受影响；
官方建议改用 CNAME 自定义域名，但那要备案 + 证书。

**修复**：上传时给 `.apk` / `.ipa` 对象加一个**不被拦的后缀**（`.bin`），索引里的
下载地址指向 `xxx.apk.bin`，而资产名 `name` 仍是 `xxx.apk`。因为客户端靠 `name`
认架构、显示文件名（`lib/update_packages.dart`），靠 url 下载，两者互不影响 ——
所以**客户端无需改动**。上传目标名与索引 url 由 `tool/oss_index.py` 的同一套规则
给出（新增 `--delivery-name`）。发版流水线新增「真去下每一个资产」的自检：再遇到
这类 400 会**当场失败**，而不是留给用户。

---

## [2.0.53] - 2026-10-10 (English)

### Fixed: Aliyun OSS channel returned 400 when downloading `.apk` / `.ipa`

**Symptom**: on the "Aliyun OSS" channel, the update page finds a new version but
"Download" fails with HTTP 400.

**Cause**: Aliyun OSS rejects public downloads of `.apk` / `.ipa` on the **default
endpoint** (`*.aliyuncs.com`) with `400 ApkDownloadForbidden` (anti-piracy / anti-abuse).
`.exe` is unaffected; the documented remedy is a CNAME custom domain, which needs ICP
filing and a certificate.

**Fix**: upload `.apk` / `.ipa` objects under a **non-blocked suffix** (`.bin`) and point
the index's download URL at `xxx.apk.bin`, while the asset `name` stays `xxx.apk`. Since
the client selects by `name` and downloads by URL (`lib/update_packages.dart`), it needs
**no change**. The upload key and the index URL are produced by the same rule in
`tool/oss_index.py` (new `--delivery-name`). The release pipeline now really downloads
every asset in a self-check, so this class of 400 fails the build instead of reaching users.

---

## [2.0.52] - 2026-10-10

### 新增：阿里云 OSS 更新通道（可选）

**背景**

国内直连 GitHub 取更新包常失败。在原有 GitHub / GitCode / Qingling 之外，
新增第四条更新渠道 **Aliyun OSS**：安装包放在阿里云对象存储（OSS），客户端从
`aprslocus.oss-cn-guangzhou.aliyuncs.com` 走**阿里云 CDN** 取包，国内可达性好。
该通道**默认不启用**，需在更新页手动切换。

**费用提示**

该通道的流量费由**开发团队**承担，所以切到该渠道时，更新页顶部会常驻一条
提示，请用户**少量使用** 🙏。其它渠道不受影响。

**改动**

- 渠道登记：`AppState.updateChannelBases` / `updateChannelLabels` 增加
  `aliyun`（`https://aprslocus.oss-cn-guangzhou.aliyuncs.com`）；
- 更新页的渠道选择器、渠道图标、加载状态文案一并支持（`connectingAliyun`）；
- 该渠道用公开 CA 证书，**无需证书钉扎**（区别于 Qingling 的自签证书）；
- 发版流水线新增 `publish-oss` job：把 `.exe` / `.apk` / `.ipa` 与一份
  **GitHub 同格式的 releases 索引**一起传到 OSS（索引由 `tool/oss_index.py`
  生成，会合并线上旧索引以保留历史版本，否则旧版用户会找不到升级路径）；
- 凭据只从 GitHub Secrets 读取（`OSS_ACCESS_KEY_ID` / `OSS_ACCESS_KEY_SECRET`），
  **绝不写进仓库**；新增 `tool/check_oss_channel.py` 在 CI 里钉住接线，并守卫
  「访问密钥明文不得进仓库」。

**启用说明（维护者）**

1. 仓库 Settings → Secrets and variables → Actions 添加上述两个 Secret；
2. 把 OSS bucket 的读权限设为**公共读**（否则客户端与流水线自检都会 403）。
未配置 Secret 时 `publish-oss` 会告警并跳过（该渠道为可选）；它失败**不影响**
GitHub 的正式 Release。

---

## [2.0.52] - 2026-10-10 (English)

### Added: Aliyun OSS update channel (optional)

**Background**

Fetching updates straight from GitHub often fails from mainland China. Alongside the
existing GitHub / GitCode / Qingling channels, a fourth one -- **Aliyun OSS** -- serves
the installers from Alibaba Cloud OSS through the **Aliyun CDN**
(`aprslocus.oss-cn-guangzhou.aliyuncs.com`). It is **off by default** and must be picked
manually on the update page.

**Cost notice**

Traffic on this channel is **paid for by the development team**, so a persistent banner
on the update page asks users to use it **sparingly** 🙏. Other channels are unaffected.

**Changes**

- Registered the channel in `AppState.updateChannelBases` / `updateChannelLabels`
  (`aliyun`);
- The update page supports it in the channel picker, the channel icon and the loading
  label (`connectingAliyun`);
- It uses a public CA, so **no certificate pinning** is needed (unlike Qingling);
- A new `publish-oss` job in the release workflow uploads the `.exe` / `.apk` / `.ipa`
  plus a **GitHub-format releases index** to OSS (the index is built by
  `tool/oss_index.py`, which merges the live index to keep older versions reachable);
- Credentials come only from GitHub Secrets (`OSS_ACCESS_KEY_ID` /
  `OSS_ACCESS_KEY_SECRET`) and are **never committed**; `tool/check_oss_channel.py`
  pins the wiring in CI and guards against plaintext keys entering the repo.

**Enabling it (maintainers)**

1. Add the two Secrets under Settings -> Secrets and variables -> Actions;
2. Make the OSS bucket public-read (otherwise clients and the pipeline self-check get 403).
If the Secrets are absent, `publish-oss` warns and skips (the channel is optional) and
never blocks the official GitHub Release.

---

## [2.0.51] - 2026-10-10

### 新增：Qingling（清零）更新通道（可选，默认仍为 GitHub）

**背景**

国内直连 GitHub 取更新包常失败。新增第四条更新渠道 **Qingling**，指向自建
镜像服务：由镜像服务器先取回发行版，再以与 GitHub **同格式**的接口提供，
客户端**不直连 GitHub**。

**改动**

- 渠道地址集中到 `AppState.updateChannelBases` / `updateBaseFor()`：原先
  「更新页」与「启动提示」各写一份相同的三元表达式，新增渠道时漏改一处不会
  编译失败，只会表现成「更新页能查到、启动提示查不到」——现在共用一份；
- 切换 UI 增加 Qingling 选项，图标与加载文案按渠道映射；
- 清零通道走 **HTTPS 并内置自签证书（证书钉扎）**，且**只对交付服务器那一个
  主机钉扎**（`SecurityContext(withTrustedRoots: false)`）：其余渠道仍是默认
  信任链，否则 GitHub / GitCode 会全部握手失败。这样传输加密、中间人无法篡改，
  同时不需要域名 / 备案 / 购买证书；证书有效期 10 年（换证书须同步发新版）；
- 新增 l10n 键 `updateChannelQinglingHint`（6 语言）。

### 修复：CI 测试流水线产物

- **Windows**：测试版原先只打 Flutter 启动器（约 123 KB，缺
  `flutter_windows.dll` 与 `data/`，下载后双击无反应）→ 改为与正式发版一致的
  Inno Setup 单文件安装器，并加 `if-no-files-found: error` 防止静默空产物；
- **iOS**：测试版产物名会丢掉 fork 标识 → 保留版本后缀，避免与上游正式版
  文件名完全相同、无法区分。

### 关于版本号

v2.0.50（本提交的基线）**已经发布**，而这次带了新功能。按
[`AGENT.md`](AGENT.md) 第一节「同一版本号不得改内容」与第三节「版本号由维护者
在发版时递增」，此处将版本提到 **2.0.51**（贡献者原提交沿用 2.0.50、未递增，
发版前补齐）。

**测试**

- `tool/check_*.py` 全部通过；`flutter analyze` / `flutter test` 由 CI 复核。

---

## [2.0.51] - 2026-10-10 (English)

### Added: Qingling update channel (optional; GitHub remains the default)

**Why**

Fetching updates straight from GitHub often fails from mainland China. A fourth
channel, **Qingling**, points at a self-hosted mirror that first pulls the
release and then serves it through a **GitHub-format** API, so the client
**never talks to GitHub directly**.

**Changes**

- Channel bases are now centralized in `AppState.updateChannelBases` /
  `updateBaseFor()`: the update page and the launch prompt used to each carry
  their own copy of the same ternary, and a missed edit would not fail to
  compile -- it would only show up as "found on the update page, not on the
  launch prompt". Both now share one source;
- The switcher UI gains a Qingling option, with per-channel icons and loading
  copy;
- The Qingling channel uses **HTTPS with a bundled self-signed certificate
  (pin)** and pins **only that one host** (`SecurityContext(withTrustedRoots:
  false)`); every other channel keeps the default trust chain, otherwise GitHub
  and GitCode would fail every handshake. Traffic is encrypted and
  tamper-proof, with no domain, filing or purchased certificate needed; the
  certificate is valid for 10 years (rotating it requires an app release);
- New l10n key `updateChannelQinglingHint` (6 languages).

### Fixed: CI test-pipeline artifacts

- **Windows**: the test build shipped only the Flutter launcher (~123 KB,
  missing `flutter_windows.dll` and `data/`, so it did nothing when opened) ->
  now a single Inno Setup installer matching the release pipeline, plus
  `if-no-files-found: error` so a silent empty artifact cannot pass;
- **iOS**: the test artifact name dropped the fork suffix -> the suffix is kept
  so it no longer collides with an upstream stable filename.

### On the version number

v2.0.50 (this commit's base) is **already released**, and this change adds a
feature. Per `AGENT.md` section 1 ("the same version number must not carry
different content") and section 3 ("the maintainer bumps the version at release
time"), the version is raised to **2.0.51** (the contributor kept it at 2.0.50
without bumping, which this fills in before release).

**Testing**

- `tool/check_*.py` all pass; `flutter analyze` / `flutter test` are re-verified
  by CI.

---

## [2.0.50] - 2026-10-09

### 修复：音频参数改了不保存（失焦即丢）

**现象**

在「音频设置」里改采样率 / 波特率 / 音调 / TX 前导延时 / **输出幅度**，
改完若**直接点别处**（没按键盘的回车），返回再看，值又回到了旧的 ——
像是「改了根本没保存」。IC-705 页的电台 IP / 端口 / 用户名 / 密码 /
CI-V 地址 / TX 前导延时也是同样的问题。

**原因**

这一批输入框只挂了 `onEditingComplete`，而 Flutter 的 `onEditingComplete`
**只在按键盘「完成/回车」时触发，失焦不触发** —— 偏偏「填完随手点一下别处」
才是最常见的操作。这是本仓库在心率告警（issue #22-1）里已经修过的同一类
缺陷，当时只修了心率那一处；音频设置页、IC-705 页、TNC 页的串口线速都还
带着它，这次一并收拾干净。

**改动**（`lib/audio_page.dart`、`lib/ic705_device_page.dart`、`lib/tnc_device_page.dart`）

- 音频设置页的参数框全部改挂 **FocusNode 失焦提交**：整组输入框都不再持有
  焦点时才落定一次（组内互相切换焦点不算，避免打断输入），回车仍可立即确认；
- 输出幅度是纯发射参数，落定时**只重建调制器、不重启链路**，不打断正在
  进行的接收；
- IC-705 页的 6 个输入框、TNC 页的「串口线速」同样补上失焦提交；
- 新增「只有值真的变了才 `applyParams()`」的判断，免得看一眼没改也把好好的
  接收链路断开重连。

**测试**

- `tool/check_*.py` 全部通过；`flutter analyze` / `flutter test` 由 CI 复核。

---

## [2.0.50] - 2026-10-09 (English)

### Fixed: audio settings not saved (lost on blur)

**Symptom**

In Audio settings, after changing the sample rate / baud / tones / TX delay /
**output amplitude**, if you **tapped elsewhere** (instead of pressing Enter)
the old value was still there when you came back — as if the change was never
saved. The IC-705 page (radio IP / port / user / password / CI-V address /
TX delay) had the same problem.

**Cause**

These fields only wired `onEditingComplete`, which Flutter fires **only on the
keyboard's done/enter key, not on focus loss** — yet "fill it in, then tap
somewhere else" is the most common interaction. The repo already fixed this same
defect class for the heart-rate alarms (issue #22-1), but only there; the audio,
IC-705 and TNC serial-baud fields still carried it. This release cleans them up.

**Changes** (`lib/audio_page.dart`, `lib/ic705_device_page.dart`, `lib/tnc_device_page.dart`)

- Audio-settings fields now commit via a **FocusNode blur** handler: they settle
  once the whole group loses focus (moving focus within the group does not commit,
  so typing is not interrupted); Enter still confirms immediately;
- Output amplitude is TX-only, so its commit **rebuilds only the modulator
  without restarting the link**, keeping receive uninterrupted;
- The six IC-705 fields and the TNC serial-baud field got the same blur commit;
- Added a "only apply when a value actually changed" check so merely viewing a
  field no longer tears down a healthy receive link.

**Testing**

- `tool/check_*.py` all pass; `flutter analyze` / `flutter test` are re-verified by CI.

---

## [2.0.49] - 2026-10-09

### 修复：声卡（音频）能收不能发 —— 找不到「输出幅度」这个旋钮

**现象**

用声卡 AFSK 接电台时**只能收、发出去对方解不出**（或电台根本不发射），
而界面看起来一切正常。

**排查（先排除协议层）**

用仓库里那份**独立的 Python 参考实现**（非本应用代码）交叉验证：

- 采样率无关：8000 / 22050 / 44100 / 48000 Hz 全部 2/2 帧解出；
- 频偏鲁棒：±50 / ±100 / ±200 / ±300 Hz 全部 2/2 帧解出。

即**波形与 AX.25 协议本身没有问题**，缺陷在「音频怎么送出去」这一段。
顺着发送链路查，找到两个真实缺陷加一个接线前提：

**缺陷 1：`output amplitude` 在界面上根本改不了**

`AfskParams.amplitude`（默认 0.6）是决定**是否削顶**的增益，但音频设置页
**没有任何输入框**能改它 —— 而两条告警（`audioTxLevelClip` /
`audioTxLevelLow`）都写着「请调**输出幅度**」。用户被明确告知去调一个
**不存在的旋钮**：削顶（谐波毁掉 FSK 频谱）或电平偏低（对端信噪比不够）
时，现象正是「自检全过、对端解不出」，却无从下手。

**改动**：发射卡新增「输出幅度（0.05~1.0）」输入框，改完立刻重建**调制器**
（新增 `AudioLink.applyTxParams()`，只重建调制器、不重启链路，不打断正在
进行的接收）。

**缺陷 2：音频已连上、但不是发射来源**

三条链路（APRS-IS / TNC / 音频）可**同时接收**，但**发射来源只有一个**；
音频页此前没有任何地方体现「我这条是不是发射来源」，于是「连上了、在收包、
一按发射没反应」时页面看着全是正常，实际消息全从别的链路走了。

**改动**：采集卡新增「发射来源」一行；音频已连但非发射来源时，用橙色告警
写明「当前会从「{来源}」发出，去设置 → 设备改成音频」。

**前提 3：软件不会按电台的 PTT**

音频链路只是「往声卡播一段 AFSK 音频」，**没有任何 CAT/串口 PTT 实现**。
电台没配 **VOX 声控发射**、接线又不从数据口键控 PTT 时，电台**根本不会发射**。
已在发射卡加显式提示。

### 新增：数据包页标明来源

`Packet` 增加 `source` 字段（`aprsis` / `tnc` / `audio` / `pkwdwpl` /
`local`），数据包页的列表与原始视图都给每条报文加**来源徽标**。
此前同一台站既可能来自 APRS-IS 也可能来自射频，排查「射频通不通 / 网关有
没有转」时看不出这条到底从哪进来 —— 少了最关键的一条线索。

### 荣誉：BG2HCB「清零」授予「播种」（sower）

`docs/members.json` v61 往 `honors` 追加 `sower`（按惯例保留原主展示
`kaishan`）；`lib/early_member.dart` 的离线兜底名单同步（`_primariesCache`
无需改）。

**测试**

- 本地仅跑 `tool/check_*.py`，全部通过（含 l10n 同步 2417 键 × 6 语言、
  官网 `check_site.py`、内嵌 JS）；
- `flutter analyze` / `flutter test` / 双端构建由 CI 复核。

> ⚠️ 说明：缺陷 1 / 2 由代码路径与静态检查推出，未在真实声卡硬件上复现
> （开发环境无音频设备）。

---

## [2.0.49] - 2026-10-09 (English)

### Fixed: sound-card (audio) RX works but TX is not decoded — the missing "output amplitude" knob

**Symptom**

With a sound-card AFSK link to a radio, you could **receive but not
transmit** (the far end could not decode, or the radio never keyed at all),
while the UI looked perfectly fine.

**Investigation (ruling out the protocol layer first)**

Cross-checked with the repo's **independent Python reference implementation**
(not this app's code):

- Sample-rate independent: 8000 / 22050 / 44100 / 48000 Hz all decode 2/2 frames;
- Offset-tolerant: ±50 / ±100 / ±200 / ±300 Hz all decode 2/2 frames.

So the **waveform and AX.25 protocol are sound**; the defect is in how the audio
reaches the far end. Following the TX path turned up two real defects plus one
wiring precondition:

**Defect 1: `output amplitude` was not editable in the UI**

`AfskParams.amplitude` (default 0.6) is the gain that decides clipping, yet the
audio settings page had **no input** for it — while both warnings
(`audioTxLevelClip` / `audioTxLevelLow`) tell you to adjust the **output
amplitude**. Users were told to turn a knob that **did not exist**: whether the
waveform clipped (harmonics destroying the FSK spectrum) or sat too low (not
enough SNR at the far end), the symptom was exactly "self-test passes, peer can't
decode", with no way to fix it.

**Change**: the TX card gains an "Output amplitude (0.05–1.0)" field that takes
effect immediately by rebuilding only the **modulator** (new
`AudioLink.applyTxParams()` — no link restart, so an in-progress receive is not
interrupted).

**Defect 2: audio connected, but not the TX source**

The three links (APRS-IS / TNC / audio) can **receive simultaneously**, but there
is only **one TX source**; the audio page never showed whether it was the TX
source, so "connected, receiving, but transmit does nothing" looked all-green
while messages actually went out over another link.

**Change**: the capture card gains a "TX source" row; when audio is up but is
not the TX source, an orange warning states that traffic will go out over
"{source}" and points to Settings → Devices.

**Precondition 3: the app never keys the radio's PTT**

The audio link only **plays AFSK audio** — there is **no CAT/serial PTT** at all.
Unless the radio is set to **VOX**, or the cable keys PTT from the data port, the
radio never transmits. An explicit hint was added to the TX card.

### Added: packet source labels on the packets page

`Packet` gained a `source` field (`aprsis` / `tnc` / `audio` / `pkwdwpl` /
`local`), and the packets page now badges every frame (both list and raw views).
Previously the same station could arrive via APRS-IS or via RF, and you could not
tell which when checking "is RF working / did the gateway relay it?" — the single
most valuable clue was missing.

### Honor: "Sower" (播种) granted to BG2HCB "清零"

`docs/members.json` v61 appends `sower` to `honors` (keeping the existing primary
`kaishan`, per convention); the offline fallback list in `lib/early_member.dart`
is synced (`_primariesCache` needs no change).

**Testing**

- Locally only `tool/check_*.py` were run and all pass (including l10n sync with
  2417 keys × 6 locales, the site `check_site.py`, and embedded JS);
- `flutter analyze` / `flutter test` and both platform builds are re-verified by CI.

> ⚠️ Note: defects 1 / 2 were derived from the code path and static checks, not
> reproduced on real sound-card hardware (the dev environment has no audio device).

---

## [2.0.48] - 2026-10-09

### 修复：设置页箭头没贴右

**现象**

设置页各项右侧的箭头没有对齐到右边缘 —— 标题越短，箭头越往左飘；
说明文字（如「用户反馈」的说明）也跟着没顶到箭头前。

**原因**

`SettingsEntryTile`（以及旧的 `_noticeEntry` / 分类卡 `_catCard`）里，标题用的是
**松份额** `Flexible`：松份额只在需要时占用宽度，文字较短时**会留下剩余空间**，
箭头于是不再贴右。这与「标题:说明 = 2:3」的份额设计无关 —— 是松 / 紧份额的问题。

**改动**（`lib/settings_widgets.dart`、`lib/settings_page.dart`）

- `SettingsEntryTile` 与 `_noticeEntry` 的标题改为**紧份额** `Expanded`
  （说明列本就是 `Expanded`）。两列都把剩余宽度吃干净 → 箭头**恒定贴右**，
  且说明列起点固定，纵向看成一列。
- 分类卡 `_catCard` 说明本就 `Expanded`，箭头贴右，无需改动。

**测试**

- `tool/check_*.py` 全部通过；`flutter analyze` / `flutter test` 由 CI 复核。

---

## [2.0.48] - 2026-10-09 (English)

### Fixed: settings chevrons not pinned to the right

**Symptom**

The chevron on each settings row was not aligned to the right edge — the shorter
the title, the further left the chevron drifted.

**Cause**

In `SettingsEntryTile` (and the old `_noticeEntry` / category card), the title
used a **loose** `Flexible`: a loose fit only takes the width it needs and leaves
free space when the text is short, so the chevron no longer sat at the right edge.
It was a loose-vs-tight fit issue, not the 2:3 share.

**Changes** (`lib/settings_widgets.dart`, `lib/settings_page.dart`)

- The title in `SettingsEntryTile` and `_noticeEntry` is now a **tight** `Expanded`
  (the description column already was). Both columns consume all remaining width,
  so the chevron is **pinned to the right** and the description column starts at a
  fixed x. The category card already used `Expanded`.

**Testing**

- `tool/check_*.py` all pass; `flutter analyze` / `flutter test` are re-verified by CI.

---

## [2.0.47] - 2026-10-09

### 改进：点空白收起键盘 / 设置页整理对齐 / 反馈入口

**需求**

- 点了输入框后**取消不了聚焦**；应当**点聊天框以外**就取消聚焦（收起键盘）。
- 设置页有点乱，**图标等没对齐**，请整理。
- 设置页**加一个反馈链接**，路由到仓库的 **ISSUE**。

**改动**

- **点空白取消聚焦**（`lib/messages_page.dart`）：消息页根节点套一层
  `GestureDetector`（`HitTestBehavior.opaque`），点输入框以外任意处即
  `_inputFocus.unfocus()`；落在按钮/链接/可点气泡上的点击仍由子控件先消费。
  失焦同时把主操作键从「发送」切回「＋」。
- **设置页对齐整理**（`lib/settings_page.dart`、`lib/settings_widgets.dart`）：
  主页十个入口原先各写各的，图标底座 32/40、图标 17/20、箭头 18/20、
  标题/说明排布两种（`Text+Expanded` 与 `Flexible(2)+Expanded(3)`）混用 ——
  正是「没对齐」的来源。抽出统一的 `SettingsEntryTile`：**底座 32、图标 17、
  箭头 18**，标题/说明按 **2:3** 固定份额，所有入口说明左端对齐；分类卡
  `_catCard` 一并归一（40→32、20→17、圆角 12→8）；`SettingsNavRow` 图标底座
  30→32、图标 16→17，子页入口同grid对齐。
- **反馈入口**（`lib/settings_page.dart`）：设置页「关于」下方新增「**用户反馈**」
  入口，点击用系统浏览器打开 `github.com/dariondong/APRSLocus/issues`；
  新增 l10n 键 `feedbackEntryDesc` / `openLinkFailed`（六语言）。

**测试**

- `tool/check_*.py`（23 项）与 `check_l10n_sync.py` 全部通过；`flutter analyze`
  / `flutter test` 由 CI 复核。

---

## [2.0.47] - 2026-10-09 (English)

### Improved: tap-outside to dismiss keyboard / tidier, aligned settings / feedback entry

**Request**

- Tapping into the compose box left it stuck focused; tapping **anywhere outside**
  it should clear focus (and dismiss the keyboard).
- The settings page looked cluttered — **icons and rows were not aligned**.
- Add a **feedback link** in settings that routes to the repo **issues**.

**Changes**

- **Tap-outside to unfocus** (`lib/messages_page.dart`): the page root now wraps
  its content in a `GestureDetector` (`HitTestBehavior.opaque`) so a tap anywhere
  outside the field calls `_inputFocus.unfocus()`; taps on buttons/links/tappable
  bubbles are still consumed by the child first. Losing focus also returns the main
  key from "send" back to "+".
- **Settings alignment pass** (`lib/settings_page.dart`, `lib/settings_widgets.dart`):
  the ~10 home entries each hand-rolled their row with icon tiles at 32/40, icons at
  17/20, chevrons at 18/20, and two different title/description layouts
  (`Text+Expanded` vs `Flexible(2)+Expanded(3)`) — the source of the "misaligned"
  look. Extracted a shared `SettingsEntryTile`: **tile 32, icon 17, chevron 18**,
  title/description at a fixed **2:3** share so every row's description starts at
  the same x. The category card `_catCard` is normalized to the same metrics
  (40→32, 20→17, radius 12→8), and `SettingsNavRow` icons go 30→32 / 16→17.
- **Feedback entry** (`lib/settings_page.dart`): a "**Feedback**" entry below
  "About" opens `github.com/dariondong/APRSLocus/issues` in the system browser;
  new l10n keys `feedbackEntryDesc` / `openLinkFailed` (six languages).

**Testing**

- `tool/check_*.py` (23 checks) and `check_l10n_sync.py` all pass; `flutter analyze`
  / `flutter test` are re-verified by CI.

---

## [2.0.46] - 2026-10-09

### 改进：位置点小面板 / 输入键随输入切换 / 译发移到外面

**需求**

- **自由选点**点按后，先弹一个小面板，让用户选「**在地图上查看**」或「**导航**」。
- 消息输入框默认显示「**＋**」，**输入框激活（聚焦）时**变成「**发送**」符号。
- **翻译按钮**不要收在「＋」里面，**提到外面**，方便一键按到。

**改动**

- **位置点小面板**（`lib/messages_page.dart`）：自由选点气泡点按后弹出底部面板，
  显示坐标与两个动作：**在地图上查看**（复用 [AppState.focusOnMap]）与
  **导航**（`geo:` → 浏览器 OSM 兜底）。分享台站仍是直接打开台站面板。
- **输入栏主操作键**：默认是「**＋**」（打开位置点菜单）；输入框**聚焦**或有
  文字时变为蓝色「**发送**」键。发送后输入清空且保持焦点，继续输入。
- **「译发」前置**：从「＋」浮出菜单移到输入栏右侧**常驻**（单聊可见，
  群聊不显示）；「＋」菜单只保留「发送位置点」。

**测试**

- `tool/check_*.py`（23 项）与 `check_l10n_sync.py` 全部通过；`flutter analyze`
  / `flutter test` 由 CI 复核。

---

## [2.0.46] - 2026-10-09 (English)

### Improved: location action sheet / input key follows the field / translate moved out

**Request**

- Tapping a **free-picked** point should first open a small sheet to choose
  "**view on map**" or "**navigate**".
- The compose box should show "**+**" by default and switch to a "**send**" icon
  when the field is **active (focused)**.
- The **translate button** should not live inside "+" — surface it for one-tap use.

**Changes**

- **Location action sheet** (`lib/messages_page.dart`): a free-picked location
  bubble now opens a bottom sheet showing the coordinates and two actions —
  **view on map** (`AppState.focusOnMap`) and **navigate** (`geo:` → browser OSM
  fallback). Shared stations still open the station panel directly.
- **Compose main key**: shows "**+**" (opens the location menu) by default and
  becomes a blue "**send**" key when the field is **focused** or has text. After
  sending, the field clears and keeps focus.
- **"Translate" promoted**: moved out of the "+" sheet to a **permanent button**
  beside the field (private chats only); the "+" sheet now only holds "send
  location".

**Testing**

- `tool/check_*.py` (23 checks) and `check_l10n_sync.py` all pass; `flutter analyze`
  / `flutter test` are re-verified by CI.

---

## [2.0.45] - 2026-10-09

### 改进：位置点自由选 / 台站可搜索选择 / 呼号识别修正

**需求**

- 分享的**位置点要能自由选点**（地图上任意一点），并且**套用台站面板样式**，
  方便直接**呼出导航**等操作。
- 「+」菜单里要能**选择 / 分享台站**；台站很多，必须能**搜索**、能**翻页**。
- 台站详情的「**更多**」里要能**把该台站分享到其它会话**。
- 对话里的**呼号识别不到位**，明明写着呼号却**点不动**。

**改动**

- **选点浮层**（`lib/location_picker_page.dart`）改为两条互不干扰的路径：
  **自由选点**（在地图上点 / 拖任取坐标，默认行为）与**选择台站**。
  「选择台站」进入**可搜索、可分页**的独立面板：每页 20 条，底部有
  「上一页 / 第 n / m 页 / 下一页」**带文字的按钮**（不再把翻页藏成角落里的小箭头），
  有定位时按**近 → 远**排序，行尾可先看台站详情。
- **分享的位置点套用台站面板**：位置点 / 台站卡片气泡点按后，如果是台站则
  复用 [StationDetail]（可直接**导航**、看轨迹等），自由选点仍跳主地图聚焦。
- **台站详情「更多」新增「分享台站」**：选一个会话，把该台站的**坐标 + 呼号**
  作为一条位置消息发给对方（走与私聊「发送位置点」同一套 `Q` 协议）。
- **呼号识别修正**（`lib/messages_page.dart`）：形如业余呼号、左右边界正确的词
  即可点击（**不再要求先收到过该台站的信标**）；已在台站列表的用**实线**下划线，
  暂未收到的用**虚线**下划线，点开都会显示台站面板（未收到的显示「未收到报文」）。
- l10n：六语言新增 `locationPickStations` / `locationSearchHint` /
  `locationNoStation` / `locationPrevPage` / `locationNextPage` /
  `locationPageInfo` / `shareStation` / `shareStationPick` / `shareStationSent`。

**测试**

- `tool/check_*.py`（23 项）与 `check_l10n_sync.py` 全部通过；`flutter analyze`
  / `flutter test` 由 CI 复核。

---

## [2.0.45] - 2026-10-09 (English)

### Improved: free-pick a location / searchable station picker / callsign fixes

**Request**

- A shared **location point must be free-picked** (any point on the map) and should
  **reuse the station panel style**, so **navigation** is one tap away.
- The "+" menu must support **choosing / sharing a station**; with many stations it
  needs **search** and **paging**.
- A station's "**More**" menu must let you **share that station to other chats**.
- **Callsign recognition** in messages was incomplete — a callsign in the text was
  **not tappable**.

**Changes**

- **Picker overlay** (`lib/location_picker_page.dart`) now has two independent
  paths: **free pick** (tap/drag any point on the map, the default) and
  **pick a station**. "Pick a station" opens a **searchable, paged** panel:
  20 rows per page, with a bottom bar of **labelled "Prev / Page n / m / Next"
  buttons** (no more tiny arrows hidden in a corner), sorted **near → far** when a
  position is known, and a per-row shortcut to view station details first.
- **Shared location reuses the station panel**: tapping a station card or a
  location bubble reuses [StationDetail] (so **navigation**, tracks, etc. are one
  tap away); a free-picked point still jumps to the main map.
- **Station "More" → "Share station"**: pick a conversation and the station's
  **coordinates + callsign** are sent as a location message (same `Q` protocol as
  the private "send location").
- **Callsign fix** (`lib/messages_page.dart`): any word that looks like an amateur
  callsign with correct boundaries is now clickable (**no longer requires a
  beacon to have been heard first**); known stations get a **solid** underline,
  not-yet-heard ones a **dotted** underline, and both open the station panel
  (unheard ones show "no packet received").
- l10n: nine new keys across six languages.

**Testing**

- `tool/check_*.py` (23 checks) and `check_l10n_sync.py` all pass; `flutter analyze`
  / `flutter test` are re-verified by CI.

---

## [2.0.44] - 2026-10-09

### 新增：私聊发送位置点 / 分享台站 / 消息内呼号可点击

**需求**

- 在一对一（私聊）会话中，能够向对方**发送一个位置点**。
- 支持**分享其他台站**；点击台站即可**呼出对方的台站面板**。
- 对话消息中**自动识别台站呼号**，像超链接一样可点击，打开台站详情。
- 输入栏聚合为左侧一个「**+**」（微信风格），主操作区只保留输入框与发送键。

**改动**

- **私聊位置点（协议）**（`lib/strategy_map.dart`）：新增策略操作码 `Q`
  （`$M1 Q <ID> <lat>,<lng> [标签]`），仅用于**一对一**投递；标签采用保留
  `:` 与 `-` 的专用规范化，支持 `S:<呼号>` 台站标记。位置点**不进入策略图层**，
  不会污染群共享图层。
- **发送 / 接收**（`lib/state.dart`）：新增 `AppState.sendLocation()`，与普通
  私信共用同一投递路径（带 ack 单播、射频限长、离线仅本地入库）；收到私聊 `Q`
  帧入 `type='location'` 消息，`S:<呼号>` 标签按台站卡片呈现。
- **选点浮层**（`lib/location_picker_page.dart`，新增）：私聊「+」进入后拖动 /
  点按地图任取坐标；右侧台站列表点整行**呼出台站面板**、点行尾图标把该台站
  坐标设为待发；底部为「我的位置 / 发送给 XX」。
- **台站卡片消息**（`lib/messages_page.dart`）：位置点消息渲染为专用气泡 ——
  自由选点为蓝色「位置点」（点按跳主地图聚焦），分享台站为青色台站卡片
  （点按打开台站详情）。新增消息字段 `stationCall` 并随本地存储持久化。
- **呼号超链接**（`lib/messages_page.dart`）：文本气泡中形如业余呼号、且**确实
  在台站列表内**的词自动变为可点击链接（绿色下划线），点击打开台站详情；与网址
  识别共存，URL 优先，且不切进单词或带 SSID 呼号的中间。
- **输入栏「+」**（`lib/messages_page.dart`）：输入栏原「译发」按钮收进「+」
  浮出菜单（微信风格），与「位置点」并列。
- l10n：六语言新增 `sendLocation` / `needFixToSendLocation` / `msgLocation` /
  `locationTapToView` / `locationPickTitle` / `locationPickHint` /
  `locationMyPos` / `locationSendTo` / `chatMore` / `stationTapToView`。

**测试**

- `tool/check_*.py`（23 项）与 `check_l10n_sync.py` 全部通过；`flutter analyze`
  / `flutter test` 由 CI 复核。

---

## [2.0.44] - 2026-10-09 (English)

### New: send a location in a private chat / share a station / clickable callsigns in messages

**Request**

- In a one-to-one (private) conversation, be able to **send a location point**.
- Support **sharing another station**; tapping a station opens **its station panel**.
- **Recognize station callsigns** in chat messages and make them clickable like
  hyperlinks, opening station details.
- Collapse the compose bar into a **single "+"** (WeChat style), leaving only the
  text field and send button in the main action area.

**Changes**

- **Private location (protocol)** (`lib/strategy_map.dart`): new strategy op `Q`
  (`$M1 Q <ID> <lat>,<lng> [label]`), used for **one-to-one** delivery only; a
  dedicated label normalization keeps `:` and `-` so `S:<CALL>` can mark a shared
  station. Location points **never enter the strategy layer**, so they cannot
  pollute the group's shared layer.
- **Send / receive** (`lib/state.dart`): new `AppState.sendLocation()`, sharing
  the private-message delivery path (acked unicast, RF length limit, local-only
  when offline); an inbound private `Q` frame is stored as a `type='location'`
  message, and an `S:<CALL>` label renders as a station card.
- **Picker overlay** (`lib/location_picker_page.dart`, new): drag/tap any point on
  the map to choose coordinates; tap a row in the station list to **open the
  station panel**, or its trailing icon to use that station's coordinates; the
  footer offers "My position / Send to XX".
- **Station card message** (`lib/messages_page.dart`): location messages render
  with a dedicated bubble — a free pick is a blue "Location" (tap to focus it on
  the main map), a shared station is a teal station card (tap to open station
  details). New message field `stationCall`, persisted with local storage.
- **Callsign hyperlinks** (`lib/messages_page.dart`): a token that looks like an
  amateur callsign **and is actually present in the station list** becomes a
  clickable link (green underline) opening station details; it coexists with URL
  detection, URLs win, and it never cuts into a word or the middle of an SSID.
- **Compose "+"** (`lib/messages_page.dart`): the "translate" button moves into a
  "+" pop-up menu (WeChat style), side by side with "Location".
- l10n: six languages add `sendLocation` / `needFixToSendLocation` / `msgLocation`
  / `locationTapToView` / `locationPickTitle` / `locationPickHint` /
  `locationMyPos` / `locationSendTo` / `chatMore` / `stationTapToView`.

**Tests**

- All `tool/check_*.py` (23) and `check_l10n_sync.py` pass; `flutter analyze` /
  `flutter test` are verified by CI.

---

## [2.0.43] - 2026-10-09

### 新增：策略地图外部导航 / 自身位置 / 点队友看详情；群聊提示策略变动

**需求**

- 策略地图上**点队友标点**要能打开**台站详细面板**。
- **划线 / 改动的策略元素**也要在群聊留提示；**删除**同样要提示。
- **群聊发送**不再弹「确定 / 取消」确认，直接发。
- 策略点「导航」交给手机地图应用（与台站详情一致）；地图上能看见**自己**。

**改动**

- **点队友 / 自己 → 台站详情**（`lib/strategy_map_page.dart`）：平移模式下先做
  队友与自己的命中测试（26px 容差），命中即呼出 `StationDetail` 底部面板，
  与主地图点台站同一入口；点「我」用 `myStation`。
- **群聊提示补全**（`lib/state.dart`）：新增 / 改动策略元素在群聊留提示
  （动词区分「共享 / 更新」，内容没变不刷）；**删除**单个元素（本地 + 收到
  队友 `D`）与**清空图层**（本地 + 收到队友 `X`）均在群聊留提示；空图层收到
  `X` 不重复提示。快照重播（`S`）用内容比对挡掉，不刷屏。
- **策略地图外部导航**（`lib/strategy_map_page.dart`）：策略点「导航」改为与
  台站详情同一套做法（高德 → 系统地图 → 浏览器 OSM 逐级回退）；原 App 内聚焦
  保留为「在地图查看」。
- **自身位置标记**（`lib/strategy_map_page.dart`）：地图上新增「我」的蓝点 +
  「我·呼号」+ 方位角角标，右侧「定位到我」一键回位；未定位时提示条直说，
  不再让人以为坏了。
- **发送前连接自检**（`lib/messages_page.dart` / `lib/tracker_page.dart`）：
  群聊发送、长按快捷面板发送前，未连接服务器则拦下并明确提示。
- **群聊发送去掉确认**（`lib/messages_page.dart` / `lib/tracker_page.dart`）：
  不再弹「确定 / 取消」，直接发；连接自检与超长确认保留。
- l10n：六语言新增 `chatNeedConnect` / `strategyUpdatedItem` /
  `strategyDeletedItem` / `strategyClearedMsg`。

**测试**

- `tool/check_*.py` 与 `check_l10n_sync.py` 全部通过；`flutter analyze` /
  `flutter test` 由 CI 复核。

---

## [2.0.43] - 2026-10-09 (English)

### New: strategy map external navigation / self location / tap teammate for details; chat notices for strategy changes

**Request**

- Tapping a **teammate marker** on the strategy map opens the **station detail panel**.
- **Line edits / changes** to strategy elements must leave a **group-chat notice**;
  **deletions** must too.
- **Group send** no longer asks for a confirm/cancel — it just sends.
- Strategy-point "navigate" hands off to the phone's map app (like station detail);
  the map shows **yourself**.

**Changes**

- **Tap teammate/self → station detail** (`lib/strategy_map_page.dart`): in pan mode
  teammate and self hit-testing runs first (26px tolerance); a hit opens the
  `StationDetail` bottom sheet — the same entry point as tapping a station on the
  main map. Tapping "me" uses `myStation`.
- **Notice completeness** (`lib/state.dart`): new/edited strategy elements leave a
  group-chat notice (verb differs for shared/updated; no notice when content is
  unchanged); **deleting** a single element (locally and on a peer's `D`) and
  **clearing** the layer (locally and on a peer's `X`) both leave a notice; an
  empty layer receiving `X` no longer double-notifies. Snapshot replays (`S`) are
  filtered by content comparison so they don't spam.
- **External navigation** (`lib/strategy_map_page.dart`): strategy-point
  "navigate" now uses the same ladder as station detail (AMap → system maps →
  browser OSM); the in-app focus is kept as "view on map".
- **Self-location marker** (`lib/strategy_map_page.dart`): a blue "me" dot +
  "me·call" + bearing badge, with a "locate me" button on the right; when there is
  no fix the hint bar says so instead of silently drawing nothing.
- **Pre-send connection check** (`lib/messages_page.dart` / `lib/tracker_page.dart`):
  group send and the long-press quick panel stop and warn when the server is not
  connected.
- **Group send confirm removed** (`lib/messages_page.dart` / `lib/tracker_page.dart`):
  no more confirm/cancel dialog; the connection check and over-length confirm stay.
- l10n: `chatNeedConnect` / `strategyUpdatedItem` / `strategyDeletedItem` /
  `strategyClearedMsg` added across six languages.

**Testing**

- All `tool/check_*.py` and `check_l10n_sync.py` pass; `flutter analyze` /
  `flutter test` are verified by CI.

---

## [2.0.42] - 2026-10-09

### 新增：策略地图支持队友方位 / 可选颜色 / 群聊跳转，并适配射频

**需求**

- 地图上显示**队友位置 + 方位角小角标**。
- **线 / 圈可选择颜色**。
- 画点等**策略消息在群聊留提示**，队友可点击跳转策略地图。
- **射频**（TNC / 音频）下也能用群聊与策略地图。
- 修复策略点「跳转导航」不可用。

**改动**

- **队友位置 + 方位角**（`lib/state.dart` / `lib/strategy_map_page.dart`）：
  `strategyTeammates` 按**去 SSID 的基呼号**把群成员匹配到台站，地图上画
  青点 + 呼号 + 沿航向的方位角小三角（静止 / 无航向则不画角标）；队友位置
  来自普通 APRS 信标，不需额外协议。
- **线 / 圈可选颜色**（`lib/strategy_map.dart` / `lib/strategy_map_page.dart`）：
  新增全网一致的六色调色板（顺序即协议，只可往后追加）；帧里只传**下标**
  （`StrategyProto.colorIndex`，-1 为默认色）。取色放在模型层，编码与绘制
  同源，避免「我选红、对面见蓝」；分片线只在首段带一次颜色。
- **策略消息进群聊**（`lib/state.dart` / `lib/messages_page.dart`）：新增可点击
  系统消息（`type='strategy'`），点一下经 `openStrategyMap` 跳进对应群的策略
  地图；收发新元素都留提示（快照重播 / 编辑不重复提示）。跳转沿用
  「页面 → 外壳 → 地图」的序号请求机制，避免在半截面板里 push 全屏页。
- **射频适配**（`lib/state.dart`）：`groupChatAllowed` 放开为**始终可用**
  （射频队友都在守听群呼号）；`sendGroupMessage` 去掉射频拦截。策略帧射频下
  改用带 ack 格式，借**队友标准自动 ack** 判断送达（APRS-IS 仍走 no-ack 广播），
  90s 未确认视为「不确认」（队友可能关了自动 ack），可在策略地图页手动重发
  （`retryStrategy` / `strategyAckPending`）。消息页建群面板在射频下补一条说明。
- **跳转导航修复**（`lib/map_page.dart`）：策略点不在台站表里，补画一枚焦点
  标记 `_focusMarker`；跳转改为**瞬时落位**（不走过渡动画），避免页面被覆盖 /
  冻结后停在「飞了一半」的中间态。
- l10n：六语言补齐新增文案（`strategyTeammates` / `strategyColor` /
  `strategySharedItem` / `strategyAck*` / `groupRfNotice` 等）。
- **测试**：`test/strategy_map_test.dart` 新增「线 / 圈颜色往返一致」用例。

**测试**

- `tool/check_*.py`、`check_l10n_sync.py` 全部通过；`flutter analyze`
  除已知的 `vector_map.dart` 误报外无新增错误；`flutter test` 由 CI 复核。

---

## [2.0.42] - 2026-10-09 (English)

### New: strategy map teammates/bearing, selectable colors, chat jump; RF support

**Request**

- Show **teammate positions with a bearing badge** on the map.
- **Selectable colors** for lines/circles.
- Strategy messages (points etc.) leave a **clickable notice in group chat**
  that jumps to the strategy map.
- **RF** (TNC / audio) supports group chat and the strategy map too.
- Fix the broken "jump to navigation" on strategy points.

**Changes**

- **Teammates + bearing** (`lib/state.dart` / `lib/strategy_map_page.dart`):
  `strategyTeammates` matches group members to stations by **SSID-stripped base
  callsign**; the map paints a cyan dot + callsign + a small triangle along the
  heading (no badge when stationary/unknown). Positions come from ordinary APRS
  beacons — no extra protocol needed.
- **Selectable line/circle colors** (`lib/strategy_map.dart` /
  `lib/strategy_map_page.dart`): a network-wide six-color palette (order is the
  protocol; append-only); frames carry only the **index**
  (`StrategyProto.colorIndex`, -1 = default). Color resolution lives in the
  model so encode and paint can't drift; chunked lines carry the color once.
- **Strategy notices in group chat** (`lib/state.dart` /
  `lib/messages_page.dart`): a clickable system message (`type='strategy'`) that
  jumps into the group's strategy map via `openStrategyMap`; both sent and
  received new elements leave a notice (snapshot replay / edits don't duplicate).
  The jump reuses the "page → shell → map" sequence-request mechanism so a
  full-screen page is never pushed from a clipped panel.
- **RF adaptation** (`lib/state.dart`): `groupChatAllowed` is now **always on**
  (RF teammates do listen on the group callsign) and `sendGroupMessage` drops the
  RF guard. Strategy frames on RF use ack-requesting format and rely on
  receivers' **standard auto-ack** for delivery (APRS-IS still broadcasts with
  no-ack); unacked after 90s counts as "unconfirmed" (the peer may have auto-ack
  off) and can be manually resent (`retryStrategy` / `strategyAckPending`). The
  new-group sheet adds an RF note.
- **Navigation fix** (`lib/map_page.dart`): strategy points aren't in the
  station list, so a focus marker `_focusMarker` is painted; the jump now snaps
  instantly (no animation) instead of stalling mid-flight when the page is
  covered/frozen.
- l10n: added strings across six languages (`strategyTeammates` /
  `strategyColor` / `strategySharedItem` / `strategyAck*` / `groupRfNotice` …).
- **Tests**: `test/strategy_map_test.dart` gains a line/circle color round-trip.

**Testing**

- All `tool/check_*.py` and `check_l10n_sync.py` pass; `flutter analyze` shows
  no new errors besides the known `vector_map.dart` false positive; `flutter
  test` is verified by CI.

---

## [2.0.41] - 2026-10-03

### 新增：群内「策略地图」+ 台站长按快捷消息；移除 OOBE Passcode 提示

**需求**

- 移除 OOBE（首次启动引导）里的「获取 Passcode」提示。
- 地图上长按 beacon / 台站，弹出快捷消息面板。
- 设计并实现**策略地图**：与队友 / 群组共享**标点、线、圈、集合点**，
  复用现有群组，数据经 APRS 消息传输。
- 画出的点支持**跳转导航**，并可编辑附带信息；UI 协调、实用。
- 地图上显示**队友位置 + 方位角小角标**；线 / 圈可**选择颜色**；
  策略消息在**群聊**留可点击提示，点一下跳进策略地图。
- **射频**（TNC / 音频）下同样能用群聊与策略地图。
- 发版。

**改动**

- **OOBE**（`lib/oobe_page.dart`）：去掉 Passcode 获取提示。
- **长按快捷消息**（`lib/map_page.dart`）：台站 / 信标标记加入长按入口，
  新增 `_showQuickMessage(Station s)`，复用现有发送与 l10n 链路；
  顺带修掉 `FocusNode` 的 dispose 风险（改 `autofocus`）。
- **策略地图**：
  - `lib/strategy_map.dart`（新增）：`StrategyKind` / `StrategyItem` 模型与
    `StrategyProto` 编解码。帧前缀 `$M`（如 `$M1 P YW3 39.1,116.1 救援`），
    与群协议零冲突；任何输入都保证帧 ≤ 67 字符，超长的线**自动分片**
    （`L <ID> <i>/<n> …`，收齐才落图）。
  - `lib/strategy_map_page.dart`（新增）：策略地图页 —— 地图 + 元素图层 +
    底部工具条（标点 / 划线 / 圈 / 集合点 / 平移）。单击放点或选中元素、
    双击元素跳转导航；选中后可「导航 / 编辑信息 / 删除」；「清空图层」同步全群。
  - `lib/state.dart`：策略元素的持久化（`strategyItems`）、收信分发
    （`$M` 帧**不进聊天列表**）、发送 / 更新 / 删除 / 快照 API；
    元素 owner 统一取**去 SSID 的基呼号**。
  - `lib/map_page.dart`：右侧工具列新增「策略地图」入口（无群提示先建群，
    多群弹选择）。
  - `lib/backup.dart`：`strategyItems` 归入群聊备份分组，换机不丢图层。
  - **队友位置 + 方位角**（`lib/state.dart` / `lib/strategy_map_page.dart`）：
    新增 `strategyTeammates`，按**去 SSID 的基呼号**把群成员匹配到台站；
    地图上画青点 + 呼号 + 沿航向的方位角小三角（无航向就不画角标）。
  - **线 / 圈可选颜色**（`lib/strategy_map.dart` / `lib/strategy_map_page.dart`）：
    新增全网一致的六色调色板，帧里只传**下标**（`StrategyProto.palette` /
    `colorIndex`）；模型层取色与绘制同源，避免「我选红、对面见蓝」。
  - **策略消息进群聊**（`lib/state.dart` / `lib/messages_page.dart`）：新增
    可点击系统消息（`type='strategy'`），点一下经 `openStrategyMap` 跳进对应群
    的策略地图；收发新元素都会留提示（重播快照不重复提示）。
  - **射频适配**（`lib/state.dart`）：`groupChatAllowed` 放开为始终可用；
    策略帧射频下改用带 ack 格式，借**队友标准自动 ack** 判断送达，超过 90s
    未确认可在策略地图页手动重发（`retryStrategy` / `strategyAckPending`）；
    APRS-IS 仍走 no-ack 广播。
  - **跳转导航修复**（`lib/map_page.dart`）：策略点不在台站表里，补画一枚
    焦点标记 `_focusMarker`；跳转改为**瞬时落位**（不做动画），避免被覆盖 /
    冻结后停在半路。
  - l10n：六语言补齐策略地图文案；并修正划线提示为「点『完成』结束」。
- **测试**：`test/strategy_map_test.dart`（编解码往返、67 上限、分片、
  畸形帧拒绝、ID 生成、线 / 圈颜色往返一致）。
- 设计文档：`STRATEGY-MAP.md`（含设计稿与实现现状的差异说明）。

**测试**

- `tool/check_*.py`、`check_l10n_sync.py` 全部通过；`flutter analyze/test`
  由 CI 复核。

---

## [2.0.41] - 2026-10-03 (English)

### New: in-group "Strategy Map" + long-press quick message; remove OOBE passcode hint

**Request**

- Remove the "get Passcode" hint from OOBE (first-run guide).
- Long-press a beacon/station on the map to open a quick-message sheet.
- Design and ship a **Strategy Map**: share **points, lines, circles and rally
  points** with teammates/groups, reusing existing groups, transported over
  APRS messages.
- Elements support **jump-to-navigation** and editing attached info; UI must be
  coherent and practical.
- Show **teammate positions with a bearing badge** on the map; lines/circles
  get **selectable colors**; strategy messages leave a **clickable notice in
  group chat** that jumps into the strategy map.
- **RF** (TNC / audio) supports group chat and the strategy map too.
- Cut a release.

**Changes**

- **OOBE** (`lib/oobe_page.dart`): removed the passcode hint.
- **Quick message** (`lib/map_page.dart`): station/beacon markers gain a
  long-press action via `_showQuickMessage(Station s)`, reusing the existing
  send and l10n path; also fixed a `FocusNode` dispose hazard (use `autofocus`).
- **Strategy Map**:
  - `lib/strategy_map.dart` (new): `StrategyKind` / `StrategyItem` model and
    `StrategyProto` codec. Frame prefix `$M` (e.g. `$M1 P YW3 39.1,116.1 救援`),
    no clash with the group protocol; every frame is guaranteed ≤ 67 chars and
    long lines are **auto-chunked** (`L <ID> <i>/<n> …`, assembled once complete).
  - `lib/strategy_map_page.dart` (new): the strategy map page — map + element
    layer + bottom toolbar (point / line / circle / rally / pan). Tap to place
    or select, double-tap an element to jump to navigation; a selected element
    supports "Navigate / Edit info / Delete"; "Clear layer" syncs to the group.
  - `lib/state.dart`: persistence (`strategyItems`), inbound dispatch (`$M`
    frames **never enter the chat list**), send/update/delete/snapshot APIs;
    element owner is normalized to the **SSID-stripped base callsign**.
  - `lib/map_page.dart`: "Strategy Map" entry on the right toolbar (prompts to
    create a group when none, shows a picker when several).
  - `lib/backup.dart`: `strategyItems` added to the chats backup group.
  - **Teammates + bearing** (`lib/state.dart` / `lib/strategy_map_page.dart`):
    `strategyTeammates` matches group members to stations by **SSID-stripped
    base callsign**; the map paints a cyan dot + callsign + a small triangle
    along the heading (no badge when heading is unknown).
  - **Selectable line/circle colors** (`lib/strategy_map.dart` /
    `lib/strategy_map_page.dart`): a network-wide six-color palette, with only
    the **index** sent in frames (`StrategyProto.palette` / `colorIndex`); the
    model resolves the color so encode and paint can't drift.
  - **Strategy notices in group chat** (`lib/state.dart` /
    `lib/messages_page.dart`): a clickable system message (`type='strategy'`)
    that jumps into the group's strategy map via `openStrategyMap`; both sent
    and received new elements leave a notice (snapshot replays don't duplicate).
  - **RF adaptation** (`lib/state.dart`): `groupChatAllowed` is now always on;
    strategy frames on RF use ack-requesting format and rely on receivers'
    **standard auto-ack** for delivery, with a manual resend
    (`retryStrategy` / `strategyAckPending`) after 90s; APRS-IS still broadcasts
    with no-ack.
  - **Navigation fix** (`lib/map_page.dart`): strategy points aren't in the
    station list, so a focus marker `_focusMarker` is painted; the jump now
    snaps instantly (no animation) instead of stalling mid-flight.
  - l10n: strategy map strings added across six languages; line hint corrected
    to "tap Done to finish".
- **Tests**: `test/strategy_map_test.dart` (codec round-trip, 67-char cap,
  chunking, malformed-frame rejection, ID generation, line/circle color
  round-trip).
- Design doc: `STRATEGY-MAP.md` (with a design-vs-implementation section).

**Testing**

- All `tool/check_*.py` and `check_l10n_sync.py` pass; `flutter analyze/test`
  is verified by CI.

---

## [2.0.40] - 2026-10-08

### 新增：消息页标题右侧「发射位置信标」按钮

**需求**

- 用户要求：在消息页的消息大标题右侧，添加一个「发射位置信标」的按钮。

**改动**

- 消息页标题行改为「标题 + 右侧按钮」：`lib/messages_page.dart` 把原来的标题
  `Text` 换成 `Row`，标题用 `Expanded` 吃掉剩余宽度，右侧放「发射位置信标」按钮。
  点击调用 `AppState.sendBeacon()`（与地图页「立即上报」同一动作），手动发射一次
  位置信标，不改动自动上报开关。
- **不在按钮里 `Navigator.pop`**：消息页不是弹层路由（地图页那个上报按钮在弹层内），
  照搬 map_page 的 `Navigator.pop` 会把整个页面/外壳弹掉。改用 `SnackBar` 反馈，
  与地图页同样按 `myPositionReportable` 区分「已发射（含网格与附带项）」与
  「等待定位」。
- **窄容器降级**：2.0 横屏把消息页装进 ≤560 的左侧面板时，标题已占满宽度，按钮
  降级成纯图标 + `Tooltip`（`_compactPane` 判据），避免标题被压没。
- l10n：六语言新增 `sendPositionBeacon`
  （发射位置信标 / 發射位置信標 / Transmit position beacon /
  位置ビーコンを送信 / Transmitir baliza de posición / Pancarkan beacon posisi）。

**测试**

- 纯 UI 改动，无新增逻辑分支；静态检查（`tool/check_*.py`、`check_l10n_sync.py`）
  全部通过，`flutter analyze` 由 CI 复核。

---

## [2.0.40] - 2026-10-08 (English)

### New: "Transmit position beacon" button beside the Messages title

**Request**

- The user asked for a "Transmit position beacon" button to the right of the
  Messages page's large title.

**Changes**

- The Messages title row is now "title + button": `lib/messages_page.dart`
  replaces the plain title `Text` with a `Row` where the title is `Expanded`
  and the button sits on the right. Tapping it calls `AppState.sendBeacon()`
  (the same action as the map page's "Beacon now"), firing one position beacon
  without touching the automatic-report toggle.
- **No `Navigator.pop` in the button**: the Messages page is not a sheet route
  (the map button lives inside one), so copying map_page's `Navigator.pop`
  would pop the whole page/shell. It reports via `SnackBar` instead, branching
  on `myPositionReportable` just like the map page, between "beacon transmitted
  (grid + attachments)" and "waiting for a fix".
- **Narrow-container fallback**: when 2.0 landscape puts the Messages page in a
  ≤560 left panel the title already fills the width, so the button degrades to
  an icon + `Tooltip` (via the `_compactPane` check) rather than crushing the
  title.
- l10n: a new `sendPositionBeacon` key across all six locales.

**Tests**

- UI-only change with no new logic branches; static checks
  (`tool/check_*.py`, `check_l10n_sync.py`) all pass and `flutter analyze`
  is re-verified in CI.

---

## [2.0.39] - 2026-10-08

### 新增：备份包含历史轨迹 / 关于页文案去掉「本机」

**需求**

- 用户要求：导出备份时要**包含历史轨迹**，否则换机后历史轨迹全丢。
- 用户要求：关于页副标题不要「本机」，直接写「APRS 客户端」。

**改动**

- **备份包含历史轨迹**：历史轨迹原本只按天落在文件里
  （`tracklog/YYYY-MM-DD.json`），不进「只认偏好键」的备份。现在把轨迹
  **拼入「设置配置」分组** —— 勾了设置，导出的 JSON 里就多一份 `__tracks`
  载荷（按天**原样搬运**，不做解码再编码，避免丢字段），导入时按**天**合并
  写回（备份里没有的天保持本地不动），并在导入预览与完成提示里如实报告天数。
  - 备份 schema 升到 **2**：v2 能读 v1（只增不减），遇到更高 schema 仍拒绝。
  - `__tracks` 是不带类型标签的非偏好载荷，**不会**落进偏好白名单；
    导入时按 `YYYY-MM-DD` 形状校验并做点数裁剪。
  - Web 端不落盘轨迹，该载荷为空：导出照常、导入忽略。
- **关于页副标题**去掉「本机 / 本機 / Local / lokal」限定词，六语言统一为
  「APRS 客户端 · 定位与地图」（en: `APRS client · tracking & map`）。

**测试**

- `test/backup_test.dart` 增补：轨迹只在勾选设置时携带、只带轨迹的
  `settings` 组仍成立、解析时轨迹被单独取出而不进白名单、显示条目数含轨迹。

---

## [2.0.39] - 2026-10-08 (English)

### Backup now includes track history / About subtitle wording

**Requests**

- The user asked that **exported backups include track history**, otherwise the
  history is lost when moving to a new device.
- The About subtitle should drop "Local" and read "APRS client".

**Changes**

- **Backup includes track history.** Track history was stored only as per-day
  files (`tracklog/YYYY-MM-DD.json`) and never entered the prefs-only backup.
  It is now **folded into the "Settings" group**: with Settings selected, the
  exported JSON carries an extra `__tracks` payload (moved **verbatim**, day by
  day, with no decode-then-encode that could drop fields). On import the days are
  **merged** back (days absent from the backup are left untouched), and the import
  preview / done dialog reports the day count.
  - Backup schema bumped to **2**: v2 reads v1 (additive only); a higher schema
    is still rejected.
  - `__tracks` is an untyped, non-preference payload and **never** reaches the
    preference whitelist; on import it is validated by `YYYY-MM-DD` shape and the
    per-day point cap.
  - On Web there is no on-disk track log, so the payload is empty: export works
    as usual, import ignores it.
- **About subtitle** drops the "Local / 本机 / 本機 / lokal" qualifier in all six
  locales, now "APRS client · tracking & map" (zh: APRS 客户端 · 定位与地图).

**Tests**

- Extended `test/backup_test.dart`: tracks are carried only when Settings is
  selected, a tracks-only `settings` group still counts, parsing lifts tracks out
  of the preference whitelist, and the displayed count includes track days.

---

## [2.0.38] - 2026-10-07

### 新增：天地图图层（矢量 / 影像 / 地形）

**需求**

- 用户要求：在既有地形图之外**再加天地图**，而且「什么图都添加」——把天地图能用
  的图层类型都补上。

**改动**

- 底图新增 **「天地图」分组**，共三张（国家地理信息公共服务平台，WMTS 瓦片）：
  - `天地图 矢量`（`vec`）：路网 + 建筑轮廓的矢量底图；
  - `天地图 影像`（`img`）：卫星影像底图；
  - `天地图 地形`（`ter`）：地形晕渲底图，看山势起伏。
- **每张底图都叠一层注记**：天地图的 `vec`/`img`/`ter` **自身不含地名**，文字单独
  放在透明底的注记层（`cva`/`cia`/`cta`）。实现上把底图与注记**分两张瓦片**分别
  缓存（来源键 `xxx` 与 `xxx_ann`，否则同格互相顶掉），渲染时叠在一起；离线下载也
  把注记一并下下来 —— 否则离线后只剩一张没有地名的图。
- 天地图经实测为 **WGS-84**（与 Esri/OSM 影像做相位相关，偏移 0px；若是 GCJ-02
  同一位置会偏出 50~70px），因此**不做纠偏**，与 OSM 互为兜底、可离线下载。
  瓦片实测支持到 **z18**（z19 已无数据），子域名轮询 `t0..t7`。
- **Key 走构建期注入**：`const String.fromEnvironment('TIANDITU_KEY')`，与和风
  天气 key 同款；CI 从仓库 Secret `TIANDITU_KEY` 读取后以 `--dart-define` 注入
  （Windows / Android / iOS / macOS 四个构建都加）。源码不落 key。
- **没有配置 Key 时**：天地图瓦片 URL 返回空串，候选链自动退到 OSM（同为 WGS-84），
  地图照常可用 —— 不出现白屏或错位。

**测试**

- 新增 `test/tianditu_layers_test.dart`：钉住「分组 / WGS-84 / 可离线 / 注记层映射
  （vec→cva、img→cia、ter→cta）/ 底图与注记的缓存键必须分开 / 非天地图图源不得有
  注记层」，并挂进 CI（`.github/workflows/ci-test.yml`）。

---
---

## [2.0.38] - 2026-10-07 (English)

### New: Tianditu map layers (vector / imagery / terrain)

**Request**

- Asked to add **Tianditu (天地图)** on top of the existing terrain layers, and to
  add "every layer type" it offers.

**Changes**

- Added a **"Tianditu" group** with three basemaps (National Platform for Common
  Geospatial Information Services, WMTS tiles):
  - `Tianditu Vector` (`vec`): road network + building footprints;
  - `Tianditu Imagery` (`img`): satellite imagery;
  - `Tianditu Terrain` (`ter`): shaded terrain relief.
- **Each basemap is composited with an annotation overlay**: Tianditu's
  `vec`/`img`/`ter` tiles carry **no place labels** — text lives in separate
  transparent annotation layers (`cva`/`cia`/`cta`). The base and the annotation
  are cached as **two tiles** (source keys `xxx` and `xxx_ann`, otherwise they
  overwrite each other for the same cell) and drawn stacked; the offline
  downloader fetches the annotation too, so offline maps don't lose all place
  names.
- Measured as **WGS-84** (phase correlation against Esri/OSM imagery: 0px offset;
  a GCJ-02 source would be off by 50–70px), so **no GCJ shift** — falls back to
  OSM and downloads offline. Tiles verified up to **z18** (z19 has no data);
  subdomains round-robin `t0..t7`.
- **Key injected at build time**: `const String.fromEnvironment('TIANDITU_KEY')`,
  same pattern as the QWeather key; CI reads the repo Secret `TIANDITU_KEY` and
  passes it via `--dart-define` for all four builds (Windows / Android / iOS /
  macOS). No key is committed to source.
- **When the key is absent**: the Tianditu URL builder returns an empty string and
  the candidate chain falls back to OSM (same WGS-84 datum) — the map stays usable,
  with no blank tiles or offsets.

**Tests**

- Added `test/tianditu_layers_test.dart` pinning the group, WGS-84 datum, offline
  capability, the label-layer mapping (`vec`→`cva`, `img`→`cia`, `ter`→`cta`),
  the separate cache keys for base vs annotation, and that non-Tianditu sources
  have no annotation layer; wired into CI (`.github/workflows/ci-test.yml`).

---
---

## [2.0.37] - 2026-10-07

### 新增：地形 / 等高线图图层

**需求**

- 用户反馈：希望地图能加一些**等高线图 / 地形图**图层，看山势、沟壑与海拔起伏。

**改动**

- 底图新增 **「地形」分组**（原来 OpenTopo 混在「其他」里，与街道/卫星并列，
  不好找），组内共四张：
  - `OpenTopo 地形`：既有图源，带等高线的地形图（移入本组）；
  - `Esri 地形(等高线)`：路网 + 地名 + 等高线，最接近「纸质等高线地形图」；
  - `Esri 地形浮雕`：纯地形浮雕，无标注，看整体地形最干净；
  - `Esri 山体阴影`：只画山体阴影，看沟壑走向最清楚。
- 四张都是**免 Key 的 256px 国际瓦片**（WGS-84），与 OSM 互为兜底、可离线下载；
  但都**不做 GCJ 纠偏** —— 它们本就是 WGS-84，纠偏反而会整体偏出数百米。
- 底层复用既有瓦片管线（在线 / 离线 / 祖先放大 / 占位四级降级），未引入新依赖。

**测试**

- 新增 `test/terrain_layers_test.dart`：钉住「分组 / WGS-84 / 可离线 / Esri 的
  z/y/x 坐标顺序」——这些写错了编译能过、analyze 也全绿，只会取到另一张图或
  整体偏位，所以挂进 CI（`.github/workflows/ci-test.yml`）。

---
---

## [2.0.37] - 2026-10-07 (English)

### New: terrain / contour map layers

**Request**

- Reported: wanted **contour / terrain** layers on the map to read ridgelines,
  valleys and elevation.

**Changes**

- Added a **"Terrain" group** to the basemaps (OpenTopo used to sit among
  "Others" next to streets/satellite and was hard to find), with four layers:
  - `OpenTopo Terrain`: existing source, terrain map with contours (moved here);
  - `Esri Topo (contours)`: roads + labels + contours, closest to a paper
    contour topo map;
  - `Esri Shaded Relief`: pure relief, no labels — cleanest for overall terrain;
  - `Esri Hillshade`: hillshade only — clearest for valley direction.
- All four are **key-free 256px international tiles** (WGS-84), fall back to OSM
  and can be downloaded offline. They are **not** GCJ-shifted — they are already
  WGS-84, and shifting them would offset everything by hundreds of metres.
- Reuses the existing tile pipeline (online / offline / ancestor upscale /
  placeholder), no new dependencies.

**Tests**

- Added `test/terrain_layers_test.dart` pinning the group, WGS-84 datum,
  offline capability and Esri's z/y/x tile order — all of which compile and pass
  analyze while silently fetching the wrong tile or shifting the map, so it is
  wired into CI (`.github/workflows/ci-test.yml`).

---
---

## [2.0.36] - 2026-10-03

### 优化：连接后由用户手动确认「开始上报」

**背景**

- 用户反馈：无论用哪种方式定位，连上服务器后**不应该自动上报位置**，要由用户
  手动确定、确认坐标有效之后才开始上报。

**原因**

- 此前连上服务器、信标开关开着、又已拿到本轮定位时，定时器会**立刻**开始自动
  上报 —— 用户还没看清当前坐标是否正确，位置就已经发到全网。

**改进**

- 新增「本次连接是否已确认开始上报」的闸（`beaconArmed`）：连上服务器后它**默认
  关着**，`canAutoBeacon` 不成立，因此**任何定位方式都不会自动上报**。
- 连接状态下，主界面上报动作组会显示一枚醒目的正式**「开始上报」**按钮（不用弹窗、
  不打扰）：拿到本轮有效定位前按钮置灰显示「等待定位」，确认坐标有效后再点一下即
  开始按间隔自动上报，并立刻补发一次让用户在地图上看到自己。
- 断开 / 重连 / 重开 App 都会**复位**这个确认（不持久化）—— 绝不回到「连上就自动
  上报」，与用户要求的「每次都要手动确认」一致。
- 顺带去掉连接成功后自动弹出的「是否自动上报」询问弹窗：改为上面那枚正式按钮
  （用户明确表示不用提示、只要按钮）。
- `tool/check_pos_quality.py` 增加回归守卫；新增 `test/report_confirm_test.dart`。

---
---

## [2.0.36] - 2026-10-03 (English)

### Improvement: manual "start reporting" confirmation after connecting

**Context**

- Reported: whatever positioning method is used, the app **should not auto-report the
  position after connecting** to the server — the user must confirm the coordinates are
  valid and start reporting manually.

**Cause**

- Previously, once connected (beacon switch on, fresh fix available) the timer started
  auto-reporting **immediately** — the position went out to the network before the user
  could even check whether the current coordinate was correct.

**Changes**

- New per-connection gate `beaconArmed`: it is **off by default on each new connection**,
  so `canAutoBeacon` is false and **no positioning method auto-reports**.
- While connected, the report action group shows a prominent formal **"Start reporting"**
  button (no popup, non-intrusive): it stays disabled showing "Waiting for fix" until a
  valid fix for this round arrives, then one tap starts interval reporting and sends an
  immediate beacon so the user can see themselves on the map.
- Disconnect / reconnect / app restart all **reset** this confirmation (not persisted) —
  never falling back to "auto-report on connect", matching the requested per-connection
  manual confirmation.
- Also removed the post-connect "auto-report?" popup in favor of that button (the user
  explicitly asked for no prompt, just a button).
- Added a regression guard in `tool/check_pos_quality.py` and `test/report_confirm_test.dart`.

---
---

## [2.0.35] - 2026-10-06

### 修复：模拟位置（手动定位）重启后不自动生效

**背景**

- 用户反馈：开启「模拟位置」并选择「手动定位」，保存好坐标后重启 App，
  不会自动应用已保存的坐标 —— 界面一直显示「等待定位」，必须再手动点一次
  「应用坐标」才能定位、上报。

**原因**

- 启动时 `_loadPrefs` 把保存的 `myLat/myLng` **一律**当成「上一次的实时定位」，
  关掉上报闸（`_pendingSavedPos = true`、状态「已保存位置」）。对 GPS 模式这是
  对的 —— 防止定位还没开启就把旧坐标当「我在哪」发出去。
- 但「模拟位置」模式下保存的坐标**就是**用户显式选定的位置；而 GPS 的自动定位
  路径（构造器里延时 `startTracking`）又被 `useSimLocation` 挡掉，于是这个闸
  永远打不开 —— 坐标装回来了，却永远停在「等待定位」。

**改进**

- 载入坐标后，若 `useSimLocation` 为真，则**放行**：清掉「上次保存的位置」标记、
  状态置「模拟位置」，并同步过滤中心（`filterFollow` 时）——启动即恢复可上报。
- 顺带把模拟位置的**保活前台服务**也在启动时拉起（与 GPS 模式对称）：此前它只在
  「应用坐标」时才启动，重启后切后台连接会被冻结、信标定时器停摆。

---
---

## [2.0.35] - 2026-10-06 (English)

### Fix: simulated location (manual fix) not applied after restart

**Context**

- Users reported: with "simulated location" on and "manual fix" selected, after saving
  coordinates and restarting the app the saved coordinates were not applied automatically —
  the UI kept showing "waiting for location", and you had to tap "Apply coordinates" again to
  get a fix and report.

**Cause**

- At startup `_loadPrefs` treated the saved `myLat/myLng` **unconditionally** as "last round's
  live fix" and closed the reporting gate (`_pendingSavedPos = true`, status "saved position").
  For GPS mode that is correct — it prevents reporting a stale coordinate as "where I am"
  before location is even on.
- But in simulated mode the saved coordinates **are** the position the user explicitly chose;
  and the GPS auto-locate path (the delayed `startTracking` in the constructor) is skipped when
  `useSimLocation` is set — so the gate could never open: the coordinates were restored yet the
  UI stayed at "waiting for location".

**Changes**

- After loading the coordinates, if `useSimLocation` is true they are **accepted**: clear the
  "saved position" flag, set the status to "simulated location", and sync the filter center
  (when `filterFollow` is on) — so it is reportable again right at startup.
- Also start the simulated-mode **keep-alive foreground service** at boot (symmetric with GPS
  mode): previously it only started on "Apply coordinates", so after a restart the connection
  could be frozen in the background and the beacon timer stalled.

---
---

## [2.0.34] - 2026-10-03

### 修复：非整数缩放级别下地图发糊

**背景**

- 用户反馈「瓦片还是糊」。实测各图源返回的像素后发现，除了高德街道（wprd 主机
  + `scl=2`）给 512px，Carto / OSM / Esri / 腾讯 / 高德卫星**都只有 256px** ——
  图源本身不是主因。
- 真正的问题在选层级：地图用 `zoom.floor()` 取瓦片级，于是整档 `[z, z+1)` 都取
  z 级瓦片，越接近 `z+1` 源图被拉得越大（z=12.9 时 **1.93×**），再乘屏幕像素
  密度 2~3 倍，物理上放大 4~6 倍，必然糊。用户常在 11.5、12.4 这类非整数级看
  地图，正好落在这半档里。

**改进**

- 选层级改用 `zoom.round()`：放大封顶在 √2≈1.41×，后半档转为缩小（0.71~1×）。
  对**所有图源**生效，不只高德。
- 配合上一版的 2× 高清瓦片，缩放接近整数且用高德街道时进一步贴近物理 1:1。

---
---

## [2.0.34] - 2026-10-03 (English)

### Fix: blurry map at fractional zoom levels

**Context**

- Reported as "tiles are still blurry". Measuring the actual pixel size each source
  returns showed that apart from Gaode street (wprd host + `scl=2`, 512px), Carto / OSM /
  Esri / Tencent / Gaode satellite **only serve 256px** — the source was not the cause.
- The real issue was level selection: the map picked the tile level with `zoom.floor()`,
  so the whole `[z, z+1)` band used level-`z` tiles, stretching the source up to **1.93×**
  at z=12.9 and then 2–3× more by screen pixel density — a 4–6× physical upscale, hence
  blur. Users often view the map at fractional zooms like 11.5 or 12.4, right in that half.

**Changes**

- Level selection now uses `zoom.round()`: the upscale is capped at √2≈1.41×, and the
  upper half of the band downscales (0.71–1×). Applies to **all sources**, not just Gaode.
- Combined with the previous release's 2× tiles, near-integer zoom on Gaode street gets
  close to a physical 1:1 mapping.

## [2.0.33] - 2026-10-03

### 上报界面合并：一处开关，两处按钮

**背景**

- 用户反馈上报的开关「很乱」：地图状态栏、我的位置面板、沉浸页各写了一套
  「立即上报」，文案与行为慢慢长歪；「开通自动上报」又散落在设置页、面板里，
  同一个开关（`beaconEnabled`）在设置页叫「启用位置信标」、在别处叫别的名字。
- 地图状态栏的「立即上报」在没拿到本轮定位时按下去会被上报闸拦下，却仍弹
  「已发送」，是一条**假成功**提示。

**改进**

- 新增共用组件 `widgets.ReportActions`：**切换自动上报** + **立即上报** 两个
  按钮并排，地图状态栏、我的位置面板、沉浸页三处**同一份**。左侧胶囊显示当前
  模式（绿=自动 / 灰=单次），点一下切换；右侧「立即上报」任何模式下都立刻发一次。
- 设置页「启用位置信标」统一改名为「自动上报」，节标题同名为「自动上报」，
  并加一行说明指向主界面的一键入口 —— 从此只有一个名字、一个位置。
- 一键切换在打开自动上报时，若卡在射频信标，**顺手一并打开并如实提示**，
  杜绝「点了没反应」；有本轮定位时立刻补发一次。
- 「立即上报」统一为：没拿到本轮定位时**如实提示「等待定位」**，不再弹假的已发送。

---
---

## [2.0.33] - 2026-10-03 (English)

### Report UI consolidated: one switch, two buttons

**Context**

- Users reported the reporting controls are "messy": the map status bar, the My-position
  panel and the immersive page each had their own "report now", and the auto-report switch was
  scattered across settings and panels — the same `beaconEnabled` field was called
  "Enable beaconing" in settings and something else elsewhere.
- The map status bar's "report now" still showed a "sent" toast when pressed with no fresh
  fix, even though the send gate blocked it — a **false success**.

**Changes**

- New shared widget `widgets.ReportActions`: a **toggle auto-report** button and a
  **report now** button side by side, used by all three surfaces (map status bar, My-position
  panel, immersive page). The left pill shows the current mode (green = auto, grey = single);
  tap it to switch. The right button sends one report immediately in either mode.
- Settings' "Enable beaconing" renamed to "Auto-report", section title likewise, plus a hint
  pointing at the main-screen control — one name, one place.
- Toggling auto-report on now also enables the RF beacon if that was the blocker, and says so;
  it sends one report right away when a fresh fix exists.
- "Report now" now honestly shows "waiting for fix" instead of a false "sent" toast.

## [2.0.32] - 2026-10-03

### 改进：数据维护页重排 + 恢复出厂

**背景**

- 「清理过时台账」原本把**保留天数**放在「连接设置 → 存储上限」里，而清理按钮在
  「数据维护」页 —— 参数和它控制的功能分在两页，用户很难找到，也不理解它俩的关系。
- 手动清理**复用**了自动清理的「保留天数」，于是「点一下会清掉多少」取决于另一个
  设置，用户反馈「很混乱」。
- 想「从头再来」时，只有「清空全部数据」，它**保留呼号与所有设置**，无法真正重置。

**改进**

- **保留天数移入「数据维护」页**，与清理按钮同页、同一张卡，改成下拉选择
  （关闭 / 3 / 7 / 14 / 30 / 60 / 90 / 180 / 365 天）；「连接设置」页不再有这一项。
- 手动清理新增**独立的天数选择器**（默认「请先选择天数」，不落盘），与自动清理的
  保留天数**互不影响**；按钮上按所选天数预览「将清理 N 个」。
- 新增**「清除所有数据并重新初始化」（恢复出厂）**：清除台站、消息、日志、轨迹等
  全部数据，**并连呼号、服务器、信标、界面等全部设置一起清除**，同时复位主题、
  成就、翻译等本地状态与各类缓存文件，随后**重新运行首次引导（OOBE）**。
  与「清空全部数据」并列展示，并在两者文案里讲明差别。

**测试**

- 新增 `tool/sim_factory_reset.py`：1:1 描述清理判据，断言「保留天数已在数据维护页、
  手动清理用独立天数且不再复用自动保留天数、恢复出厂清空偏好/复位单例/重跑 OOBE」，
  接进 CI。

---
---

## [2.0.32] - 2026-10-03 (English)

### Improvement: data-maintenance page rework + factory reset

**Context**

- "Clean up stale stations" kept its **retention days** in *Connection → Storage limits*,
  while the prune button lives on the *Data maintenance* page — the parameter and the feature
  it controls were on two different pages, so users could not find it.
- Manual pruning **reused** the auto-prune retention days, so "how much does one tap remove?"
  depended on another setting. Reported as "messy".
- To truly start over there was only "Clear all data", which **keeps the callsign and all
  settings** — not a real reset.

**Changes**

- **Retention days moved to the Data maintenance page**, on the same card as the prune button,
  now a dropdown (off / 3 / 7 / 14 / 30 / 60 / 90 / 180 / 365 days); the Connection page no
  longer has this field.
- Manual pruning gets its **own day selector** (defaults to "choose a number of days first",
  not persisted), **independent** of the auto-prune retention; the button previews
  "will prune N" for the chosen days.
- New **"Erase all data and start over" (factory reset)**: clears all data (stations, messages,
  logs, tracks) **and all settings including callsign, server, beacon and UI**, resets local
  state (themes, achievements, translations) and cache files, then **re-runs the first-run
  wizard (OOBE)**. Shown next to "Clear all data", with copy that spells out the difference.

**Tests**

- New `tool/sim_factory_reset.py`: a 1:1 description of the pruning rule, asserting that
  retention now lives on the data-maintenance page, manual pruning uses its own days (no longer
  reusing the auto retention), and factory reset clears prefs / resets singletons / re-runs OOBE.
  Wired into CI.

---
---

## [2.0.31] - 2026-10-03

### 修复：自定义状态「有时还显示 CONNECT」（状态帧自愈）

**问题**

- 独立状态报文是**一对**：先发内置身份帧 `>APRSlocus CONNECT vX.Y.Z 平台`，紧接着补一帧
  用户自定义状态。两帧写的是 aprs.fi 上**同一个「台站状态」栏**，谁后到谁覆盖。
- 补发那一帧是「发射即忘」：socket 抖动 / 半开时 `write` 可能失败而被静默吞掉，于是
  aprs.fi 就**停在 CONNECT 文本上**。更糟的是每轮保活又先发一帧 CONNECT，等于每 30 秒
  把错误文本再续一次 —— 用户看到的现象就是「明明填了状态，有时还显示 CONNECT」。

**修复**

- 连接器的 `send` 现在**回传成败**（写异常时返回 `false`，并主动收掉已半开的连接让上层重连）。
- 保活记住「上次自定义状态帧没写进去」，**下一拍无视发报门槛立刻补发自定义帧本身**
  （不重复发 CONNECT），直到写成功为止；自定义文本被清空时清除标记、不发（不空转）。
- 连接成功那条路径同样记录失败标记，交给保活自愈。

**测试**

- 新增 `tool/sim_status_selfheal.py`：1:1 移植保活里与自愈相关的分支 + 回归断言
  （`--check`），断言「丢帧后下一拍补的是自定义帧且不再发 CONNECT、连败重试到成功、
  空文本清标记、链路正常不误报」，接进 CI。

---
---

## [2.0.31] - 2026-10-03 (English)

### Fix: custom status "sometimes shows CONNECT" (status-frame self-heal)

**Problem**

- An independent status report is a **pair**: the built-in identity frame
  `>APRSlocus CONNECT vX.Y.Z <platform>`, immediately followed by the user's custom status.
  Both write the **same "station status" field** on aprs.fi — last one wins.
- The compensating frame was fire-and-forget: a socket hiccup / half-open link could make the
  `write` fail silently, leaving aprs.fi **stuck on the CONNECT text**. Worse, every keep-alive
  sends a CONNECT frame first, re-writing the wrong text about every 30 s — exactly the user's
  "I set a status, yet it sometimes still shows CONNECT".

**Fix**

- The connector's `send` now **reports success** (returns `false` on write failure and tears down a
  half-open link so the upper layer can reconnect).
- Keep-alive remembers "the last custom status frame did not make it" and, on the **next tick,
  ignores the send gate and re-sends the custom frame itself** (no extra CONNECT) until it writes
  successfully; if the custom text was cleared, the flag is dropped and nothing is sent (no busy loop).
- The connect-success path records the same failure flag, handing it to keep-alive self-heal.

**Tests**

- Added `tool/sim_status_selfheal.py`: a 1:1 port of the keep-alive self-heal branch plus regression
  assertions (`--check`) covering "the tick after a loss re-sends the custom frame and no CONNECT,
  retries until success, clears on empty text, never false-positives on a healthy link", wired into CI.

---

## [2.0.30] - 2026-10-03

### 数据维护：按天数清理过时的台站数据（issue #33）

**新增**

- **台站保留天数**（设置 → 连接 → 存储上限）：超过这个天数**没再听到**的台站，会在启动时
  自动清理一次，避免历史台站无限堆积。默认 `0` = 关闭自动清理。
- **「清理过时台站」入口**（设置 → 数据维护）：手动按天数清一次，并**先显示将清理多少个**，
  确认后才执行；保留天数为 0 时提示可手动清理或先去设置天数。

**取什么、留什么**

- **只清普通台站**；**收藏 / 手动添加 / 你自己的台站永不被清理** —— 用户明确标记过的目标
  不该因为「这几天没听到」就被自动删掉（与「台站数量上限」是同一套保留规则）。
- 恰好卡在阈值上的台站**保留**（判据是「严格早于」才清）。
- 「台站数据」在这里指的就是台站条目本身及其轨迹 / 遥测记忆（收包列表只在内存、重启即空、
  不进磁盘）；清理**不可恢复**，所以只在用户显式触发或已开启的自动清理时发生，绝不静默全清。
- 保留天数纳入备份，换机后不会静默变回「关闭」。

**测试**

- 新增 `tool/sim_prune.py`：1:1 移植清理判据的算法级仿真 + 回归断言（`--check`），
  校验 Dart 判据与仿真一致，并断言「收藏/手动/自己永不被清、恰好卡阈值保留、
  保留天数 0 时不清、只清更旧的普通台站」，接进 CI。

## [2.0.30] - 2026-10-03 (English)

### Data maintenance: prune stale stations by age (issue #33)

**Added**

- **Station retention (days)** (Settings → Connection → Storage limits): stations **not heard from**
  for longer than this are pruned automatically at startup, so old stations do not pile up forever.
  Default `0` = auto-prune off.
- **"Prune stale stations"** (Settings → Data maintenance): prune manually by age, showing **how many
  will be removed** first and confirming before acting; when retention is 0 it suggests pruning
  manually or setting a number of days first.

**What is kept**

- **Only ordinary stations are pruned**; **favorites, manual contacts and your own station are never
  pruned** — targets you explicitly marked should not be deleted just because they have not been
  heard from for a few days (the same keep-rule as the station count limit).
- A station exactly at the threshold is **kept** (the rule prunes only strictly older entries).
- "Station data" here means the station entries themselves plus their track / telemetry memory
  (the RX packet list is memory-only, empty after a restart, never written to disk). Pruning is
  **irreversible**, so it only happens when you trigger it or when auto-prune is enabled — never a
  silent full wipe.
- The retention setting is included in backups, so it does not silently revert to "off" on a new device.

**Tests**

- Added `tool/sim_prune.py`: an algorithm-level simulation of the prune rule with regression
  assertions (`--check`) that verify the Dart rule matches the simulation and assert
  "favorites/manual/self are never pruned, at-threshold is kept, retention 0 prunes nothing,
  only strictly older ordinary stations are removed", wired into CI.

---

## [2.0.29] - 2026-10-03

### 修好生命守护「放手机就触发」的误报（issue #32 后续）

**修复**

- **稍微使劲把手机放在桌上就会触发碰撞提醒**：旧判据是「一个冲击尖峰 + 之后 12 秒不动」，
  而**放手机**恰好同时满足这两条 —— 一个 3~8g 的尖峰，机器接着就一动不动。阈值调高也救不了
  （放手机的尖峰本来就可能高过任何还算合理的撞击阈值），这是判据本身的问题，不是数值问题。
  现在把两种事件的要求**分开**：
  - **摔倒**：先有一段**自由落体**（失重，总加速度接近 0）再落地冲击 —— 放手机绝不会失重，
    所以这条不误伤；
  - **碰撞**：没有失重可依据，就要求那次冲击**明显更狠**（约为灵敏度阈值的两倍）—— 真实车祸
    的峰值动辄 20g 以上，翻倍照样抓得到，而轻放手机的 3~8g 被挡掉。
  两类都仍然要求「冲击之后约 12 秒没有明显运动」。
- **修一个自由落体判据的 bug**：此前判「失重」用的是**去掉重力**的线性加速度，而它在静止时
  恒为 0 —— 于是「放着不动」被当成了「一直在自由落体」，每次冲击都被判成「摔倒」，失重闸门
  也一直开着。现在判失重改用**含重力的总加速度**（正常静止≈1g，只有真失重才趋近 0）。
- 失重后的观察窗口从 4 秒收窄到 2 秒（让「摔倒」的判定更贴合真实的落地时序）。

**说明**

- 这是**启发式的收紧**，不是变得更灵敏：代价仍是**轻微碰撞（人还能动）不会提醒** ——
  这个功能的定位是「人已经动不了了」，不是「发生过撞击」。判断依据与取舍在设置页的
  说明卡里如实写明了（含「为什么放手机不再触发」）。

---

## [2.0.29] - 2026-10-03 (English)

### Fix the life-guard false alarm that fired when setting the phone down

**Fixed**

- **Setting the phone down a bit firmly triggered a crash alert**: the old rule was "an impact
  spike + then 12 s of stillness", and **setting the phone down** satisfies both at once — a 3–8 g
  spike, after which the device is perfectly still. Raising the threshold cannot fix this (a
  set-down spike can exceed any still-reasonable crash threshold); it is a flaw in the rule itself,
  not in a number. The two events now have **separate** requirements:
  - **Fall**: a **free fall** first (weightlessness — total acceleration near 0) followed by the
    landing impact — setting the phone down never goes weightless, so this does not false-alarm;
  - **Crash**: with no weightlessness to rely on, the impact must be **much harder** (about twice
    the sensitivity threshold) — a real vehicle crash peaks at 20 g or more, so it still triggers,
    while a 3–8 g set-down is rejected.
  Both still require "no clear movement for about 12 s after the impact".
- **Fixed a free-fall detection bug**: weightlessness used to be judged from the **gravity-removed**
  linear acceleration, which is always 0 at rest — so "sitting still" was mistaken for "in free
  fall", every impact was labelled a fall, and the weightlessness gate stayed open. It is now judged
  from the **gravity-included total acceleration** (~1 g at rest; only true weightlessness tends to 0).
- The post-weightlessness watch window was narrowed from 4 s to 2 s (so "fall" tracks the real
  landing timing more closely).

**Note**

- This is a heuristic **tightening**, not added sensitivity: the cost remains that **a light
  collision (person still moving) does not alert** — the feature targets "the person can no longer
  move", not "an impact happened". The criteria and trade-offs are stated honestly on the settings
  page's explainer card (including "why setting the phone down no longer triggers").

---

## [2.0.28] - 2026-10-03

### 强化生命守护：告警强提醒 + 检测算法优化（issue #32）

**新增**

- **生命守护「强提醒」**：碰撞 / 摔倒、心率异常触发时，除了应用内弹窗，还会发一条
  **高优先级系统通知**（响铃 + 震动 + 锁屏/抬头横幅）。此前告警只会挂到那条
  `IMPORTANCE_LOW` 的常驻通知上 —— 系统不为它震动、也不弹横幅，手机放在兜里
  （摔倒、开车时最常见的状态）根本察觉不到，等于「提醒不发声」。强提醒走**单独**的
  高优先级通道，与常驻通知分开；Android 需要 `VIBRATE` 权限（已加）。设置页「开启条件」
  里写明了这一点，并提示用户确认通知权限、不要把该渠道设成免打扰。
- **碰撞 / 摔倒检测灵敏度三档**：设置 → 生命守护新增「灵敏 / 标准 / 抗颠簸」。
  原来阈值写死，适配不了不同携带方式 —— 手机放裤兜里骑车，正常颠簸就能越过阈值；
  固定在车把上又一路误报。灵敏度只影响**检测**（哪个撞击算数），不影响告警动作；
  随备份一起走。
- **iOS 补齐**：此前 iOS 侧没有任何通知实现，App 在后台时告警只能靠 Android。
  现在补充本地通知（响铃 / 震动 / 横幅），并在 `MotionPlugin.swift` 里补齐与 Android
  一致的碰撞/摔倒检测与灵敏度接口。

**优化**

- **碰撞 / 摔倒检测算法**：在原有「冲击 + 随后约 12 秒静止」之外，再看冲击前有没有
  **自由落体**（加速度模 ≤ 0.35 g 持续 ≥ 80 毫秒）—— 摔倒几乎总是先自由落体再落地冲击，
  车祸撞击则没有那一段。据此把告警区分为**摔倒**与**碰撞**，标题、图标与说明文字随之变化
  （对摔倒的人说「疑似碰撞」是不准确的）。两类告警的**处理方式完全一样**，这只是把判断
  说得更准。仍然是启发式，弹窗里照旧写明「不是工程级检测」。

---

## [2.0.28] - 2026-10-03 (English)

### Stronger life guard: loud alarms and a better detection algorithm (issue #32)

**New**

- **Life-guard "strong reminder"**: when a crash/fall or an abnormal heart rate fires, besides
  the in-app dialog the app now posts a **high-priority system notification** (sound + vibration
  + lock-screen/heads-up banner). Previously alarms only went to the `IMPORTANCE_LOW` persistent
  notification — the system neither vibrates nor shows a banner for it, so with the phone in a
  pocket (the usual state during a fall or while driving) it was simply not noticed: a reminder
  that makes no sound. The strong reminder uses its **own** high-priority channel, separate from
  the persistent one; Android needs the `VIBRATE` permission (added). The "conditions" section of
  the settings page spells this out and tells the user to allow notifications and keep the channel
  out of Do Not Disturb.
- **Three sensitivity levels for crash/fall detection**: Settings → Life Guard now offers
  Sensitive / Standard / Firm. The threshold used to be hard-coded, which cannot fit every way of
  carrying the phone — in a cycling pocket an ordinary bump crosses it, while a bar-mounted phone
  then false-alarms the whole ride. Sensitivity only affects **detection** (which impact counts),
  not what the alarm does; it travels with backups.
- **iOS parity**: the iOS side previously had **no** notification implementation, so in the
  background alarms relied on Android alone. It now posts local notifications (sound / vibration /
  banner) and `MotionPlugin.swift` gained the same crash/fall detection and sensitivity channel as
  Android.

**Improved**

- **Crash/fall detection algorithm**: on top of the existing "impact + then ~12 s of stillness",
  it now also looks for a **free fall** just before the impact (acceleration magnitude ≤ 0.35 g for
  ≥ 80 ms) — a fall almost always starts with a free fall before the landing impact, whereas a
  vehicle crash does not. Alarms are therefore split into **fall** and **crash**, changing the
  title, icon and explanatory text (telling someone who fell that it was "a suspected crash" is
  inaccurate). Both kinds are **handled exactly the same**; this only makes the wording more
  accurate. It is still a heuristic, and the dialog still says so ("not engineering-grade
  detection").

---

## [2.0.27] - 2026-10-05

### 连接成功后补发自定义状态包（issue #31）

**修复**

- **连接成功时用户自定义状态包被内置身份帧顶掉**（issue #31）：连上 APRS-IS 时会先发一帧
  身份状态帧（`>APRSlocus CONNECT vX.Y.Z`，用于宣告在线 / 客户端标识），它会把 aprs.fi 上
  「台站状态」那一栏改成内置文本。此前只有 15 秒保活帧会紧随其后补一帧自定义状态
  （issue #18 的修复），而连接成功这条路径**漏了**，于是每次重连都会把用户设的状态顶掉一次。
  现在两处都补发，且共用同一个组帧方法，避免再次漂移。

---

## [2.0.27] - 2026-10-05 (English)

### Re-send the custom status packet after connecting (issue #31)

**Fixed**

- **The user's custom status packet was overwritten by the built-in identity frame on connect** (issue #31): when the app connects to APRS-IS it first sends an identity status frame (`>APRSlocus CONNECT vX.Y.Z`, to announce presence and the client id), which rewrites the "station status" field on aprs.fi with the built-in text. Only the 15-second keep-alive frame used to append a compensating custom-status frame (the issue #18 fix); the connect-success path **missed it**, so every reconnect wiped the user's status once. Both paths now re-send it, sharing a single frame builder so they cannot drift apart again.

---

## [2.0.26] - 2026-10-04

### 我的位置标记显示方位角「小角角」+ 修地图页「每 Ns」显示旧值

**新增**

- **地图「我的位置」标记显示方位角**：圆环上多出一个朝航向的三角箭头
  （蓝底白边，与圆点同一套视觉语言），一眼就能看出自己朝哪边走。
  纯网络定位 / 静止未取得航向时不画，不拿猜的方向误导。

**修复**

- **左下角「我的位置」面板显示的上报间隔与倒计时不一致**：面板那行「自动上报中 ·
  每 Ns」读的是**固定间隔**字段，而右边的倒计时读的是**当前生效间隔**。纯网络模式下
  两者不同（生效值 = 网络间隔，默认 300 秒），于是间隔卡在 GPS 模式留下的旧值不动。
  现在两处都改用生效间隔。

---

## [2.0.26] - 2026-10-04 (English)

### A heading "corner" on the my-location marker + fix for a stale interval shown on the map

**New**

- **The map's my-location marker now shows heading**: a triangular arrow
  (blue fill, white outline, matching the dot's visual language) points along
  your course so you can tell at a glance which way you are facing. It is not
  drawn for network-only fixes or when no course is known, rather than guessing a direction.

**Fixed**

- **The interval shown in the bottom-left my-location panel disagreed with the
  countdown next to it**: the panel's "auto-reporting · every Ns" line read the
  *fixed* interval field while the countdown read the *effective* one. In network-only
  mode the two differ (effective = the network interval, 300 s by default), so the
  label sat on a stale value left over from GPS mode. Both now use the effective interval.

---

## [2.0.25] - 2026-10-04

### 群发 / 邀请前各加一次确认 + 修复升级后步数归零

**新增**

- **群发前提示一次确认**：无论从消息页选中群聊发送，还是从群跟踪页的快捷聊天面板
  发给整个群，发送前都会弹一次「确认发送到 <群呼号>？」。群发是一键发给全体成员，
  发出去收不回来，值得先问一句。
- **邀请前提示一次确认**：单成员邀请（手动输入呼号或点成员旁的对勾）与建群时的
  批量邀请，都会先弹一次确认（建群那句会写明「将邀请 N 位成员」）。

**修复**

- **升级 / 更改文件重装后「今日步数」归零**（issue #22-2）：今日步数此前只存在内存里、
  从不落盘，任何一次冷启动、覆盖安装或改文件重编译都会先回到 0，若一直没等到传感器
  读数就永远停在 0。现在**每次步数变化即落盘**，启动时把今日步数接回来；跨天照常按
  日期归零，同一天内设备重启则把重启前已累计的部分接续上，不再凭空少一截。

---

## [2.0.25] - 2026-10-04 (English)

### A confirmation before mass-send / invite + fix for steps resetting on upgrade

**New**

- **Confirm once before a group mass-send**: whether you send from the messages page with a
  group selected, or from the tracker's quick-chat panel to the whole group, a single
  "Send to <group call>?" prompt appears first. A mass-send goes out to every member at once
  and cannot be recalled, so it is worth one confirmation.
- **Confirm once before inviting**: single-member invites (typing a call or tapping the check
  next to a member) and the batch invites fired when creating a group both ask once first
  (the create-group prompt states how many members will be invited).

**Fixed**

- **"Steps today" resetting to zero after an upgrade / reinstall** (issue #22-2): the count
  only ever lived in memory and was never written to disk, so any cold start, in-place upgrade
  or rebuild began at 0 and stayed there until a sensor reading arrived. The count is now
  **written on every change**, restored on launch; it still resets across a date change, and a
  same-day device reboot resumes the pre-reboot accumulation instead of losing it.

---

## [2.0.24] - 2026-10-04

### 荣誉庆祝改为「本地无记录即全部展示」+ 开发者选项可清除已阅读荣誉

**修复**

- **荣誉庆祝动画只有"被新授予"才弹，自己本来已有的荣誉从来不弹**：此前判定按
  「新用户 / 老用户升级 / 全新安装」三种情形分别"建基线"，还会等在线名单，结果
  只有刚好在运行中途被追加的称号才弹得出来。现在去掉了新老区分：判定就是一次
  差集 `当前拥有 − 已阅读`。**本地没有记录**（全新安装、老版本升级、或记录被清除）
  ⇒ 已阅读视为空集 ⇒ **当前已拥有的全部荣誉都会依次弹一遍**；只要用户看过一次，
  记录即落盘，之后启动不再重复（除该账号新获荣誉）。想重新预览，见下面的开发者项。
- **步数排行榜点「我」那一行，弹出的黑色提示条里一个字都看不清**：提示文字用了
  `ts(12)`，其默认取色是深色 `C.ink`，却压在同样是深色的 SnackBar 底上 —— 深字
  叠深底，整条就是"黑乎乎一片"。改为显式白字（`settings_pages` 里同类的一处一并修）。

**新增**

- **开发者选项新增「清除已阅读荣誉」**（设置 → 实验室与开发者工具）：清掉本机
  「已阅读」记录，下次判定会把当前已拥有的荣誉重新展示一遍，方便预览与自测。

---

## [2.0.24] - 2026-10-04 (English)

### Honor celebration now shows everything when there is no local record + a developer option to clear read honors

**Fixed**

- **The honor-celebration animation only fired for freshly granted honors, never for
  honors you already had**: the check used to build a "baseline" differently for new
  users, upgraded users, and fresh installs, and also waited for the online list - so only
  a title granted while the app happened to be running could ever show. The new/old-user
  distinction is gone: the check is now a single set difference `owned - read`.
  **With no local record** (fresh install, an upgrade from an older version, or a cleared
  record) "read" is treated as empty, so **every honor you currently own is shown in turn**;
  once you have seen them, the record is written and later launches stay quiet (unless the
  account is granted a new honor). See the developer item below to replay it.
- **Tapping your own row in the steps leaderboard showed a black-on-black toast**: the
  notice text used `ts(12)`, whose default color is the dark `C.ink`, on top of an equally
  dark SnackBar background - dark on dark, i.e. the "all black" you saw. It is now explicit
  white text (and one more instance of the same bug in `settings_pages` is fixed too).

**New**

- **Developer option "Clear read honors"** (Settings → Lab & developer tools): wipes the
  local "read" record so the next check replays every honor you currently own - handy for
  previewing and for self-testing.

---

## [2.0.23] - 2026-10-04

### 新增「始终显示地图标签」+ 修复拦截页长按解封

**新增**

- **显示设置新增「始终显示地图标签」**：打开后，无论台站多密、缩得多小，地图上都会
  显示每个台站的呼号标签（栅格与矢量两套地图都生效）。默认关，沿用原取舍（台站
  ≤ 60 个，或缩放到 13 级以上才显示）—— 打开会明显变密，标签也可能互相重叠，且更
  费渲染。该偏好会随备份一起走。

**修复**

- **拦截页「长按解封」按不出来**：远程限制名单里**软封**的隐藏解封入口（长按本机安装
  标识）此前被两处手势抢走 —— 标识用的是 `SelectableText`，长按会弹出系统选区工具栏；
  旁边的复制图标又因 `tooltip` 同样在长按时弹提示。于是长按永远不是「解封」，用户看到
  的就是「变成复制/选择工具栏」。现在标识行是**单一手势区**：点一下 = 复制、长按 = 解封
  （软封有效；硬封仍按设计**静默无反应**）。
- **配套**：手册「设置参考」页已重新生成，补上新开关并同步此前滞后的若干设置项。

## [2.0.23] - 2026-10-04 (English)

### New "always show map labels" + intercept-page long-press fix

**New**

- **Display settings: "Always show map labels"**: when on, every station's callsign label is
  drawn on the map regardless of station count or zoom (both the raster and vector maps). Off
  by default, keeping the original trade-off (labels only when ≤ 60 stations or zoom ≥ 13) -
  turning it on gets crowded, labels may overlap, and it costs more to render. The preference
  travels with backups.

**Fixed**

- **The intercept page's "unblock on long-press" never fired**: the soft-ban hidden unblock
  (long-press the install ID) was swallowed by two other gestures on the same row - the ID used
  `SelectableText`, so a long-press raised the system selection toolbar, and the copy icon's
  `tooltip` also triggers on long-press. The long-press was therefore never the unblock. The ID
  row is now a **single gesture area**: tap = copy, long-press = unblock (works for soft bans;
  hard bans stay silent by design).
- **Also**: the manual's "Settings reference" page was regenerated to include the new switch
  and to sync several previously missing settings.

## [2.0.22] - 2026-10-04

### 修复「老用户看不到荣誉庆祝」+ 首次运行不再预填连接参数

**修复**

- **老用户升级后看不到「恭喜获得」动画**：上一版加入了新荣誉庆祝，但**已见过荣誉**的
  快照只有在你关闭过动画之后才会记录 —— 老版本没有这个功能，因此升级后磁盘上只有
  荣誉表、没有「已见」记录。旧逻辑把这种情况一律当成全新安装，去「等第一份在线名单」
  再建基线，而那份名单**已经包含刚授予的称号**，于是新荣誉被算进了基线、**永远不弹**。
  现在会按「本地是否已有荣誉表」区分：老用户升级时立刻用本地缓存建立基线，本窗口内
  到达的在线新授予即可正常弹出；全新安装仍等在线名单，不会把本来就有荣誉狂弹一遍；
- **一次授予多枚荣誉只弹一枚**：旧逻辑只把展示顺序最靠前的那一枚作为主角，其余在
  「标记已见」时被一并吞掉。现在按顺序**逐枚弹出**，关闭一枚自动补下一枚。

**变更**

- **首次运行的设置向导不再预填连接参数**：服务器、端口与 Passcode 一律留空（仅以灰色
  提示常值），不再默认填好 `rotate.aprs2.net` / `14580` / `-1` —— 软件不预置、也不推荐
  任何服务器地址。重新运行向导时仍会回填你保存过的值，现有配置不会丢。

## [2.0.22] - 2026-10-04 (English)

### Fix: existing users never saw the honor celebration + no prefilled connection

**Fixed**

- **Existing users never saw the "Congratulations" animation**: the previous release added
  the new-honor celebration, but the *seen* snapshot is only written after you dismiss the
  animation - and older versions had no such feature, so after upgrading the device held a
  roster but no seen-record. The old logic treated that as a fresh install and waited for the
  first online roster to build the baseline - but that roster **already contained the newly
  granted honor**, so it was folded into the baseline and **never celebrated**. It now tells
  existing users from fresh installs by whether a local roster is stored: on upgrade the
  baseline is built immediately from the local cache, so a genuinely new online grant in the
  same session still pops; a fresh install still waits for the online roster and never replays
  honors you already had;
- **Several honors granted at once only celebrated one**: the old logic picked just the
  front-most honor and swallowed the rest when marking them seen. It now queues **every** new
  honor and shows them one after another.

**Changed**

- **The first-run wizard no longer prefills connection fields**: server, port and Passcode are
  left empty (common values only appear as grey hints) instead of defaulting to
  `rotate.aprs2.net` / `14580` / `-1` - the app presets and recommends no server. Re-running
  the wizard still restores your saved values, so nothing is lost.

## [2.0.21] - 2026-10-04

### 新获荣誉时弹「恭喜获得」庆祝动画

**新增**

- **获得新荣誉时弹出庆祝动画**：打开软件后，若检测到你的账号**被新授予**荣誉（成员称号或
  FIRST FIX），会弹出一屏「恭喜获得」：半透明遮罩上金箔粒子四散，中央白底卡片里徽章带
  光环 / 射线浮现，随后荣誉名、描述与主按钮依次淡入。造型沿用全 App 的浅色卡片语言，
  徽章配色与荣誉墙一致；点按任意处或按钮即可关闭，**同一枚荣誉只弹一次**；
- 判定只在**在线名单**到达后进行：全新安装不会把「本来就有」的荣誉误当成新授予弹一遍；
  老用户此后获得的新授予同样会弹。已见记录随备份一起保存。

## [2.0.21] - 2026-10-04 (English)

### A "Congratulations" celebration when you earn a new honor

**Added**

- **A celebration animation for a newly granted honor**: after the app starts, if your account
  has been **newly granted** an honor (a member title or FIRST FIX), a "Congratulations" screen
  pops up: gold-foil particles scatter over a dimmed backdrop while a badge emerges with rings
  and rays inside a white card, then the honor name, description and the primary button fade in.
  It follows the app's light card language, and the badge color matches the honor wall. Tap
  anywhere or the button to dismiss; **each honor is celebrated only once**;
- Detection waits for the **online roster**: a fresh install never replays honors you already
  had as if they were new, while a genuinely new grant to an existing user still shows. The
  seen record is stored alongside backups.

## [2.0.20] - 2026-10-03

### 修复地图手势与矢量热力图 + 热力图档位

**修复**

- **手指正好落在台站上时，地图无法缩放/拖动**：台站标记的手势用了 `HitTestBehavior.opaque`，
  会把**它身后**的地图手势挡掉，而地图的手势处理正在标记层之后。改成 `translucent`：标记与
  地图都收到这个指针，由手势竞技场裁决（点 = 选中台站，拖动/捏合 = 地图）。栅格与矢量两套
  地图都改了；
- **矢量地图的热力图完全失效**：`_showHeatmap` 的第一行就是 `!_usePluginMap` —— 矢量地图被
  直接排除在外。现在矢量地图也画热力图（用 flutter_map 自己的相机投影，尺寸与平移和瓦片一致），
  并去掉了那行排除；
- **「从收藏台站开始」新建会话会黑屏**：这个入口会**先关掉**「新建会话」对话框、再弹收藏面板，
  而选完人以后又走了一遍"关对话框" —— 这一次没有对话框可关，`Navigator.pop` 弹掉的是**整个
  消息页**，于是黑屏。现在选人与手打走同一条开会话的路，只有对话框还开着时才关它；
- **手动选点（模拟位置）没有系统通知**：手动设坐标那条路会先停掉前台服务，却没再把「保活」
  起回来 —— 而模拟位置模式正是靠这个前台服务在后台撑着 APRS-IS 连接、信标定时器，常驻通知
  也来自它。现在停定位后会把保活起回来（幂等，不会来回重启服务）。

**新增**

- **热力图档位（设置 → 显示 → 地图）**：弱 / 中 / 强，调整热力光斑的大小与浓度，栅格与矢量
  两套地图共用同一个值（开关仍在地图工具栏上）；
- **台站详情：PHG 重新加回**（功率 / 天线高度 / 增益 / 方向）。这次放成**独立一行**，不再硬塞
  进三列指标、也不在列表里孤立地报一个功率 —— 报文里带了 `PHG` 才出现。

## [2.0.20] - 2026-10-03 (English)

### Map gestures & vector heatmap fixes + heatmap level

**Fixed**

- **The map can't be zoomed/panned when a finger lands on a station**: the station marker used
  `HitTestBehavior.opaque`, which swallowed the map's gestures *behind* it - and the map's
  gesture handling sits after the marker layer. Switched to `translucent`: both the marker and
  the map receive the pointer and the gesture arena decides (tap = select station, drag/pinch =
  map). Applied to both the raster and the vector map;
- **The heatmap never worked on the vector map**: the first line of `_showHeatmap` was
  `!_usePluginMap`, excluding the vector map outright. The vector map now draws the heatmap too
  (projected with flutter_map's own camera, so size and panning match the tiles), and that
  exclusion is gone;
- **"Start from a favourite station" opened a black screen**: that entry closes the New
  conversation dialog before opening the favourites sheet, and the shared "start conversation"
  path then closed a dialog again - but none was left, so `Navigator.pop` removed the **whole
  messages page**. Picking a favourite now takes the same path as typing a callsign, closing the
  dialog only when one is actually open;
- **No system notification when the simulated location is set by picking a point**: setting the
  position manually stopped the foreground service but never restarted keep-alive - and that
  service is what holds the APRS-IS connection, the beacon timer and the persistent notification
  alive in the background. It is now restarted after stopping location (idempotent, no service
  churn).

**Added**

- **Heatmap level (Settings -> Display -> Map)**: Light / Medium / Strong, scaling the heat
  blobs' size and density; shared by both the raster and the vector map (the on/off toggle
  stays in the map toolbar);
- **Station detail: PHG is back** (power / antenna height / gain / direction). This time it sits
  on its **own line** instead of being crammed into the three metrics or a lone power figure in
  the list - it only appears when the packet carries `PHG`.

## [2.0.19] - 2026-10-03

### 地图不再卡（三处根因）+ 收藏筛选与排行榜等一批改进

**性能**

- **台站多就卡（矢量地图）**：那套地图**完全没有视口裁剪** —— 把全世界台站都塞进
  `MarkerLayer`，而台站版本号**每个报文都 +1**，于是**每个报文都重建几千个 Marker**。
  现在只建视口内的（含约 20% 留白），并把相机中心纳入缓存判断（否则加了裁剪后拖动会僵住）；
- **两边地图的标记都没有 `key`**：Flutter 只能按列表位置复用元素 —— 列表一变（哪怕只多一个
  台站）后面全部重建。加上 `ValueKey(呼号)`，改成按**身份**复用；
- **呼号标签**：文字排版是每个标记最贵的一步。台站密（> 60）或缩得很小（zoom < 13）时不画，
  与"近了才显示呼号"一致；
- **瓦片地图拖动不丝滑**：拖动的每一帧都会触发重建，滚进来的新瓦片**在拖动过程中**就发起
  下载与解码，跟手指抢带宽和解码器。现在**手势期间压住加载**，只用已有瓦片顶着（矢量底图
  一直可见，看不出缺图），手停 120ms 后一次性补上；
- **数据包页**：每一行都在跑淡入动画，时长还是 `220 + i*15`（第 1000 行要 15 秒），
  `ListView` 每次重建/回收都会重播 —— 一屏行逐帧重绘。改成"每个元素只淡入一次"，
  交错时长按行号取模封顶。

**新增**

- **设置主页的连接状态面板点一下** → 弹出「链路方式」浮动面板：数据来源的快捷切换。
  面板里用的是**同一张** `DataSourceCard`，所以与「连接 → 设备」页永远不会说两套话；
- **「新建会话」下面加「从收藏台站开始」**：不想手打呼号时，直接从收藏里挑一个开会话
  （没有收藏时不留空按钮，直接给"怎么收藏"的引导）；
- **台站列表加「收藏」筛选**：与该页其它筛选条件并列生效；**在收藏视图下，每行右侧一颗
  星标，点一下即取消收藏**（就地管理，不用进详情、也不用找另一个入口）；
- **运动排行榜：自己排进列表**（原来只在榜单上面挂一张卡）。榜上每个数字都来自别人上报的
  `STEPS`，而自己的步数是本机计步传感器给的 —— 所以以前从来不在榜里。

**修复**

- **佳明 LiveTrack 链接断开时的卡顿/闪退风险**：轮询间隔 5 秒、取数超时 15/20 秒，而定时器
  **不等**上一轮结束 —— 链接一断，死链路上会同时挂三四个请求，越堆越多。现在上一轮没回来
  就跳过这一轮，抓取途中被停止也立刻返回；
- **盒子不再自称 TNC**：「盒子连接」页的按钮原来写「连接 TNC」、提示"先在蓝牙设置里配对
  TNC" —— 盒子不是 TNC，补了三条属于它自己的文案；
- **盒子链路模式文案**：`wifi (no BT)` → `wifi + APRS-IS`（与盒子自身定义一致）；
- **设置主页**：删掉过时的「电台设备 · 待开放」（那页早已做好：数据来源 / 网关 / 链路状态），
  页头副标题补全为「电台、定位、链路与数据」；
- **地图页去掉「在线 / 移动 / 静止 / 离线」图例**；
- **项目描述与三语 README 顺过一遍**：官网 meta / og / twitter / 首屏、解说页、README 三语、
  `pubspec`、关于页副标题，统一成"本机工具、不预置服务器地址"的口径；README 三语结构对齐
  （各 439 行 / 44 个标题），版本徽章也接进 `sync_version.py`（以后发版自动跟随）。

## [2.0.19] - 2026-10-03 (English)

### The map no longer stutters (three root causes) + favourites, leaderboard and more

**Performance**

- **Lag with many stations (vector map)**: that map had **no viewport culling at all** - every
  station in the world went into a `MarkerLayer`, and the station version bumps on **every
  packet**, so **every packet rebuilt thousands of Marker widgets**. Now only stations inside
  the viewport are built (with ~20% margin) and the camera centre participates in the cache
  check (otherwise panning would freeze the culled set);
- **Markers had no `key`**: Flutter could only reuse elements by list position, so any list
  change (even one new station) rebuilt everything after it. They now carry
  `ValueKey(callsign)` and are reused by **identity**;
- **Callsign labels**: text layout is the most expensive part of a marker. They are skipped
  when stations are dense (> 60) or zoomed out (zoom < 13);
- **Tiles were not smooth to drag**: every frame triggered a rebuild, and tiles scrolling into
  view started downloading and decoding **during the drag**, competing with your finger.
  Loading is now held back for the duration of the gesture (the vector backdrop stays visible,
  so nothing looks missing) and resumed 120 ms after you stop;
- **Packet page**: every row ran a fade-in whose duration was `220 + i*15` (row 1000 waited 15
  seconds) and which restarted on every rebuild/recycle. It now fades in **once per element**
  with a capped stagger.

**New**

- **Tap the connection banner on the settings home page** to open a floating "link method"
  panel for quickly switching data sources. It uses the **same** `DataSourceCard`, so it can
  never disagree with the Connection -> Device page;
- **"Start from a favourite station"** under New session: pick one of your favourites instead
  of typing a callsign (with guidance instead of an empty button when you have none);
- **A "Favourites" filter in the station list**, combinable with the other filters - and in
  that view each row gets a star on the right that **un-favourites in place**;
- **Activity leaderboard: you are now ranked in the list** (you used to be a card above it).
  Every number there comes from someone's `STEPS`, while your own steps come from the phone's
  step sensor - which is why you were never in it.

**Fixes**

- **Stutter/crash risk when the Garmin LiveTrack link drops**: the poll interval is 5 s while
  fetching times out at 15/20 s, and the timer did **not** wait for the previous round - so a
  dead link accumulated three or four in-flight requests. A round is now skipped while one is
  still running, and a stop mid-fetch returns immediately;
- **The box no longer calls itself a TNC**: the box page's button said "Connect TNC" and told
  you to pair a TNC; the box is not a TNC, and now has its own wording;
- **Box link-mode text**: `wifi (no BT)` -> `wifi + APRS-IS` (matching the box's own definition);
- **Settings home page**: the stale "Radio gear - coming soon" is gone (that page has long been
  done: sources / iGate / link status), and the subtitle now reads "Station, location, links
  and data";
- **The map legend (online / moving / stationary / offline) was removed**;
- **Project description and the three READMEs** were swept: site meta/og/twitter/hero, the
  guide page, all three READMEs, `pubspec` and the About subtitle now consistently describe a
  local tool that bundles no server address; the READMEs are structurally aligned (439 lines /
  44 headings each) and their version badge is now maintained by `sync_version.py`.

## [2.0.18] - 2026-10-02

### 新增：Icom 电台 Wi-Fi / 以太网直连（IC-705 / IC-9700 / IC-7610 / IC-905）

手机与电台处在**同一个局域网**里，就能直接收发 APRS 音频 —— 不用声卡，也不用 TNC：

- **支持机型**：IC-705、IC-9700、IC-7610、IC-905（Icom 的 LAN 遥控协议）；
- **不占用音频口**：PTT 与频率/模式控制走 CI-V、音频走网络，所以手机还能同时连着蓝牙
  耳机或手台，互不打架；
- **一级入口**：新增独立的「IC-705 电台」设备页，并在数据来源卡片里与 APRS-IS、TNC、
  音频、PKWDWPL 并列成为一条链路；
- **可靠性**：语音包重排与丢包策略、PTT 状态机、断线重连调度、会话计时策略各自独立实现，
  并带 **19 个新测试文件**；
- **安卓侧**：新增平台网络选择器（可指定走 Wi-Fi，不需要外部 AP 路由），不含第三方依赖。

使用前请在电台的 WLAN 设置里开启遥控并设置 Network User 与密码，手机与电台保持同一网段。

> 本功能由社区贡献者 **nimenhagg** 实现（PR #29）。合并前只调整了本地化生成文件的排版
> （把整份重新生成改成仓库惯用的外科式补键，`+36343/-25096` → `+10729/-130`），
> 功能代码未作改动。

## [2.0.18] - 2026-10-02 (English)

### New: direct Icom radio connection over Wi-Fi / Ethernet (IC-705, IC-9700, IC-7610, IC-905)

With your phone and radio on the **same LAN**, you can send and receive APRS audio directly -
no sound card and no TNC:

- **Supported models**: IC-705, IC-9700, IC-7610, IC-905 (Icom's LAN remote-control protocol);
- **No audio port used**: PTT and frequency/mode control go over CI-V while audio goes over the
  network, so the phone can stay paired to a Bluetooth headset or handheld at the same time;
- **First-class entry**: a dedicated "IC-705 radio" device page, and a data source that sits
  alongside APRS-IS, TNC, audio and PKWDWPL;
- **Reliability**: audio packet reordering and loss policy, a PTT state machine, a reconnect
  scheduler, and session timing policy each have their own implementation and tests -
  **19 new test files** in this release;
- **Android**: a platform network selector (you can pin the connection to Wi-Fi without an
  external AP route), with no third-party dependencies.

Before use, enable remote control in the radio's WLAN settings and set a Network User and
password; keep the phone and the radio on the same subnet.

> Contributed by **nimenhagg** (PR #29). Before merging, only the layout of the generated
> localisation files was corrected (whole-file regeneration replaced by the repository's
> surgical key insertion: `+36343/-25096` -> `+10729/-130`); the feature code is unchanged.

## [2.0.17] - 2026-10-02

### 用户协议 V1.2：不提供服务器地址与互联网服务 + 首次引导默认不连接

- **协议 V1.2**（三语，41 → 47 条）：新增 2.4 / 2.5（不提供、不运营、也不推荐任何 APRS
  服务器地址；不提供 APRS-IS、iGate、数据上传、中转或存储等互联网服务；**软件不预置任何
  服务器地址或端口，首次启动与默认配置下不连接任何 APRS-IS、iGate 或其他网络服务器**；
  与任何第三方服务器无隶属、代理或合作关系，自行配置者自担数据出境、个人信息处理、无线电
  管理等责任）、3.8（遵守《数据安全法》《个人信息保护法》，禁止非法追踪、骚扰、干扰）、
  4.8（勿发送国家秘密、商业秘密、个人隐私或敏感位置信息）、7.8（自行配置服务器、自行上传
  数据造成的损失不担责）；新增 5.4（启动时只请求"公告、远程配置名单、设备标识库、成员名单"这几样静态内容，只下载、不上传）；并删掉 5.1 与 4.2 里点名的第三方服务。
- **首次引导：不再预填公共服务器、也不再自动连接**。服务器留空 = 不连接任何服务器，软件只在
  本地工作；要联网由用户自行填写服务器与端口。原文案"可保持默认配置直接使用"一并改掉
  （那等于在推荐）。
- **移除 QQ 群入口**：应用内的 QQ 群横幅、「关于」页的 QQ 群链接、用户协议第十节里的 QQ 群
  联系方式，以及公告里"本群"的说法，全部去掉。

## [2.0.17] - 2026-10-02 (English)

### Terms V1.2: no server address, no Internet service + first run connects to nothing

- **Terms V1.2** (all three languages, 41 -> 47 clauses): adds 2.4 / 2.5 (we neither provide,
  operate, nor recommend any APRS server address, and provide no Internet service such as
  APRS-IS, iGate, upload, relay, or storage; **the software ships with no server address or
  port and, on first launch and under default settings, connects to no APRS-IS, iGate, or other
  network server**; we have no affiliation, agency, or cooperation with any third-party server,
  and users who configure one bear the responsibility for cross-border transfer, personal-data
  processing, and radio regulation), 3.8 (comply with data-protection and personal-information
  laws; no unlawful tracking, harassment, or interference), 4.8 (do not send state secrets,
  trade secrets, personal data, or sensitive location information), and 7.8 (no liability for
  losses caused by servers you configure or data you upload); and removes the server addresses
  named in clause 5.1.
- **First run: no pre-filled public server and no automatic connection.** An empty server field
  means no connection at all, with the app running locally only; to go online the user enters a
  server and port. The old wording "the default settings work as-is" is gone (it amounted to a
  recommendation).
- **QQ group removed**: the in-app QQ banner, the QQ link on the About page, the QQ contact
  in section 10 of the Terms, and the "group" wording in the notice are all gone.

## [2.0.16] - 2026-10-02

### 修复

- **启动时的远程检查更及时**：原来只在"距上次成功检查超过 6 小时"时才检查，现在
  **每次启动（新会话）都检查一次**，6 小时节流只用来挡同一会话内的重复检查。

## [2.0.16] - 2026-10-02 (English)

### Fix

- **Remote checks are now timely at launch**: they used to run only when more than 6 hours had
  passed since the last success; the app now checks on **every launch** (each new session),
  with the 6-hour throttle only limiting repeat checks within a session.

## [2.0.15] - 2026-10-01

### 📄 用户协议更新到 V1.1（含赞赏声明）+ 三处修复

**协议 V1.1**（三语同步，34 → 41 条）把"软件实际会做的事"补齐了 —— 以前有几件事代码里
做了、协议里却没写：

- **3.5 网关转发责任**：把 APRS-IS 的报文转到射频发射等于**代表他人在业余频段上发射**，
  呼号/频率/功率/工作方式都需合法合规；
- **3.6 未成年人**：应在监护人同意与指导下使用，后果由监护人承担；不得在无相应资格时发射；
- **3.7 发出内容的正确性、合法性与各国文化差异**：APRS 是公开跨国网络，内容须真实、
  准确、合法，并尊重各国法律、宗教与文化习俗；
- **5.3 与哪些第三方通信**：天气发送位置、翻译发送待翻译文本、更新向 GitHub 请求版本、
  佳明 LiveTrack 访问你填的链接、地图瓦片来自多源 —— **不使用该功能就不会发生**；
- **7.6 "生命守护"等不是医疗设备**：碰撞/摔倒检测与心率告警只是辅助提醒，可能漏报误报
  或延迟，**不是紧急救援服务**；紧急情况请直接拨打急救电话；
- **7.7 数据可能传入第三方软件服务的免责声明**；
- **9.4 关于赞赏**：赞赏完全自愿，不换取任何功能、优先支持或服务承诺，且不予退还；
  未成年人需先取得监护人同意（赞赏页在二维码之前也写了同一口径的声明）。

### 修复

- **蓝牙连不上就闪退**：`BluetoothSocket.connect()` 是阻塞调用却跑在**主线程**上
  （方法通道回调），连不上要等十几秒 → 系统判定"应用无响应"并杀掉它。现在连接在
  工作线程进行、结果回主线程，失败时把半开的 socket 关掉；"连上后重算前台服务类型"
  也改成连接成功的回调触发（否则 Android 14+ 后台会限制蓝牙）；
- **手机电量同步不及时**：电量原来只在**定位回调**里刷新（手机放着不动、系统停发定位点
  时就冻住），盒子上的电量会是几小时前的 → 改成按时间自节流刷新（30 秒，挂在已有的
  1 秒 tick 上），与定位解耦；
- **运动排行榜**：每行的副标题/尾标原来是占位文字（"今日 · …"、"未带步数"）、没有名次
  数字、卡片副标题与页头重复、"我"卡片复述长说明；点台站只有它用整页 push（改成全应用
  统一的底部面板）；**自己在榜上并标出来**；今日榜**只统计今天**听到的（三天前的步数
  不再排在今天前面）。

## [2.0.15] - 2026-10-01 (English)

### ?? Terms of Use updated to V1.1 (with a donation clause) + three fixes

**Terms V1.1** (all three languages, 34 -> 41 clauses) now documents what the software
actually does:

- **3.5 Gateway responsibility**: forwarding APRS-IS packets onto RF means you **transmit on
  amateur bands on behalf of others** - callsign, frequency, power and mode must be lawful;
- **3.6 Minors**: use with a guardian\'s consent and guidance, who bears the consequences; do
  not transmit without the required qualifications;
- **3.7 Accuracy, legality and cultural differences of what you send**: APRS is a public,
  international network; content must be truthful, accurate and lawful and must respect local
  laws, religions and customs;
- **5.3 Which third parties see what**: weather sends a location, translation sends the text,
  update checks query GitHub, Garmin LiveTrack opens the link you add, map tiles come from
  several providers - **none of it happens unless you use that feature**;
- **7.6 Life Guard etc. are not medical devices**: crash/fall detection and heart-rate alarms
  are auxiliary reminders that may miss, misfire or lag - **not an emergency service**;
- **7.7 Disclaimer: data may be passed to third-party software services**;
- **9.4 About tips and donations**: entirely voluntary, they buy no feature, priority support
  or service commitment, and are non-refundable; minors need a guardian\'s consent (the
  sponsor page states the same before the QR codes).

### Fixes

- **Crash when Bluetooth fails to connect**: the blocking `BluetoothSocket.connect()` ran on
  the **main thread** (method-channel callback) and could block for tens of seconds, so the
  system declared the app unresponsive and killed it. Connecting now runs on a worker thread
  with the result posted back; half-open sockets are closed on failure, and refreshing the
  foreground-service type is triggered by the connected callback (otherwise Android 14+ would
  restrict Bluetooth in the background);
- **Stale phone battery**: it was only refreshed inside the location callback (a stationary
  phone stops receiving fixes, freezing the value). It is now refreshed on a 30 s self-throttled
  timer, independent of location;
- **Sport ranking**: rows showed placeholder text ("Today - ...", "No steps"), had no rank
  number, and the card subtitle duplicated the page header; tapping a station used a full-page
  push instead of the app-wide bottom sheet; you are now on the board (and marked), and the
  board counts **today only**.

## [2.0.14] - 2026-10-01

### 📊 新：盒子上的「APRSLOCUS」实时仪表盘（手机状态一眼可见）

接着 2.0.13 的盒子支持，这一版把**手机那侧的实时状态**也推了过去：盒子上多了一页
**APRSLOCUS** —— 心率、速度、方位、**自动上报倒计时**、里程（本次/累计）、电量、步数、
定位精度、APRS-IS 与未读。跑步骑车时手机在包里，这些**不用掏手机就能看到**。

- **心率当主角**：测到心率就放大显示（与应用里那颗红心同源）；没测到就自动换成
  速度当主角，不留空白；
- **上报倒计时 + 进度条**：与应用主页那根"上报横杠"**同一个判据**（`canAutoBeacon`），
  一眼看出"还有多久发下一帧"；
- **里程 / 电量 / 步数 / 精度**：来自应用的本次里程、累计里程、电量、步数、定位精度
  （电量 ≤20% 会变橙色提醒）；
- **附近台站**另拆一页 **NEARBY**（整屏 8 行：呼号 · 距离 · 方位 · 年龄 + 选中台备注）；
- **协议改用 `TEL k=v …`**（不再堆位置参数）：应用以后加字段**不用动固件** ——
  盒子对不认识的键静默跳过；值为空的键干脆不发，盒子写 `--`，绝不显示一个假的 0；
- **时效照旧不骗人**：没推过写 `none`、超过 120 秒写 `stale`。

盒子固件那边同时修了两处真 bug：README/HELP 承诺却**没实现**的 `CFG?`，
以及 `NEAR 0`（清空附近台站列表）。

### 📡 修：`IS rx-only` 说清楚 + 实时性（倒计时本地走）

- **`IS rx-only` 不是故障**：`pass` 为 `-1`（默认"只收不发"）或 passcode 不对时，
  APRS-IS 只认**通过验证**的登录，服务器回一句 `unverified` —— 以前这句话只存在
  盒子内存里，界面只写 `RX-only`，让人以为坏了。现在三处都写清楚：首页卡片直接给
  **`set pass`**；**SYS 页**补 `is RUN rxonly` 与**服务器的原话**
  （`passcode invalid: RX only`）；这条状态变化还会作为 `EVT ERR …` 进应用的盒子事件
  日志。**修法**：`pass` 填**基础呼号**（不含 `-SSID`）的 passcode，改完自动重连；
- **实时性改成"盒子自己走"**：自动上报 / 自动信标的倒计时由**盒子本地每秒递减**
  （应用只推"当下的事实"，盒子记住收到时刻自己减），这两页 **1 Hz 重绘** ——
  屏幕每秒都在动，而不是等下一次推送；
- **推送节奏收紧**：状态 **5 秒**、附近台站 **15 秒**、喂位置 **15 秒**。

## [2.0.14] - 2026-10-01 (English)

### 📊 New: the box now shows an "APRSLOCUS" live dashboard

Building on the box support in 2.0.13, this release also pushes the phone live status
to the box: a new **APRSLOCUS** page shows heart rate, speed, course, the **auto-report
countdown**, mileage (trip / total), battery, steps, GPS accuracy, APRS-IS state and
unread messages - all visible without taking the phone out of the bag.

- **Heart rate takes the lead when available** (same source as the red heart in the
  app); when there is none, speed takes that slot instead of leaving a blank;
- **Countdown + progress bar** share the same rule as the app home bar
  (`canAutoBeacon`), so "when does the next frame go out" is one glance;
- **Mileage / battery / steps / accuracy** come from the app (battery turns orange at
  20% or below);
- **Nearby stations moved to their own NEARBY page** (8 rows: callsign, distance,
  bearing, age, plus the selected station comment);
- **The protocol now uses `TEL k=v …`** instead of positional fields: the app can add
  a key without touching the firmware - the box silently skips keys it does not know,
  and keys with no value are simply not sent (the box shows `--`, never a fake 0);
- **Freshness still never lies**: `none` if nothing was pushed, `stale` past 120 s.

The box firmware also fixes two real bugs: `CFG?`, which the README and HELP promised
but the code never implemented, and `NEAR 0` (clearing the nearby list).

### 📡 Fix: `IS rx-only` explained + real-time (local countdown)

- **`IS rx-only` is not a fault**: when `pass` is `-1` (the default, receive-only) or the
  passcode is wrong, APRS-IS only accepts a **verified** login and answers `unverified`.
  That sentence used to live only in the box memory while the UI just said `RX-only`, so it
  looked broken. Three places now spell it out: the home card shows **`set pass`**, the
  **SYS page** gained `is RUN rxonly` plus the **server own words**
  (`passcode invalid: RX only`), and a change of that state is pushed as `EVT ERR …` into
  the app box log. **Fix**: set `pass` to the passcode of the **base callsign**
  (without the -SSID); the box reconnects automatically;
- **Real-time now comes from the box itself**: the auto-report / auto-beacon countdown
  ticks **locally every second** (the app only pushes current facts; the box remembers when
  it received them) and those two pages redraw at 1 Hz;
- **Push cadence tightened**: status every **5 s**, nearby stations every **15 s**,
  position feed every **15 s**.

## [2.0.13] - 2026-10-01

### 📦 新：APRSlocusBOX（APRS 小盒子）—— 用手机管你那台小盒子

「设备」页多了一条 **APRSlocusBOX**：连上盒子之后，手机上就能把它管起来 ——
读配置、改配置、把手机的位置喂给它、催它发一帧信标、看它到底在干什么。

- **连接**：蓝牙 SPP 与 USB 串口都可以（按绑定设备自动选路，线速默认 115200）。
  它走**独立通道** —— 管盒子不会打断正在收发的 TNC；
- **盒子状态**：读回来的呼号/SSID、链路模式、自动信标间隔、APRS-IS 服务器、
  GPS 波特率，以及 TX / BEACON / RXMSG / ACK / ERR 计数与最近一条事件；
- **盒子配置**：全部 23 个键（键名与盒子文档逐字一致），点一项就地改，发 `CFG 键=值`；
  改完自动回读 —— 显示的是**盒子里的真值**，不是你刚输入的值；
- **把位置喂给盒子**：`POS lat lon [alt] [spd] [crs]`，可开「自动喂位置」（30 秒一次）——
  盒子没有 GPS 时，出门带手机就能用；
- **手机状态给盒子**：把**手机这侧看到的东西**推过去 —— 自己的速度/方位/海拔/
  有没有定位/APRS-IS 通不通/未读消息，以及**附近台站列表**（按距离，最多 8 条）。
  盒子的 **PHONE 页**显示这些：盒子只跑蓝牙（自己不上 APRS-IS）时，
  「旁边有谁」在它上面本来是空的，现在这份数据能顶上去；
- **盒子动作**：立即信标 / 状态报文 / 重连 APRS-IS / 清空台站 / 格式自检 / 重启盒子；
- **盒子事件**：盒子推回来的 `EVT …` 与命令回执原文，可一键复制（排查时的唯一证据）。

两条刻意的规矩：

- 盒子**不是**「数据来源」：它自己就上 APRS-IS、自己组报文，本应用再收一遍只会重复，
  所以它只作为「一台要管的设备」出现在设备页，不进数据来源多选；
- **绝不自动发射**：信标与状态报文必须人点（与「射频发射永远要显式」同一条规矩）；
  自动的只有本地的位置喂养与状态推送 —— 它们只写盒子的位置与屏幕，不上射频。

顺带：备份里补上了盒子的配置与绑定设备，换机不用重新配一遍。

> 盒子固件是配套的另一份工程（本版应用把协议与界面这一半做完了；固件那半需要有盒子的人
> 自行烧录）。盒子侧同步新增了 **PHONE 页**与一次界面重做。

## [2.0.13] - 2026-10-01 (English)

### 📦 New: APRSlocusBOX — manage your little APRS box from the phone

The Device page has a new entry, **APRSlocusBOX**: once connected you can manage the
box from the phone — read its config, change it, feed it your position, trigger a
beacon, and see what it is actually doing.

- **Connection**: Bluetooth SPP or USB serial (picked automatically from the bound
  device; baud defaults to 115200). It uses its **own channel**, so managing the box
  never interrupts a TNC that is receiving or transmitting;
- **Box status**: callsign/SSID, link mode, beacon interval, APRS-IS server, GPS baud,
  plus TX / BEACON / RXMSG / ACK / ERR counters and the latest event;
- **Box config**: all 23 keys (names match the box documentation), tap one to change it;
  the app sends `CFG key=value` and then re-reads — so what you see is the **real value
  in the box**, not the value you typed;
- **Feed a position to the box**: `POS lat lon [alt] [spd] [crs]`, with an optional
  "feed automatically" (every 30 s) — handy when the box has no GPS of its own;
- **Phone status to the box**: pushes what the **phone** sees — speed, course, altitude,
  fix, APRS-IS up/down, unread messages, and the **nearby station list** (by distance,
  up to 8). The box shows them on its new **PHONE** page: in Bluetooth-only mode the box
  has no APRS-IS of its own, so this is the only way it can show "who is nearby";
- **Box actions**: beacon now / status packet / reconnect APRS-IS / clear stations /
  format self-test / reboot the box;
- **Box events**: the `EVT …` lines and command replies the box sends back, with
  one-tap copy — the only evidence when something is wrong.

Two deliberate rules:

- the box is **not** a "data source": it talks to APRS-IS by itself, so receiving its
  packets again here would only duplicate them — it appears as a managed device only;
- **nothing is transmitted automatically**: beacons and status packets must be tapped
  (same rule as "RF transmission is always explicit"); only position feeding and status
  pushing are automatic, and they never go on air.

Also: the box config and bound device are now included in backups.

> The box firmware is a separate companion project; the app half (protocol + UI) is
> done in this release. The firmware gained a **PHONE** page and a UI refresh.

## [2.0.12] - 2026-10-01

### 🧭 修：更新页不再让你自己选包，也不再跳浏览器

2.0.11 里我把三个包的名单摆出来、点一行去浏览器下载 —— **这是错的**：
绝大多数人只知道「我要更新」，让他去理解 `armeabi-v7a` 是什么、该选哪一个，
等于把应用该做的事推给用户；而且下载本来就该在应用里完成。

现在更新页**按本机 CPU 自动挑好对应的包**（`dart:ffi` 的 `Abi.current()`，
不需要任何原生通道），**直接在应用内下载**，只把「这次下的是哪个包」如实写出来
（文件名 · 架构 · 大小）：

- **32 位老机型自动拿到 `_armeabi-v7a`**、模拟器自动拿到 `_x86_64`、
  64 位手机照旧拿 `APRSLocus_<版本>.apk` —— 不会再出现「下完提示与设备不兼容」；
- 认不出架构（桌面端 / Web / 没见过的 ABI）时回退到**分架构之前的行为**
  （列表里第一个 `.apk`），所以认不出来也不会变成「挑不到包」；
- 跟随的是**运行态** ABI：64 位手机若装的是 32 位包，就继续给它 32 位包
  （同架构才能覆盖安装）。

配套：挑包规则抽进 `lib/update_packages.dart`（纯函数），单测 8 条
（其中一条专门钉「32 位机器绝不能拿到 64 位包」）；`tool/check_release_assets.py`
扩到 9 条判据（含「本机架构标签必须与产物标签逐字一致」「更新页不许出现跳浏览器的入口」），
负向自测 9/9 报红。

## [2.0.12] - 2026-10-01 (English)

### 🧭 Fix: the update page no longer asks you to choose a package, and never opens a browser

In 2.0.11 I laid out the three packages as a list and had a tap open the browser download — **that was wrong**. Almost everyone only knows "I want to update"; making them work out what `armeabi-v7a` means and which row to pick pushes the app's job onto the user. And a download belongs inside the app anyway.

The update page now **picks the package matching this device's CPU by itself** (`Abi.current()` from `dart:ffi` — no platform channel needed) and **downloads it in-app**, simply stating which file it is fetching (name · architecture · size):

- a **32-bit device automatically gets `_armeabi-v7a`**, an emulator gets `_x86_64`, and a 64-bit phone keeps getting `APRSLocus_<version>.apk` — no more "downloaded, but Android says it is incompatible";
- when the architecture cannot be determined (desktop / web / an ABI we have not seen) it falls back to the **pre-split behaviour** (the first `.apk` in the list), so an unknown device never ends up with "no package to download";
- it follows the **running** ABI: a 64-bit phone that installed the 32-bit build keeps getting 32-bit packages, which is what an in-place update needs.

Alongside: the picking rules moved into `lib/update_packages.dart` (pure functions) with 8 unit tests, one of which pins "a 32-bit device must never receive the 64-bit package"; `tool/check_release_assets.py` grew to 9 assertions (including "the local architecture labels must match the release labels character for character" and "the update page must not contain an external-browser entry point"), and its negative self-test goes red 9/9.

## [2.0.11] - 2026-10-01

### 📦 安卓安装包按 CPU 架构分包：81.6 MB → 约 30 MB

实测 v2.0.10 的包（81.6 MB）里，**76.6 MB（94%）是三套原生库** —— 每套包含
应用代码编译出的机器码（`libapp.so` 14~17 MB）与 Flutter 引擎（`libflutter.so`
8~12 MB），分别对应 arm64-v8a / armeabi-v7a / x86_64。**而一台手机只会用得上其中一套**，
另外两套是白带的。

现在改成 `--split-per-abi`：Release 里有**三个各约 30 MB** 的包 ——
**64 位**（沿用原来的文件名 `APRSLocus_2.0.11.apk`，**应用内更新默认下这个，
逻辑一行没改**）、**32 位**（`_armeabi-v7a`）、**x86_64**（`_x86_64`，模拟器 / Chromebook）。

「64 位沿用原名」不是随手定的：应用内更新取的是资产列表里**第一个 `.apk`**，
而 GitHub 按**名字升序**返回 —— `.`（0x2E）比 `_`（0x5F）小，所以 64 位永远排第一。
这条不变量由 `tool/check_release_assets.py` 钉住（8 条判据 + 负向自测 8/8 报红），
破坏它**不会有任何东西失败**，只会有人默默下到装不上的包。

### 🧭 更新页新增「选择安装包」

安卓上若该版本有多个包，「检查更新」页会列出一行一个包（**文件名 · 架构 · 大小**），
第一个标「推荐」= 应用内更新会挑的那个；**点一行在浏览器打开该包的下载地址**，
方便只支持 32 位的老机型直接取 `_armeabi-v7a`。只在 ≥2 个包时出现，单包页面不变。

- 顺带修：下载中以前英雄卡与下方卡片**各画一条进度条**（同一个下载看起来像两个任务），现在只留一条。
- 挑包 / 命名 / 列表顺序这三条跨处约定抽成 `lib/update_packages.dart`（纯函数，页面要 AppState + 网络测不动），新增 6 条单测；其中一条专门钉住「**标推荐的那个 == 应用内更新会挑的那个**」。

### 📣 公告

公告整条改为说明这次「包小了、以及三个包怎么选」（简中 / 繁中 / 英文，官网同源）。

## [2.0.11] - 2026-10-01 (English)

### 📦 Android packages split per CPU architecture: 81.6 MB → about 30 MB

In the v2.0.10 package (81.6 MB), **76.6 MB — 94% — was three sets of native libraries**, each holding the machine code compiled from the app (14–17 MB `libapp.so`) plus the Flutter engine (8–12 MB `libflutter.so`) for arm64-v8a / armeabi-v7a / x86_64. **A phone only ever uses one of them**; the other two were dead weight.

The build now uses `--split-per-abi`, so a release carries **three packages of about 30 MB each**: **64-bit** (keeping the original file name `APRSLocus_2.0.11.apk` — **this is what the in-app update downloads, and that logic is untouched**), **32-bit** (`_armeabi-v7a`) and **x86_64** (`_x86_64`, for emulators / Chromebooks).

Keeping the plain name for the 64-bit build is not arbitrary: the in-app updater takes the **first `.apk`** in the asset list, and GitHub returns assets in **ascending name order** — `.` (0x2E) sorts before `_` (0x5F), so the 64-bit package is always first. `tool/check_release_assets.py` pins that invariant down (8 assertions, and its own negative self-test goes red 8/8), because breaking it **fails nothing at all** — someone just silently downloads a package that will not install.

### 🧭 A "choose a package" block on the update page

On Android, when a release has more than one package, the update page lists one row per file (**name · architecture · size**) with the first marked "Recommended" — the one the in-app update fetches — and **tapping a row opens that package's download URL in the browser**, so 32-bit-only devices can grab `_armeabi-v7a` directly. It only appears when there are two or more packages.

- Also fixed: while downloading, the hero card and the card below it **each drew a progress bar** for the same download (it read as two separate tasks); now there is one.
- The three cross-cutting rules — which package updates fetch, how they are named, and the order the list uses — were extracted into `lib/update_packages.dart` (pure functions; the page itself needs AppState and the network, so it cannot be unit-tested). Six unit tests cover them, one of which pins "**the row marked Recommended is the one the update downloads**".

### 📣 Notice

The in-app notice now explains the smaller package and which of the three to pick (Simplified Chinese / Traditional Chinese / English, generated for the website from the same source).

## [2.0.10] - 2026-09-30

### 🌏 新：支持国区（中国大陆）佳明 LiveTrack

佳明的账号体系分**国际区**与**国区**两套服务器：国际区在 `livetrack.garmin.com`，
国区在 `livetrack.garmin.cn`。此前只认国际区域名 —— 国区用户从佳明 App 分享过来
只会看到「没有找到 LiveTrack 链接」，而且**连一次网络请求都没发出**，功能是静默失效的。

现在三种域名写法都认（`.com` / `.cn` / `.com.cn`），**没有 `https://` 的一段链接也认**
（从聊天窗口里复制出来的常常就是那样），并补了两处兜底：解析时会在**整篇文档**里找
`trackPoints`（国区与老版分享页不是 Next.js 的流式块形态），抓取时照旧跟随 301 跳转。

### 🐛 修：macOS 上主界面中文乱码

正文几乎全部走同一个文字样式，而它的「主字体」在 macOS 上被写死成一个 CoreText
**私有字体名**（`.SF NS Text`）。这个名字解析不到时，中文就**没有可回退的字体**，
于是地图页、设置页的中文整片乱码。

现在 macOS 交回系统默认字体（本来就是 SF，观感一致，但「挑字体 + 中文回退」交给系统做），
并把中文回退表补全（`PingFang SC` / `Microsoft YaHei` / `Noto Sans CJK SC` …）；
等宽区域（报文、日志、荣誉墙）也补上了中文回退 —— 等宽字体同样不含中文字形。
`tool/check_ui_wiring.py` 加了判据：**不许再出现那个私有字体名**，回退表必须含三平台的中文字体。

### 🐛 修：聊天输入框上方的长度计数器不实时

报的是「字符数 / 整包字节」那一行不跟着打字变，**要等输入框失去焦点才更新**。

根因：它在页面构建时读一次输入内容，而打字只会重建输入框自己，不会重建它旁边的计数器；
「失焦」恰好也是一次重建，所以看起来像是失焦才刷新。

现在它**自己监听输入**（打字时只重建这一行，不在每次按键时重建整个消息页），
译发预览的判定（预览原文 == 当前输入）也一并搬进去；并补了回归测试 ——
把监听去掉时测试立刻报红。

## [2.0.10] - 2026-09-30 (English)

### 🌏 New: LiveTrack from China-region Garmin accounts

Garmin runs **two separate account systems** on two sets of servers: the international one at `livetrack.garmin.com` and the China-region (mainland) one at `livetrack.garmin.cn`. Only the international host was recognised, so a link shared from the China-region app just said "no LiveTrack link found" — and **not a single network request was ever made**, making the feature silently dead.

All three host forms are accepted now (`.com` / `.cn` / `.com.cn`), including a link **without `https://`** (which is what copying from a chat window usually gives), and two fallbacks were added: parsing searches the **whole document** for `trackPoints` (the China-region and older share pages are not Next.js streaming chunks), and fetching still follows the 301 redirect.

### 🐛 Fix: Chinese text was garbled across the macOS UI

Almost all body text goes through one shared text style, and on macOS its "primary font" was pinned to a CoreText **private** family name (`.SF NS Text`). When that name fails to resolve, **no fallback is left for Chinese**, so the map page and the settings pages came out as garbage.

macOS now uses the system default font instead (it is SF either way, so nothing looks different — the OS just does the font picking and CJK fallback), and the CJK fallback list was completed (`PingFang SC` / `Microsoft YaHei` / `Noto Sans CJK SC` …). Monospace areas (packets, logs, the honour wall) got CJK fallbacks as well — monospace faces carry no Chinese glyphs either. `tool/check_ui_wiring.py` now refuses that private font name and requires the three platforms' CJK families.

### 🐛 Fix: the length counter above the chat input was not live

Reported: the "characters / whole-packet bytes" row did not follow typing and **only updated once the field lost focus**.

Cause: it read the field once during a page build, and typing rebuilds only the text field itself, never the counter beside it; losing focus happens to be one such rebuild, which is why it looked focus-driven.

It now **listens to the input** (typing rebuilds just that one row, not the whole messages page), the translation-preview rule (the preview counts only while its source still matches what is typed) moved in with it, and a regression test goes red the moment that subscription is removed.

## [2.0.9] - 2026-09-28

### 🆘 新：生命守护增加「碰撞与摔倒检测」（测试）

用手机加速度判断，检测到就弹提醒（与心率告警同一套动作：**我没事 / 拨打急救 /
向附近台站求助**），通知栏也会提示。

判据是**两段式**的：① 加速度出现一个很陡的尖峰（车祸与摔倒都会有）；
② 之后连续 12 秒几乎没有运动。两段都要满足才提醒。

为什么要第二段：只看尖峰的话，**过减速带、手机掉在桌上、甩一甩**全都算，
一天响好几次就没人再看了。代价写清楚：**轻微碰撞（人还能动）不会提醒** ——
这个功能的定位是「人已经动不了了」，不是「发生过撞击」。

**它会误报**（过减速带之后正好等红灯停了 12 秒），所以提醒里第一个按钮就是
「我没事」；页面上也写明这是**启发式判断**，不是工程级碰撞检测。
设置项在**设置 → 生命守护**，旁边还有「检测到冲击，正在观察」的实时状态。

### 🐛 修：步数一直显示「请授权」，但其实已经授权了

读数是 `-1` 时有**三种**完全不同的原因 —— 没有计步传感器、没有活动识别权限、
以及**还没收到第一个硬件事件**（没权限时系统只是不派发事件，不报错）。
之前把它们混为一谈，于是「刚授权、还没走过路」被显示成「请授权」，点授权按钮
也永远是「已授权」，怎么看都不对。

现在原生单独上报权限状态，App 里把步数收成**四态**（不支持 / 需授权 /
**等待数据** / 正常），两个页面共用同一份判定 —— 以前两处各写一遍，都漏了
「等待数据」这一档。顺带修掉两个相关问题：**计步不再依赖「传感器辅助」开关**
（关掉它也会继续计步，那个开关只管加速度计与指南针）；只有真的没授权时才显示
授权按钮。

### 🐛 修：生命守护页的开关点了没反应

这一页的开关（启用异常告警、阈值、紧急号码）写回状态后界面不刷新 ——
`SettingsPageShell` 的 `state` 参数只服务于页首的引导卡，并不会让页面跟随状态刷新
（它的注释以前写着「传入后自动监听刷新」，把人带沟里了，已经订正）。

### 🐛 修：速度档编辑弹层的「保存」被三大金刚键压住

那个底部弹层只让出了键盘高度，键盘收起时「保存」正好压在导航栏底下，点不到而且
看不出来是被挡住了。现在底部同时让出键盘与**系统导航栏**；顺带把另一处同类弹层
一起修了。取值取 `padding` 与 `viewPadding` 的较大者 —— 有些 ROM 在全面屏下
`padding.bottom` 给 0（`SafeArea` 同样是 0，所以不能只靠它）。

## [2.0.9] - 2026-09-28 (English)

### 🆘 New: crash and fall detection in Life guard (beta)

Judged from the phone accelerometer, it raises an alert when detected (same actions as the heart-rate alarm: **I am fine / call emergency services / ask nearby stations**), and it also shows up in the notification.

The test is **two-stage**: (1) a sharp spike in acceleration (both crashes and falls produce one); (2) then almost no movement for 12 seconds. Both must hold.

Why the second stage: with the spike alone, **speed bumps, a phone dropped on a desk and a good shake** all qualify, and an alert that fires several times a day gets ignored. The trade-off is stated plainly: **a minor impact (where you can still move) will not alert** — this is about "I cannot move", not "a collision happened".

**It can false-alarm** (a speed bump followed by a 12-second stop at a red light), so the first button in the alert is "I am fine", and the page states that this is a **heuristic, not engineering-grade crash detection**. The switch lives in **Settings → Life guard**, next to a live "impact detected — watching" indicator.

### 🐛 Fix: steps always showed "permission needed" even after granting it

A reading of `-1` has **three** completely different causes — no step sensor, no activity-recognition permission, and **no hardware event received yet** (without permission the system simply does not dispatch events and reports no error). They were being treated as one, so "granted, but has not walked yet" read as "permission needed", and pressing the grant button kept saying "granted" — nothing made sense.

The native side now reports the permission state separately, and steps are modelled as **four states** (unsupported / needs permission / **waiting for data** / ok) with a single shared decision — the two pages used to each have their own copy and both missed "waiting for data". Two related fixes came along: **step counting no longer depends on the "sensor assist" switch** (turning it off only disables the accelerometer and compass, not the pedometer), and the grant button now only appears when permission is genuinely missing.

### 🐛 Fix: switches on the Life guard page did nothing

Toggles there (enable the alarm, thresholds, emergency number) wrote back to the state but the UI never refreshed: `SettingsPageShell`'s `state` parameter only serves the guide card at the top, it does not make the page follow state changes (its comment claimed otherwise — it has been corrected).

### 🐛 Fix: the speed-tier editor's "Save" was covered by the navigation bar

That bottom sheet only reserved space for the keyboard, so once the keyboard was hidden "Save" sat under the navigation bar — unreachable, and nothing indicated it was covered. It now reserves both the keyboard and the **system navigation bar**, and another sheet of the same kind was fixed too. The inset takes the larger of `padding` and `viewPadding`: on some ROMs `padding.bottom` is 0 in edge-to-edge mode (and `SafeArea` reads the same value, so it cannot be relied on alone).

## [2.0.8] - 2026-09-28

### 🐛 修：心率异常告警的上/下限改不动

三个输入框原来只在 `onEditingComplete` 里提交，而 Flutter 的这个回调**只在按键盘「完成/回车」时触发，失焦不触发** ——
改完随手点别处，什么都没保存，表现就是「数值无法更改」。现在输入即保存（解析不出来的中间态不写），
失焦/回车再做一次范围校正与回显；卡片里新增一行**「当前生效 40 ~ 150 bpm」**，
改没改、改成多少一眼可见（用户说的「按钮更新并不及时」正是缺这个反馈）。

### ❤️ 新：「生命守护」页（设置页底部）

心率异常告警从「设备 → 心率」搬进独立的**生命守护**页 —— 那个页面讲的是「心率带怎么连」，
与「安全策略」不是一类东西。新页面把三件事说清：
**这是什么**（越界弹警告 + 通知栏，可拨急救或向附近台站求助）、
**开启条件**（开关打开 / 外置心率设备在正常推数据 / 越界 / 距上次告警超 3 分钟）、
以及**向附近台站求助的口径**（手动触发、100 公里内最近 5 个、发送前再确认一次）。
并明确标注**这是测试功能** —— 判定只基于心率数值，没有任何医学依据。
原位置留了一行入口，老用户不至于找不到。

### 🚶 新：运动步数与信标上传

- 新增**计步**：读手机的硬件计步传感器（比用加速度计估算准、也更省电），
  设置页可以看到「今日步数」。跨天自动归零；手机重启（硬件计数回到 0）也不会让今日步数回退。
- **信标里可以附带 `STEPS=`**（非标准字段，与 `TRV:`/`ODO:` 同类），默认关闭 ——
  分享自己的数据应当由你决定。
- 读不到步数时会**分清**是「这台设备没有计步传感器」还是「有传感器但没授权」，
  后者给一个授权按钮 —— 两者要给的动作完全不同，混成一句「无数据」等于没法处理。

### 🏆 新：运动排行榜（设置页，荣誉墙上方）

今日步数排行榜，点一行进台站详情。
**它是什么要说清**：这里没有服务器，数据只能来自**本机收到的报文**里那个 `STEPS=`，
所以榜单的语义是「你听得到的、且开了步数上报的 APRSlocus 邻居」，不是全网排行 ——
这一条写在页面最上面。没带步数的 APRSlocus 台站单独列一段（不参与排序），
免得看着像「附近只有这几个人在用」。

**并且：自己不开上传就看不到榜单。** 榜上每个数字都是别人主动发出来的，
只收不发的人拿得到别人的步数却不贡献自己那份。未开启时页面只给一张「门票」卡：
说清为什么、写明开启后我会发出什么（`STEPS=<今日步数>`）、一键开启，开完立刻放行。

### ⬇️ 新：更新包支持后台下载

原来下载写在更新页里：用户一离开页面，进度就没人更新；而且**下完之后会拿已经失效的页面
去弹安装对话框**——轻则毫无提示，重则踩到「用了已卸载的 context」。
现在下载任务归一个独立单例所有，页面只是订阅者：

- 离开页面 / 切到后台，下载继续；回到页面从当前进度接着显示；
- **通知栏里能看到进度**（「正在下载更新 vX · 45%」），完成/失败各有提示；
- 先写 `.part` 再原子改名：中途断掉留下的是半截文件，不会被「已下载」当成可用安装包；
- 同一时刻只跑一条流，进度卡上可以**取消下载**。

边界也写在界面上：进程被系统结束时会中断（几百 MB 的包不做断点续传）。

## [2.0.8] - 2026-09-28 (English)

### 🐛 Fix: the heart-rate alarm limits could not be changed

The three fields only committed in `onEditingComplete`, and Flutter fires that **only when you press the keyboard's done/enter key — not on focus loss**. So editing a value and tapping elsewhere silently saved nothing. Input now saves as you type (unparseable intermediate states are skipped), and blur/enter does a range correction plus write-back. A new line shows **"Currently active 40 ~ 150 bpm"**, so what actually took effect is visible — which is exactly the missing feedback behind "the button doesn't update in time".

### ❤️ New: a "Life guard" page at the bottom of Settings

The heart-rate alarm moved out of Devices → Heart rate into its own page, because that page is about *how to connect a strap*, which is a different subject from *a safety policy*. The new page spells out three things: **what it is** (out-of-range warning plus notification, offering an emergency call or a help message to nearby stations), **the exact conditions** (switch on / external device actually streaming / reading out of range / more than 3 minutes since the last alarm), and **what "ask nearby stations" does** (manual trigger, 5 closest within 100 km, one more confirmation). It is also clearly marked as a **beta** feature — the judgement is based on the heart-rate number alone, with no medical basis. A pointer row remains in the old location so existing users can find it.

### 🚶 New: step counting and steps in the beacon

- **Step counting** from the phone's hardware step counter (more accurate and cheaper than estimating from the accelerometer), with today's steps shown in Settings. It resets across midnight, and a device reboot (the hardware counter returning to 0) no longer makes today's count go backwards.
- The beacon can include **`STEPS=`** (a non-standard field, same family as `TRV:`/`ODO:`), off by default — sharing your data should be your decision.
- When steps are unavailable, it distinguishes "this device has no step sensor" from "there is one but permission was not granted", the latter offering a grant button — the two need completely different actions, and merging them into "no data" leaves the user stuck.

### 🏆 New: activity leaderboard (in Settings, above the honour wall)

Today's steps ranking; tapping a row opens the station detail. **What it is must be stated**: there is no server, so the data can only come from `STEPS=` in **packets this device has received** — the ranking therefore means "the APRSlocus neighbours you can hear who enabled steps upload", not a network-wide ranking, and that is written at the top of the page. APRSlocus stations without steps are listed separately (not ranked), so it does not look like nobody nearby is using it.

**And you cannot see the board without contributing**: every number on it was sent by someone else, and someone who only receives gets everyone's steps without contributing their own. When upload is off, the page shows a single "ticket" card explaining why, stating what will be sent (`STEPS=<today's steps>`), and offering a one-tap enable — which immediately unlocks the list.

### ⬇️ New: background downloads for the update package

The download used to live in the update page: leaving it meant nobody updated the progress, and when the download finished it would **pop an install dialog from an already-dead page** — at best no notice at all, at worst a disposed `context`. The job now belongs to a standalone singleton and the page is merely a subscriber:

- leave the page or background the app — the download continues, and returning shows the current progress;
- **progress is visible in the notification** ("Downloading update vX · 45%"), with completion/failure notices;
- it writes a `.part` file and renames atomically, so an interrupted download can never be mistaken for a usable installer;
- only one stream runs at a time, and the progress card offers **cancel**.

The boundary is stated in the UI too: killing the process aborts it (no resume for a few hundred MB).

## [2.0.7] - 2026-09-28

### 🐛 修：沉浸地图一拖就跳回北京

沉浸式导航页跟着你走时，视野是**按你的位置实时算**出来的；一旦开始手动拖动，
那个「跟随时用的偏移量」从来没有交给手动模式 —— 于是拖动的那一瞬间地图平移到了
投影基准点（代码里写的是北京天安门），也就是「一拖就跑到北京」。现在拖动会先从
当前视野接手，再切手动。顺带把**旋转**算进去：横屏导航时航向朝上，屏幕上的位移要
先换算回画布方向再累加，否则「往哪拖就往斜里跑」。

### 📊 新：地图页上报状态栏可以切成「详细」

详细档多一行**当前触发条件**：现在是哪一档（智能档按速度区间 / 固定间隔 / 纯网络固定）、
还有多少秒、距离打点还差多少米、转弯还差多少度。转弯那两个「闸」也如实摆出来 ——
速度不到 5 km/h 或距上次上报不到 20 秒时它根本不参与判断，不写出来会让人以为功能失灵。

刷新频次只给那一行（秒级 tick），面板和地图不跟着每秒重建。
不想要的人在**电台设置 → 信标**里切回「经典」即可。

### 🆘 新：心率异常告警

连了外置心率设备时，读数越过你设的上/下限会弹警告，并出现在系统通知栏。警告里给两条路：
**拨打紧急电话**（号码可改，默认 120）与**向附近台站求助**（取 100 公里内最近的 5 个台站
各发一条消息，正文简到 `SOS HR=… 坐标`，避免撞上 67 字符上限）。

两条刻意的约束：**它只提醒，不代替你行动** —— 拨号与发求助都必须你亲手按；
**读数过期时不报警**。误报的代价是不对称的：静默不动只是错过一次提醒，
而自动发出去的 SOS 会让一群人真的出动。

阈值、号码、开关都在**设置 → 设备 → 心率**。

### 🛰 新：外置 GPS 优先时手机 GPS 待机

外置 GPS（佳明 LiveTrack）在推数据时，停掉手机定位以省电；外置失效时自动切回手机 GPS，
并在状态栏、日志与通知里**明说现在是谁在供位**（写清「外置 GPS 已失效」，
而不是让用户看到位置突然换了一批点却不知道发生了什么）。
关掉它也不会让位置变错 —— 位置优先级本来就是「外置优先」。

### 🔄 修与改：公告、网络定位符号、未连接提示、赞助入口

- **公告更新后横幅会重新出现**。以前关掉横幅 = 关掉一个开关，将来真出了新公告也永远
  看不到；现在「关掉的是哪一条」也记着（公告正文指纹），内容变了就重新显示一次。
- **纯网络定位可以单独选台站图标**：网络点可能偏几百米到几公里，换个图标让旁人一眼
  看出「这是网络标的位」。默认跟随「我的符号」。
- **2.0 主页的未连接提示会说清缺什么**：服务器地址或验证码没填时直接写出来 ——
  这种情况点多少次「连接」都不会成功，只写「未连接」等于让用户白查设置。
- **赞助与鸣谢入口挪到设置页「关于」上方**，并带上说明（以前藏在关于页第二屏）。

### 🔧 修：更新页三处

- 渠道文案跟着当前渠道走（默认已是 GitHub，而这里一直写死「GitCode」）。
- **长更新日志默认折叠**（只露前 8 行，可展开）：几十行整段铺开会把「立即下载」挤出屏幕。
- **下载完成后按钮变成「安装 / 运行安装程序」**，而不是消失让用户去下面找入口。

### 🔧 修：浮动面板与退出动画（上一版的追加反馈）

- **三大金刚键压住浮动面板**：面板可用高度与底部胶囊的位置改用「系统 UI 内边距」
  （取 `padding` 与 `viewPadding` 的较大值，但键盘弹出时只用前者），
  某些只报 `viewPadding` 的 ROM 上以前会算成 0。
- **退出设置子页「没有动画、一片纯色然后消失」**：上一版给转场加的那份「底」画在了
  动画之外，整段退出期间都把底下的地图盖着。现在它画在**页面自己的子树里**，
  跟着页面一起动 —— 退出时地图是被逐渐露出的，退回动画也就回来了。
  （对应的静态检查器也重写了断言，并用回归样本验证过会报红。）

## [2.0.7] - 2026-09-28 (English)

### 🐛 Fix: dragging the immersive map jumped to Beijing

The immersive navigation page derives its viewport from your live position. That follow-mode offset was never handed over to manual mode, so the instant you dragged, the map pitched to the projection's base point (Beijing — hence "drag and it jumps to Beijing"). Dragging now picks up the current viewport first, and the map's rotation is handled too: with the heading pointing up, a screen-space drag has to be converted back into canvas space, otherwise it goes off at an angle.

### 📊 New: the beacon status bar can be switched to "Detailed"

Detailed mode adds a line showing what will actually trigger the next report: the active tier (smart tier by speed range / fixed interval / network-only interval), the seconds left, how many metres the distance trigger still needs, and how many degrees the turn trigger still needs. The turn trigger's two gates are spelled out as well — it is ignored below 5 km/h and within 20 s of the last report, and hiding that makes the feature look broken. Only that one line refreshes each second; the panel and the map are not rebuilt with it. Switch back to "Classic" under **Station settings → Beacon**.

### 🆘 New: heart-rate alarm

With an external heart-rate device connected, a reading outside your upper/lower limits raises a warning dialog and a notification. It offers two paths: **call emergency services** (number configurable, 120 by default) and **ask nearby stations** (the 5 closest within 100 km, each getting a short `SOS HR=… position` message to stay under the 67-character limit).

Two deliberate constraints: it only warns — **it never acts for you**, since calling and asking for help both require your own tap; and it never fires on a stale reading. The cost of a false alarm is asymmetric: staying silent merely misses one reminder, while an automatically transmitted SOS sends people out. Thresholds, number and the switch live in **Settings → Devices → Heart rate**.

### 🛰 New: idle the phone GPS while an external GPS is feeding data

While an external GPS (Garmin LiveTrack) is supplying position, the phone location is stopped to save power; when it goes stale the phone GPS takes over and the status line, log and notification **say so explicitly** ("external GPS lost") instead of the position quietly changing source. Turning this off cannot make the position wrong — the external source is already preferred.

### 🔄 Fixes and changes: notice banner, network symbol, connection hint, sponsors

- **The notice banner comes back when the notice changes.** Dismissing it used to just turn off a switch, so a future notice would never be seen. The banner now also remembers *which* notice was dismissed (a fingerprint of the body) and reappears once the content changes.
- **A separate station icon for network-only positioning**: network fixes can be off by hundreds of metres to kilometres, and a distinct icon makes that obvious to others. Defaults to following your own symbol.
- **The 2.0 home connection banner now says what is missing** (server address or passcode) instead of only repeating "not connected" — in that state tapping connect can never succeed.
- **The sponsors entry moved above "About"** in Settings, with a description (it used to be buried on the second screen of the About page).

### 🔧 Fixes on the update page

- The channel text follows the current channel (GitHub is the default now, but the line still said "GitCode").
- **Long release notes are collapsed by default** (first 8 lines, expandable): dozens of lines push the download button off screen.
- **After downloading, the button becomes "Install / Run installer"** instead of disappearing and sending you hunting for the entry below.

### 🔧 Fixes: floating panels and the exit animation (follow-up feedback)

- **The navigation bar covered floating panels.** Panel height and the bottom pill now use the system-UI inset, taking the larger of `padding` and `viewPadding` (falling back to `padding` while the keyboard is up) — some ROMs only report `viewPadding`, where this used to compute as 0.
- **Leaving a settings sub-page showed "no animation, just a flat colour, then gone".** The backdrop added in the last version was painted outside the animation, covering the map for the whole exit. It now lives inside the page's own subtree and moves with the page, so the map underneath is progressively revealed. (The static checker for that backdrop was rewritten too, and verified against regression samples.)

## [2.0.6] - 2026-09-28

### 📈 新：历史轨迹折线图 + 心率记录

**一、轨迹点开始记心率。** 来源与信标备注里的 `HR=` 完全一致（蓝牙心率带 / 佳明 LiveTrack）。
只记「有读数」的时刻 —— 没有读数就不记，而不是记 0（记 0 会在图上画出一条扑到地上的线，
也会把平均心率算错）。

**二、历史轨迹详情页新增折线图面板**，三条曲线：**心率 / 速度 / 里程**。
可以逐条开关，也可以整块隐藏（隐藏后控制条上留一个按钮，随时再打开）。
播放时有一条竖直指示线对着当前位置，心率那一栏还会显示当天的最低–最高值。

关于性能：一天最多 4 万个点，每帧重画三条 4 万点的折线会明显掉帧。所以曲线在进页时
**一次性分桶**到 240 个点（心率取桶内**有读数点**的平均、速度取最大值、里程取最后一个点的累计值），
播放期间每帧只画 240 个点。心率没有读数的时段曲线会**断开**，不会连成直线骗人。

### 🎧 新：Windows 可选音频设备与发射串口

**一、音频页可以选择播放设备与采集设备。** 此前 Windows 只能用系统默认设备；现在可以选具体声卡，
直接决定接到电台的是哪一路信号。选完提示「重新连接音频链路后生效」。
（Android / iOS 不显示这个选择器 —— 音频路由由系统决定，摆一个假开关只会误导人。）

**二、TNC 设备页可以选择「发射串口」。** 默认仍与接收共用一个口；分成两个口可以避开
Windows 上同一个 COM 口开读、写两个句柄互相打架的问题（也可以实现「一个口收、一个口发」的接法）。

### 🐛 修：一轮用户反馈（#12 / #13 / #15 / #16 / #18 / #19）

**一、#19 电台身份卡片里的「更多附加」设过就删不掉。** 海拔 / 功率 / 天线高度 / 增益这四项
留空时的语义是「不发送」，而保存时只是**跳过写入** —— 上一次的值永久留在本地，重启又被读回来。
现在留空会真的把该项清掉。

**二、#18 自定义状态被心跳包顶掉。** 链路保活帧（每 15 秒一帧的 `APRSlocus CONNECT v…`）会把
aprs.fi 上的「台站状态」改写成内置文本，于是用户自己填的状态每 15 秒被覆盖一次。
现在填了自定义状态就紧跟着**补发一帧**（不走会弹提示的那条路径，避免每 15 秒打扰一次）。

**三、#12 三大金刚键压住页面底部的按钮。** Android 15 起强制 edge-to-edge，窗口不再自动让出
导航栏的高度，设置子页与检查更新页最底下那个按钮会被导航栏盖住、点不到。
现在滚动内容底部额外让出导航栏高度（非 edge-to-edge 的系统上该值为 0，不会多留白）。

**四、#16 设置详情页面板的展开/收起会闪一下、或者突然填充。** 原因是只有外框在做动画，
内容本身是瞬间出现、瞬间消失的。现在高度与透明度**一起**动，裁切也不再溢出卡片。

**五、#13 下载完成后「立即下载」按钮还在。** 「已下载」的判断拿文件名里的版本号（`2.0.5`）
去比 API 给的 tag（`v2.0.5`），永远不相等。现在比较时忽略 `v` 前缀，已下过最新版就不再显示那个按钮
（下面那张「已下载」卡片里本来就有安装 / 重新下载 / 删除）。

**六、#15 更新渠道默认改为 GitHub**（仍可在更新页一键切回镜像）。

## [2.0.6] - 2026-09-28 (English)

### 📈 New: history charts and heart-rate logging

The history track detail page now has a chart panel with three series — **heart rate / speed / distance**. Each series can be toggled, and the whole panel can be hidden (a button on the control bar brings it back). A vertical cursor tracks the playback position, and the heart-rate row shows the day's min–max.

Track points now record heart rate, from exactly the same source as `HR=` in the beacon comment (BLE chest strap or Garmin LiveTrack). Only readings that actually exist are stored — a missing reading is stored as absent, not as 0 (0 would draw a line pinned to the floor and skew the average).

On performance: a day can hold 40,000 points, and redrawing three 40k-point polylines every frame visibly drops frames. So the curves are bucketed **once** when the page opens, down to 240 points (heart rate = mean of the readings in the bucket, speed = maximum, distance = last cumulative value). Heart-rate gaps are drawn as **breaks**, not interpolated lines. A day with no heart-rate data at all simply doesn't show that row.

### 🎧 New: selectable audio devices and a TX serial port on Windows

- The audio page now lets you pick the **playback and capture device**, instead of being stuck with the system default. This decides which sound card actually feeds the radio. Android/iOS don't show the picker — audio routing there is the OS's job, and a fake switch would only mislead.
- The TNC device page now lets you pick a **separate TX serial port**. The default is still one port for both directions; splitting them avoids two handles fighting over the same COM port on Windows (and supports the "one port in, one port out" wiring).

### 🐛 Fixes (GitHub issues #12, #13, #15, #16, #18, #19)

- **#19 — "Advanced" extras could not be cleared.** Altitude override, power, antenna height and gain all mean "don't send" when empty, but saving only *skipped* the write, so the previous value stayed on disk and came back after a restart. Clearing a field now removes the stored key.
- **#18 — a custom status was overwritten by the keep-alive frame.** The 15-second keep-alive (`APRSlocus CONNECT v…`) rewrites the station status shown on aprs.fi, so a user's own status lasted at most 15 seconds. A custom status is now re-sent right after the keep-alive frame (through a path that doesn't touch connection state or spam notifications).
- **#12 — the navigation bar covered buttons at the bottom of a page.** Android 15 forces edge-to-edge, so the window no longer reserves space for the navigation bar, and the last button on settings sub-pages and the update page became unreachable. Scrollable content now adds the navigation-bar inset at the bottom (which is 0 on systems that still reserve it, so nothing is double-padded).
- **#16 — expand/collapse flashed or snapped.** Only the outer frame was animating while the content appeared and disappeared instantly. Height and opacity now animate together, and the clip no longer overflows the card.
- **#13 — the download button stayed after the download finished.** The "already downloaded" check compared a version parsed from the file name (`2.0.5`) with the API tag (`v2.0.5`), which can never match. The comparison now ignores the `v` prefix, so the button disappears once the latest version is on disk (the "already downloaded" card already offers install / re-download / delete).
- **#15 — the update channel now defaults to GitHub** (the mirror is still one tap away on the update page).

## [2.0.5] - 2026-09-27

### 📡 修：PHG 在第三方侧其实没生效（2.0.4 的问题）

**一、2.0.4 的 PHG 读不出来 —— 这一版修好它。**

2.0.4 里填了「功率 / 天线高度 / 增益」之后，报文长这样：

```
BG7LZQ-2>APALOC,TCPIP*,qAC,T2FZ:!2155.17N/11052.40Eb000/000 PHG2130 /A=000033 Bat:22%
                                                         ↑ 扩展之间被空格分隔
```

用参考实现（aprslib）解这条报文，`phg` **完全缺失**、`PHG2130` 被当成普通备注文字 ——
也就是说第三方地图上看不到覆盖范围，这个功能等于没做。原因是**两个独立的坑**，只修一个都不够：

1. **数据扩展之间不能有空格**。APRS101 把 PHG、`/A=`、CsT 这些定义为**固定长度的数据扩展**，
   直接拼在符号之后、彼此不用空格分隔。真实台站都长这样：
   `!3155.21N/12016.69ErPHG1460/A=000071`。一旦在中间插空格，解析器只认得出最前面那一段。
2. **CsT 与 PHG 争同一个「注释开头」**。解析器（aprslib 的 `parse_data_extentions()`）先匹配
   `^\d{3}/\d{3}`，**一旦命中就只再看 DF 测向报文，根本不再去找 PHG**。所以哪怕紧贴，
   只要 `000/000` 排在 PHG 前面，PHG 照样读不出来。

修法：扩展块**整块紧贴**，且**位置让给 PHG** —— 填了 PHG 时 CsT 不再随位置报文发送。
修好后同一条报文：

```
BG7LZQ-2>APALOC,TCPIP*,qAC,T2FZ:!2155.17N/11052.40EbPHG2130/A=000033 Bat:22%
                                    ↑ 坐标+符号 紧贴 PHG，再紧贴 /A=，空格只在扩展块与备注之间
```

**二、一个要说明的取舍**：同时填了 PHG 的**移动台**，aprs.fi 上就没有速度/方位角了 ——
两者都要「注释开头」这一个位置，无法共存。PHG 描述的是固定天线安装，与移动台本不是一类台站；
想让速度/方位角被解析，只能不填 PHG。**没有填 PHG 的台站一切照旧**（已加回归测试钉住）。

**三、顺手把这类问题挡在发版之前**：信标报文的第三方兼容性测试已纳入 CI（Analyze 作业）——
它编译得过、analyze 也全绿，只有第三方解析器读不出来，所以只能靠测试守住。

> 如果你装了 2.0.4，**建议升级到 2.0.5**：2.0.4 的 PHG 在第三方侧不生效。

- [下载最新版](https://github.com/dariondong/APRSLocus/releases)
- [查看完整更新日志](https://github.com/dariondong/APRSLocus/blob/main/CHANGELOG.md)
- [反馈与建议](https://github.com/dariondong/APRSLocus/issues)

## [2.0.5] - 2026-09-27 (English)

### 📡 Fix: PHG never actually took effect for third parties (a 2.0.4 bug)

**1 · PHG was unreadable in 2.0.4 — this build fixes it.**

In 2.0.4, once power / antenna height / gain were filled in, the packet looked like this:

```
BG7LZQ-2>APALOC,TCPIP*,qAC,T2FZ:!2155.17N/11052.40Eb000/000 PHG2130 /A=000033 Bat:22%
                                                         ↑ the extensions are space-separated
```

Parsed with the reference implementation (aprslib), `phg` is **missing entirely** and `PHG2130` ends up
as ordinary comment text — which means third-party maps showed no coverage at all and the feature did
nothing. The cause was **two independent traps**, and fixing only one is not enough:

1. **Data extensions must not contain spaces.** APRS101 defines PHG, `/A=` and CsT as **fixed-length
   data extensions**, appended directly after the symbol with no separators between them. Real stations
   look like `!3155.21N/12016.69ErPHG1460/A=000071`. Insert a space in the middle and a parser only
   recognises the piece before it.
2. **CsT and PHG compete for the same "start of comment" slot.** Parsers (aprslib's
   `parse_data_extentions()`) match `^\d{3}/\d{3}` first and, **once it hits, only look for a DF report
   and never search for PHG at all**. So even when everything is glued together, PHG is still unreadable
   if `000/000` comes before it.

The fix: keep the extension block **glued together**, and **give the first slot to PHG** — when PHG is
present, CsT is no longer sent with the position packet. The same packet afterwards:

```
BG7LZQ-2>APALOC,TCPIP*,qAC,T2FZ:!2155.17N/11052.40EbPHG2130/A=000033 Bat:22%
                                    ↑ lat/lon+symbol glued to PHG, then /A=; spaces only between the block and the comment
```

**2 · One trade-off to be aware of**: a **mobile** station that also fills in PHG will no longer show
speed/bearing on aprs.fi — both need the single "start of comment" slot and cannot coexist. PHG
describes a fixed antenna installation, which is not the same kind of station as a mobile one; to have
speed/bearing parsed, PHG has to be left empty. **Stations that do not fill in PHG are unaffected**
(a regression test now pins this down).

**3 · Stopping this class of bug before release**: the beacon packet's third-party compatibility test
now runs in CI (the Analyze job) — the code compiles and analyze is green, and only a third-party parser
can tell that something is unreadable, so a test is the only guard.

> If you have 2.0.4 installed, **upgrading to 2.0.5 is recommended**: 2.0.4's PHG does not take effect
> for third parties.

- [Download the latest version](https://github.com/dariondong/APRSLocus/releases)
- [Full changelog](https://github.com/dariondong/APRSLocus/blob/main/CHANGELOG.md)
- [Feedback & suggestions](https://github.com/dariondong/APRSLocus/issues)

## [2.0.4] - 2026-09-27

### 📡 位置报文数据扩展（高度 / PHG）· 独立状态报文 · 若干修正

本版把此前因**版本号变更**被撤回的那批功能，去掉版本号变更后按正常流程重新合并，正式发布。

**一、位置报文数据扩展（PHG · APRS101 第 9 章）**：电台设置 → 台站备注 →「高级设置」里新增
功率（瓦）/ 天线高度（英尺）/ 增益（dB）。填任一项即附上固定 7 字节的 `PHGphgd`，留空即不发送。
量化编码照规范做了两件容易做错的事：功率**只取不超过实际值的最大档**（25 W 报 25、30 W 也只报
25 —— 报大了等于虚报覆盖范围），天线高度按 10×2ⁿ 英尺取档。设置页把**实际会被编进去的结果回显**
出来：量化过程用户看不见，不摆出来就无从知道到底发了什么。
报文里的位置照规范来：`PHGphgd` **紧跟符号**（`!坐标/符号` 之后，排在 `/A=` 海拔与其它备注文字之前），
与标准报文 `…:!2216.45N/11113.90ErPHG5950` 形状一致 —— 第三方解析器按「注释开头的数据扩展」识别
PHG，插在后面就读不出来了。

**二、高度（`/A=`）**：新增手填海拔，**留空跟随定位**（默认行为与之前完全一致）。
定位给的海拔在不少机型上不可用（无气压计、室内、只有网络定位），而台站的实际海拔是用户查得到
的确定值。设置页显示当前将发出的 `/A=aaaaaa` 片段；发送与回显走**同一个出口**，不会出现
「显示一个值、发出去的是另一个」。注意「天线高度」是 PHG 里**高于当地平均地面**的高度，
与这个**海拔**是两个量，不能互相替代。

**三、独立状态报文**：高级设置里可填状态文本，与位置报文共用一个「发射」按钮 ——
两者哪个有内容就发哪个，状态文本留空时发内置的 `APRSlocus CONNECT vX.Y.Z 平台` 在线帧。
状态报文是**独立一帧**（`>` 开头、不含坐标、不会移动你在 aprs.fi 上的位置），所以没有定位也能发。
发送时**一律直接读输入框的当前内容**，不依赖输入事件的时序 —— 中文输入法组合输入时曾出现
「明明填了，却发出默认帧」。收下来的状态报文（如中继台的 `Powered by …`）现在会落进台站。

**四、台站详情与地图信息窗**：台站详情新增一行**独立状态报文**（紫色 + 播报图标），
与「位置备注」分开显示 —— 两者来源不同（频点常写在位置备注里、设备来源常写在状态报文里），
混成一行就分不出哪个是哪个。此前这类文本只进数据包页的原文，台站详情里彻底看不到；
若台站只有状态包、位置包还没到，则不建台站（没有坐标的台站会被画到 (0,0)，比不显示更糟）。
地图标记信息窗新增**高度**、**位置备注**、**状态文本**三行，且**按需出现**而不是常驻占位 ——
绝大多数台站没有这些字段，常驻只会给出两行 `--`，把「没有」和「没收到」显示成同一个样子。

**五、其他修正**：

- **发射按钮会先查链路**：未连接时直接提示「请先连接链路」，不再静默只做本地记录、让人以为信号已发出；
- **填了 PHG 却没有定位时如实说明**：没坐标不能发位置包，回执会写明「带 PHG 的位置报文没能发出」；
- **状态报文用自己的连接文案**：此前只发状态帧时，界面却写着「位置已上报」；
- **地图页「距下次上报」的秒数每秒刷新**：此前只在有台站刷新时才动，没有流量时秒数会停住；
- **设备页「链路自检」不再出现两遍标题与副标题**；
- **手机电量开关保持在信标页「信标上报内容」**，默认值不变（上一版曾把它挪进「高级设置」，现已回原位）；
- 手填的这几项（功率 / 天线高度 / 增益 / 手填海拔 / 状态文本）都会进备份，换机不必重新照电台手打。

**六、致谢**：授予 **BH7GZB「开发人员」** —— 贡献代码：位置报文数据扩展（`/A=` 高度、
PHG 功率 / 天线高度 / 增益）与独立状态报文（收发、台站详情与地图信息窗显示）。
关于页「代码贡献」新增这一行，官网三语首页贡献者区与荣誉墙同步。

- [下载最新版](https://github.com/dariondong/APRSLocus/releases)
- [查看完整更新日志](https://github.com/dariondong/APRSLocus/blob/main/CHANGELOG.md)
- [反馈与建议](https://github.com/dariondong/APRSLocus/issues)

## [2.0.4] - 2026-09-27 (English)

### 📡 Position data extensions (altitude / PHG) · standalone status packets · fixes

This release ships the changes that had been withdrawn because of the **version-number change**:
with that change removed, they went back through the normal process and are released here.

**1 · Position packet data extension (PHG, APRS101 chapter 9)**: Radio settings → Station comment →
"Advanced" now takes power (W) / antenna height (ft) / gain (dB). Filling in any one of them appends
the fixed 7-byte `PHGphgd`; leaving them empty sends nothing. The encoding follows the two rules that
are easy to get wrong: power uses the **largest step that does not exceed the real value** (25 W
reports 25, and 30 W still reports 25 — over-reporting claims coverage you do not have), and antenna
height snaps to 10×2ⁿ feet. The settings page **echoes back what will actually be encoded**, because
quantisation is invisible and there would otherwise be no way to know what went out. In the packet the
extension sits where the spec puts it: `PHGphgd` comes **immediately after the symbol** (right after
`!lat/lon/symbol`, ahead of the `/A=` altitude and any other comment text), matching the standard
packet `…:!2216.45N/11113.90ErPHG5950` — third-party parsers look for PHG as a data extension at the
start of the comment, and reading it after other fields fails.

**2 · Altitude (`/A=`)**: a manually entered altitude overrides the fix, and **empty means "follow the
fix"**, so the default behaviour is exactly as before. The altitude a fix reports is unusable on plenty
of devices (no barometer, indoors, network-only positioning), while a station's actual altitude is a
known value the user can look up. The settings page shows the `/A=aaaaaa` fragment that will be sent,
and sending and the preview share **one source**, so what is displayed is what goes out. Note that the
antenna height above is the PHG height above **local average terrain** — a different quantity from this
**altitude**, and the two cannot stand in for each other.

**3 · Standalone status packets**: a status text can be entered in Advanced, sharing one "Transmit"
button with the position packet — whichever of the two has content is sent, and an empty status text
sends the built-in `APRSlocus CONNECT vX.Y.Z` online frame. A status packet is a **frame of its own**
(`>`-prefixed, carrying no coordinates, and it does not move you on aprs.fi), so it can be sent even
without a fix. Transmitting reads **the current contents of the field directly** instead of relying on
input-event timing — with an IME composing text the app used to send the default frame even though the
user had typed something. Received status text (a repeater's `Powered by …`) now lands on the station.

**4 · Station details and the map info window**: station details gained a line for the **standalone
status packet** (purple, with a megaphone icon), shown separately from the position comment — the two
come from different packets (frequencies usually live in the position comment, device provenance in the
status packet), and merging them makes it impossible to tell which is which. That text used to appear
only in the raw packet console and never on the station; and if only a status packet has arrived for a
station whose position packet has not, no station is created (a station without coordinates would be
drawn at (0,0), which is worse than not showing it). The map marker info window gained **altitude**,
**position comment** and **status text** lines, each appearing **only when present** rather than as a
permanent placeholder — few stations carry these fields, and placeholders would print two rows of `--`,
making "absent" and "not received" look identical.

**5 · Fixes in this build**:

- **The Transmit button checks the link first**: with no link it says "connect the link first" instead
  of silently recording locally and letting you think a signal went out;
- **PHG without a fix is reported honestly**: no coordinates means no position packet, and the receipt
  now says the position packet with PHG was not sent;
- **Status packets use their own connection text**: previously the banner claimed "position beacon
  sent" when only a status frame had gone out;
- **The map page's "next report in …" countdown ticks every second**: it used to move only when a
  station update arrived, so it froze whenever there was no traffic;
- **The device page's link self-test no longer shows its title and subtitle twice**;
- **The phone-battery switch stays on the beacon page** ("Beacon contents") with unchanged defaults
  (the previous build moved it into Advanced; it is back where it was);
- The manually entered values (power / antenna height / gain / altitude override / status text) are
  included in backups, so a new device does not mean retyping them from the radio.

**6 · Credits**: **BH7GZB** is awarded the **Developer** badge for contributing the position-packet
data extensions (the `/A=` altitude and the PHG power / antenna height / gain fields) and standalone
status packets (receiving, sending, and showing them on station details and the map info window). The
About page gains a matching line under "Code contributions", and the website's contributor section (all
three languages) and honor wall are updated too.

- [Download the latest version](https://github.com/dariondong/APRSLocus/releases)
- [Full changelog](https://github.com/dariondong/APRSLocus/blob/main/CHANGELOG.md)
- [Feedback & suggestions](https://github.com/dariondong/APRSLocus/issues)

## [2.0.2] - 2026-09-26

### 🗺️ 百度图源 · 纯网络定位 · 公告内嵌视频

**一、地图 · 新增百度图源**：加入「百度地图 / 百度卫星」。
百度不是 Web Mercator —— 它用 BD-09 坐标 + 自有多项式投影，且瓦片 y 轴朝北、
每级瓦片数不是 2^z。为此引入「按图源切换投影」：渲染、标记 / 轨迹、沉浸地图、
跟踪、历史回放、离线下载全部走同一套投影，标记与瓦片不再错开。

**二、定位 · 新增「纯网络」模式**：只用基站 / Wi-Fi（不注册 GPS），
适合没有 GPS 的设备，也用于极端省电。该模式下自动上报视为用户显式选择：
不必再开「强制接受网络定位自动上报」，并使用**专用固定间隔**（默认 300 秒、
可调）—— 网络没有可靠速度，智能信标的按速度 / 距离 / 转弯都不适用。
其余粗定位行为不变：GPS + 网络 的兜底点仍不写轨迹、默认不自动上报。

**三、公告**：应用内公告改为手写 Markdown（简中 / 繁中 / 英文），
新增 `@video` 内嵌视频（Android / iOS / macOS 内嵌播放；Windows / Linux / Web
回退为「在浏览器打开」）。旧版本读到 `@video` 那行只会当普通文字（仍是可点链接）。

**四、更新提醒**：启动后检查一次新版本，有新版弹提醒（每版本只提醒一次、可稍后）。

**五、修复**：
- 修 2.0.1 地图信息窗仍显示「点击查看」—— 之前只改了生成的 l10n 产物、漏改 ARB 源，构建时被覆盖；现已改到位（六语言）。
- Windows 构建：移除与当前工具链不兼容的 webview_windows，Windows 走外部浏览器打开。

- [下载最新版](https://github.com/dariondong/APRSLocus/releases)
- [查看完整更新日志](https://github.com/dariondong/APRSLocus/blob/main/CHANGELOG.md)
- [反馈与建议](https://github.com/dariondong/APRSLocus/issues)

## [2.0.2] - 2026-09-26 (English)

### 🗺️ Baidu map sources · network-only positioning · embedded video in notices

**1 · Map · new Baidu sources**: "Baidu Map" and "Baidu Satellite" are now available.
Baidu is not Web Mercator — it uses BD-09 coordinates plus its own polynomial
projection, its tile y-axis points north, and the tile count per level is not 2^z.
So a per-source projection was introduced: rendering, markers / tracks, the immersive
map, the tracker, track replay and offline downloads all use the same projection, and
markers no longer drift against the tiles.

**2 · Location · new "Network only" mode**: cell / Wi-Fi only (GPS is not registered);
for devices without GPS and for extreme battery saving. In this mode auto-beaconing is
treated as the user's explicit choice — there is no need to enable "force auto-beacon on
coarse fixes" — and it uses a **dedicated fixed interval** (default 300 s, configurable).
Network fixes have no reliable speed, so smart beaconing (speed / distance / turn) does
not apply. Other coarse-fix behaviour is unchanged: GPS + Network fallback fixes are
still never written to the track and do not auto-beacon by default.

**3 · Notices**: the in-app notice is now hand-written Markdown (Simplified Chinese /
Traditional Chinese / English) with an `@video` embed (in-app playback on Android /
iOS / macOS; Windows / Linux / Web fall back to "open in browser"). Older app versions
simply show that line as plain text (still a clickable link).

**4 · Update reminder**: on launch the app checks once for a new version and shows a
reminder dialog when one exists (once per version, dismissible).

**5 · Fixes**:
- The map info window no longer shows "Tap to view" (2.0.1 had only changed the
  generated l10n output and missed the ARB source, so the build reverted it); fixed in
  all six languages.
- Windows build: removed the webview_windows plugin, which is incompatible with the
  current toolchain; Windows opens such links in the external browser.

- [Download the latest version](https://github.com/dariondong/APRSLocus/releases)
- [Full changelog](https://github.com/dariondong/APRSLocus/blob/main/CHANGELOG.md)
- [Feedback & suggestions](https://github.com/dariondong/APRSLocus/issues)

## [2.0.1] - 2026-09-26

### 🔧 iOS 原生能力补齐 · 信标里程 · 交互打磨

**一、iOS 原生能力**：补上运动传感器（CoreMotion）—— 加速度计判断「真的在动」、指南针补正低速航向；
蓝牙心率带（CoreBluetooth，标准心率服务 0x180D，自动写 CCCD）与电量读取（UIDevice）；
声卡 TNC 的实时音频（AVAudioEngine，AFSK 采集 / 播放，发射时半双工暂停采集）。
心率 / 传感器 / 音频因此在 iOS 上真正可用。TNC / PKWDWPL 由于 iOS 不向第三方开放
经典蓝牙 SPP / USB 串口（仅 MFi 配件），保持置灰并给出原因，可改用 APRS-IS。

**二、信标与里程**：信标备注可选附带**本次里程**（`TRV:`，信标本次开启起）与
**累计总里程**（`ODO:`，跨重启累计、进备份），两个独立开关默认关。

**三、消息页**：修「单聊会话头部呼号被压窄、提前省略号」—— 原为 Flexible + Spacer 各分走一半宽度；
会话列表呼号改单行省略。

**四、地图**：台站信息窗提示由「点击查看」改为「双击信标查看更多」（六语言）。

**五、更新页**：主「立即下载」按钮上移到顶部版本卡（不用再滚到底部找）；
去掉顶部会被误当成下载按钮的向下箭头；新增扫光与线性进度动画。

**六、数据页**：新增「清除台站列表」独立选项 —— 只清收到的台站及其轨迹，
不动消息 / 日志 / 数据包，也不动「我的轨迹」。

- [下载最新版](https://github.com/dariondong/APRSLocus/releases)
- [查看完整更新日志](https://github.com/dariondong/APRSLocus/blob/main/CHANGELOG.md)
- [反馈与建议](https://github.com/dariondong/APRSLocus/issues)

## [2.0.1] - 2026-09-26 (English)

### 🔧 iOS native features · beacon mileage · interaction polish

**1 · iOS native features**: motion sensors (CoreMotion — accelerometer for "really moving", compass for
low-speed heading), Bluetooth heart-rate strap (CoreBluetooth, standard Heart Rate Service 0x180D with
an automatic CCCD write) and battery level (UIDevice), and real-time sound-card audio (AVAudioEngine,
AFSK capture/playback with a half-duplex pause while transmitting). Heart rate / sensors / audio are now
actually usable on iOS. TNC / PKWDWPL stay greyed out with an explanation because iOS does not expose
classic Bluetooth SPP / USB serial to third-party apps (MFi only); use APRS-IS instead.

**2 · Beacon & mileage**: the beacon comment can optionally carry **trip distance** (`TRV:`, since the
beacon was turned on this time) and **cumulative total distance** (`ODO:`, persisted across restarts and
included in backups) — two independent switches, off by default.

**3 · Messages**: fixed the single-chat header callsign being squeezed and ellipsized early (it used
Flexible + Spacer, which split the free space in half); the conversation-list callsign now truncates on
a single line.

**4 · Map**: the station info window hint changed from "Tap to view" to "Double-tap beacon for more"
(6 languages).

**5 · Update page**: the primary "Download now" button moved up into the top version card (no more
scrolling to the bottom to find it); the top arrow icon that looked like a download button is gone;
added a sheen sweep and linear progress animations.

**6 · Data page**: a separate "Clear station list" option — clears only the received stations and their
tracks, leaving messages / logs / packets and your own track untouched.

- [Download the latest version](https://github.com/dariondong/APRSLocus/releases)
- [Full changelog](https://github.com/dariondong/APRSLocus/blob/main/CHANGELOG.md)
- [Feedback & suggestions](https://github.com/dariondong/APRSLocus/issues)

## [2.0.0] - 2026-09-25

### 🚀 TOUCH SKY · 2.0 正式版：从纯网络到射频，从「看见」到「抵达」

**1.5.8 → 2.0，322 次更新。** 逐版细节在下方 v1.6.x 各条目里（v1.5.8 之后一路到
v1.6.177）；这里给出这一整段的总览 —— 也就是 2.0 这一路的全部脚印。

**一、界面 · 全新 UI 2.0**：以地图为基底的布局 —— 地图常驻整屏、其余内容装进可拖拽面板，
显示设置里可切回 1.0；底部悬浮胶囊导航（滑动指示胶囊）＋右上悬浮胶囊（天气 / 连接 / 定位）；
把手加大到 44px 且整页可拖；横屏在手机 / 平板 / 桌面三端统一为左栏 + 地图；
去掉顶部搜索框、返回键回到地图、补回天气与一键连接；16 个页面新增「首次进入小提示卡」。

**二、材质与主题**：新增磨砂玻璃（Acrylic）与云母（Mica）材质，另有「满血磨砂」档；
主题的颜色 / 图标 / 文字可自定义，支持背景图与导出 JSON（可带图）；
更多令牌、界面松紧与字体、分页签强调色；备份与恢复把设置与数据导出成一个 JSON。

**三、地图 · 沉浸地图**：多图源（高德 / 卫星 / 矢量免 Key / Carto / OSM / OpenTopo / Esri）；
新增沉浸地图页（导航风格，左侧附近台站）；台站筛选可应用到地图；离线地图按区域下载；
去掉聚合；历史轨迹回放（点进某天，动画重播）。

**四、台站与识别**：接入 aprs.org 官方设备库，自动识别厂商 / 型号 / 类别；
内置 37 个符号表、3571 个标准图标；台站操作菜单（收藏 / 复制呼号 / 删除）与 APRS.tv 查询；
APRSlocus 平台识别（不再一律归为手机 App）；
打点算法重做（旧帧、重复帧、错包与模糊位置都不再骗人）。

**五、消息与翻译**：单聊群聊统一会话 + ACK 确认；群聊重构（建群 / 邀请 / 成员 / 离开，no-ack 广播）；
聊天翻译接口从 4 家扩到 7 家，默认自动、默认走免费免密钥接口；
支持双向翻译、对照显示、发送前翻译、语言自动识别与记忆。

**六、连接与射频**：新增蓝牙 TNC（完整 KISS，真正修好「能收不能发」）与
音频声卡 TNC（AFSK 1200，手机 + 一根音频线即 TNC）；新增 PKWDWPL（Kenwood 航点，只收不发）与网关（iGate）；
多数据来源可同时接收、发射来源单独指定；配套链路自检；
修「TNC 与 PKWDWPL 同设备瓜分数据」与「音频发射对方解不出」。

**七、定位与信标**：iOS 原生定位、macOS 改原生定位；网络粗定位不再自动上报；自身定位静止防抖；
智能信标支持「按转弯」（先分清真拐弯与 GPS 抖动）与「按距离」打点；
轨迹采样细化并标出信标点；轨迹与数据包上限可配置。

**八、天气 · 传播 · 建议**：天气面板（实时 + 高低温 + 体感 + 湿度 / 气压 / 露点 / 风向 / 能见度 / 云量）；
业余无线电建议按「安全警示 > 注意 > 通联机会 > 操作提示」分级，含灰线、雨衰、结冰驻波、大气波导等结论；
短波 / 电离层传播逐波段日 / 夜条件，6m 单独预测。

**九、桌面小组件（Android）**：天气 + 业余无线电提示（4 档尺寸自适应）、短波传播组件、系统状态组件；
真实图标与图形 logo；支持缩放与暗黑模式；新增设计预览工具。

**十、数据 · 导出 · 备份**：ADIF 导出（频率可自定义、导出选项可选）；修导出路径与文件名；
数据包控制台（原始 / 解析、手动注入、分类筛选）；新增台站面板内的统计视图。

**十一、设备集成**：佳明 App 分享短链（gar.mn）与 LiveTrack；蓝牙心率带（BLE 0x180D）心率随信标上报；
设备页新增「其他数据来源」。

**十二、多语言与本地化**：界面语言增至 6 种（简体 / 繁體 / English / 日本語 / Indonesia / Español）；
多批中文硬编码清理；荣誉墙与赞助名单多语言化。

**十三、社区 · 荣誉 · 公告**：荣誉墙展示每枚徽章的获得条件，含「开发人员」「FIRST FIX · 至高荣誉」「早期成员」；
赞助墙补齐遗漏；应用内公告横幅取自官网 Markdown。

**十四、平台 · 性能 · 稳定**：iOS / macOS / 桌面三端支持与横屏打磨；
修「越用越卡」的 APRS-IS 重建 + socket 泄漏；磨砂玻璃与动态背景性能优化；大量回归测试与静态检查。

以及数不清的修复：关于页卡片贴住下个板块、底图切换面板弹不出来、图层面板点了没反应、
会话输入框藏底下、「在地图查看」不回地图、天气面板点空白关不掉……
它们共同构成了从 1.5.8 到 2.0 的 322 次更新。

> FIRST FIX 是起点，TOUCH SKY 是致意。2.0，是下一次出发。
> 天空很大，我们继续同行。

> 电波无限，感谢同行！73！
> APRSLocus 开发团队
> 2026 年 9 月 25 日

- [下载最新版](https://github.com/dariondong/APRSLocus/releases)
- [查看完整更新日志](https://github.com/dariondong/APRSLocus/blob/main/CHANGELOG.md)
- [反馈与建议](https://github.com/dariondong/APRSLocus/issues)

## [2.0.0] - 2026-09-25 (English)

### 🚀 TOUCH SKY · 2.0 — from network-only to radio, from "seeing" to "reaching"

**1.5.8 → 2.0, 322 updates.** The release-by-release detail lives in the v1.6.x entries
below (everything after v1.5.8 through v1.6.177); this entry is the overview of that whole
stretch — every step of the 2.0 journey.

**1 · UI 2.0**: a map-first layout — the map stays full-screen and everything else lives in
a draggable sheet, switchable back to 1.0 in Display settings; a floating bottom capsule nav
(sliding indicator) plus a top-right capsule (weather / connection / locate); a 44px grab
handle with full-page dragging; landscape unified across phone / tablet / desktop as a left
rail + map; the top search bar removed, back returns to the map, weather and one-tap connect
restored; 16 pages get a first-visit tip card.

**2 · Materials & themes**: new frosted glass (Acrylic) and mica materials plus a "full glass"
tier; theme colors / icons / text are editable, with background images and JSON export
(images included); more tokens, density and font controls, per-tab accents; backup & restore
exports settings and data as one JSON.

**3 · Map & immersive map**: many sources (AMap / satellite / vector without an API key /
Carto / OSM / OpenTopo / Esri); a new immersive map page (navigation style, nearby stations on
the left); station filters apply to the map; offline map downloads by region; clustering
removed; track replay (tap a day to replay it).

**4 · Stations & identification**: the aprs.org device database identifies vendor / model /
class; 37 symbol tables and 3571 icons built in; a station action menu (favorite / copy
callsign / delete) and APRS.tv lookup; APRSlocus platform identification (no longer just
"a phone app"); a rebuilt plotting algorithm so stale, duplicate, bad and fuzzy positions no
longer fool you.

**5 · Messaging & translation**: a unified chat and group list with ACK; group-chat refactor
(create / invite / members / leave, no-ack broadcast); translation providers grew from 4 to 7,
defaulting to auto and to a free keyless endpoint; two-way translation, side-by-side view,
translate-before-send, automatic language detection and memory.

**6 · Links & RF**: new Bluetooth TNC (full KISS — the real fix for "receives but will not
transmit") and sound-card TNC (AFSK 1200 — a phone plus one audio cable); new PKWDWPL (Kenwood
waypoints, receive-only) and iGate; several sources can receive at once with the transmit
source picked separately; a built-in link self-test; fixes for "TNC and PKWDWPL splitting one
device" and "on-air audio not decodable".

**7 · Positioning & beaconing**: native iOS and macOS location; coarse network fixes no longer
auto-beacon; stationary debounce for your own GPS; smart beaconing by turn (telling a real turn
from a GPS glitch) and by distance; finer track sampling with beacon dots; configurable track
and packet caps.

**8 · Weather · propagation · advice**: a weather panel (now + high/low + feels-like + humidity /
pressure / dew point / wind / visibility / cloud); ham advice ranked safety > caution >
opportunity > tip, covering the gray line, rain fade, icing SWR and ducting; HF/ionospheric
propagation with day/night per band and a separate 6m forecast.

**9 · Home-screen widgets (Android)**: weather + ham tips (4 adaptive sizes), an HF propagation
widget and a system-status widget; real icons and a graphic logo; scaling and dark mode; a
design preview tool.

**10 · Data · export · backup**: ADIF export (custom frequency, selectable options); export path
and filename fixes; a packet console (raw / parsed, manual inject, type filters); a stats view
inside the station panel.

**11 · Device integrations**: Garmin app share links (gar.mn) and LiveTrack; BLE heart-rate
straps (0x180D) with HR carried in the beacon; an "other data sources" entry on the device page.

**12 · Languages & localization**: six UI languages (Simplified / Traditional Chinese / English /
Japanese / Indonesian / Spanish); multiple rounds of hard-coded Chinese cleanup; the honor wall
and sponsors localized.

**13 · Community · honors · announcements**: the honor wall shows how to earn each badge,
including "Developer", "FIRST FIX · highest honor" and "early member"; the sponsors list filled
in; the in-app announcement banner comes straight from the website's Markdown.

**14 · Platforms · performance · stability**: iOS / macOS / desktop support and landscape polish;
a fix for the "slower the longer it runs" APRS-IS rebuild + socket leak; frosted-glass and
dynamic-background performance; plenty of regression tests and static checks.

Plus countless fixes: the About card spacing, the base-map panel not opening, the layer panel
not responding, the chat input hidden below, "view on map" not returning, the weather panel not
closing on an outside click… Together they make the 322 updates from 1.5.8 to 2.0.

> FIRST FIX is where we started; TOUCH SKY is a salute. 2.0 is the next departure.
> The sky is vast — let's keep going together.

> Radio waves never end — thanks for traveling with us! 73!
> The APRSLocus Team
> September 25, 2026

- [Download latest](https://github.com/dariondong/APRSLocus/releases)
- [View full changelog](https://github.com/dariondong/APRSLocus/blob/main/CHANGELOG.md)
- [Feedback & Suggestions](https://github.com/dariondong/APRSLocus/issues)

## [1.6.177] - 2026-09-25

### 📡 信标上报页新增「强制接受网络定位自动上报」（默认关）

用户要求：**在信标上报页面留一个按钮，可开启强制接受网络定位自动上报**。

这条需求动到的是一条**既有约定**：v1.6.163 起粗定位（网络 / 基站 / 被动）
**不自动上报** —— 粗点常偏几百米、还会原地漂，自动发出去等于向全网宣告一个错坐标，
收端看到的是一条乱跳的轨迹。当时的理由是充分的，但它漏了一类用户：
**手里这台设备根本没有 GPS**（平板、只有网络定位的机器、长期室内）。
对他们来说可选的位置只剩网络定位，一律不发等于「自动上报」这个功能整个不存在，
而界面上只写着「网络定位中 · 暂不自动上报」—— 他们没有任何办法把它打开。

现在信标上报页多了一个开关（默认关，位置就在那条「为什么没在报」的提示旁边）：

* **默认行为一个字没变**：关着时粗定位仍然不自动上报（老约定继续生效）；
* 打开后粗定位也会自动发射 —— 开关旁边常驻一句取舍说明（粗点偏差、
  什么场景才该开、以及**手动「立即上报」不受它影响**）；
* 打开且当前确实是粗点时，状态不再是普通的绿色倒计时，而是**单独一档**
  （`BeaconPhase.coarseForced`）：横杠、沉浸页、「我的位置」面板、设置页
  四处都显示「网络定位（粗）」—— 否则界面与 GPS 正常时一模一样，
  用户看不出「现在发出去的是个偏几百米的坐标」。

**关键取舍：这个开关只放开「自动上报」这一道闸**，位置质量闸一道都没动
（GPS 新鲜度、跳变上限、静止防抖滑窗、轨迹与历史台账、APRS-IS 过滤中心仍然把粗点
当噪声，粗点也仍然不许覆盖佳明给的位置）。也就是说它**不会**让地图与轨迹重新
「飞来飞去」—— 那正是 v1.6.163 修掉的东西。

落盘与备份都补上了（丢了它，换机后自动上报会静默变回「一直不报」，
而用户很可能正是因为设备没有 GPS 才需要它）。

**顺带抓出并修掉一个已经躺了很久的 l10n 产物缺陷**：新加的 l10n 形态检查（第 6 条）
第一次跑就报出 `beaconGarminNext` / `positionBeaconDetail` / `beaconAttachedHr` /
`hrLineHr` / `posSourceUsing` 五个带占位符的键，在**每一个语言类**里都存在**两份**：
gen-l10n 生成的那份是对的（`String x(String s) => "... $s"`），而被 `add_*_l10n.py`
追加的那份是 `String get x => "... {s}"` —— 同一个类里两个同名成员，是 Dart 的
duplicate_definition **编译错误**。它一直没被发现，因为 CI 的 `flutter pub get`
会按 arb 重新生成产物，把错的版本盖掉；而本机手动改完不重生成就会撞上。
五个键共 30 处重复成员已清掉（`lib/l10n/app_localizations*.dart`），生成脚本
`tool/add_l10n_keys.py` 也修成「带占位符就写**带参数的方法**」，并新增
`check_l10n_sync.py` 第 6 条把这个形态钉住（两个回归样本验过会报红）。

检查器：`tool/check_pos_quality.py` 里「粗点不许自动上报」那两条**改了判据**
（从「排除粗点」升级成「默认排除粗点，唯一例外是用户显式开关」——守的还是同一件事：
不许**代码**替用户默认把粗点发出去），另新增 11 条（`coarseForced` 独立成档、
开关不许顺手放宽三道位置质量闸、开关要落盘 + 进备份、以及**接线**三条：
页面上真有这个控件 / `onChanged` 真接了 setter / 强制档在页面上真有如实提示）。
11 个回归样本全部验过会报红。新增行为测试 `test/beacon_coarse_force_test.dart`
并接进 CI（默认不发 / 打开后真的能发 / 独立成档 / GPS 回来后归位 / 关掉立刻生效）。

## [1.6.177] - 2026-09-25 (English)

### 📡 New switch on the beacon page: "beacon network (coarse) fixes anyway" (off by default)

User request: **put a button on the beacon-reporting page that enables force-accepting
network location for automatic reports**.

This touches an **existing rule**: since v1.6.163, coarse fixes (network / cell / passive)
are **not beaconed automatically** - they are often hundreds of metres off and drift in
place, so beaconing one announces a wrong coordinate to everyone and the receiver sees a
track that jumps around. That reasoning was sound, but it missed a class of users: **devices
with no GPS at all** (tablets, network-only machines, long spells indoors). For them the
only available position is the network one, so "never beacon it" means the auto-beacon
feature simply does not exist - and the UI just said "Network fix - auto beacon paused",
with no way to change it.

The beacon page now has a switch for it (off by default, sitting right next to the
explanation of why nothing is being sent):

* **the default behaviour is unchanged** - with the switch off, coarse fixes are still not
  beaconed (the old rule still applies);
* with it on, coarse fixes do get beaconed - and a permanent note next to the switch
  spells out the trade-off (how far off coarse fixes are, when it is worth enabling, and
  that manual "beacon now" is unaffected);
* when the switch is on *and the current fix really is coarse*, the status is no longer an
  ordinary green countdown but a **separate phase** (`BeaconPhase.coarseForced`): the map
  bar, immersive page, "my position" panel and settings page all say "network (coarse)"
  - otherwise the UI looks exactly like a normal GPS beacon and the user cannot tell that
  what is going out is a coordinate that may be hundreds of metres off.

**The key trade-off: this switch only opens the auto-beacon gate.** Not one position-quality
gate was touched (GPS freshness, jump limit, stationary smoothing window, own track and
history log, APRS-IS filter centre all still treat coarse points as noise, and a coarse
point still may not overwrite a Garmin position). So it does **not** bring back the
"marker flying around" behaviour - that was what v1.6.163 fixed.

Persistence and backup were updated too (lose the flag and, after switching devices, auto
beaconing silently reverts to "never" - and the user quite likely needs it precisely
because their device has no GPS).

**A long-standing l10n product defect was found and fixed on the way**: the new l10n
shape rule (no. 6) reported on its very first run that five placeholder keys -
`beaconGarminNext`, `positionBeaconDetail`, `beaconAttachedHr`, `hrLineHr` and
`posSourceUsing` - exist **twice** in **every language class**: the gen-l10n one is correct
(`String x(String s) => "... $s"`), while the copy appended by `add_*_l10n.py` is
`String get x => "... {s}"`. Two members with the same name in one class is Dart's
duplicate_definition, i.e. a **compile error**. It went unnoticed because CI's
`flutter pub get` regenerates the products from the arb files and overwrites the bad
version; only a local build that does *not* regenerate hits it. All 30 duplicate members
(5 keys x 6 language classes) were removed from `lib/l10n/app_localizations*.dart`, the
generator `tool/add_l10n_keys.py` now emits a **method with parameters** whenever a key has
placeholders, and rule 6 in `check_l10n_sync.py` pins that shape down (verified with two
regression samples).

Checker: the two "coarse points must not be auto-beaconed" rules in
`tool/check_pos_quality.py` had their **criteria changed** (from "exclude coarse points" to
"exclude coarse points by default, the only exception being the user's explicit switch" -
guarding the same thing: the *code* must not decide on the user's behalf to send a coarse
point out). Eleven more rules were added (`coarseForced` as its own phase, the switch must
not relax any of the three position-quality gates, the flag must be persisted and backed
up, plus three **wiring** rules: the control really is on the page / `onChanged` really is
wired to the setter / the forced phase really produces an honest note there). All 11
regression samples were verified to go red. A new behaviour test,
`test/beacon_coarse_force_test.dart`, was added to CI (off by default / really beacons when
on / separate phase / returns to normal once GPS is back / switching off takes effect
immediately).

## [1.6.176] - 2026-09-25

### 📐 2.0 横屏重做：借 1.0 的骨架（用户：「2.0 横屏没有 1.0 横屏好看」）

上一版 2.0 横屏是「地图整屏 + 左侧 70px 图标竖条 + 半透明内容面板」。按用户这句话
复盘，翻出三条**结构**原因（都不是配色问题）：

* **竖条只有 70px、只有图标**：没有 Logo、没有标题、没有「我的位置」，而 1.0 的侧栏
  （120~232px）三样都有 —— 它单薄得不像导航，像一排临时按钮；
* **竖条形态会变**：选「地图」时它是一小条**垂直居中飘着**的卡，展开后变通高。
  导航是「永远在同一个地方」的东西，它却有两个位置；
* **内容面板半透明、背后就是地图**：文字与瓦片叠在一起发灰发脏，而 1.0 的内容区是
  实底；顶栏只剩右上角一簇胶囊，屏幕上沿整条空着 —— 没有骨架。

这一版把 1.0 的三样东西借过来，同时**保留 2.0 的身份**（地图仍是铺满整屏的底，
只是左侧被实底的工作区盖住）：

* 左侧导航 **108 / 232 两档**（矮横屏 / 高窗口），**贴顶通高**，图标与文字**横排**
  （与 1.0 侧栏同一形态）；高窗口下底部还带「我的位置」面板，而且它与 1.0 的侧栏
  **共用同一份**（新文件 `lib/my_panel.dart`）—— 不是抄一份；
* **顶栏横贯一条**：浅底 + 下沿分隔线，左端当前页标题、右端原来那簇胶囊；
* 竖条与内容面板都是**实底**（与 1.0 的侧栏/顶栏同一个色），瓦片不再从字底下透出来。

地图仍是 `Positioned.fill`：左侧被工作区盖住的部分看不见，但**图幅没有被压缩** ——
平移/缩放不变形是 2.0 相对 1.0 的实质好处，这一版保住了。

顺带把「同一个东西两处各写一份」的苗头收掉两处：`_navItem` 的两种形态（底部导航竖排 /
横屏竖条横排）与未读角标都收敛成一份。

检查器：`tool/check_landscape_layout.py` 第 4 条**换了意图** —— 老判据守的是「收起时
竖条卡收缩得对」（`IntrinsicHeight`），而新设计的要求是「根本不该收缩」（贴顶通高），
旧判据守的东西整个消失；文件头写清了为什么换，免得下一个人以为检查器不认识
`IntrinsicHeight` 了、顺手加回去。另新增 6 条（竖条宽度档位 / 品牌行 / 横排导航 /
共用角标 / 共用「我的位置」面板 / 顶栏横贯含标题与分隔线 / 内容面板实底），
16 个回归样本全部验过会报红 —— **其中 3 条样本当场抓出我自己刚写的假通过**
（子串匹配、`or` 短路、扫描窗口被另一个同类调用填满），已逐条修掉。

## [1.6.176] - 2026-09-25 (English)

### 📐 2.0 landscape rebuilt on 1.0's frame ("2.0 landscape doesn't look as good as 1.0")

The previous 2.0 landscape was "full-screen map + a 70px icon rail on the left + a
translucent content pane". Going back through the complaint turned up three **structural**
causes - none of them about colour:

* **The rail was 70px wide with icons only**: no logo, no title, no "my position" - while
  1.0's sidebar (120-232px) has all three. It read as a row of temporary buttons, not as
  navigation;
* **The rail had two different shapes**: on the map tab it was a small card floating
  **vertically centred**, and once expanded it became full height. Navigation is the one
  thing that should always be in the same place;
* **The pane was translucent over the map**: text and map tiles layered on top of each
  other, going grey and muddy, where 1.0's content area is solid; and the top bar was just
  a cluster of pills in the top-right corner, leaving the whole top edge empty - no frame.

This version borrows 1.0's three pieces while keeping 2.0's identity (the map is still the
base, filling the screen - the left side is simply covered by a solid workspace):

* the left rail is now **two stops, 108 / 232** (short landscape / tall window), **pinned
  to the top and full height**, with icon **beside** label (same shape as 1.0's sidebar);
  tall windows also get the "my position" panel at the bottom - and it is the **same
  widget** 1.0's sidebar uses (new file `lib/my_panel.dart`), not a copy;
* **one full-width top bar**: light fill, a hairline along its bottom edge, the current
  page title on the left and the existing pill cluster on the right;
* the rail and the pane are both **solid** (the same colour 1.0's sidebar/top bar use), so
  tiles no longer show through the text.

The map is still `Positioned.fill`: the part under the workspace is hidden, but the **map
itself is never squeezed** - pan/zoom stay undistorted, which is 2.0's real advantage over
1.0, and this version keeps it.

Two more "one thing written twice" risks were closed on the way: the nav item's two shapes
(stacked for the bottom bar, side-by-side for the rail) and the unread badge are now a
single implementation each.

Checker: rule 4 in `tool/check_landscape_layout.py` had its **intent changed** - the old
rule guarded "the collapsed rail card shrinks correctly" (`IntrinsicHeight`), but the new
design requires that it never shrinks at all (pinned, full height), so what the old rule
guarded no longer exists. The file header records why, so the next person doesn't just see
"the checker no longer understands IntrinsicHeight" and put it back. Six more rules were
added (rail width stops / brand row / horizontal nav items / shared unread badge / shared
"my position" panel / full-width top bar with title and hairline / solid pane), and all 16
regression samples were verified to go red - **three of those samples immediately caught
false passes in the rules I had just written** (substring match, `or` short-circuit, and a
scan window filled by another call of the same kind); each was fixed.

## [1.6.175] - 2026-09-24

### 📡 TNC/射频：第三方包（DTI `}`）没解包 —— 消息被当成「位置」，消息页一条也收不到 / Unwrapping third-party packets

用户反馈（TNC 模式）：数据包列表里那几条**明明是消息**，却标着绿色的「位置」，
消息页也一条收不到。原文长这样：

    LX0WX-13>APMI06,TCPIP,LX0WX-13*:}BG7LZQ-2>APALOC,TCPIP,LX0WX-13*::LX6FB-15 :I received it.{5224
    └──────── 外层：射频上是谁发的这条 ────────┘└────────── 内层：真正的报文 ──────────┘

信息字段以 `}` 开头 = APRS 的**第三方包**（DTI `}`）：`}` 后面是**另一条完整的报文**
（`SRC>DEST,PATH:info`）。iGate 把互联网上的报文转到射频、中继台之间互转时大量使用，
所以射频上遇到的并不都是「一条报文明文」。截图里那句 `[via APMI06,` 正好断在信息栏
80 字上限处，与这个读法逐字吻合（不解包时信息栏显示的是内层原文 + 外层路径）。

以前不认内层，于是一整类报文被吃掉：

* 内层是消息 → 落到默认类型「位置」：数据包页把消息标成位置，**消息页一条也收不到**
  （也就不会回 ack，发信方以为没送到）；
* 内层是位置包 → 更彻底：内层台站根本不上图（图标、轨迹、详情页都没有）。

现在 `}` 解包后**整条流水线按内层走**（类型判定、发信台、消息与 ack、台站与轨迹全用
内层），外层只把「谁转递的」写进信息栏（`· [转递 LX0WX-13]`）；「原始」模式与长按
复制里仍是那条**真正收到**的外层报文。

三件必须说清的事：

1. **只按内层重算，不改外层**：射频上「听到过」的是外层发射台（双向网关据此判断一条
   互联网消息值不值得占射频时隙），拿内层台去记会让网关把消息发在没人听的链路上，
   所以 `_noteHeard` 仍用外层。
2. **层数上限 3 层，且每层都要求内层确实是 TNC2**（缺 `>` 或 `:` 就原样保留外层）：
   既不会把「正文里恰好以 `}` 开头」的正常报文吃掉，也不会为畸形套娃失控。
3. **只入列表一条**（内层那条）：外层再单独入一条会凭空多算一个「收包数」。

顺带修掉同一个坑的另一半：`;` 对象报告以前也落到默认的「位置」，于是数据包页的
「对象」筛选**永远筛不出东西**（截图里第 4 条 `;145.5875D*131532z4939.25N/…` 就是）。

同一批改动还收掉了一处**同类偏差**：数据包页的「手动注入」工具自己写了一份类型表，
也不会把注入的消息放进会话列表 —— 同一个包注入时显示「未知」、真机显示「消息」。
现在接收路径与注入工具共用同一个类型出口（`_packetType`），注入一条消息也会进消息页
（这个工具本就是「手动模拟接收」）。**这是新加的 CI 测试当场抓出来的**：6 条断言里
红了 4 条，全是「同一个东西两处各写一份」这个老毛病。

回归测试 `test/third_party_packet_test.dart`（截图原文的分类、发给本机的消息进列表、
内层位置包上台站、畸形内层原样保留、两层套娃）；`_splitTnc2Header` / `_unwrapThirdParty`
另用真实代码文本跑了 13 条断言（本机 `dart run`，含 5 层套娃不失控、普通包不受影响）。

## [1.6.175] - 2026-09-24 (English)

### 📡 TNC/RF: third-party packets (DTI `}`) were never unwrapped — a message showed up as "position"

User report (TNC mode): entries in the packet list that are plainly messages carried the green
"position" tag, and none of them reached the message page. The line looks like this:

    LX0WX-13>APMI06,TCPIP,LX0WX-13*:}BG7LZQ-2>APALOC,TCPIP,LX0WX-13*::LX6FB-15 :I received it.{5224
    +------- outer: who transmitted it on RF -------++----------- inner: the real packet -----------+

An info field starting with `}` is an APRS **third-party packet** (DTI `}`): everything after
`}` is **another complete packet** (`SRC>DEST,PATH:info`). iGates use this whenever they put an
internet packet on the air, and digipeaters use it when relaying, so what arrives on RF is not
always "one plain packet". The `[via APMI06,` in the screenshot stops exactly at the info
field's 80-character cap, which matches this reading character for character (without unwrapping
the info field shows the inner text plus the outer path).

The inner packet used to be ignored, and that swallowed a whole class of traffic:

* inner is a message -> it fell through to the default type "position": the packet list tagged a
  message as position and **nothing reached the message page** (so no ack was sent either, and
  the sender assumed it never arrived);
* inner is a position -> worse: the inner station never appeared on the map at all.

Now the `}` is unwrapped and **the whole pipeline runs on the inner packet** (type, sender,
messages and acks, stations and tracks), while the outer frame only contributes a note in the
info field (`· [relayed by LX0WX-13]`). "Raw" mode and long-press copy still show the outer
packet — the bytes actually received.

Three things worth spelling out:

1. **Only the inner packet is re-derived; the outer one is untouched.** What was "heard on RF" is
   the outer transmitter (the two-way gateway uses that to decide whether an internet message is
   worth a time slot), so `_noteHeard` still records the outer call.
2. **Depth is capped at 3, and every level must actually be TNC2** (missing `>` or `:` means the
   outer packet is kept as-is): a normal packet whose text merely starts with `}` is never
   eaten, and malformed nesting can't run away.
3. **Only one entry is pushed** (the inner one): adding the outer one as well would inflate the
   received-packet counter out of thin air.

While in there, the other half of the same hole: `;` object reports also used to fall through to
"position", which made the packet page's "object" filter **match nothing, ever** (the 4th entry
in the screenshot, `;145.5875D*131532z4939.25N/…`, is one of those).

The same batch also closed one more instance of the same drift: the packet page's "manual inject"
tool had its own copy of the type table and never put an injected message into the conversation
list, so the very same packet read "unknown" when injected and "message" on the air. Both paths
now share a single classifier (`_packetType`), and injecting a message reaches the message page
too - which is what "simulate reception" was always supposed to mean. The brand-new CI test
caught this on its first run: 4 of its 6 assertions went red, all of them the same "two copies
of one thing" disease.

Regression test `test/third_party_packet_test.dart` (classification of the screenshot's line, a
message addressed to us reaching the message list, the inner position packet becoming a station,
a malformed inner packet being preserved, two-level nesting). The `_splitTnc2Header` /
`_unwrapThirdParty` code text itself was run against 13 assertions locally (`dart run`), including
5-level nesting not running away and normal packets being unaffected.

## [1.6.174] - 2026-09-24

### 📡 转弯打点：先分清「真的拐了」和「GPS 胡说」 / Turn-based beaconing: tell a real turn from a GPS glitch

智能信标里那条「航向变化超过 N 度就补一个点」的判据（v1.6.156 加的）有一个前提一直
没人管：**「当前航向」是不是真的**。手机给的 course 在多径反射、低速、地库出口这些时候
会一帧跳几十度，而判据把它当成一次真实转向。

用 `tool/sim_turn_dot.py`（新增，已进 CI）把这件事量了一下 —— 城市档（60s · 400m · 45°）
跑 16 分钟 1Hz 的仿真：

* **城市直路：旧算法发了 19 个转弯补点**，而那条路是直的，补点让弦高改善**为 0** ——
  19 次发射全是白发的（APRS 是共享信道）；
* 更糟的是发完之后 `基准航向 ← 当前航向`，野值被钉成新基准，真实航向与它差 60°，
  回正后还会再触发一次 —— 一次野值换两个点。

现在多了一层 `lib/turn_dot.dart`：**只把物理上不可能的一帧航向丢掉**（一帧就转
40°/秒以上 ≈ 20 m/s 下横向 14 m/s²，远超轮胎能给的附着），取替代、也不改判据本身。

同一组仿真里：直路 19 个 → **0 个**；发卡弯平均弦高 14.0m → 9.9m（点数不变）；
连续弯、高速匝道、S 弯的弦高都不退化，也没有多花信道。

**没做**什么，以及为什么（都是仿真里被数据否掉的，不是没想到）：

* **不做航向平滑**：3 点中位数会把一个 50° 的 S 弯峰值削到约 44° —— 恰好掉到用户设的
  45° 之下，**整个弯一个点都不补**。「转过 45° 就补报」这句话得算数。
* **不做连续确认**：30° 的出口匝道配 30° 阈值，超阈值的帧只有一帧，要求连续两帧就
  再也补不上点。
* **不做峰值锁存**：它把补点推到闸门打开那一刻，点落在弯**之后** —— 发卡弯平均弦高
  从 8.0m 坏到 22.4m。
* **不动 20 秒闸门**：5s/10s/20s 都试过，收紧它只在连续弯上多花信道，弦高没有改善。

两件**必须**做对的小事，都写在代码里：

1. **连续丢帧要有上限**（`maxDrops`）。一个持续超过 40°/秒的**真实**转向会让每一帧都
   相对「上一个可信值」超限 —— 不设上限就会**永久失明**（仿真里发卡弯从 21 个点掉到
   10 个、平均弦高翻倍）。
2. **基准航向取「上一个可信航向」**，不是调用方手里的原始航向 —— 否则发送那一刻的
   野值会被钉成新基准，与「丢帧」是同一件事的两面。

门限是**按秒折算**的（40°/秒 × 距上一帧的秒数），所以佳明那种十几秒一个点的稀疏序列
不会被误杀（也不会受它保护）；阈值 40 的两侧都有依据：25° 会把真实转向（发卡弯
22.5°/秒 + σ=7° 噪声）一起丢掉，60° 会正好放行 60° 的野值。

检查器：`tool/check_beacon_track.py` 增补 6 条（门**用在判断里**、丢帧上限、基准取可信
航向、180° 环绕折算搬到了新文件、两条路径都要喂样本、发送后要复位），全部按
「必须会报红」用回归样本验过。

---

## [1.6.174] - 2026-09-24 (English)

### 📡 Turn-based beaconing: tell a real turn from a GPS glitch

Smart beaconing has had a "beacon after turning more than N degrees" criterion since v1.6.156.
It rests on an assumption nobody checked: **is "the current heading" real?** The heading the
phone reports jumps by tens of degrees on multipath, at low speed, and at garage exits — and the
criterion happily treats that as a genuine turn.

A new simulation (`tool/sim_turn_dot.py`, now in CI) puts numbers on it. City tier
(60 s · 400 m · 45°), 16 minutes at 1 Hz:

* **A straight city road: the old criterion emitted 19 turn dots**, on a road where the sag
  improvement was **exactly zero** — 19 transmissions that carried nothing (APRS is a shared
  channel).
* Worse, each send then did `reference heading ← current heading`, so the glitch got nailed down
  as the new reference; when the heading snapped back it differed by 60° and triggered again.
  One glitch, two dots.

There is now a small layer, `lib/turn_dot.dart`, that **discards the frames that are physically
impossible** (more than 40°/s in one frame ≈ 14 m/s² lateral at 20 m/s, well beyond tyre grip).
It replaces nothing and changes no threshold.

In the same simulation: straight road 19 → **0**; hairpin mean sag 14.0 m → 9.9 m (same dot
count); the winding-road, motorway-ramp and S-curve cases neither regress nor spend more channel.

**What was deliberately not done** (each rejected by data, not by taste):

* **No smoothing**: a 3-point median flattens a 50° S-curve to about 44° — just under the user's
  45° setting, so the whole curve gets **no dot at all**. "Beacon after turning 45°" has to mean
  what it says.
* **No run-length confirmation**: for a 30° ramp exit with a 30° threshold only one frame exceeds
  the threshold, so requiring two consecutive frames loses the dot entirely.
* **No peak latch**: it defers the dot to the moment the rate gate opens, which lands it *after*
  the corner (hairpin mean sag 8.0 m → 22.4 m).
* **The 20 s gate is unchanged**: 5/10/20 s were all tried; tightening it only spends more channel
  on winding roads, with no accuracy gain.

Two small things that **must** be right (both documented in the code):

1. **Consecutive drops need a ceiling** (`maxDrops`). A *real* sustained turn above 40°/s makes
   every frame exceed the limit against the last trusted value — without a ceiling the detector is
   **blinded forever** (hairpin dots 21 → 10 in the simulation, mean sag doubled).
2. **The reference heading is the last *trusted* heading**, not whatever the caller holds —
   otherwise a glitch that happens to coincide with a send becomes the new reference. That is the
   same failure the gate exists to prevent.

The limit is scaled by elapsed time (40°/s × seconds since the previous frame), so Garmin's
sparse points (one every 10–60 s) are neither rejected nor protected. The value 40 has evidence
on both sides: 25° throws away real turns (hairpin 22.5°/s plus σ=7° of noise), while 60° lets
60° glitches straight through.

Checks: `tool/check_beacon_track.py` gained six assertions (the gate **used in the comparison**,
the drop ceiling, the trusted-reference rule, the 180° wrap moved to the new file, both feed
paths, and the reset after a send) — each verified to go red on a regression sample.

---

## [1.6.173] - 2026-09-24

### 🐞 佳明页：不会自动填充、没有确定按钮、看不出生效了没有 / Garmin page: no auto-fill, no confirm button, no status

用户实测反馈三条（原话：「它也不会自动填充」「我也不知道他生效了没有，都没有一个确定按钮，
和状态显示」）。三条都属实，逐条改：

1. **自动填充**：链接框原来只在 `initState` 读一次 `state.garminUrl` —— 分享进来时页面
   **已经开着**（或顺序反过来）时，文本框永远停在旧内容。现在监听 state 同步进文本框
   （正在手动编辑时不覆盖），并显示一行**「已自动填入分享链接」**让用户知道发生了。
2. **确定按钮**：原来只有一个 `Switch`，标签还写着「追踪中」—— 那是**状态**不是**动作**，
   用户根本不知道点了会不会生效。现在换成明确的 `[开始追踪]` 主按钮 + `[停止追踪]`。
3. **状态显示**：新增状态卡 —— **未开启追踪** / **追踪中**（含已转发点数、最后更新时间）/
   **抓取失败**（含原因）；链接框下面还会实时显示**链接有效**或格式不对。

顺带：分享到达的提示从默认 4 秒延长到 **8 秒**（带「去设置」按钮）—— 那是一条
「刚刚发生了什么 + 去哪儿看」的通知，4 秒常常还没读完就消失了。

（另附核实：用户给的短链 `gar.mn/RKE070EQgn` 用抽取函数实测**能正确识别**，
所以问题确实在页面本身，不在链接解析。）

---

## [1.6.173] - 2026-09-24 (English)

### 🐞 Garmin page: no auto-fill, no confirm button, no status

Three things reported from a real device — "it doesn't auto-fill either", "I can't tell whether it
took effect; there's no confirm button and no status display". All three were true:

1. **Auto-fill**: the URL field only read `state.garminUrl` once in `initState`, so when a share
   arrived **while the page was already open** (or in the reverse order) the field stayed on stale
   content. It now follows the state (without clobbering what you are typing) and shows a
   **"Share link filled in automatically"** line so you can see that it happened.
2. **A confirm button**: there used to be only a `Switch` labelled "Tracking" — a *state*, not an
   *action*, so there was no way to tell whether tapping it did anything. It is now an explicit
   **[Start tracking]** primary button plus **[Stop tracking]**.
3. **A status display**: a new status card — **Not tracking** / **Tracking** (with forwarded-point
   count and last update time) / **Fetch failed** (with the reason); the field also shows
   **Link is valid** or the format error live as you type.

Also: the "share received" toast now lasts **8 s** instead of the default 4 (it carries an "Open
settings" action) — 4 s was often gone before it could be read.

(For the record: the short link the user sent, `gar.mn/RKE070EQgn`, **does** parse correctly with
the extractor — so the problem really was the page, not link parsing.)

---


## [1.6.172] - 2026-09-24

### 🐞 关于页名片卡贴住下个板块 + 位置来源「听谁的」说清楚 / About card spacing + a single source-of-truth for the position source

**关于页：名片卡与下面板块靠太近。** 名片卡下面**直接**就是「代码贡献」的节标题（间距 0），
看着像黏在一起。现在留 22 —— 与其它节之间的间距一致（节间距本来就是 22）。

**位置来源「不重复了吗？听谁的？」** 用户问得对，这是一个**真实的表述缺陷**：界面把来源
拆成两半说 —— 定位上报页写「定位 / 模拟位置」、设备页写「手机 GPS / 佳明」—— 于是
「定位」和「手机 GPS」看着像两件不同的事，而佳明只在一边出现。
**代码里的优先级一直只有一处**（`_onFix` 开头那两道 return），现在把它做成单一出口并在
两处都写明：

1. `AppState.positionSourceNow`（新枚举 `PositionSourceNow`）是唯一判断：
   **模拟/手动位置 › 佳明（手表有实时数据时）› 手机 GPS**；
2. 定位上报页的那个选项**改名成「手机 GPS」**（与设备页同名，不再叫「定位」），
   并在卡片里加一句优先级说明 + 一行「当前使用：…」（读同一个 getter）；
3. 设备页的「位置来源」也显示同一句优先级 —— 两处文案同一份，不会各说一套。

---

## [1.6.172] - 2026-09-24 (English)

### 🐞 About card was touching the next section; and the position source now has one source of truth

**About page: the name card sat flush against the next section.** Right under the card came the
"Code contributions" header with **zero** gap, so they read as one glued block. It is now 22 — the
same gap the other sections already use.

**"Isn't the position source duplicated? Which one wins?"** Fair question, and it exposed a real
wording defect: the UI described the source in two halves — the beacon page said "Location /
Simulated", the Devices page said "Phone GPS / Garmin" — so "Location" and "Phone GPS" looked like
two different things, and Garmin only appeared on one side. **The actual priority has always lived
in exactly one place** (`_onFix`'s two early returns). It is now a single exported getter, stated in
both places:

1. `AppState.positionSourceNow` (new `PositionSourceNow` enum) is the only decision:
   **simulated/manual › Garmin (while the watch has live data) › phone GPS**;
2. the beacon page's option is **renamed to "Phone GPS"** (same name as on the Devices page — it no
   longer says "Location"), with the priority line plus an "In use now: …" row reading the same
   getter;
3. the Devices page's position-source card shows the same priority sentence — one string, two
   places, so they cannot drift apart.

---


## [1.6.171] - 2026-09-24

### 🐞 佳明分享「有时候行有时候不行」+ 冷启动毫无反馈 / Garmin share: flaky receive + no feedback on cold start

用户报「佳明跟踪的识别还是不够强壮，有时候是这个（长链）有时候短的；跳转之后还是没有反馈」。
先实测**链接抽取本身没问题**（长链 / 短链 / 整段分享文本 7/7 全对），真正的原因是三处：

1. **取分享文本只读 `EXTRA_TEXT`** → 不少应用（部分佳明版本、浏览器、笔记类）把文本放在
   `intent.clipData` 里，`extras` 读到 null 就**整条静默**（什么都不发生）。这正是
   「有时候行、有时候不行」的机制 —— 取决于那一次分享走了哪条路径。
   现加 `clipData` 兜底（`getItemAt(0)` + `coerceToText`）。
2. **读不到文本时直接静默 return** → 用户点了分享既没有提示也没有日志可查。
   现在照样推一次（空串），由 Dart 侧如实提示「没有找到佳明链接」。
3. **冷启动竞态 → 完全没有反馈**（就是「跳转之后还是没有反馈」）：`AppState` 在
   `_AppState` 的字段初始化时就构造（**早于**外壳 `initState`），而 `ensureInit()` 里那次
   `takePendingSharedText` 的平台往返可能**更早**返回 —— 那一刻 `onGarminShared` 还是 null，
   回调直接丢了。现在改成「有回调就调、没回调就**存进 state**」，两套外壳在 `initState`
   里主动 `consumeShareNotice()` 取一次再提示。

顺带把识别放宽：短链码**长度不限 + 大小写不敏感**（原来写死 `{4,32}`，佳明换码长或码里
带大写就会静默失配）。

---

## [1.6.171] - 2026-09-24 (English)

### 🐞 Garmin share: flaky receive + no feedback on cold start

Reported as "Garmin tracking recognition still isn't robust — sometimes it's the long link,
sometimes the short one; and after the hand-off there's still no feedback". Measured first: **link
extraction itself is fine** (long form / short form / whole share text — 7/7 correct). The real
causes were three:

1. **Share text was only read from `EXTRA_TEXT`** → plenty of apps (some Garmin versions, browsers,
   note apps) put it in `intent.clipData`; reading `extras` alone returned null and the whole share
   went **silent** (nothing happened). That is exactly the "sometimes it works, sometimes it
   doesn't" mechanism — it depends which path that particular share took. A `clipData` fallback
   (`getItemAt(0)` + `coerceToText`) was added.
2. **No text meant a silent `return`** → the user got neither a message nor a log line. It now
   still emits once (with an empty string) so Dart can say "no Garmin link found".
3. **A cold-start race meant no feedback at all** (the "still no feedback after the hand-off"):
   `AppState` is constructed in `_AppState`'s field initialiser, i.e. **before** the shell's
   `initState`, while the `takePendingSharedText` round trip inside `ensureInit()` can resolve
   **earlier** — at that instant `onGarminShared` is still null and the callback is simply lost.
   It is now "call the callback if present, otherwise **store it in state**", and both shells call
   `consumeShareNotice()` once in `initState`.

Link detection was also widened: the short code is now **unbounded in length and
case-insensitive** (it used to be `{4,32}`, so a longer code or one containing capitals would
silently fail to match).

---


## [1.6.170] - 2026-09-24

**「数据来源」卡收敛到一处（用户反馈「感觉乱套了」）**：那张卡（APRS-IS / TNC /
音频 / PKWDWPL 四条链路的勾选 + 发射来源）原来**同时挂在三个页面**（设备页 / 连接页 /
音频页），三份一样的列表、改一处也不知道该看哪一处。现在：
* **设备页是唯一的「来源选择」处**（勾选链路 + 发射来源 + 位置/心率来源）；
* **连接页**专注「**这条链路**的参数」（下面每张卡只在该链路启用时出现），顶部留一句
  「要启用 / 切换数据来源，请到设置 → 设备」；
* **音频页**同理（它原来那张纯属重复）。
删卡必须配指路文案，否则用户会以为「启用 TNC 的入口没了」—— 这条也钉进了检查器
（两页都不许再挂 DataSourceCard，且必须有 `sourceMovedHint`）。

### ❤️ 心率说明来源 + 关于页空隙 / Heart-rate source labelling + About page spacing

**心率说明来源**（用户要求「如果链接了佳明就提示从佳明追踪获取」）：心率有两个来源
（BLE 胸带 / 佳明点里的心率），现在**佳明在供数据时**心率卡与「数据来源」卡的心率行都会
写明「心率来自佳明 LiveTrack（手表）· 128 bpm」，没插胸带也不会再显示成「未连接」，
用户一眼知道这个数字从哪来。

**关于页空隙**（用户反馈「一些组件空隙不够」）：节标题与卡片之间 8 → 12；致谢卡里
「测试成员」标签到呼号胶囊 8 → 11、胶囊之间 8 → 10；`BA3RZL` 那组的标签到胶囊 6 → 8、
与上方胶囊组之间留 6；卡片底部 12 → 14。

---

## [1.6.170] - 2026-09-24 (English)

**The "Data sources" card now lives in exactly one place** (reported as "it feels like a mess").
That card (the APRS-IS / TNC / audio / PKWDWPL tick list plus the transmit source) used to be
mounted on **three pages at once** (Devices, Connection, Audio) — three identical lists, and no way
to tell which one to look at. Now:
* **Devices is the single place to choose sources** (link ticks, transmit source, position and
  heart-rate sources);
* the **Connection** page focuses on **that link's parameters** (each card only appears for an
  enabled link) and carries a "to enable or switch data sources, go to Settings → Devices" line;
* the **Audio** page likewise (its copy was pure duplication).
Removing the card requires that pointer text, otherwise users assume the entry point is gone — the
checker now enforces both (no `DataSourceCard` on those two pages, and `sourceMovedHint` present).

### ❤️ Heart-rate source labelling + About page spacing

**Heart rate now names its source** (on request: "if Garmin is linked, say the rate comes from
Garmin tracking"). There are two sources (a BLE strap / the heart rate inside Garmin's points), so
while Garmin is supplying data both the heart-rate card and the heart-rate row in the data-sources
card now say "Heart rate from Garmin LiveTrack (watch) · 128 bpm" — no more "not connected" when no
strap is worn, and it is obvious where the number comes from.

**About page spacing** (reported as too tight): section header → card 8 → 12; inside the credits
card the "test members" label → callsign chips 8 → 11 and chip gaps 8 → 10; the `BA3RZL` group's
label → chip 6 → 8 with 6px of separation from the chips above; card bottom padding 12 → 14.

---

## [1.6.169] - 2026-09-24
**关于页：BA3RZL 单独成行，并与上面的呼号同一套样式**（用户明确要求，原话「这很重要」，
随后追问「跟上面呼号一样吗，这是个重要人物」）。原来那一行是 `AI 算力支持 · BA3RZL 养生`：
扫过去只看到「标签」，提供算力的人在句子中间、一眼看不见。
现在**标签一行、呼号胶囊一行**：`BA3RZL` 用与上面测试成员**同一个 `_memberChip`**
（同一颗绿色胶囊 + 天线图标），「养生」作为胶囊后的小字备注 —— 既单独成行，样式也和
被点名的那些呼号一致。
### 🐞 1.0 布局下「佳明分享」仍然毫无反应（两个回调都只在 2.0 注册）/ Garmin share still silent in the 1.0 layout

上一版把「分享过来的内容里没有链接」也做成**可见提示**（`onGarminShareNoLink`），但那个
回调**只注册在 2.0 外壳**里 —— 用 **1.0 布局**的用户分享完依然是**毫无反应**，
和「没识别」看起来一模一样（上一版刚给 `onGarminShared` 补过同一个缺口，这次是它的兄弟）。

现在 1.0（`home_page.dart`）两个回调都注册：收到链接给「已收到佳明分享链接 + 去设置」，
没找到链接给「没有识别到佳明链接」——**失败也看得见**。

守卫也一起修了两处（都是我自己写松的）：
* 原来的 `need(MainActivity, 'livetrack.garmin.com')` 是**假通过** —— 原生侧早已取消域名过滤，
  文件里只剩注释提到这个词；改成**反向禁止**域名过滤（`TRACK_HOSTS` / `LIVETRACK_HOST`），
  因为那道过滤拦不住任何东西，只会把「佳明换了域名」变成静默丢弃；
* 「两套外壳都要注册」的判据漏了第二个回调，现在**两个回调 × 两套外壳**逐个点名。

---

---

## [1.6.169] - 2026-09-24 (English)
**About page: BA3RZL gets its own line, styled exactly like the callsigns above** (an explicit
request — "this is important" — followed by "is it the same as the callsigns above? This is an
important person"). The line used to read `AI compute support · BA3RZL`; scanning it you only saw
the label, with the person who provided the compute buried mid-sentence. It is now **label on one
line, callsign chip on the next**: `BA3RZL` uses the very same `_memberChip` as the test members
above (same green pill, same antenna icon), with 养生 as a small note after it — so it is both on
its own line and visually identical to the callsigns being named.
### 🐞 Garmin share still silent in the 1.0 layout (both callbacks were registered in the 2.0 shell only)

The previous release made "the shared content contains no link" **visible** too
(`onGarminShareNoLink`), but that callback was **registered only in the 2.0 shell** — so anyone on
the **1.0 layout** still saw *nothing at all* after sharing, which looks exactly like "not
recognised". (The same gap had just been fixed for `onGarminShared`; this is its sibling.)

The 1.0 shell (`home_page.dart`) now registers both: a shared link shows "Garmin share link
received" plus an "Open settings" action, and a share without a link shows "no Garmin link
recognised" — **failures are visible too**.

Two guards were also fixed (both were mine, and both were too loose):
* the old `need(MainActivity, 'livetrack.garmin.com')` was a **false pass** — the native side no
  longer filters by host and only a comment still mentions that word; it is now a **forbidden**
  host filter (`TRACK_HOSTS` / `LIVETRACK_HOST`), because that filter blocks nothing and merely
  turns "Garmin changed the domain" into a silent drop;
* the "both shells must register" check missed the second callback; it now names **both callbacks
  across both shells**.

---

## [1.6.168] - 2026-09-24

### 🐞 「位置来源」不再是二选一，改成如实的状态行 / Position source is an honest status row, not a two-way choice

**「位置来源」不该是二选一（用户实测指出）**：没启动追踪时，那一栏里「手机 GPS」
照样画着**实心选中圆点**（其实什么都没在跑），而「佳明」那行也可以被「选中」——
只看 `garminOn`，**没看追踪到底有没有启动**。而且佳明与手机 GPS 本来**不是二选一**：
手表在直播时优先用手表，超过 120s 没新点自动交回手机。现在改成**如实的状态行**
（没有选中圆点）：未启动定位就写「未追踪（未启动定位）」；在跑时写
「追踪中（手机 GPS 已让位）」；佳明链接配了但没新点则写「链接有效，但佳明没有新点」。
心率那一行也顺带显示当前 bpm。

**「佳明分享没被识别」：短链本身是好的，缺的是 1.0 布局的反馈。** 按用户给的链接实测：
`gar.mn` → `301` → 长链 → `200`，我们自己的抓取代码也能正常跟随跳转并拿到页面；
链接抽取对「用户复制的那段真实分享文本」也完全正确（长链/短链/不带 `https://` 都认）。
真正的问题是 **`onGarminShared` 只注册在 2.0 外壳**（`shell2.dart`）里 —— 用 **1.0 布局**
的用户分享完之后**界面上什么都不会发生**，看起来自然是「没被识别」。
现在 1.0（`home_page.dart`）也注册同一条提示（含「去设置」按钮），并把这个缺口钉进检查器
（两套外壳都必须注册）。顺带说明：抓取失败与「活动还没有数据」是两件事 —— 后者会如实显示
「还没有取到点」。

**佳明分享「没识别」的根因是两个静默丢弃**：

* `_onSharedIncoming` 在解析失败时**直接 return** —— 用户分享完什么都没发生、也没有任何解释；
* Android 侧按域名过滤（`TRACK_HOSTS`）只放行 `livetrack.garmin.com` / `gar.mn`，**理由本身是错的**：
  应用是否出现在分享面板只由 manifest 的 intent-filter（`text/plain`）决定，那道理过滤不掉任何东西，
  唯一的实际作用是把「佳明换了域名 / 分享的是别的形式」变成**连一次网络请求都没发出**的静默失败。

改法：原生侧一律透传给 Dart；Dart 的链接识别放宽到「任何佳明域名的链接」（长链 → `gar.mn`
短链 → `*.garmin.com` 兜底），识别不到就**写日志（含原文前 120 字）+ 弹提示**
（新增 `garminShareNoLink`，6 语言）。顺带删掉 manifest 里重复的 SEND filter 与过期注释。
---

## [1.6.168] - 2026-09-24 (English)

### 🐞 Position source is an honest status row, not a two-way choice

**"Position source" must not be a two-way choice (pointed out from a real device).** With
tracking not started, the "Phone GPS" row still showed a **filled selection dot** (nothing was
running at all) and the "Garmin" row could be "selected" — the state only looked at `garminOn`
and **never at whether tracking was actually running**. Worse, Garmin and the phone GPS are not a
choice at all: while the watch is live it wins, and after 120 seconds without a fresh point the
phone takes over automatically. It is now an **honest status row** (no selection dot): "Not
tracking (location off)" when nothing runs, "Tracking (phone GPS stepped aside)" while live, and
"Link set, but Garmin has no fresh points" when the link is configured but idle. The heart-rate
row now shows the current bpm too.

**"The Garmin share was not recognised": the short link is fine — what was missing is feedback
in the 1.0 layout.** Measured with the link the user supplied: `gar.mn` → `301` → long link →
`200`, and our own fetcher follows the redirect and gets the page just fine; link extraction also
handles the exact shared text the user copied (long form, short form, and a bare `gar.mn/xxx`
without a scheme all match). The real gap was that **`onGarminShared` was only registered in the
2.0 shell** (`shell2.dart`) — so anyone on the **1.0 layout** saw *nothing at all* after sharing,
which naturally reads as "not recognised". The 1.0 shell (`home_page.dart`) now registers the same
notice (with an "Open settings" action), and the checker requires both shells to register it. Note
also that a fetch failure and "the activity has no points yet" are different things — the latter
honestly reports "no points yet".

**Why Garmin sharing "wasn't recognised": two silent drops.**

* `_onSharedIncoming` **just returned** when parsing failed — the user shared something and
  nothing happened, with no explanation at all;
* Android filtered by host (`TRACK_HOSTS`, allowing only `livetrack.garmin.com` / `gar.mn`), and
  **the stated reason was simply wrong**: whether the app appears in the share sheet is decided
  by the manifest's intent-filter (`text/plain`) alone, so that filter blocked nothing — its only
  real effect was turning "Garmin changed the domain / shares something else" into a silent
  failure where **not even one network request was made**.

Now the native side always forwards the text to Dart; Dart's link detection was widened to "any
Garmin-hosted link" (long form → `gar.mn` short link → a `*.garmin.com` fallback), and when it
finds nothing it **logs the first 120 characters and shows a toast** (new `garminShareNoLink`,
six locales). The duplicated SEND intent-filter and the stale comments in the manifest are gone
too.
---

## [1.6.167] - 2026-09-24

### 🐞 佳明接管时的上报 UI 说清来源；佳明/心率成为「数据来源」的选项 / Garmin beacon UI + Garmin·strap as data sources

**入口位置改对了**：心率带与佳明 LiveTrack 都是**设备**（要搜、要连、会掉线），
与「信标怎么发」是两件事 —— 所以入口统一放在**设置 → 设备**的子页入口列表里
（与 TNC / 音频 / PKWDWPL 并列），**不再塞在信标设置页**。心率那页是新加的
（`hr_page.dart`，正文复用原来那张卡，不重写一份）。

**佳明接管时的「定位上报」UI 写清楚了**：位置来自手表时，上报横杠改为显示
**来源 + 倒计时 + 心率**（`佳明上报 · 45s · ❤128`，红色），而不是一个看不出差别的普通
倒计时 —— 两者可能差几十公里，只写倒计时用户会以为发的是手机定位。

**顺带修了一个真隐患**：佳明**不再新鲜**（活动结束 / 链接过期）时手机 GPS 会接回来，
但**粗定位点**不行 —— 它会拿一个偏几百米的基站质心去替换手表给的位置，而此刻横杠正
显示着正常的倒计时（`counting`），**用户完全看不出正在发一个错坐标**。
现在 `if (coarse && garmin.on) return;` 把粗点挡住，宁可保持上一个（手表的）位置，
等真 GPS 接回来。

**佳明/心率成为「数据来源」里的可选来源**（用户要求：佳明应当作为数据来源的一种选择）：
数据来源卡里新增两组选择 —— **位置来源**（手机 GPS / 佳明 LiveTrack，单选）与
**心率来源**（蓝牙心率带）。它们与上面那些**报文链路**分开列：那几条的语义是「报文从哪条
链路收发」，而这两条是「**我自己的位置/心率**从哪来」，混成一组会让发射来源的判定变乱。

**心率带连上了，主屏幕却不显示心率（用户实测报的）**：设置页那张卡直接读
`bleHr.bpm`，而地图上的心率胶囊、上报横杠的 ❤、信标里的 `HR=` 读的都是 `myHr` ——
而 `bleHr` 的变更回调只 `_notify()`、**从没把读数同步到 `myHr`**。于是「设置页显示已连接、
有 128 bpm，主屏幕一直是空的、信标也不带 HR」。已修（并写进检查器：`bleHr.onChanged`
里必须出现 `myHr =` —— 这类「两个来源各自同步漏一处」的缺陷只有真机能发现）。

**手动上报的提示现在会说清「实际带了什么」**：有用户问「手动上报…没有附带心率？」——
核实结果是**带的**（手动与自动上报走的是同一段组包代码，全仓库只有一处
`AprsFmt.position(...)`，备注与 `HR=` 都在里面），但提示当时只说网格，看不出带了什么。
现在提示为「位置信标 · 网格 FN20xx · 心率 128 bpm」或「… · 未附带心率」。

---

## [1.6.167] - 2026-09-24 (English)

### 🐞 Garmin beacon UI; Garmin and the strap as data sources

**Entry points moved to the right place.** The strap and Garmin LiveTrack are **devices** (you
scan, you connect, they drop out) — a different concern from "how the beacon transmits" — so
their entries now live in **Settings → Devices**, alongside TNC / audio / PKWDWPL, and are **no
longer inside the beacon settings page**. The heart-rate page is new (`hr_page.dart`) and reuses
the existing card rather than duplicating it.

**The beacon UI now says where the position comes from.** While Garmin is live the beacon bar
shows **source + countdown + heart rate** (`Garmin · 45s · ❤128`, in red) instead of an
indistinguishable countdown — the two positions can be tens of kilometres apart, and a bare
countdown would read as "this is my phone's location".

**A real hazard fixed along the way.** When Garmin goes stale (activity ended, link expired) the
phone GPS correctly takes over — but a **coarse (cell/Wi-Fi) fix** must not: it would replace the
watch's position with a cell-tower centroid while the bar shows a perfectly normal countdown
(`counting`), so **nothing on screen reveals that a wrong coordinate is being transmitted**. It is
now blocked with `if (coarse && garmin.on) return;`, keeping the last (watch) position until real
GPS returns.

**Garmin and the strap are now selectable "data sources".** The Data sources card gained two
groups — **position source** (phone GPS / Garmin LiveTrack, single choice) and **heart-rate
source** (the BLE strap). They are listed separately from the packet links above: those mean
"which link do packets arrive on", whereas these mean "where does *my own* position/heart rate
come from"; merging them would muddy the transmit-source logic.

**A connected strap showed nothing on the main screen (reported from a real device).** The
settings card reads `bleHr.bpm` directly, but the map's heart-rate chip, the ❤ on the beacon bar
and `HR=` in the beacon all read `myHr` — and the `bleHr` change callback only called `_notify()`,
**never copying the reading into `myHr`**. So the settings page said "connected, 128 bpm" while the
main screen stayed empty and the beacon carried no HR. Fixed, and pinned in the checker: the
`bleHr.onChanged` body must contain `myHr =` — this class of "one of the two sources forgot to
sync" bug is only visible on a real device.

**The manual-beacon toast now says what was actually attached.** A user asked "does manual
beaconing not include the heart rate?" — it **does** (manual and automatic beaconing share the
same packet builder; there is exactly one `AprsFmt.position(...)` call site in the whole
codebase, and the comment plus `HR=` are in it), but the toast only showed the grid square, so
there was no way to tell. It now reads "Position beacon · Grid FN20xx · HR 128 bpm", or
"· no heart rate".

---

## [1.6.166] - 2026-09-24
### 🐞 佳明 App 分享的短链（`gar.mn/…`）之前根本进不来 / Garmin app share links (gar.mn) never got through
**现状**：佳明 App 的「分享」按钮给的是**短链** `gar.mn/xxxx`，而我们的链接正则只认长链
`livetrack.garmin.com/session/…/token/…`，Android 分享入口的域名闸门也只放行后者 ——
于是用户「在佳明 App 里点分享 → 选 APRSlocus」，表现是**什么都没发生**。
**为什么参考项目没有这个问题**：`garmin-livetrack-aprs-openwrt` 只从 **Gmail 邮件**里抠链接，
而邮件里给的就是完整长链 —— 它的代码里压根没有短链分支。手机分享面板是**另一条路**，
只能自己补。
**实测**（2026-09-24）：`https://gar.mn/<code>` → `301` →
`https://livetrack.garmin.com/session/<uuid>/token/<hex>` → `200`，页面与直接访问长链完全一致。
所以**不需要自己解短链**，抓取时跟随跳转即可。
**修了三处**：

* `lib/garmin.dart` 同时识别长链与短链，并兼容「只复制到 `gar.mn/xxx`（没有 `https://`）」；
* Android 分享入口的域名闸门放行 `livetrack.garmin.com` 与 `gar.mn` 两个域名；
* 抓取时显式 `followRedirects` —— 顺带发现并修掉了「属性写错对象」的错误：
  `followRedirects` / `maxRedirects` 是 **`HttpClientRequest`** 上的，不是 `HttpClient` 上的
  （第一版写在 `HttpClient()..followRedirects` 上，本机 `dart` 编译直接报
  `no setter named 'followRedirects'`——好在没推上去白等一轮 CI）。
**另外**：写日志前把链接里的 token 打码（`maskLiveTrackUrl`）。分享链接本身就是**读取
实时位置与心率的凭据**，原样落进日志或截图里等于把它公开出去（参考项目的文档也专门强调
「token 只应存在于运行时」）。
**说明**：页面解析逻辑（从公开分享页的 Next.js 流式数据块里取 `trackPoints`）**保持与参考
项目一致**，本版没有改动它。（拿真实分享链接实测时页面里 `trackPoints` 是空数组、
`position` 字段一个都没有 —— 那是**那个会话本身还没有数据**，不是解析器坏了；空会话会
照常给出「还没有取到点」的提示。）

---

## [1.6.166] - 2026-09-24 (English)
### 🐞 Garmin app share links (gar.mn) never got through
**The problem.** The Garmin app's Share button produces a **short link**, `gar.mn/xxxx`, while
our URL pattern only accepted the long form (`livetrack.garmin.com/session/…/token/…`), and the
Android share target's host gate only allowed the same host — so "Share → APRSlocus" in the
Garmin app **did nothing at all**.
**Why the reference project never hit this.** `garmin-livetrack-aprs-openwrt` only scrapes links
out of **Gmail messages**, and the mail contains the full long URL — there is no short-link branch
in its code. The phone share sheet is a **different path**, which we had to add ourselves.
**Measured** (2026-09-24): `https://gar.mn/<code>` → `301` →
`https://livetrack.garmin.com/session/<uuid>/token/<hex>` → `200`, and the page is identical to
opening the long link directly. So there is **no need to resolve the short link ourselves** —
following redirects while fetching is enough.
**Three fixes**: `lib/garmin.dart` now recognises both forms (and tolerates a bare `gar.mn/xxx`
with no scheme); the Android share gate allows both hosts; and fetching sets `followRedirects`
explicitly — which also surfaced a mistake of mine: `followRedirects` / `maxRedirects` live on
**`HttpClientRequest`**, not `HttpClient` (the first attempt put them on `HttpClient()..` and the
local `dart` compiler rejected it outright with `no setter named 'followRedirects'`, so no CI
round was wasted).
**Also**: the token is masked before anything is logged (`maskLiveTrackUrl`). A share link *is*
the credential for reading someone's live position and heart rate — logging it verbatim publishes
it (the reference project's docs stress the same point: "the token should only ever exist at
runtime").
**Note:** the page parser (pulling `trackPoints` out of the public share page's Next.js streamed
data blocks) is **unchanged and matches the reference project**. (When testing with a real share
link the page's `trackPoints` was an empty array with no `position` fields at all — that session
simply **had no data yet**, it was not a broken parser; an empty session keeps showing the
"no points yet" notice.)

---
## [1.6.165] - 2026-09-24

### ❤️ 蓝牙心率带（信标附带心率）+ ⌚ 佳明 LiveTrack / BLE heart-rate straps (HR in the beacon) + Garmin LiveTrack

### 一、蓝牙心率带（BLE 标准心率服务 0x180D）

信标设置页新增「心率」一卡：搜索 / 连接 / 查看当前心率与电量 / 断开 / 忘记设备，并有一个
**「信标附带心率」**开关（默认开）。开启后位置包的备注里会加 `HR=nn`（APRS 的通行写法，
第三方地图当备注显示）。**没有读数时什么都不发** —— 发 `HR=0` 会被收端读成「心率 0」而不是
「没测」。心率带与佳明 LiveTrack 共用这一个开关与同一个 `myHr`。

**与 TNC 的蓝牙通道不冲突**（这是明确要求，也是实现里最花心思的一处）：

* 两条链路是**两套栈** —— TNC/PKWDWPL 走经典蓝牙 SPP，心率走 BLE GATT，可以同时工作；
* 真正的风险是**经典蓝牙发现 `startDiscovery()` 会打断正在工作的 SPP 连接**：原生侧只用
  `BluetoothLeScanner`，绝不调用它（检查器把这条钉成了「必须没有」）；
* 另一处风险是**同一台设备不能同时当两者**（双模设备的经典地址与 BLE 地址是同一个 MAC）：
  `MainActivity` 把「正被 SPP 占用的地址」传给心率管理器，撞上就回 `ADDR_IN_USE` 并给出人话理由；
* 前台服务的 `connectedDevice` 类型声明改成**统一汇总**（TNC / PKWDWPL / USB / BLE 四条里
  还有活着的就保留）—— 原来各处各传一个布尔，先断开的那条会把仍在工作的那条的类型撤掉。

### 二、佳明 LiveTrack（手表的活动位置直接进来）

两条路都支持：

* **分享入口**：注册了 `ACTION_SEND`（text/plain），佳明 Connect App 的分享面板里会出现
  APRSlocus，点一下链接就落到应用里并直接开始追踪（附提示条 + 「去设置」按钮）；
* **手贴链接**：信标设置页新增「佳明 LiveTrack」入口 → 新页面里可粘贴 / 从剪贴板取 /
  开关追踪 / 看状态，并写清「怎么从佳明 App 拿到链接」。

实现按参考项目（garmin-livetrack-aprs-openwrt）的公开分享页方案：抓
`livetrack.garmin.com/session/…/token/…` 的页面，从 Next.js 的流式数据块里取
`trackPoints`，读经纬度 / 海拔 / 速度 / 心率。节流策略同参考实现：**只接受 120 秒内的点、
积压超过 60 秒就跳到最新点、两次转发至少隔 10 秒**（APRS 信道是共享资源）。
佳明在跑且还新鲜时**手机 GPS 让位**（否则两路会互相把标记拉来拉去），超过 120 秒没新点
就自动交还手机定位。

页面入口、`locStatus`、l10n 六语言、备份分组都补齐；`HR=` 与 `locStatus` 的新状态串都在
`widgets.dart` 的登记白名单里（漏登记会让非中文界面漏出中文）。

### 三、心率上主屏幕；佳明接管期间补齐航向与历史台账；设备页加「其他数据来源」

* **心率显示在主屏幕**：地图左上竖列**最上面**一个心率胶囊（❤ `128` bpm + 来源
  BLE/Garmin）。**没有读数时整块不出现** —— 一屏浮层上摆一个永远空白的胶囊比不显示更糟。
  原来只在信标设置页能看到。
* **佳明接管期间的两个缺口**（「是否已完全替换 GPS 与其他来源」的答案是：方向对，但之前
  不完整）：
  * **航向 `myCourse` 之前根本没算**。佳明 LiveTrack 的点里没有航向字段，不自己算就会
    **沿用手机 GPS 的旧值** —— 指南针停在上次的方向不动，比不显示更误导。现在用前后两点
    算初始方位角（`garmin.dart` 的 `bearingDeg`，与参考项目同款公式）。
  * **历史台账 `TrackLogStore` 之前没写**。而手机 GPS 又正被让位 —— 于是佳明接管期间在
    历史记录里是**一段空白**，用户回头看会觉得那段路凭空消失。现在与 GPS 路径同一套落盘。
  （位置 / 速度 / 海拔 / 心率都已是佳明优先；精度字段佳明页面不给 → 保持 0 = 未知，
  不画精度圈；电量仍用手机，这是合理的。）
* **设备页新增「其他数据来源」卡**：心率带与佳明 LiveTrack 都是「**自己位置**的来源」，
  不是报文链路，所以没有混进那张勾选式的「数据来源」（那卡的语义是「报文从哪条链路来」，
  混进去会让发射来源的判定变乱）。改为在它下面单独一张卡、两个入口，复用信标页里那两个
  组件（不另写一套，免得两处漂移），并说明「与上面的链路互不影响，可以同时使用」。

### 四、守卫

新增 `tool/check_hr_garmin.py`（已接进 CI 的 Analyze job）：BLE 的服务 UUID / CCCD 写入 /
`TRANSPORT_LE` / 主线程发事件 / 权限码不撞车，**禁止** `startDiscovery`、`adapter.disable`；
分享入口的 intent-filter、`onNewIntent`、域名闸门、冷启动取文本；`trackPoints` 解析与三条
节流常数；`HR=` 只在有读数时发；6 语言键齐。**首版检查器自己踩了「注释里提到就误报」的坑**
（BleHrManager 的注释正写着「绝不调用 startDiscovery」），已改成先剥注释再判，并用 5 个
回归样本验证会报红。此外 `check_hr_garmin.py` 又加了 8 条断言（心率必须挂在地图竖列、
`_onGarminPoint` 里必须有 `bearingDeg` 与 `TrackLogStore`、设备页必须有「其他来源」卡）。
其中「历史台账」那条**第一版不严**：全文件搜索会被 GPS 路径里的同名调用满足，于是
「佳明不写台账」永远抓不到（回归样本当场证明），已改成**限定在函数体内**搜索。

`check_l10n_sync.py` 新增第 5 条检查：**代码里 `s.xxx` / `S.of(context).xxx` 用到的键
必须存在**。起因就是本版：重写键表时漏了 `garminUrlHint`，而 `arb ↔ 产物` 是「一致地缺」
的，前 4 条检查全绿、只有 `flutter analyze` 报 `undefined_getter`（三个 job 全红）。
写这条检查时自己也踩了两次假失败（注释里的示例 `s.xxx` 被当成用法；`s` 在某些文件里是
台站对象），都已修掉：先剥注释与字符串，再**数绑定次数**判断同名歧义，并豁免
`extension on AppLocalizations` 里的方法。

---

## [1.6.165] - 2026-09-24 (English)

### ❤️ BLE heart-rate straps (HR in the beacon) + ⌚ Garmin LiveTrack

**Bluetooth heart-rate straps (standard BLE service 0x180D).** The beacon settings page gained
a Heart rate card: scan / connect / see the current BPM and battery / disconnect / forget,
plus a **"Send heart rate in beacon"** switch (on by default). With it on, position comments
carry `HR=nn` (the common APRS convention; third-party maps show it as a comment). **With no
reading we send nothing at all** — `HR=0` would be read as "pulse 0" rather than "not measured".
The strap and Garmin LiveTrack share this switch and the same `myHr`.

**It does not fight with the TNC Bluetooth link** (an explicit requirement, and where most of
the care went): the two links use different stacks (TNC/PKWDWPL are classic Bluetooth SPP;
heart rate is BLE GATT) so they run side by side. The real hazards are (a) **classic discovery
(`startDiscovery()`) tearing down a working SPP connection** — the native side only ever uses
`BluetoothLeScanner`, and the checker pins the forbidden call; and (b) **one device cannot be
both** (a dual-mode device has the same MAC for classic and BLE) — `MainActivity` passes the
addresses currently held by SPP to the heart-rate manager, which rejects the clash with
`ADDR_IN_USE` and a plain-language reason. The foreground service's `connectedDevice` type is
now computed in **one place** across TNC / PKWDWPL / USB / BLE, so a link that disconnects
first can no longer revoke the type still needed by a link that is working.

**Garmin LiveTrack** — two ways in: an **Android share target** (`ACTION_SEND`, text/plain) so
the Garmin Connect app lists APRSlocus and one tap lands the link in the app and starts
tracking (with a toast and an "Open settings" action), and **manual paste** on a new page
(also "paste from clipboard"), which explains how to get the link. The implementation follows
the reference project's public-share-page approach: fetch
`livetrack.garmin.com/session/…/token/…`, pull `trackPoints` out of the Next.js streamed data
blocks, and read position, altitude, speed and heart rate. The throttling matches the
reference: **accept only points up to 120s old, skip to the newest when the backlog exceeds
60s, and forward at most one point every 10s** (the APRS channel is shared). While Garmin is
running and fresh the **phone GPS steps aside** (otherwise the two sources would pull the
marker back and forth), and hands back automatically after 120s without a new point.

**Heart rate on the main screen.** The map's top-left column now starts with a heart-rate
chip (❤ `128` bpm plus its source, BLE or Garmin). **It disappears entirely with no reading** —
a permanently blank chip on an already busy overlay is worse than nothing. Previously the value
was only visible on the beacon settings page.

**Two gaps while Garmin is driving** (so the answer to "is Garmin fully replacing GPS and other
sources?" was: the direction was right, but it was incomplete):

* **Heading (`myCourse`) was not computed at all.** Garmin LiveTrack points carry no heading
  field, so without computing one the app **kept the phone GPS's last value** — a compass frozen
  in the old direction, which is worse than showing nothing. It is now derived from the previous
  and current point (`bearingDeg` in `garmin.dart`, the same initial-bearing formula the
  reference project uses).
* **The daily history log (`TrackLogStore`) was not written.** Since the phone GPS is standing
  down at the same time, that period was simply **missing from the history** — it looks like the
  route vanished. It is now recorded exactly like the GPS path.
  (Position, speed, altitude and heart rate already prefer Garmin; accuracy stays 0 = unknown
  because the share page does not provide it, so no accuracy circle is drawn; battery still
  comes from the phone, which is the sensible choice.)

**A new "Other data sources" card on the device page.** The strap and Garmin LiveTrack supply
**your own position**, they are not packet links, so they were deliberately *not* mixed into the
tick-list "Data sources" card (whose semantics are "which link do packets arrive on"; mixing
them in would muddy the transmit-source logic). They get their own card right below it, reusing
the very same widgets as the beacon page (so the two can never drift apart), with a note that
they are independent of the links above and can run at the same time.

**Guards.** New `tool/check_hr_garmin.py` (wired into the CI Analyze job) covers the BLE service
UUID / CCCD write / `TRANSPORT_LE` / main-thread events / distinct permission code, **forbids**
`startDiscovery` and `adapter.disable`, checks the share intent-filter, `onNewIntent`, the
domain gate and the cold-start path, the `trackPoints` parsing with its three throttling
constants, that `HR=` is only sent with a reading, and that all six locales have the keys.
**The first version of this checker produced false failures by reading its own explanatory
comments** (the file literally says "never call startDiscovery") — it now strips comments
before the forbidden-call checks, and five regression samples were verified to fail. Eight more
assertions were added later (the heart-rate chip must be wired into the map column,
`_onGarminPoint` must contain `bearingDeg` and `TrackLogStore`, the device page must carry the
"other sources" card). The history-log one was **too weak at first**: a whole-file search is
satisfied by the identical call in the GPS path, so "Garmin never writes the log" could never be
caught (the regression sample proved it); it now searches **inside the function body only**.

`check_l10n_sync.py` gained a fifth check: **every key used in code (`s.xxx` /
`S.of(context).xxx`) must exist**. That is exactly what this release tripped over — while
rewriting the key table I dropped `garminUrlHint`, and because `arb` and the generated output
were "consistently missing" it, the first four checks stayed green and only `flutter analyze`
reported `undefined_getter` (all three jobs red). Writing that check produced two false failures
of its own (an `s.xxx` example inside a comment counted as usage; `s` is a station object in some
files); both are fixed by stripping comments and string literals first, counting bindings to
detect name collisions, and exempting methods defined in `extension ... on AppLocalizations`.

---


## [1.6.164] - 2026-09-24

### 🐞 三处「挤 / 没填满 / 显示不全」/ Three layout fixes: the share sheet, the About cover, and the messages pane

### 一、关于页 · 分享弹层：「APRSlocus 的下面太挤了」

分享弹层头部的标题与副标题**直接贴在一起（0 间隙）**：「分享 APRSlocus」下面紧接着
「APRSlocus · v1.6.x」，看着就是被挤成一团。现在：

* 标题与副标题之间留 3px；
* 头部与选项列表之间 14 → 18px；
* 选项之间 8 → 10px，选项自身的上下内边距 11 → 12px。

### 二、关于页 · 封面：「横屏 logo 背景没有完全填充」

不是 Logo 自己的问题，而是**封面的底图没铺满**。封面原来在「超宽」时走
`BoxFit.contain`（怕把火山裁掉），但判据是 `容器宽 / 卡高 > 1.62`，而卡片高度有
**300 的上限**、容器宽到 600 ——「2.0 > 图片比例 1.5」在**任何 ≥600 宽**的屏幕上
都成立，于是**每次**都走 contain：照片缩成中间一条，两侧各空 75px。横屏时最明显：
Logo 那张玻璃卡正坐在左边的空白上（看起来就像「Logo 背景没填满」）。

改成 `BoxFit.cover` + `Alignment.topCenter`：铺满整张卡，同时保住雪顶（在图片 27%
高处）与天空；被裁掉的是最下面那一带近景岩石 —— 那张图里信息量最低的部分。

### 三、消息页：「手机的消息面板显示不全」

根因是**换栏按「朝向」判**：`narrow = !landscape && maxWidth < 720` —— 等价于
「只要是横屏就走双栏」。而 2.0 横屏是把消息页装进**左侧面板**的（宽 ≤560，手机上常
200~280），于是双栏里那个**固定 280** 的列表栏直接把会话区挤成负宽度：两栏一起溢出、
右侧被裁。三处一起修：

* **换栏只看可用宽度**（`constraints.maxWidth < 640`）：朝向不决定有多少宽度可用，
  可用宽度才决定；
* **列表栏宽度跟着容器走**（`maxWidth × 0.34`，夹在 240~280）—— 2.0 的面板最宽 560，
  而 1.0 的平板/桌面可以很宽；
* 新增 **`_compactPane`（<520）行内降级**：单聊标题行的呼号可省略、末尾的网格先让位；
  群聊标题行那 5 个操作胶囊改成**换行排**（`Wrap`，一个都不藏）。

单聊/群聊标题行原来是一整行固定宽度的控件，窄容器里同样会撑爆 —— debug 下是溢出
条纹，**release 下不报错、只是默默少东西**，所以一并按可用宽度降级。

### 四、守卫

`check_landscape_layout.py` 增两组判据（共 10 条）：不许按朝向换栏/降级（并要求
`_compactPane` 与群聊的 `Wrap`）、关于页封面必须 `cover` + `topCenter` 且不许再出现
`tooWide` 分支、分享弹层标题与副标题之间必须有间隙。**9 个回归样本逐个验证过会报红。**

---

## [1.6.164] - 2026-09-24 (English)

### 🐞 Three layout fixes: the share sheet, the About cover, and the messages pane

**About → share sheet: the title and subtitle were touching (0 gap).** "Share APRSlocus"
had "APRSlocus · v1.6.x" jammed right underneath it. Now: 3px between title and subtitle,
14 → 18px between the header and the option list, 8 → 10px between options, and each
option's vertical padding 11 → 12px.

**About → cover: "the logo backdrop isn't filled" was really the cover photo not filling.**
The hero used `BoxFit.contain` for "ultra-wide" boxes (to avoid cropping the volcano), but
the test was `container width / card height > 1.62` while the card height is **capped at
300** and the container goes to 600 — so "2.0 > the image's 1.5" holds on **every screen
600 wide or more**, meaning `contain` always won: the photo shrank to a band in the middle
with 75px of empty space on each side. Landscape made it obvious: the logo's glass card sat
on that left-hand gap, which reads as "the logo backdrop isn't filled". Fixed with
`BoxFit.cover` + `Alignment.topCenter`: the photo fills the whole card while keeping the
snow-capped summit (at 27% of the image height) and the sky; what gets cropped is the
bottom strip of foreground rocks — the least informative part of the shot.

**Messages: "the panel isn't fully displayed" came from switching columns by orientation.**
The rule was `narrow = !landscape && maxWidth < 720`, i.e. "any landscape screen gets two
columns". But the 2.0 landscape shell puts the messages page inside the **left pane** (≤560,
often 200–280 on a phone), where the **fixed 280** list column pushes the chat column to a
negative width: both columns overflow and the right-hand side is clipped. Three changes:

* **Column switching now looks only at the available width** (`constraints.maxWidth < 640`)
  — orientation does not decide how much width you have, width does;
* **the list column follows its container** (`maxWidth × 0.34`, clamped to 240–280), because
  the 2.0 pane tops out at 560 while 1.0 tablets and desktops are far wider;
* a new **`_compactPane` (<520) inline degradation**: the callsign in the one-to-one header
  may ellipsise and the trailing grid square yields first; the group header's five action
  chips now **wrap onto their own row** (`Wrap`, nothing hidden).

Both chat headers are single rows of fixed-width widgets, so they overflowed in a narrow
container too — an overflow stripe in debug, and in release **no error at all, just missing
pieces**, which is why they now degrade by available width as well.

**Guards.** `check_landscape_layout.py` gained two groups (ten invariants in total): no
column switching or degradation by orientation (it also requires `_compactPane` and the
group-header `Wrap`), the About cover must be `cover` + `topCenter` with no `tooWide` branch,
and the share sheet must keep a gap between title and subtitle. **All nine regression samples
were verified to fail as expected.**

---

## [1.6.163] - 2026-09-24

### 🔧 网络定位降权：粗定位不再自动上报；关于页名片留白；横屏三端（手机/平板/桌面）打磨 / Network fixes de-emphasised (never auto-beacon), a roomier About card, and landscape polish for phone, tablet and desktop

### 一、网络定位（粗定位）不再自动上报

「自动上报」是**「我在这里」的公开宣告**，而网络/基站定位常年偏几百米、还会原地漂 ——
报出去的是个错坐标，收端（igate 与其它台站）看到的是一条乱跳的轨迹。所以：

* `canAutoBeacon` 新增条件 `!myFixCoarse`（**唯一出口**，与 `beaconPhase` 同源）；
* `BeaconPhase` 新增 `coarseFix` 档：地图上报横杠 / 沉浸地图 / 首页 / 设置页都显示
  「网络定位中 · 暂不自动上报」（而不是一个照走的倒计时），设置页另给一句解释；
* **手动「立即上报」不受影响**：那是用户的显式动作，知情且即时；
* GPS 一恢复就自动继续（倒计时按上次成功上报算，所以那一刻会立刻补报一次）。

### 二、顺带把网络定位的权重整体压下来

粗点现在**不产生任何对外影响**（信道 / 链路 / 轨迹 / 历史），剩下的作用只是「GPS 真的
没了时，地图上还给个大概位置」。配套收紧了三个常数（`tool/check_pos_quality.py` 同步）：

| 常数 | 旧 | 新 | 理由 |
| --- | --- | --- | --- |
| `_kCoarseHoldSec` | 120s | **300s** | 2 分钟的 GPS 缝隙（城市峡谷 / 高架 / 室内）太常见，粗点会顶上来 |
| `_kCoarseJumpKm` | 8.0km | **3.0km** | 基站 / Wi-Fi 的单跳误差本来就在公里级，8km 等于不设防 |
| `_kCoarseAccuracyFloorM` | 150m | **300m** | 基站质心常在几百米到公里级，150 仍然偏乐观 |

另外**粗点不再推动 APRS-IS 过滤中心**：过滤串按 0.01°（约 1.1km）取整，粗点漂移越过一条
边界就会触发一次整链路重连（见 `_refreshFilter`）—— 拿几百米精度的点换一次 reconnect，
代价与收益完全不成比例。

### 三、关于页名片卡：不再挤

头部内边距 14/12/10 → 16/15/14/13、标题与副标题间距 2 → 4px、标题 13.5 → 14.5、
分享行 14/11 → 16/13，官网图标 32 → 34 并加了 tooltip（桌面悬停能看出它指向哪）。

### 四、横屏：手机 / 平板 / 电脑三端

* **面板内的宽度不再按屏幕宽度算**。2.0 横屏把消息页装进左侧面板（≤560，手机上常
  200~280），而消息气泡原来取「屏幕宽 × 0.55」：桌面 1920 时会算成 1056，超出的部分
  被面板的 `ClipRect` 直接裁掉 —— 长消息读不全，而且不报任何错。现在按消息区
  **实际宽度**（布局期记下的 `_availW`）取比例。
* **左上统计条按可用宽度降级**。横屏 + 内容面板展开时，地图左上控件可能只剩 200 出头，
  而三段计数（在线 / 移动 / 台站）都是定宽子项 —— 必然撑爆 `Row`。现在窄的时候只留
  「在线 + 台站」，每段再用 `Flexible` + ellipsis 兜底（西语的 `en movimiento` 长一倍）。
* **「矮横屏」改按顶栏之下的可用高度判断**。顶部让位量会被未连接 / 公告横幅各顶掉一行
  （合计 +84），桌面上又常有「很宽但很矮」的窗口；按裸屏高判断会漏判，而漏判的表现就是
  工具列最下面的「定位」被裁掉、点不到。阈值也与按钮尺寸挂钩（`_kToolbarColH`），不再
  是一个没有来历的「520」。
* **桌面端鼠标指针**：自绘按钮（导航项 / 地图工具钮 / 顶栏胶囊 / 立即上报…）统一包一层
  `ClickCursor`（`MouseRegion` + `SystemMouseCursors.click`）—— `GestureDetector` **没有**
  `mouseCursor` 参数（第一版就是这么写错的，CI 报 `undefined_named_parameter`）；没有 Material
  水波的情况下，鼠标悬停至少要有「可点」的反馈。触屏无影响。

### 五、检查器

`check_landscape_layout.py` 增加 3 条（面板内宽度按局部约束 / 统计条可降级 / 矮横屏按可用
高度判），`check_pos_quality.py` 更新 3 个常数并新增 3 条（粗点不自动上报 / 粗点不推过滤
中心 / `BeaconPhase` 有 `coarseFix` 档）。8 个回归样本逐个验证过会报红。

---

## [1.6.163] - 2026-09-24 (English)

### 🔧 Network fixes are de-emphasised (never auto-beacon), the About card gets room to breathe, and landscape is polished for phone, tablet and desktop

**Coarse (network/cell) fixes are no longer transmitted automatically.** An automatic beacon
is a public statement of "I am here"; a coarse fix is routinely hundreds of metres off and
wanders in place — what goes out is simply a wrong coordinate, and receivers (igate and
other stations) see a track that jumps around. So `canAutoBeacon` gained the condition
`!myFixCoarse` (the **single place** that decides whether a beacon is really sent, sharing
its source of truth with `beaconPhase`), and `BeaconPhase` gained a `coarseFix` state: the
map beacon bar, the immersive map, the 1.0 home page and the settings page now all say
"network fix · auto beacon paused" instead of running a countdown that never fires, with an
explanation line in settings. **Manual "beacon now" is untouched** — that is an explicit,
informed action. Automatic reporting resumes the moment GPS returns (the countdown is
measured from the last successful report, so one goes out right away).

**And the weight of network positioning is lowered overall.** A coarse fix now has *no*
external effect at all (channel, link, track, history); its only remaining job is "show an
approximate position on the map when GPS is really gone". Three constants were tightened
accordingly (kept in sync by `tool/check_pos_quality.py`):

| Constant | Before | After | Why |
| --- | --- | --- | --- |
| `_kCoarseHoldSec` | 120s | **300s** | two-minute GPS gaps (urban canyon, flyover, indoors) are far too common to hand over to a cell-tower centroid |
| `_kCoarseJumpKm` | 8.0km | **3.0km** | single-hop cell/Wi-Fi error is already kilometre-scale; 8km was no guard at all |
| `_kCoarseAccuracyFloorM` | 150m | **300m** | cell centroids are usually hundreds of metres to kilometres off; 150 was still optimistic |

Coarse fixes also **no longer move the APRS-IS filter centre**: the filter string is rounded
to 0.01° (≈1.1km), so a drifting coarse fix can cross a boundary and trigger a full link
reconnect (see `_refreshFilter`) — trading a few-hundred-metre fix for a reconnect is a
terrible deal.

**About page: the name card is no longer cramped.** Header padding 14/12/10 → 16/15/14/13,
title-to-subtitle gap 2 → 4px, title 13.5 → 14.5, share row 14/11 → 16/13, and the website
icon went 32 → 34 with a tooltip (so a desktop hover tells you where it points).

**Landscape, on all three form factors.**

* **Widths inside the pane are no longer computed from the screen.** In the 2.0 landscape
  shell the messages page lives in the left pane (≤560 wide, often 200–280 on a phone),
  while bubbles used to take `screen width × 0.55`: on a 1920-wide desktop that is 1056px,
  and everything past the pane edge was silently clipped by the pane's `ClipRect` — long
  messages were cut off with no error anywhere. Bubbles now use the message area's **actual
  width** (`_availW`, captured during layout).
* **The top-left station chip degrades by available width.** With landscape plus an open
  content pane the map's left overlay can be down to about 200px, and its three counters
  (online / moving / stations) are all fixed-width children — they inevitably blew out the
  `Row`. It now drops to "online + stations" when tight, with `Flexible` + ellipsis as a
  backstop (Spanish's `en movimiento` is twice as long as the Chinese).
* **"Short landscape" is now judged by the height actually available below the top bar,**
  not by raw screen height: the top inset grows by a row for each of the disconnected and
  notice banners (+84 total), and desktop windows are often wide and short. Judging by raw
  height misses those cases — and what they produce is exactly the clipped, unreachable
  "locate" button at the bottom of the tool column. The threshold is now tied to the real
  button size (`_kToolbarColH`) instead of a magic "520".
* **Desktop mouse cursors**: self-drawn buttons (nav items, map tool buttons, top-bar pills,
  "beacon now"…) are now wrapped in `ClickCursor` (`MouseRegion` + `SystemMouseCursors.click`)
  — `GestureDetector` has **no** `mouseCursor` parameter (the first attempt assumed it did and
  CI caught the `undefined_named_parameter` error), and with no Material ink splash at least a
  hover should tell you the thing is clickable. Touch is unaffected.

**CI guards**: `check_landscape_layout.py` gained three invariants (pane-local widths,
station-chip degradation, short-landscape by available height) and `check_pos_quality.py`
was updated for the three constants plus three new ones (coarse never auto-beacons, coarse
never moves the filter centre, `BeaconPhase` has the `coarseFix` state). All eight
regression samples were verified to fail as expected.

---

## [1.6.162] - 2026-09-23

### 🔧 功能引导收敛：地图/沉浸地图改用一次性弹层；卡片更小更安静 / Guides tidied up: the full-screen map views use a one-off sheet, and the tip card is smaller and quieter

### 一、地图页「UI 重叠」的根因

上一版给引导卡硬写了 `top: topBase + 46`，而**沉浸地图入口**正好在
`top: topBase + 44` —— 卡片直接把那个按钮糊掉了。

修法走了两步，第一步是错的，记在这里：

1. 先把「统计条 + 沉浸入口」并成**同一个 `Column`** 顺序排布（结构上不可能再重叠）。
   看着对了，但按**真实几何**量过之后发现：这个竖列的高度全看字体度量，而右上图例
   是独立浮层 —— 卡片按列排下去，与图例下沿**只差 1px 就相交**。靠「差一点」压住的
   布局，换个语言（西语那句更长）或换个缩放必然翻车。
2. 最终：**地图页与沉浸地图都改用一次性底部弹层**（进入该页时弹一次，关掉即记为
   已看）。全屏地图四周全是浮层（统计 / 图例 / 工具列 / 上报横杠 / 比例尺），浮卡片
   找不到「一定不重叠」的位置 —— 弹层不参与那套定位，从根上绕开。

弹层只在页面**真的在前台**时才弹：地图在 `IndexedStack` 里（1.0 布局五个 tab 一次
全建），否则用户还在别的 tab 上时它就会抢着冒出来。

其余 14 个页面仍是正文顶部的内联卡片（它们排在内容流里，不存在重叠）。

### 二、卡片做得更小更安静

* 底色 8% → 6%、描边 22% → 16%、圆角 16 → 14、图标底托 30 → 28、说明行高 1.5 → 1.45；
* 右侧那个孤零零的 × 图标 → **「知道了」文字按钮**（更好按，也把「关掉 = 看过」说清了）；
* 地图那条文案改短：这张卡在地图左侧列里只有约 300px 宽（右侧要让开工具列），
  原来那句会折成四行；
* 弹层里多一行「之后可在『设置 → 重新查看功能引导』里再看」—— 全屏页面没有顶栏，
  这是唯一的去处提示。

### 三、顺手修了一个「检查器自己会误伤重构」的问题

`check_landscape_layout.py` 原来数 `14 + widget.leftInset` 的**出现次数**（要求 ≥4：
信息条 / 沉浸入口 / 上报横杠 / 底部坐标条）。把信息条与沉浸入口合并成同一个竖列之后，
入口自己不再需要 `leftInset`（它跟着列走），计数掉到 3 就报了个**假失败**。假失败比
没有检查更坏 —— 修它的人通常会把规则放宽。判据改成按**结构**判：竖列本身要让开、
**沉浸入口必须真的在那个竖列里**、上报横杠与底部条各自让开。新判据同样验证过会报红。

---

## [1.6.162] - 2026-09-23 (English)

### 🔧 Guides tidied up: the full-screen map views now use a one-off sheet, and the tip card is smaller and quieter

**Why the map page had overlapping UI.** The previous build hard-coded the guide card at
`top: topBase + 46`, while the immersive-map entry sits at `top: topBase + 44` — the card
covered that button outright.

The fix took two attempts, and the first one is worth recording:

1. Merging the station-count chip and the immersive entry into **one `Column`** so they
   flow in order (structurally impossible to overlap). It *looked* right, but measuring the
   real geometry showed the column's height depends entirely on font metrics while the
   legend is a separate overlay — the card ended up **one pixel** away from intersecting
   the legend. A layout held together by "it just barely fits" will break with a longer
   language (Spanish) or a different text scale.
2. Final approach: **both full-screen map views use a one-off bottom sheet** (shown once
   when the page opens; closing it records the guide as seen). A full-screen map has
   overlays on every side — count chip, legend, tool column, beacon bar, scale bar — so
   there is no position where a floating card is guaranteed not to overlap. A sheet does
   not participate in that positioning at all.

The sheet only fires when the page is **actually in the foreground**: the map lives inside
an `IndexedStack` (in the 1.0 layout all five tabs are built at once), so without that
guard it would pop up while the user was still on another tab.

The other fourteen pages keep their inline card at the top of the content — they sit in
the scroll flow, where overlap is not possible.

**Smaller, quieter card.** Background tint 8% → 6%, border 22% → 16%, radius 16 → 14,
icon chip 30 → 28, body line height 1.5 → 1.45. The lone × icon became a **"Got it" text
button** (easier to hit, and it makes "closing = seen" explicit). The map copy was
shortened, because the card is only about 300px wide there (the tool column takes the rest)
and the original sentence wrapped to four lines. The sheet gained a line pointing at
Settings → "Show all feature guides again", since full-screen pages have no app bar to
put a "show again" button in.

**Also fixed a check that punished refactoring.** `check_landscape_layout.py` used to
*count* occurrences of `14 + widget.leftInset` (requiring ≥4: info chip / immersive entry /
beacon bar / scale bar). After merging the info chip and the immersive entry into one
column, the entry no longer needs `leftInset` of its own — it inherits it — so the count
dropped to 3 and the check reported a **false failure**. A false failure is worse than no
check, because the person hitting it usually just loosens the rule. The criterion is now
structural: the column itself must be inset, **the immersive entry must really live inside
that column**, and the beacon bar and scale bar must each be inset. The new criterion was
verified to fail as well.

---

## [1.6.161] - 2026-09-23

### ✨ 功能引导：16 个页面各有「首次进入的小提示卡」/ In-app feature guides: 16 pages now show a one-off tip card on first visit

### 一、为什么不是把首次启动向导（OOBE）做长

OOBE 只解决「装完第一次怎么配」（语言 / 协议 / 呼号 / 符号 / 筛选 / 服务器）。而
**设备链路、离线地图、日志、备份**这些页面是「用着用着才会遇到」的 —— 第一次打开
时满屏控件，没人告诉你先点哪里。这版给这类页面各配一句话的提示。

### 二、形态：正文顶部一张可关闭的小卡片

* 首次进入该页时出现，**关掉即记为「已看」，不再打扰**；已看过时**不占任何位置**；
* 卡片配色与页面语义一致（图标底托 + 淡色描边 + 一句话说明「从哪下手」）；
* 设置类子页的顶栏多一个「重看本页引导」按钮，临时想再看一眼不必去设置里重置；
* 地图与沉浸地图是 Stack，卡片**浮在上面**而不插进布局 —— 插进去会改变地图尺寸。

覆盖 16 个页面：地图（主页）、台站列表、沉浸地图、消息、数据包、设备、设置、离线
地图、日志、备份、轨迹回放、主题与界面、翻译、声卡 TNC、蓝牙 TNC、PKWDWPL。

### 三、看过哪些，是可持久化、可重置的

「已看」记录存进设置（`guideSeen`，与 `oobeDone` 同类）并**纳入备份** —— 换机后
不该把已经看过的提示卡再弹一遍。设置里新增「重新查看功能引导」：确认后清空记录，
各页的小提示卡会再出现一次（挨着「重新运行设置向导」）。

### 四、引导文案是 6 语言的，且有三道静态检查兜底

加一条引导要同时动**四处**：引导表、l10n 键（6 语言）、gen-l10n 产物、页面接入点。
漏任何一处都**不会让编译或测试失败**，只会表现为「引导永远不出现」或「某个语言下
运行时崩」。新增 `tool/check_guides.py` 把这四处一一对应钉住，两个方向都查
（缺一步、以及页面里写了不存在的 id）。这条检查自己也被验证过会报红 —— 它在写完
当次就抓出了三处真问题：`audio` / `backup` / `offlineMap` 三页只给了 `guideId`
却没给 `state`，卡片会静默不出现。

---

## [1.6.161] - 2026-09-23 (English)

### ✨ In-app feature guides: 16 pages now show a one-off tip card on first visit

**Why not simply make the first-run wizard longer.** OOBE covers "how to configure the
app once" (language, terms, callsign, symbol, filter, server). But device links,
offline maps, the log and backup are pages users meet *later*, when the screen is
already full of controls and nothing says where to start.

**What it looks like.** A small dismissible card at the top of the page body, shown
once: closing it records "seen" and it never takes up space again. The card uses the
page's own accent colour and gives one line of "start here" advice. Sub-pages built on
the settings shell also get a "show this guide again" button in the app bar, so
re-reading one does not require resetting everything. On the map and immersive map the
card **floats above** the stack instead of being inserted into the layout, which would
change the map's size.

Sixteen pages are covered: map (home), station list, immersive map, messages, packets,
devices, settings, offline maps, log, backup, track replay, theme, translation,
sound-card TNC, Bluetooth TNC and PKWDWPL.

**Seen-state is persisted and resettable.** The record lives in settings (`guideSeen`,
the same family as `oobeDone`) and is **included in backups**, so a restored device
does not replay guides the user already read. Settings gained "show all feature guides
again", which clears the record after a confirmation.

**Guides are localised into six languages, with a static check behind them.** Adding a
guide touches four places: the guide table, the l10n keys (6 locales), the generated
l10n output, and the page that shows it. Missing any one of them breaks neither the
build nor the tests — it just means the guide never appears, or crashes at runtime in
one locale. The new `tool/check_guides.py` ties the four together in both directions.
The check itself was validated to fail; it immediately caught three real problems while
being written: `audio`, `backup` and `offlineMap` passed a `guideId` without `state`,
so their cards would have silently never appeared.

---

## [1.6.160] - 2026-09-23

### 🔧 名片卡不再压住封面：退回封面下方，中间留 12px / The business card no longer overlaps the hero — it sits below it with a 12px gap

上一版让名片卡上骑 14px 压住照片下缘（想做出「卡片骑在图上」的层次）。实机看下来
不合适：照片底部被挡掉一条，**圆角切在图上**，看着像没对齐而不是有意为之。

现在名片卡退回封面下方，中间留 12px 间隙 —— 封面是完整的一张照片，名片卡是
封面之下的第一张卡，层次由留白而不是重叠来表达。

只改这一处间距，其余版式与上一版一致。

---

## [1.6.160] - 2026-09-23 (English)

### 🔧 The business card no longer overlaps the hero — it sits below it with a 12px gap

The previous build lifted the business card by 14px so that it rode the bottom edge
of the photo. On a real device this reads wrong: a strip of the photo is hidden and
the card's rounded corners cut into the image, which looks like a misalignment
rather than a deliberate layer.

The card now sits **below** the hero with a 12px gap — the hero is one complete
photograph, and the card is simply the first card under it. Depth comes from the
whitespace instead of the overlap.

Only this spacing changed; the rest of the layout is identical to the previous
version.

---

## [1.6.159] - 2026-09-23

### 🎨 关于页重做：实景封面 + 玻璃质感排版，删掉「功能特性」一节 / About page redesigned with a photo hero cover and glass-styled layout; the Features section is removed

## 一、封面从「Logo 底图」换成实景照片

原来的封面是 `assets/logobg.jfif`（一张 Logo 底图）压在圆角卡片里，中央堆一个
Logo + 标题，四边留一堆空。问题不在图本身，而在**信息全挤在正中**：上下各空出
一大条，看着像占位符。

现在换成泰德峰（Pico del Teide）实景照，内容按从左下角生长：

* **版本号**挪进右上角的玻璃胶囊，不再在正文里单独占一行；
* **Logo + APRSlocus + 副标题**落到左下角，压一层「顶部轻压暗 → 中部透明 →
  底部深墨」的渐变，白字压在亮天空上也读得清；
* 卡片内侧补一道 0.8px 半透明描边，图与卡片之间多一道光边。

## 二、封面高度随宽度走，不再硬编码 252

底图是 3:2（1280×853）。原来容器固定 252px，在桌面宽屏（卡片宽 700+）下
`BoxFit.cover` 会把图裁成中间一条 —— 火山正好被切出去。

现在高度由宽度推：`(宽 × 0.64).clamp(196, 300)`。手机竖屏约 232，平板/桌面给到
300 封顶。宽度/高度比超过 1.62（比原图还扁的超宽屏）时改用 `BoxFit.contain`：
宁可上下留一点边，也不能把主体裁掉。

## 三、桌面宽屏限宽居中

封面与正文套**同一个** `ConstrainedBox`（600）。之前 Windows 全屏时卡片会被
拉成整屏宽，行宽过长很难读；限宽居中后视觉焦点回来了。一开始是封面 560、
正文 640 两套宽度，宽屏下两者边缘对不齐、看着像错位，索性并成一个容器。

## 四、删掉「功能特性」一节

七行 `_feature`（实时地图 / GPS / 信标 / 消息 / 自动连接 / 图层过滤 / FMO）在
App 里是用户已经看得见的功能，关于页重复列一遍只是把页面拉长。整节移除，
`features` 系列 l10n 键保留（不删键，避免影响其它语言文件同步）。

## 五、其它排版

* 「分享」从一个孤零零的描边小胶囊改成**整行可点**的入口（图标 + 标题 + 箭头）；
* 分节标题改成「淡色底托图标 + 标题 + 右侧细横线」，一页看下来有节奏；
* 页脚加了分割线、放大了行高，并在最底部标出封面摄影署名
  （Pixabay / frankpotters7）。

## 六、版式改成「名片式」：分节 8 → 5

- **名片卡压在封面下缘**（上骑 14px）。左上是「呼号 · 名字」，右上是一颗官网
  图标按钮，下面一整行是分享入口。以前这三样拆成「作者」分节 + 一张独立的分享
  卡，光这两块就占两个分节；并成一张卡后封面与身份连成一体，整页少一个分节。
- **去掉作者个人站（theez.top）与「站长」字样**。官网按钮改为指向 App 官网
  `aprslocus.theez.top`（底部「用户反馈」里本来就有这一项），关于页不再出现
  作者个人站。
- **「开源致谢」+「许可证声明」→ 一节「开源与许可」**：四个开源项排成 2×2 网格
  （原来四行「图标 + 标题 + 说明」白占四行高度），下面接 GPL v3、用户协议与
  许可声明正文。
- **「测试成员」+「AI 算力支持」+「赞助与鸣谢」→ 一节「致谢名单」**：呼号改成
  chip 后按 `Wrap` 自动折行，AI 算力支持收成一行小字，赞助入口降为卡内一行。
- 分节标题文案随之新增两个 l10n 键（`ossLicenseSection`、`creditsSection`，
  6 语言齐全）；旧键（`openSource`、`licenseSection`、`website` 等）保留不删，
  避免影响其它语言文件的键同步。
- 长按彩蛋全部保留：名片卡的呼号仍是 `BG7LZQ`，测试成员 chip 与「代码优化」
  那行也都能长按。

---

## [1.6.159] - 2026-09-23 (English)

### 🎨 About page redesigned with a photo hero cover and glass-styled layout; the Features section is removed

**Hero cover.** The old hero used `assets/logobg.jfif` (a logo backdrop) with a
logo and title stacked in the centre, leaving large empty bands above and below.
It is replaced by a real photograph of Pico del Teide with the content anchored
to the lower-left: the version moves into a frosted-glass pill in the top-right,
and the logo, wordmark and subtitle sit on a dark gradient (light at the top,
transparent in the middle, deep ink at the bottom) so white text stays readable
against the bright sky. A 0.8px translucent inner border separates the photo from
the card edge.

**Adaptive hero height.** The photo is 3:2 (1280×853). With the old fixed 252px
height, `BoxFit.cover` cropped it to a thin centre strip on wide desktop windows
and cut the volcano out of frame. The height is now derived from the width —
`(width × 0.64).clamp(196, 300)` — roughly 232 on a phone and capped at 300 on
tablets/desktop. When the width/height ratio exceeds 1.62 (ultra-wide windows) it
falls back to `BoxFit.contain`, preferring letterboxing over cropping the subject.

**Constrained width on desktop.** The hero and the body now share **one**
`ConstrainedBox` (600). Previously the cards stretched across a full-screen
Windows window, producing unreadably long lines. An earlier pass capped them
separately (hero 560, body 640), which left their edges misaligned on wide
screens — hence the single container.

**Features section removed.** The seven `_feature` rows (live map, GPS, beacon,
messages, auto-connect, layer filter, FMO) duplicated functionality the user can
already see in the app, and only made the page longer. The `features` l10n keys
are kept so the other locale files stay in sync.

**Business-card layout (sections 8 → 5).** A single card now rides the bottom edge
of the hero (lifted 14px), carrying the callsign and name, a globe button on the
right, and a full-width share row. Those three used to be an "Author" section plus
a separate share card; merging them removes one section and ties the hero to the
app's identity. The author's personal site (`theez.top`) and the "site owner"
label are **removed** — the globe button now opens the app's own site
(`aprslocus.theez.top`), which the Feedback section already listed. "Open source
thanks" and "License" merged into "Open source & licence", with the four projects
in a 2×2 grid (they previously occupied four full rows); "Test members", "AI
compute support" and the sponsor entry merged into "Credits", with the callsigns
as wrapping chips. Two new l10n keys were added (`ossLicenseSection`,
`creditsSection`) across all six locales; older keys are kept so the locale files
stay in sync. Every long-press easter egg still works.

**Other polish.** The share entry became a full-width tappable row (icon, title,
chevron); section headers gained a
tinted icon chip and a trailing hairline rule; and the footer now has a divider,
looser line height and a photo credit for the cover
(Pixabay / frankpotters7).

## [1.6.158] - 2026-09-23

### 🐛 修「退出设置子页时公告横幅闪一下」；公告入口搬到设置主页最底下 / Fixing the flash when leaving a Settings sub-page, and moving the announcement entry to the bottom of the Settings home screen

## 一、「公告横幅怎么显示在设置子页？退出动画会闪一下」

这不是横幅的问题，而是**转场底**的判据在**弹出方向**漏了整整一帧。

背景：应用只有一层底（`MaterialApp.builder` 里那层）。而 Flutter 在路由转场期间会把
新路由的 OverlayEntry 设为**非 opaque**，于是动画期间**旧路由照常绘制**；
本项目各页面底色是**透明**的（`C.pageFill`：有底时透明）—— v1.6.146 就是因此
给转场期额外加了一份「底」，免得动画期间透出上一页。

那份底的判据写的是 `v >= 1 ? 不画 : 画`：

* **推入**时它是对的（推入第一帧值就是 0，底照画）；
* **弹出**时正好反了 —— `AnimationController.reverse()` 只把 status 置为 reverse，
  **值要等下一个 tick 才动**，而 ticker 的**首次回调 elapsed 恒为 0**：值仍然是 1.0。

于是弹回后的第一帧里三件事同时发生：框架已按 `opaque = false` 把**底下那一页**画了；
退出中的页面是透明的；这份「底」又被 `v >= 1` 判成「不用画」。三者叠加 =
**底下那一页整整透出一帧**。2.0 布局下底下就是地图，而公告横幅正好浮在地图上、
位置又与设置子页里那条横幅同高 —— 看起来就成了「横幅显示在设置子页上」。

**修法**：判据从「值到没到 1」改成「**转场是否进行中**」（status），并挂
`addStatusListener`。这里必须挂状态监听：`reverse()` **不通知值监听器**
（`ValueListenableBuilder` / `AnimatedBuilder` 都收不到那一下），而弹出时
**恰恰只有在值还没变的那一帧**需要把底画上。新的 `_TransitionBackdrop` 用
**排除法**判断没停稳（`completed` / `dismissed` 之外都算转场中），不列举
forward / reverse —— 将来状态只可能更多。停稳后照样不常驻，不会与 `builder` 那份底重复合成。

⚠ 这也意味着：这个闪只在**开了磨砂玻璃/云母材质或设了背景图**时才会出现
（那时页面底色才是透明的；材质关掉时页面是实色，透不出来）。

## 二、公告：子页不再放横幅，入口搬到设置主页最底下

* **设置子页（设置 → 显示）里不再放横幅**，只留「公告横幅」开关；
* **设置主页最底部**新增「公告」入口（在备份之后、关于之前；退出应用那颗销毁性
  按钮仍留在最底）。

为什么是「按钮」而不是在设置主页也放一条横幅：横幅是**被动可见**的通知
（主页/地图那条已经在做这件事），这里要的是「我想看时点一下」—— 两处都放横幅
才是重复的。

这个入口的几个取舍：

* **点它才联网**（先网络、失败退缓存），不在进入设置页时预拉。横幅那个开关的承诺是
  「关了就不在后台联网」，而**用户主动点这一下**不是后台行为 —— 所以开关关着时
  这个入口**依旧可用**；否则「不想在主页看到横幅」的人就再也读不到公告了。
* 取不到就如实弹一句「暂无公告」，不留白也不假装成功。
* 全文仍是**底部弹层**（与横幅点开的是同一个），没有退回整页。
* 加了一颗转圈与防连点：否则手抖两下会发两次请求、叠两层弹层。

## 三、检查器：抓到一个真实的「假绿」

`tool/check_notice.py` 原来有一条断言「设置子页必须有 `NoticeBanner(`」。
而开关那一行写的是 `st.setNoticeBanner(v)` —— **它含有 `NoticeBanner(` 这个子串**，
所以这条断言一直是假绿的（子页横幅删了也不会报）。这次删掉横幅才暴露出来。
现在改成：先把 `setNoticeBanner(` 整个剔掉再搜（只加左括号是不够的）。

同时补了两条正向断言（设置主页必须 `showNoticeSheet(` —— 点了要真的打开全文；
必须 `NoticeStore.instance.load(` —— 得先取到内容才能弹层）和一条反向断言
（设置子页不许再出现 `NoticeBanner(`）。三个回归样本都验过会报红。

另新增 `tool/check_transition_backdrop.py`（已接进 CI）：钉住「转场底必须按 status 判断」
（不许再出现 `value >= 1` 当转场结束）、必须挂/摘状态监听、底必须画在页面之下、
底必须与 `builder` 同源，并顺带钉住这套机制的前提（`C.pageFill` 仍是「有底时透明」）。

## 四、手册：显示那一节不再说「顶部有一条公告横幅」

横幅现在在主页/地图顶部、不在显示子页里 —— 三语手册改成「另有公告横幅开关」
并补上设置主页底部那个入口。三语 39 页已重新生成。

---

## [1.6.158] - 2026-09-23 (English)

### Fixing the flash when leaving a Settings sub-page, and moving the announcement entry to the bottom of the Settings home screen

## 1) “Why is the announcement banner showing inside a Settings sub-page? Leaving the page flashes”

It was not the banner — the backdrop painted during route transitions was being skipped for
**exactly one frame on the pop direction**.

The app has a single backdrop layer (the one in `MaterialApp.builder`). During a route
transition Flutter marks the incoming route's OverlayEntry **non-opaque**, so the **old route
keeps painting**; and this project's pages are **transparent** by design (`C.pageFill` is
transparent whenever a backdrop exists). That is why v1.6.146 added an extra copy of the
backdrop for the duration of a transition.

That copy decided what to do with `v >= 1 ? skip : paint`:

* on **push** it was correct (the value starts at 0, so the backdrop was painted);
* on **pop** it was backwards — `AnimationController.reverse()` only sets the status to
  reverse; the **value moves on the next tick**, and a ticker's **first callback always
  reports elapsed = 0** — so the value is still 1.0.

On that first frame after a pop, three things happen at once: the framework already paints
the **page underneath** (`opaque = false`); the outgoing page is transparent; and the
backdrop is skipped because `v >= 1`. The result is **the page underneath showing through
for a full frame**. In the 2.0 layout that page is the map, and the announcement banner
floats on the map at exactly the height of the banner in the sub-page — so it reads as
“the banner is displayed inside the Settings sub-page”.

**The fix**: the criterion is now “**is a transition in progress**” (status) instead of “did
the value reach 1”, driven by `addStatusListener`. A status listener is mandatory here
because `reverse()` **does not notify value listeners** (`ValueListenableBuilder` /
`AnimatedBuilder` never hear about it), yet on pop the backdrop is needed **precisely on
the frame where the value has not changed yet**. The new `_TransitionBackdrop` decides by
**elimination** (anything other than `completed` / `dismissed` counts as in-transition)
rather than listing forward / reverse. Once settled it still does not persist, so it never
double-composites with the builder's backdrop.

⚠ This also means the flash could only appear with the **frosted-glass/mica material or a
background image** enabled — that is when page backgrounds are transparent.

## 2) Announcements: no banner in the sub-page, entry moved to the bottom of Settings

* The **Settings sub-page (Settings → Display) no longer shows a banner**, only the
  “Announcements” toggle;
* The **bottom of the Settings home screen** gained an “Announcements” entry (after Backup,
  before About; the destructive “Quit app” button stays last).

Why a button rather than another banner on the Settings home screen: a banner is a
**passively visible** notice (the home/map banner already does that job) — what was asked
for here is “a tap when I want to read it”. Two banners would simply be duplication.

A few deliberate choices in that entry:

* **It only goes online when tapped** (network first, cached copy as fallback); nothing is
  prefetched on entering Settings. The banner toggle promises “off means no background
  network requests”, and **the user tapping this** is not a background request — so the
  entry **stays available even when the toggle is off**. Otherwise anyone who hid the
  banner on the home screen could never read announcements again.
* If nothing can be fetched it says “No announcements yet” instead of showing a blank or
  pretending to succeed.
* The full text still opens in a **bottom sheet** (the very same one the banner opens) —
  no regression to a full page.
* A spinner and a double-tap guard were added; without them two quick taps fire two
  requests and stack two sheets.

## 3) Checkers: caught a real false green

`tool/check_notice.py` had an assertion “the Settings sub-page must contain
`NoticeBanner(`”. But the toggle line reads `st.setNoticeBanner(v)` — which **contains the
substring `NoticeBanner(`** — so that assertion had been passing vacuously all along (it
would not have reported the banner's removal either). It only surfaced when the banner was
deleted. The check now strips `setNoticeBanner(` first (adding the opening parenthesis
alone is not enough).

Two positive assertions were added (the Settings home screen must call `showNoticeSheet(`
— tapping has to actually open the full text — and must call
`NoticeStore.instance.load(` — content is needed before a sheet can be shown) plus one
negative assertion (no `NoticeBanner(` in the Settings sub-page). All three regression
samples were verified to go red.

A new `tool/check_transition_backdrop.py` (wired into CI) pins the fix: the backdrop must
be judged by status (no `value >= 1` as “transition finished”), the status listener must be
added **and removed**, the backdrop must sit **behind** the page, it must come from the same
source as the builder's, and the mechanism's precondition (`C.pageFill` still transparent
with a backdrop) is pinned too.

## 4) Manual: the Display section no longer claims a banner “at the top”

The banner now lives at the top of the home screen / map, not in the Display sub-page — the
three-language manual says “an announcement toggle” and mentions the new entry at the bottom
of the Settings home screen. All 39 pages were regenerated.

## [1.6.157] - 2026-09-23

### 🐛 修「底图切换面板弹不出来」（v1.6.151 起一直坏着）；顺手补同类守卫 / Fixing the base-map panel that would not open, plus a guard against the same class of bug

## 一、底图按钮点不开

反馈：「在主界面不能切换地图类型，无法弹出选择面板」。

**根因非常小**：工具列第三颗按钮（底图）的回调写成了

```dart
onTap: () => _showMapTypeMenu,      // 漏了 ()
```

箭头函数体是一个**裸标识符** —— 它只是**返回这个函数本身**，从不调用它。
点下去什么都不发生，面板自然弹不出来。

**为什么编译、analyze、测试全都不会报**：`GestureDetector.onTap` 的类型是
`VoidCallback`（返回 `void`），而 Dart 在**返回值位置**把 `void` 当作顶类型，
于是 `void Function() Function()`（返回函数的函数）可以赋给 `void Function()`。
没有任何内置 lint 会拦这种写法 —— 典型的「能编译、点了没反应」。

这一处是 v1.6.151 重排工具列时手滑改坏的（改之前是正确的方法引用），
所以 **v1.6.151 ~ v1.6.156 都点不开底图面板**。现在恢复成直接传方法引用，
结构上不可能再犯。

## 二、检查器：补一条同类守卫

`tool/check_ui_wiring.py` 增加第 6 组：回调不能「只返回函数、不调用」。
判据限定在 `onXxx: () => 名字` 这一形态上 —— 不限定作用域的话会误报
`builder: (_, __) => icon`（builder 返回一个局部 widget 变量，完全合法），
这一点是实测出来并写进注释的。已用回归样本验证：把括号去掉，CI 直接报红。

## 三、顺手把两处「写死的判据」改成自洽判据

本月被同一类问题咬了三次（v1.6.155 首页条数、v1.6.156 首页条数、这次手册设置页行数）：
判据里写死数字，写死之后**加了内容就误报** ——「内容是对的、检查是旧的」。
两处都改成自洽判据：

* **首页更新日志**：不再数「有几条」，而是**逐条点名** —— 生成器里配置的每个版本
  都必须在三页上出现（少一个版本就报红）。
* **手册设置页表格**：不再比 196 行，而是要求**三语表格互相对齐** + 15 个分组 +
  行数下限（某语言的表格漏行才是真问题，而那次正是加了一个设置项触发的）。

## 四、公告横幅挪到主页，打开改成底部弹层，并且能关

（这一条是 v1.6.156 之后、同一批改动里的调整）原先横幅只在**设置子页**里、
点开是 **push 一个整页**。现在按反馈调成：

* **主页也有横幅**：1.0 放在顶栏与内容之间；2.0 压在地图上、顶栏之下
  （横屏同样有，且左边让开导航竖条/内容面板）。两处都跟设置页那条共用同一份内容。
* **打开改成底部弹层**：从底部升起、可拖动关闭、长内容整层可滚 —— 读公告不必
  离开地图、也不必按返回。
* **横幅自带关闭按钮**：点它 = 把「公告横幅」这个**开关置为 off**（所以两处的
  横幅一起收起，设置页的开关同步变成「关」）。刻意不另存一个「已忽略」标记：
  那种状态用户看不见、也回不去，会出现「我明明关了它明天又回来」；置 off 之后
  想再看，打开开关即可 —— 一个来源、两种入口。
* 2.0 那边把横幅高度**算进地图的顶部让位量**（常量 34px），否则它会压住地图
  自己的信息条 / 图例 / 工具列 —— 与未连接横幅同一套口径。

## 五、手册补上 v1.6.156 的新东西（三语 39 页已重新生成）

* **位置信标 → 速度分档**：补「航向变化」打点，含两道闸 —— **只在行驶中生效**
  （停着不动时航向本身就是噪声）、**两次之间至少隔 20 秒**（发卡弯上会把信道刷满）；
* **设置参考 → 显示**：补公告横幅的说明（内容取自官网公告区、改官网即可发通知、
  断网用缓存、关掉后不再联网）。

---

## [1.6.157] - 2026-09-23 (English)

### Fixing the base-map panel that would not open, plus a guard against the same class of bug

## 1) The base-map button did nothing

The report: “on the main screen I cannot switch map type — the selection panel will not open.”

**The cause was tiny**: the third toolbar button (base map) had its callback written as

```dart
onTap: () => _showMapTypeMenu,      // the () is missing
```

The arrow body is a **bare identifier** — it merely **returns the function itself**
and never calls it. Tapping does nothing, so the panel never opens.

**Why neither the compiler, analyze, nor tests catch it**: `GestureDetector.onTap` takes
a `VoidCallback` (returning `void`), and Dart treats `void` in **return position** as a
top type — so `void Function() Function()` (a function returning a function) is
assignable to `void Function()`. No built-in lint rejects that — the classic
“compiles fine, does nothing when tapped”.

This was broken by a slip while rearranging the toolbar in v1.6.151 (it had been a correct
method reference before), which means **v1.6.151 through v1.6.156 could not open the base
map panel at all**. It is back to passing the method reference directly, a form that
cannot regress this way.

## 2) A guard for the same class of bug

`tool/check_ui_wiring.py` gained a sixth group: callbacks must not “return a function
without calling it”. The check is scoped to the `onXxx: () => name` shape — without
that scoping it false-positives on `builder: (_, __) => icon` (a builder returning a local
widget variable, perfectly legal), a detail that was measured and is recorded in the code.
Verified against a regression sample: remove the parentheses and CI goes red.

## 3) Two hard-coded assertions replaced with self-consistent ones

This month the same class of problem bit three times (homepage entry count in v1.6.155,
again in v1.6.156, and the manual settings row count now): a hard-coded number means
**adding content trips the check** — “the content is right, the check is stale”.
Both are now self-consistent:

* **Homepage changelog**: no longer counts entries; it **names every version** in the
  generator's config and requires each to appear on all three language pages.
* **Manual settings table**: no longer compares against 196 rows; it requires the three
  languages to **agree with each other**, 15 groups, and a row-count floor (a missing row
  in one language is the real problem — and that is exactly what adding a setting caused).

## 4) The announcement banner moves to the home screen, opens in a bottom sheet, and can be closed

(An adjustment made after v1.6.156, shipped in the same batch.) The banner used to live
only inside the **Settings sub-page**, and tapping it **pushed a full page**. It now works
as follows:

* **The home screen has a banner too**: in 1.0 it sits between the top bar and the content;
  in 2.0 it floats over the map, under the top bar (landscape included, shifted right to
  clear the navigation rail and content pane). Both share the same content as the one in
  Settings.
* **Opening uses a bottom sheet**: it rises from the bottom, can be dragged away, and the
  whole sheet scrolls for long notices — reading an announcement no longer takes you off
  the map and no longer needs a Back press.
* **The banner carries its own close button**: tapping it sets the **announcement switch to
  off** (so both banners collapse together and the Settings switch follows). A separate
  “dismissed” flag was deliberately avoided: that state is invisible and irreversible,
  producing “I definitely turned it off and it came back tomorrow.” With the switch off,
  just turn it back on — one source of truth, two entry points.
* In 2.0 the banner’s height is **counted into the map’s top inset** (a 34 px constant);
  otherwise it would sit on top of the map’s own info chip, legend and tool column — the
  same convention as the offline banner.

## 5) The manual now covers v1.6.156's additions (39 pages regenerated, three languages)

* **Beacon → speed tiers**: the new **turn** trigger, including its two gates — **only
  while moving** (heading is noise when parked) and **at least 20 s apart** (hairpins would
  otherwise flood the channel);
* **Settings reference → Display**: a note on the announcement banner (content comes from
  the website's announcement section, publishing needs no app release, the cached copy is
  used offline, and switching it off stops all network requests).

---

## [1.6.156] - 2026-09-23

### 📢 公告横幅（官网 Markdown，应用内渲染）；智能信标支持「按转弯」打点；台站备注看得出能输入 / An announcement banner rendered from the website's Markdown; turn-based smart beaconing; an editable-looking comment field

## 一、公告横幅：改官网就能发通知，不用等新版

用户要的是「一个用户可以打开的公告横幅，内容从官网文件夹拉取，md 应用内支持渲染
MD 和超链接」。现在设置 → 显示 里多了一条横幅，默认开启。

**官网那侧**：`docs/notice/<语言>.md`（六份：简中 / 繁中 / 英 / 日 / 西 / 印尼）。
**改文件 → 推 main → 官网部署（约一分钟）→ 用户下次打开设置就能看到**，
不必发新版本 —— 这才是「公告」该有的时效性。

**应用那侧三层**：

* 拉取有**兜底链**：`notice/<当前语言>.md` → `notice/en.md` → **上次成功拉到的缓存**。
  缓存的意义是「断网也看得见」：没有它，飞机上、地铁里打开设置就是一片空白。
* **渲染用 `markdown` 解析器 + 自己拼 Flutter widget**（只引解析器，不引渲染库）：
  样式跟随应用自己的排版令牌，链接行为也由我们决定。支持标题、粗斜体、列表、
  引用、代码块、**表格**、图片、删除线、自动链接。
* 全部拿不到时如实写「暂无公告」+ 重试按钮，**不留白** —— 留白会让人以为功能坏了。

三个细节值得一提：

1. **开关关掉时一次网络请求都不发**。用户关它多半就是不想让它联网，所以这不只是
   「藏起来」。
2. **打开时先用缓存立刻显示**，再后台刷新；刷新失败**保留**旧内容而不是清空。
3. 缓存内容会标出「离线缓存 · 时间」，用户据此知道这不是最新的。

## 二、智能信标新增「按转弯」打点（角度每档可自定义）

原来的智能信标有「定时」和「按距离」两路判据。距离与定时都答不了
**「这个弯该不该补一个点」**：盘山路上车速慢，距离门限很久才够，而连续发卡弯
正是最该有轨迹的地方 —— 缺了这条，地图上那段就是一串被拉直的直线。

现在上报判据是「定时到了，**或**走够了，**或**拐过去了」。角度**每一档单独设置**
（10~180°，0 = 关闭），默认城市档 45°、高速档 30°；档位行显示成
「每 60 秒 · 或移动 400 m · 或转 45°」。直路巡航时航向不变，它一次都不会触发。

三个必须处理的细节（缺一个都会变成「每个点都发」，把共享信道刷满）：

* **角度要环绕**：359° → 1° 是转了 2°，不是 358°。直接相减会把「几乎没转」判成
  「转了大半圈」。
* **只在行驶中生效**（≥5 km/h）：停着不动时航向本身就是噪声，指南针也会被身边
  铁器带偏，抖动足以越过 45°。
* **两次之间至少 20 秒**：发卡弯上 30° 阈值可能几秒就满足一次，各家智能信标都带
  速率上限正是这个原因。

## 三、台站备注：看得出来这里能输入

反馈是「台站备注，用户都不知道那里是可以输入的」。根因很具体：输入框是
**无边框、无底色、无占位提示**的，而「台站备注」默认就是空的（v1.6.80 起
默认清空）—— 于是那一行右边**整片空白**，和旁边静态的「标签 + 值」行长得一模一样。

现在做三件事：**空值显示占位提示**（通用的「点击输入」，台站备注那一行写
「未填写 · 点这里输入」）、**输入区给一层浅底 + 圆角 + 淡描边**、**聚焦时描边变蓝**。
全仓 42 处输入行一起受益。

## 四、检查器

新增 `tool/check_notice.py`（已接进 CI）：官网六个语言文件齐备、**开关关闭时不联网**、
Markdown 走 GFM 扩展集、链接交给系统浏览器、相对地址补全、表格/代码块/图片分支都在、
开关落盘并进备份。这几条都能正常编译、也能通过 analyze，只在真机上表现成
「某些语言看不到公告」「关了还在请求」「链接点了没反应」。

`check_beacon_track.py` 增补 8 条盯住转弯打点（环绕折算、两道闸**被用上**、
记录上次航向、落盘读回、设置页字段与写回）。

## 五、这一轮踩的坑（都记在代码里）

* **检查器匹配到了文档注释里的字**：`markdown_view.dart` 的注释里写着「用
  `ExtensionSet.gitHubFlavored` 是为了表格」，于是把代码换成 commonMark 仍然报绿。
  已加 `code_only()`，只搜代码行。
* **断言了名字、没断言实现**：只查 `_abs(` 出现过 —— 把**定义**改名后调用点仍在，
  照样报绿；转弯打点的两道闸也只查了常量名。已改成断言真正起作用的那一行。
* **`git checkout <file>` 会把未提交的改动一起还原**（本轮犯了两次），改用 `cp` 备份。
* CI 报的 4 处编译错误：可空值未提升 ×3、l10n 占位符 `type: int` 却传了字符串 ×3、
  `late` 字段初始化器里引用 `widget` ×2。

---

## [1.6.156] - 2026-09-23 (English)

### An announcement banner rendered from the website's Markdown; turn-based smart beaconing; a comment field that looks editable

## 1) The announcement banner: publish from the website, no new release needed

The request: a banner the user can switch on, whose content is pulled from a folder on
the website, with Markdown and hyperlinks rendered in-app. There is now a banner at the
top of Settings → Display, on by default.

**On the website**: `docs/notice/<language>.md` (Chinese, Traditional Chinese, English,
Japanese, Spanish, Indonesian). **Edit the file → push to main → the site deploys
(~a minute) → users see it the next time they open Settings** — no new version
required, which is the whole point of an announcement.

**In the app**, three layers:

* Fetching has a **fallback chain**: `notice/<current language>.md` → `notice/en.md`
  → **the last successfully fetched copy**. The cache exists so announcements remain
  visible offline — without it, Settings on a plane is simply blank.
* **Rendering uses the `markdown` parser plus our own Flutter widgets** (parser only, no
  rendering library): styling follows the app's own type tokens and link behaviour stays
  ours. Headings, bold/italic, lists, quotes, code blocks, **tables**, images,
  strikethrough and autolinks are all supported.
* When nothing can be obtained it says “No announcements yet” with a Retry button
  rather than showing nothing — blank space reads as “the feature is broken”.

Three details worth naming:

1. **With the switch off, not a single network request is made.** People usually turn it
   off because they do not want it online, so this is not just “hidden”.
2. **Opening it shows the cached copy immediately**, then refreshes in the background;
   a failed refresh **keeps** the old content instead of clearing it.
3. Cached content is labelled “Offline copy · time” so users know it may be stale.

## 2) Smart beaconing gains a third trigger: turning (angle configurable per tier)

Smart beaconing had *timer* and *distance*. Neither answers **“should this corner add a
point?”** — on mountain roads you are slow, so the distance threshold takes ages to
reach, yet those hairpins are exactly where the track matters most. Without this trigger
that stretch becomes a series of straightened lines.

The trigger is now “the timer expired, **or** you moved far enough, **or** you turned far
enough”. The angle is **per tier** (10–180°, 0 = off); defaults are 45° for the city
tier and 30° for the highway tier, and each row reads “Every 60 s · or 400 m · or 45°”.
Cruising straight, the heading does not change and it never fires.

Three details that each turn this into “beacon on every fix” if missed — and flood a
shared channel:

* **Wrap the angle**: 359° → 1° is a 2° turn, not 358°. Subtracting directly makes
  “almost no turn” read as “turned most of a circle”.
* **Only while moving** (≥ 5 km/h): heading is pure noise when parked, and a compass near
  iron drifts enough to cross 45° on its own.
* **At least 20 s between turn-triggered beacons**: on a hairpin a 30° threshold can be
  satisfied within seconds; rate limiting is why every smart beacon implementation has it.

## 3) The station comment now looks editable

The report: “nobody knows that the station comment can be typed into”. The cause was
concrete: the field had **no border, no fill and no placeholder**, and the comment
defaults to empty (since v1.6.80) — so the right-hand side of that row was **entirely
blank**, indistinguishable from the static “label + value” rows beside it.

Three changes: **an empty field shows a placeholder** (“Tap to type” generally; “Not
set · tap to type” on the comment row), **the input area gets a soft fill, rounded
corners and a hairline border**, and **the border turns accent blue on focus**. All 42
input rows in the app benefit.

## 4) Checkers

New `tool/check_notice.py` (wired into CI): the six website files exist, **the switch
being off means no network call**, Markdown uses the GFM extension set, links go to the
system browser, relative URLs are completed, table/code/image branches exist, and the
switch persists and is included in backups. All of these compile and pass analyze fine
and only misbehave on a device (“some languages never see announcements”, “it still
phones home after I turned it off”, “the link does nothing”).

`check_beacon_track.py` gained eight assertions covering the turn trigger (angle wrap,
both rate gates **actually used**, last heading recorded, persisted and restored, the
settings field and its write-back).

## 5) Things this round taught us (all recorded in the code)

* **A check matched text inside a doc comment**: `markdown_view.dart` comments explain
  why `ExtensionSet.gitHubFlavored` is used, so swapping the code to commonMark still
  passed. `code_only()` now restricts checks to code lines.
* **Asserting a name instead of the implementation**: checking that `_abs(` appears
  passes even after the **definition** is renamed, since call sites remain; the two turn
  gates only checked constant names. Both now assert the lines that actually do the work.
* **`git checkout <file>` also discards uncommitted work** (twice this round) — switched
  to `cp` for backup/restore.
* Four compile errors reported by CI: nullable values not promoted × 3, l10n placeholders
  declared `type: int` while strings were passed × 3, and `late` fields referencing
  `widget` in initializers × 2.

---

## [1.6.155] - 2026-09-23

### 🖱 四条界面反馈：图层面板「点了没反应」、会话输入框藏底下、未连接提示、在地图查看不回地图 / Four UI reports: unclickable layer panel, hidden chat input, weak offline notice, and “view on map” not switching back

## 一、地图上的按钮「点了没反应」—— 只有图标那一小块能点

反馈是「图层选择面板打不开」。真凶不在面板，在**按钮的命中区**：

按钮的底色来自 `BoxDecoration`，而它对应的 `DecoratedBox`
（`RenderDecoratedBox extends RenderProxyBox`）**没有重写 `hitTestSelf`** ——
也就是**不吸收点击**，命中全交给子节点。于是默认的 `deferToChild` 把可点区域
缩到中间那个 **20px 图标**上：38px 的按钮只有中心约 28% 能点，按到边缘、
圆角**完全没反应**。

对比很能说明问题：Flutter 自己的 `IconButton` / `InkWell` 全是 opaque；
而本应用里，外壳（顶栏/导航）的按钮早就写了 opaque，**只有地图页的按钮漏了**
—— 与「地图上的控件点了没反应」这句反馈完全吻合。

已修：工具列（图层 / 轨迹分组 / 底图）与右列缩放工具（放大/缩小/轨迹/
热力图/定位）共 13 颗按钮，一律 `HitTestBehavior.opaque` —— 整块都能点。

## 二、会话页的输入框藏在面板底下 → 进会话自动展开

2.0 的内容面板是**按最高档高度布局、只裁出可视区**的（这是 v1.6.148 治
「拖动卡 + 一拖就变白」的设计）。于是半屏档下页面只露出上半部分，而输入框在
页面最底部 —— 正好落在裁切线之下，**看不见也点不到**，必须先手动把面板拉到
最高才能打字。

现在一进入会话就请求外壳把面板展开到最高档（退回会话列表时复位），
打字前不再需要先找把手。

## 三、未连接提示强化

2.0 里「未连接」只由右上角那一颗小胶囊表达，还和天气、连接按钮、定位按钮挤在
一起 —— 未连接时整屏看起来「一切正常」，而实际上**发送、信标、消息全都发不
出去**。（1.0 里有一条明显的横幅，重写 2.0 外壳时只留下了胶囊。）

现在补回一条**未连接横幅**：橙边框、两行说明 +「连接」按钮，**整条都可点**
（点一下即连）。三个细节：

* **只读模式不显示** —— 只启用 PKWDWPL 这类只收来源时，没有发射链路本来就是
  正常的，挂一条「未连接」只会让人白去点连接、白去查设置；
* 它占用的高度**算进地图的顶部让位量**（与底部让位同一套口径），否则会压住
  地图自己的信息条 / 图例 / 工具列；
* 竖屏与横屏各一处。

## 四、台站页「在地图查看」之后不回地图

`focusOnMap` 只改了一个状态值，而**切回地图页这件事是外壳的职责**。
1.0 里这段逻辑在 `HomePage._onStateChanged` 里，重写 2.0 外壳时整段漏掉了 ——
结果是：地图在背后悄悄飞到了那个台站，用户却还停在台站面板上，看着就像
「点了没反应」。

现在外壳接住了这个请求（以及「在地图选点」）：切回地图页并把内容面板收起，
与 1.0 的行为一致。

⚠ 一个容易写错的地方：这类「页面请求外壳做事」的信号**不改变外壳自己显示的
值**，所以必须放在外壳那行「显示值没变就直接返回」的**前面**，否则会被它
提前返回吃掉（检查器专门盯这一条）。

## 检查器

新增 `tool/check_ui_wiring.py`（已接进 CI）：自绘按钮必须 opaque、外壳对三种
跨页请求（在地图查看 / 在地图选点 / 展开面板）的处理位置、未连接横幅的两条
约束。这几条**编译与 analyze 全绿**，只有手指按下去才知道不对。
按惯例用回归样本验证过会报红（去掉 `_toolBtn` 的 opaque、把跨页请求挪到提前
返回之后），验完 md5 确认源码完整还原。

---

## [1.6.155] - 2026-09-23 (English)

### Four UI reports: unclickable layer panel, hidden chat input, weak offline notice, and charging back to the map

## 1) Buttons on the map “did nothing” — only the icon was clickable

The report was “the layer panel won't open”. The culprit was not the panel but the
**button's hit area**:

The button's fill comes from a `BoxDecoration`, and the `DecoratedBox` behind it
(`RenderDecoratedBox extends RenderProxyBox`) **does not override `hitTestSelf`** —
it **does not absorb hits**, passing them all to its child. The default
`deferToChild` therefore shrinks the clickable area to the **20 px icon** in the
middle: of a 38 px button only the central ~28 % responded, and taps on the edge
or the rounded corners **did nothing at all**.

The comparison is telling: Flutter's own `IconButton` / `InkWell` are opaque, and
in this app the shell's buttons (top bar, navigation) already were — **only the
map page's buttons were missed**, which matches “controls on the map don't
respond” exactly.

Fixed: the tool column (layers / track groups / base map) and the zoom tools
(zoom in/out, tracks, heatmap, locate) — 13 buttons in all — now use
`HitTestBehavior.opaque`, so the whole button responds.

## 2) The chat input was hidden under the panel → auto-expand on entering a chat

The UI 2.0 content panel is laid out at its **tallest height and only clipped to
the visible area** (the v1.6.148 design that fixed “janky dragging and the white
flash”). Half-open, the page shows only its upper part — and the input sits at
the very bottom of the page, just below the clip line: **invisible and
untappable** until you dragged the panel to full height by hand.

Now entering a chat asks the shell to expand the panel to full height (reset when
you go back to the conversation list), so you no longer have to hunt for the
handle before typing.

## 3) A stronger offline notice

In UI 2.0 “not connected” was conveyed only by the small pill in the top-right
corner, squeezed in with the weather, connect and locate buttons — so a
disconnected app looked “fine” while **sending, beaconing and messages were all
silently dead**. (1.0 had a prominent banner; only the pill survived the rewrite.)

A **disconnected banner** is now back: orange border, two lines of explanation and
a “Connect” button, with the **whole bar tappable** (one tap connects). Three
details:

* **Not shown in receive-only mode** — with only read-only sources such as
  PKWDWPL enabled, having no transmit link is normal, and a “not connected”
  banner would send people chasing a connection and digging through settings;
* Its height is **counted into the map's top inset** (same convention as the
  bottom inset), otherwise it would sit on top of the map's own info chip,
  legend and tool column;
* Present in both portrait and landscape.

## 4) “View on map” from the station list didn't return to the map

`focusOnMap` only changes a state value; **switching the shell back to the map is
the shell's job**. That logic lived in `HomePage._onStateChanged` in 1.0 and was
dropped entirely when the 2.0 shell was written — so the map quietly flew to that
station in the background while the user stayed on the station panel, which looks
exactly like “tapping did nothing”.

The shell now handles that request (and “pick on map” too): it switches to the
map tab and collapses the content panel, matching 1.0's behaviour.

⚠ One easy mistake: these “page asks the shell to do something” signals **do not
change any value the shell itself displays**, so they must be handled **before**
the shell's “displayed values unchanged → return” line — otherwise the early
return swallows them (a checker watches for exactly this).

## Checkers

New `tool/check_ui_wiring.py` (wired into CI): self-drawn buttons must be opaque,
where the shell handles its three cross-page requests (view on map / pick on map /
expand panel), and the two constraints on the offline banner. All of these
**compile and pass analyze cleanly** and only misbehave once a finger touches
them. As usual the checks were verified against regression samples (removing the
opaque flag from `_toolBtn`, moving the cross-page request after the early return)
and the source restored byte-identical (md5).

---

## [1.6.154] - 2026-09-23

### 🛰 轨迹采样细化 + 标出信标点 + 智能信标「按距离打点」；四反馈修复 / Finer track sampling, beacon dots, distance-based smart beaconing, and four reported fixes

这一版一半是四条反馈，一半是「轨迹与信标」这条主线。

## 一、实时轨迹：采样从 10 秒细化到 1 秒

反馈是「实时轨迹的采样率有点低」。根因在 Android 侧：定位注册用的是
`requestLocationUpdates(GPS, 10000L, …)` —— 这是**省电优先**的取值，
轨迹每 10 秒才落一个点。骑车、开车时一个拐弯正好落在两个点之间，
画出来就是一条**切角的斜线**（明明是直角弯，看着像抄了近路）。

现在 GPS 按 **1 秒**注册（导航类应用的常规取样率）。费用方面：最小位移仍是
5 米，静止时 GPS 本身不给回调，所以待机和「坐下喝茶」时的功耗并不跟着涨；
**网络定位保持 10 秒**——它只做 GPS 停更时的兜底，按 1 秒轮询基站不会更准，
只会更费电。

落点判据也从「只看距离」改成**两条任一**：

* 位移超过门限（按速度自适应）→ 保证拐弯不被切角；
* 距上一个点已过 5 秒、且确实挪动了 → 保证**慢速也有稳定密度**。

只有前一条时，速度越低点越疏（步行 8 米才落一个点），而慢速恰恰是最想看清
细节的时候。距离门限本身也改成按**固定 5 秒参考窗口**计算 —— 原来用的是
真实回调间隔，1 秒采样下那个间隔≈1 秒，门限每次都被下限兜住，
「按速度自适应」名存实亡。

## 二、把「发到服务器的点」在地图上标出来

地图上现在有一条轨迹线（我走过哪里），另外用**橙色小菱形**标出
**信标点**（我报到哪里）—— 这是两件事，用户要能一眼分清「轨迹画得对不对」
与「对方到底收到几个点、间隔合不合预期」。

它们刻意分开存：轨迹点会被抽稀、封顶、位置跳变时整条清空 —— 那是
「屏幕上这条线好看」的语义；而「这个点我确实发出去了」是个**事实**，
不该被这些规则吃掉（对方已经收到了）。所以信标点单独记一份，
且**只在真的发出去时**才记（未连接时只是本地记录，不算发出）。

## 三、智能信标支持「按距离打点」

原来的智能信标只有「按速度分档 → 每档一个时间间隔」。定时上报有个先天缺口：
**两点之间走了多远，与「过了多久」无关**。堵车时 300 秒一个点完全够
（根本没动），而 60 km/h 的国道上 60 秒能走 1 公里 —— 中间那段路在 aprs.fi
上就是一条直线，拐弯全被抹平。

现在每档多一个**距离**条件，触发改为「**定时到了，或者走够了**」：

* 走得快 → 按距离补点，拐弯不再被拉直；
* 停下来 → 距离不动，自然退回纯定时，不白发报文、不占信道。

默认值按「该档速度在一个上报间隔内走的路程」给（静止 200 米 / 步行 250 米 /
城市 400 米 / 高速 700 米），设置页里每一档都能单独改（0 = 关闭），
档位列表上直接显示成「每 60 秒 **· 或移动 400 m**」。

## 四、四条反馈

**1）2.0 面板「抓不住：抓哪儿都变滚动」**

面板本来就设计成「内容滚到边之后，继续拖就交给面板」—— 但只做了
**到顶继续下拉**（收面板）这半边，缺了**到底继续上推**（展开面板）。
于是想展开只能去抓那根 44px 的把手。现在两个方向都交棒。

顺带收严了判据：只认**手指还在拖**的越界 —— 惯性撞墙、iOS 回弹也会发
越界通知，那两种不该拽面板（否则松手后会被莫名吸一下）。

**2）热力图不容易触发**

自动显示热力图的阈值从「缩到省/区域级」（zoom ≤ 6.5）放宽到**城市级**
（≤ 9.0），可见台站门槛从 20 降到 10 —— 台站开始挤成一团恰恰是在城市级，
而原来那个级别根本触发不了。

**3）进子页时背景色「先透明后出现，动画完才正常」**

应用只有一层底（压在导航器之下），而 Flutter 在路由转场动画期间会把新页面
标记为**非全屏不透明**、旧页面照常绘制 —— 新页面是透明底，于是动画期间
透出来的是**上一页**的内容，动画一完底才「出现」。
修法是转场期间让页面**自带一份底**（与全局那份同一个来源，逐像素一致），
动画结束即停画，不常驻、不重复合成。

**4）历史轨迹「退出就没了」—— 其实是被覆盖清空**

这条最严重：台账是**整档覆盖写**，而内存里那一档在重启后是**空的** ——
于是重启后第一次落盘，就把当天早些时候（上一个进程里）已经写好的点
**全部抹掉**。用户看到的正是「退出就没了」。

现在启动时先把当天已有的记录读回内存，新点在旧点之上继续追加，
覆盖写写回的是两者之并集。另外「手动退出应用」走的是原生直接结束进程，
`dispose()` 不会被调用，所以退出前补了一次落盘（台账的写盘节流是 8 秒，
不补的话最后一段会丢）。

## 五、检查器

新增 `tool/check_beacon_track.py`（已接进 CI）：GPS 采样率、落点保底、
信标点（只记已发送 / 可清空 / 地图有图层）、智能信标的「定时或距离」——
这四组**全都能正常编译、也能通过 analyze**，只在真机上看得出差别
（轨迹过疏、拐弯被拉直、清空后剩一串孤点），所以钉在 CI 里。
按惯例用回归样本验证过会报红（把采样退回 10 秒、去掉距离触发），
验完 md5 确认源码完整还原。

---

## [1.6.154] - 2026-09-23 (English)

### Finer track sampling, beacon dots, distance-based smart beaconing, and four reported fixes

Half of this release is four user reports; the other half is the track-and-beacon
main line.

## 1) Live track: sampling refined from 10 s to 1 s

The report was that the live track felt sparsely sampled. The cause was on the
Android side: location was registered with
`requestLocationUpdates(GPS, 10000L, …)` — a **battery-first** choice that
lands one track point every ten seconds. On a bike or in a car a corner falls
between two points, and the line drawn is a **cut corner** — a right-angle turn
looks like a shortcut.

GPS is now registered at **1 s** (the usual rate for navigation apps). On cost:
the minimum displacement is still 5 m and GPS itself delivers nothing while you
stand still, so standby and “sitting over tea” power draw does not follow suit.
**Network positioning stays at 10 s** — it only backstops a stalled GPS, and
polling cell towers once a second is not more accurate, only more expensive.

The point-acceptance rule also changed from “distance only” to **either of two**:

* displacement past the threshold (speed-adaptive) — so corners are not cut;
* five seconds since the last point **and** a real move — so **slow speeds keep a
  steady density**.

With only the first rule, the slower you go the sparser the track (a point every
8 m on foot) — yet slow is exactly where detail matters most. The distance
threshold itself is now computed over a **fixed 5 s reference window**: it used to
use the real callback interval, and at 1 s sampling that interval is ~1 s, so the
floor caught it every time and “speed-adaptive” was adaptive in name only.

## 2) The points actually sent to the server are now drawn on the map

The map shows a track line (where I have been) and now also marks the
**beacon points** (where I have reported) as **small orange diamonds** — two
different questions: “is the track drawn correctly” versus “how many points did the
other side actually receive, and is the spacing what I expect”.

They are deliberately stored separately: track points get thinned, capped, and
wiped entirely when a position jump is confirmed — that is the “make the line on
screen look right” contract. “I really transmitted this point” is a **fact** that
should not be lost to those rules (the other side already has it). So beacon
points are recorded on their own, and **only when the packet really went out**
(while disconnected it is a local record, not a transmission).

## 3) Smart beaconing gains “beacon by distance”

Smart beaconing used to be “speed tiers → one time interval each”. Timed
beaconing has an inherent gap: **how far you travelled between two points has
nothing to do with how long it took**. In a traffic jam a point every 300 s is
plenty (you are not moving), while on an open road at 60 km/h sixty seconds is a
kilometre — that stretch becomes a straight line on aprs.fi and every corner is
flattened.

Each tier now carries a **distance** condition, and the trigger is
“**the timer expired, or you have moved far enough**”:

* moving fast → points are added by distance, corners are no longer straightened;
* stopped → distance does not grow, so it falls back to pure timing — no wasted
  packets, no wasted channel time.

Defaults follow “the distance this tier's speed covers in one interval” (stationary
200 m / walking 250 m / city 400 m / highway 700 m). Every tier is editable in
settings (0 = off), and the tier list shows “Every 60 s **· or 400 m**”.

## 4) The four reports

**a) UI 2.0 sheet: “can't grab it — dragging anywhere just scrolls”**

The sheet was designed so that once the content hits an edge, dragging further
belongs to the sheet — but only the **top edge** half existed (pull down past the
top to close). The **bottom edge** half was missing, so the only way to open the
sheet was the 44 px handle. Both directions now hand off.

The rule is also stricter: only overscroll **while a finger is still dragging**
counts — fling-into-the-wall and the iOS bounce also emit overscroll, and those
must not yank the sheet (otherwise it snaps oddly after you let go).

**b) The heatmap was hard to trigger**

The auto-heatmap threshold moved from “zoomed out to province/region level”
(zoom ≤ 6.5) to **city level** (≤ 9.0), and the visible-station threshold from
20 to 10 — stations start bunching up exactly at city level, which the old
threshold could never reach.

**c) Entering a sub-page: the background colour “appears only when the animation
finishes”**

The app has a single backdrop layer (beneath the navigator), and during a route
transition Flutter marks the incoming page as **not fully opaque** while the old
page keeps painting — so with a transparent page background, what shows through
during the animation is **the previous page**, and the backdrop only “appears”
once the animation ends. The fix has the transition carry **its own copy of the
backdrop** (same source as the global one, pixel-identical), stopping once the
animation completes — not resident, not composited twice.

**d) Track history “disappears when I exit” — actually it was being overwritten**

This one was the most serious: the log is written by **replacing the whole day**,
and the in-memory day starts **empty** after a restart — so the first flush after
restarting **erased every point recorded earlier that day** by the previous
process. That is exactly what “it's gone after I exit” looked like.

On startup the existing day is now read back into memory and new points are
appended on top, so the rewrite writes the union of both. Separately, “quit the
app” goes through the native path that kills the process outright — `dispose()`
never runs — so a flush was added before exit (the log throttles writes to every
8 s, so without it the last stretch was lost).

## 5) Checkers

New `tool/check_beacon_track.py` (wired into CI): GPS sampling rate, the
point-acceptance fallback, beacon points (only-when-sent / cleared with data /
has a map layer), and the smart beacon's “timer or distance”. All four **compile
and pass analyze fine** and only differ on a real device (a sparse track,
straightened corners, orphan dots after clearing) — hence in CI. As usual the
guards were verified against regression samples (sampling back to 10 s, distance
trigger removed) and the source restored byte-identical (md5).

---

## [1.6.153] - 2026-09-22

### 🐛 修 2.0 面板「下面被切成直角」/ Fixing the 2.0 sheet's bottom being cut into right angles

从底部导航弹出的卡片面板（信息页 / 设置页那种）半开时，下沿是一条**直角硬切口**。

**根因**：面板为了治「拖动卡 + 一拖就变白」，几何固定为最高档高度、只靠外层裁口
裁出可视区（v1.6.148 的设计）—— 而裁口用的是直角矩形 `ClipRect`。半开时裁口落在
面板中途，面板自身的 24 圆角全在裁口底下，用户看到的「卡片下沿」就是这条直角边。

**修法**：外层裁口改成 `ClipRRect`（底边圆角 24，与面板自身一致）：

* 半开时：裁口伪装成卡片下沿，任意拖动高度都是完整圆角卡；
* 全开时：裁口恰好落在面板自身的圆角上，两个圆角重合，不会「圆角套圆角」；
* 模糊层的几何一点没动 —— v1.6.148 那套「拖动不卡、不变白」的机制不受影响。

`tool/check_frame_cost.py` 加了第 11 条守卫（底边圆角参数不许丢）：改回直角裁口
编译与测试都拦不住，只在真机半开面板时看得出来。按惯例用回归样本验证过会报红，
验完 md5 确认源码完整还原。

---

## [1.6.153] - 2026-09-22 (English)

### Fixing the 2.0 sheet's bottom being cut into right angles

The card sheet popped from the bottom navigation (the one hosting the info / settings
pages) showed a **hard right-angled cut** along its bottom edge when half open.

**Cause**: to keep dragging smooth (and stop the white flash), the sheet’s geometry is
pinned to its tallest height and the visible area is produced by an outer clip (the
v1.6.148 design). That clip was a plain rectangular `ClipRect`. Half open, the clip line
falls in the middle of the sheet, where the sheet’s own 24 px rounded corners are far
below the fold — so the “card bottom” you see is that straight right-angled edge.

**Fix**: the outer clip is now a `ClipRRect` with **rounded bottom corners (24, matching
the sheet itself)**:

* Half open: the clip edge now looks like a real card bottom at any drag height;
* Fully open: the clip line lands exactly on the sheet’s own corners — the two
  roundings coincide, no “corner-in-corner”;
* The blur layer’s geometry is untouched — the v1.6.148 “no jank, no white flash”
  machinery is unaffected.

`tool/check_frame_cost.py` gained guard #11 (the rounded-bottom parameter must not be
dropped): reverting to a square clip compiles and passes tests fine — it only shows up
on a real device with the sheet half open. Verified to go red against a regression
sample, then restored byte-identical (md5).

---

## [1.6.152] - 2026-09-22

### ⚡ 磨砂玻璃再优化：列表滚动不再卡 / Frosted-glass performance, again: smooth list scrolling

反馈是「开磨砂玻璃会卡顿」，最明显在**列表页滚动**（Android）。复查下来这次的问题不在
模糊本身，而在**层数** —— 更准确地说：**每层模糊都要让引擎把当前画面收尾一次再重开**。

**一、贵的不是模糊，是「收尾 → 采样 → 重开」的次数**

每个 `BackdropFilter` 的输入是「当前已经画好的内容」，引擎必须先结束当前渲染通道
（Android 上就是一次贴着屏幕大小的收尾 + 重开），采样，再继续画 —— 每层模糊都是一次
**通道切换**，与面积、半径关系不大，**每个实例各付一次**。而地图页一屏有十来个 38px
小浮层（工具钮 8 颗 + 图例 + 上报横杠 + 底部坐标条），背后都是同一张地图，却各付一次；
列表一滚动（60fps）就是每秒上千次通道切换，顶栏那层更是每帧一次。

现在 `MaterialSurface` 改用 `BackdropFilter.grouped`，并把地图页那一簇（连续绘制、
互不重叠、背后同一张地图）包进一个 `BackdropGroup`：**只采一次底**；又因为各层模糊
半径完全相同（都是 `C.chipBlur`），**模糊也只算一次**，再按各自的矩形贴上去 ——
观感逐像素不变。其余调用点不用动：没有 `BackdropGroup` 祖先时 `.grouped` 与原来的
写法完全等价。

**二、只压在壁纸上的壳，不再插模糊层**

1.0 的顶栏 / 侧栏 / 底栏、各子页的 AppBar —— 它们**不压在内容上**（正文排在它们下面），
背后只有壁纸。而壁纸是**渐变**：模糊一层渐变 ≈ 渐变本身（材质壁纸当初就因此刻意不
模糊），视觉上零收益，却每帧白付一次通道切换 —— 列表一滚动就是每帧一次，这正是列表页
卡顿的直接来源。

这些壳现在标注 `overWallpaper: true`，直接不插模糊层。两个例外都处理了：

* 主题设了**背景图**的用户照旧模糊（照片有细节，该糊还得糊）；
* `track_day_page` 写了 `extendBodyBehindAppBar: true`（顶栏背后是地图），显式传
  `overWallpaper: false`，照旧真模糊。

**三、检查器**

`tool/check_frame_cost.py` 新增两条守卫：`.grouped` / `BackdropGroup` 被改回默认构造、
以及写了 `extendBodyBehindAppBar` 的页面漏传 `overWallpaper: false` —— 这两种退化都
只在真机上表现为「磨砂又卡了」「顶栏透字」，编译与测试都拦不住。

开发途中还踩了一次「参数加错层」（`overWallpaper` 写进了 `AppBar(...)` 里，analyze
报 `undefined_named_parameter`）：`MaterialAppBar(AppBar(...))` 是两层嵌套，参数要加给
外层。这条已写进代码注释。

---

## [1.6.152] - 2026-09-22 (English)

### Frosted-glass performance, again: smooth list scrolling

The report: “turning on frosted glass feels janky”, worst when **scrolling lists**
(Android). The cause this time is not the blur itself but the **number of layers** — more
precisely, **every blur layer makes the engine wrap up the current frame once and reopen it**.

**1) The cost is the “close → sample → reopen” count, not the blur**

Each `BackdropFilter` samples “content already painted”, so the engine has to end the
current render pass first (on Android: a screen-sized wrap-up + reopen), sample, then keep
painting. Every frosted surface therefore pays one **pass switch** — barely related to its
area or radius, and paid **per instance**. The map screen carries about a dozen 38 px widgets
(8 tool buttons + legend + beacon bar + bottom coordinate strip), all blurring the same map,
each paying its own; scrolling a list at 60 fps turns that into thousands of pass switches a
second, and the top bar pays one every single frame.

`MaterialSurface` now uses `BackdropFilter.grouped`, and the map’s cluster (painted
consecutively, never overlapping, all blurring the same map) sits under one
`BackdropGroup`: the backdrop is sampled **once**, and since every layer uses the same sigma
(`C.chipBlur`) the blur is computed **once** too and pasted into each rectangle —
**pixel-identical looks**. Other call sites need no changes: without a `BackdropGroup`
ancestor, `.grouped` behaves exactly like the old constructor.

**2) Surfaces that only sit on the wallpaper no longer blur**

The 1.0 top bar / sidebar / bottom bar and the sub-page AppBars don’t sit **on content**
(the body is laid out below them) — behind them there is only the wallpaper, which is a
**gradient**. Blurring a gradient ≈ the same gradient (the material wallpaper is
deliberately unblurred for the very same reason): zero visual gain, one pass switch per
frame. Scrolling a list re-blurs the top bar every frame — the direct cause of the jank.

These surfaces now declare `overWallpaper: true` and skip the blur layer entirely. Two
exceptions are handled:

* Themes with a **background photo** still blur (photos have detail worth blurring);
* `track_day_page` sets `extendBodyBehindAppBar: true` (the bar sits over the map) and passes
  `overWallpaper: false`, keeping its real blur.

**3) Checkers**

`tool/check_frame_cost.py` gained two guards: `.grouped` / `BackdropGroup` regressing to the
default constructors, and `extendBodyBehindAppBar` pages missing `overWallpaper: false`.
Both regressions only show up on a real device as “frosted glass is janky again” or
“text bleeding through the bar” — compile and tests won’t catch them.

One lesson from the development loop: `overWallpaper` first landed inside `AppBar(...)`
instead of the enclosing `MaterialAppBar`, and analyze reported
`undefined_named_parameter` — with `MaterialAppBar(AppBar(...))` the parameter must go to
the outer call. It is now noted in the code.

---

## [1.6.151] - 2026-09-22

### 🌟 2.0 横屏收拾一遍：五处「只有真机横屏才看得出来」的毛病 / UI 2.0 landscape, tidied: five defects that only show up on a real device

横屏是**矮的那一维**，手机横放常常只剩 300px 出头的高度，所以这一类问题在竖屏下怎么试都不会露出来。
这一版不动设计骨架，只把已经知道的五处缺陷修掉。

**一、左侧竖条与内容面板压住了地图的控件**

横屏下 2.0 把导航竖条（以及展开时的内容面板）摆在左边，而地图仍是**整屏铺满**的。
地图自己的贴左控件 —— 信息条、沉浸入口、上报横杠、底部比例尺/坐标条 —— 原先都锚在
`left: 14`，正好落在竖条底下。而且不是「被挡住」这么干脆：竖条是**58% 透明的磨砂卡**，
所以控制条会在卡片背后若隐若现，看着像渲染坏了。

修法是给地图加一个 `leftInset`（与 `bottomInset` 同一套口径：给「被占用的边界」），
横屏时把**竖条 + 内容面板**的宽度一起传下去，贴左控件整体右移。面板展开时也要算进去
—— 否则地图的左半边控件仍然在卡片背后。搜索提示条也从「整屏居中」改成
「可见地图区居中」，不然它会偏向卡片那一侧。

**二、右侧工具列在手机横屏被裁掉，「定位」点不到**

单列是 8 个按钮 ≈ **346px**（3 个小工具钮 126 + 5 个缩放钮 214 + 间隙），而手机横放
可用高度常只有 300px 出头。`Stack` 默认 `Clip.hardEdge`，于是最下面的**「定位」被剪掉
且点不到** —— 偏偏那是横屏看地图时最常用的那一个。

横屏横向空间宽裕，所以矮横屏（`shortWide`）改成**两列**：左列「图层 / 轨迹分组 / 底图」，
右列「缩放 / 轨迹 / 热力图 / 定位」，两列都靠上对齐（否则高的那列会把矮的推居中、
上沿就不齐了）。最高一列 214px，300px 的高度也放得下。

**三、底部让位量把安全区算了两遍**

`MapPage` 的口径是「相对底部安全区」—— 它自己会加一次 `MediaQuery.padding.bottom`。
竖屏那边是**减掉** `pad.bottom` 再传的，横屏却直接传了 `_kGutter + pad.bottom`，
于是横屏（尤其带手势条/挖孔的机器）底部控件会凭空抬高一个安全区的高度。
这类错误的特点是「只是位置偏一点」，不会报错、也不会崩，所以最容易被留下。

**四、收起时的竖条卡被撑成通高空框**

设计要求是「选地图页时只剩一张竖条卡并**垂直居中**，贴顶会显得像掉在上面」。
但没生效：竖条内容为极矮横屏套了 `SingleChildScrollView`，而它**没有 `shrinkWrap`**
—— 在高度有界的父约束下会直接**填满**可用高度。于是卡片变成一条通高的空框、
5 个导航项全挤在上沿，正是注释里说要避免的那个样子；外层 `Align` 居中的是一个
已经满高的盒子，所以「居中」等于没做。

修法是包一层 `IntrinsicHeight`：它取内容高度并按父约束夹住，两个目的一次达成 ——
内容矮就收缩（居中才真正生效），内容高（极矮横屏）则被夹在可用高度内、照旧可滚，
不会溢出成黄条纹。

**五、横屏两个轴的刘海安全区没让**

手机的挖孔/刘海在横屏时跑到**左、右两侧**（不在顶部）。竖条与顶栏原先只用裸的
`_kGutter`，带刘海的机器会把竖条最上面那颗图标吃掉一半。现在统一用
`safeL = pad.left + _kGutter` / `safeR = pad.right + _kGutter`。
（竖屏下 pad.left/right 通常是 0，所以这两项只在横屏生效。）

**六、把上面的判据钉进 CI**

这五条**全都能正常编译、也能通过 analyze**，只在真机横屏才看得出来。新增
`tool/check_landscape_layout.py`（已接进 CI 的 Analyze job），断言：贴左控件确实让开了
`leftInset`、工具列走 `_rightToolbar(shortWide)` 且两列靠上对齐、横屏 `bottomInset`
不含安全区、`_railCard()` 里有 `IntrinsicHeight`、左右安全区都让。
按惯例**每条都先用回归样本验证会报红**（去掉传参、漏一个贴左控件、工具列退回单列、
`bottomInset` 改回含安全区、去掉 `IntrinsicHeight` —— 五个样本都报了红），验完 md5 确认
源码完整还原。

---

## [1.6.151] - 2026-09-22 (English)

### UI 2.0 landscape, tidied: five defects that only show up on a real device

Landscape is the **short** dimension: a phone on its side often has barely 300 px of height,
which is why none of these show up when you only test in portrait. The design skeleton is
unchanged; this release fixes five known defects.

**1) The rail and the content pane were sitting on top of the map's controls.** In landscape,
UI 2.0 puts the navigation rail (and the content pane when open) on the left while the map is
still **full-bleed**. The map's left-anchored controls — info chip, immersive entry, beacon
bar, bottom scale/coordinate strip — were pinned to `left: 14`, exactly under the rail. And
not cleanly "covered": the rail is a **58 %-transparent frosted card**, so those controls
showed through it and looked like a rendering glitch.

Fixed by giving the map a `leftInset` (same convention as `bottomInset`: the **occupied
boundary**), passing the combined width of **rail + content pane** so left-anchored controls
shift right. The pane has to be included — otherwise the map's left half stays behind the card
when the pane is open. The search hint also changed from "centred on screen" to "centred over
the visible map area", so it no longer leans towards the card.

**2) The right toolbar was clipped in phone landscape and "locate me" was unreachable.** A
single column is 8 buttons ≈ **346 px** (3 tool buttons = 126, 5 zoom buttons = 214, plus gaps),
while a phone on its side often has barely 300 px of height. `Stack` defaults to
`Clip.hardEdge`, so the bottom-most button — **"locate me"**, the one you actually use most
while looking at a map in landscape — was cut off and unclickable.

Landscape has width to spare, so in short landscape (`shortWide`) the toolbar becomes **two
columns**: layer/track-group/basemap on the left, zoom/tracks/heatmap/locate on the right, both
top-aligned (otherwise the shorter column gets pushed to centre and the tops no longer line up).
The tallest column is 214 px, which fits even in 300 px.

**3) The bottom inset counted the safe area twice.** `MapPage` measures from the **bottom
safe area** — it adds `MediaQuery.padding.bottom` itself. Portrait **subtracted** `pad.bottom`
before passing it; landscape passed `_kGutter + pad.bottom` directly, so in landscape (especially
with a gesture bar or a cutout) the bottom controls floated a whole safe area too high. This
kind of bug only looks "slightly off", never errors and never crashes — which is exactly why it
survives.

**4) The collapsed rail card was stretched into a full-height empty frame.** The design says
"on the map tab only a rail card remains, **vertically centred** — top-aligned looks like it
fell from above". That never actually happened: the rail items use a `SingleChildScrollView`
(for very short landscape), and it has **no `shrinkWrap`** — under a height-bounded parent it
simply **fills** the available height. So the card became a full-height empty frame with all
five items pushed to the top, exactly the look the comment wanted to avoid; the outer `Align`
was centring an already full-height box, so "centred" meant nothing.

Fixed with an `IntrinsicHeight` wrapper: it takes the content height and clamps it to the parent
constraints, achieving both goals at once — short content shrinks (so centring really works),
tall content (very short landscape) is clamped and still scrolls instead of overflowing into
yellow stripes.

**5) Cutout safe areas on the two side axes were ignored.** A phone's cutout moves to the
**left and right** sides in landscape (not the top). The rail and top bar used the bare
`_kGutter`, so on a notched device the notches ate half of the rail's top icon. Now both use
`safeL = pad.left + _kGutter` / `safeR = pad.right + _kGutter`. (In portrait `pad.left/right`
are usually 0, so this only takes effect in landscape.)

**6) The invariants above are now pinned in CI.** All five **compile and analyse cleanly** and
only show up on a real device in landscape, so `tool/check_landscape_layout.py` was added
(wired into the CI Analyze job). It asserts that left-anchored controls really respect
`leftInset`, that the toolbar goes through `_rightToolbar(shortWide)` with both columns
top-aligned, that the landscape `bottomInset` excludes the safe area, that `_railCard()`
contains `IntrinsicHeight`, and that both side safe areas are respected. As usual **each check
was first verified to go red with a regression sample** (dropping the argument, missing one
left-anchored control, reverting the toolbar to one column, putting the safe area back into
`bottomInset`, removing `IntrinsicHeight` — all five went red), and md5 confirmed the sources
were restored byte-for-byte.

## [1.6.150] - 2026-09-22

### 🌟 历史轨迹可点进去看 + 回放动画 + 治「网络定位让位置飞来飞去」 / Tap into a day and replay it, plus a fix for jittery network fixes

**一、历史轨迹：点进某一天看地图与回放**

上一版只给了一张极简的点列预览 —— 只能看出「形状对不对」，看不出「怎么走的」。
现在**点按某一天**进入详情页：

* 底图用与主地图**同一套** `TileMapView`（同缓存、同离线规则、同坐标纠偏），
  所以 GCJ 图源下轨迹不会整体偏 500m；
* 轨迹线随播放**生长**：已走过的实线、未走的淡线，终点是当前点并带**航向箭头**
  —— 单向道、掉头这种一眼就分得出来；
* 进度条可拖、可 ×0.5 / ×1 / ×2 / ×4 倍速、可「跟随」把视野钉在当前点上。

**时间轴是压缩过的，这点必须说清**：直接按墙上时钟播没有意义（一天跨 10 小时、
真正在动的可能只有 40 分钟，照实播就是盯着一个点不动两小时）。所以相邻点间隔
照实计入，但**超过 45 秒的停顿只按 45 秒计** —— 长停顿被整体快进，而移动中的
快慢差异完整保留，你仍能看出「这段骑得快、那段在走路」。进度条拖到任意位置都会
按**时间轴二分**取那个时刻的点，不是「已播放的点」上插值。

**二、网络定位不再让位置飞来飞去**

这是「优化 GPS + 网络」那条反馈的落点。原生侧其实早就有保护（GPS 优先、网络仅在
GPS 停更 20 秒后兜底、精度超 150m 丢弃），但**漏洞在两个地方**：

1. 原生一直在事件里发 `provider`（gps/network/passive），而 **Dart 侧从来没读**
   —— 于是「基站/Wi-Fi 粗定位」和「GPS 实测」在上层长得一模一样；
2. **跳变守卫的阈值是 30km** —— 那是给「缓存点跨城市」调的，而网络粗定位的漂移
   是 200m~3km，**整个落在阈值以下**，等于完全没被拦；再加上系统对 Wi-Fi/基站
   点自报的 accuracy 经常过于乐观（报 20~40m，实际偏几百米），精度门控也拦不住。

这一版按**来源**判，而不是只看精度：

* **GPS 新鲜时，粗点一律丢弃** —— GPS 在城市峡谷里一闪一断，粗点就在缝里把标记
  拉走再拉回，这才是「飞来飞去」的真正成因；
* GPS 真的停更 **2 分钟**（不是 20 秒）以上，粗点才允许兜底 ——「宁可停两分钟
  不动，也不要抖」；
* 粗点自己一口气跳出去 **8km** 以上的，连兜底都不算，直接丢（那多半是换了个
  Wi-Fi，不是我们移动了）；
* 粗点**绝不**进静止防抖的滑窗、**绝不**推进跳变参照点、**绝不**写轨迹与历史台账、
  **不更新速度与航向**（基站定位没有多普勒，speed/bearing 常是 0 或残值）；
* 界面上如实标注 **「网络定位（粗）」**，并把精度显示的下限压到 150m —— 系统原值
  会让精度圈画得和 GPS 一样小，比不画更骗人。

「设置 → 定位 → 定位模式」里那句「网络辅助，定位更快」也改成了如实的
「网络仅作兜底（GPS 停更时），粗定位不写轨迹」，并补了一条说明 —— 说不清楚，
用户就会以为是应用坏了。

**三、检查器**

`tool/check_pos_quality.py` 新增了 11 条断言锁住上面的行为（粗定位的两道闸、
不写轨迹、不进滑窗、不推参照点、精度下限、状态串登记……）。新检查按惯例**逐个用
回归样本验证会报红**：拆掉闸门、让粗点能写轨迹、不解析 provider —— 三种都报了红，
然后 md5 确认源码完整还原。

---

## [1.6.150] - 2026-09-22 (English)

### Tap into a day and replay it, plus a fix for jittery network fixes

**1) Track history: tap a day to see the map and a replay animation.**

The previous release only had a minimal polyline preview — enough to tell whether the
*shape* was right, not *how you actually moved*. Tapping a day now opens a detail
page with a real base map, using the **same** `TileMapView` as the main map (same
cache, same offline rules, same datum correction, so GCJ sources do not shift the
track by ~500 m).

The track **grows** as it plays: a solid line for the part already travelled, a faded
line for the rest, and a current point carrying a **heading arrow** — so one-way
streets and U-turns are obvious at a glance. The progress bar is draggable, with
×0.5 / ×1 / ×2 / ×4 speeds and a "follow" button that pins the view to the current
point.

One thing must be stated plainly: **the timeline is compressed.** Replaying wall-clock
time is pointless — a day often spans 10 hours of which only 40 minutes were spent
moving, so an honest replay means staring at a motionless dot for two hours. Gaps
between points are counted as they are, but **any pause longer than 45 s counts as
45 s**, so long stops are fast-forwarded while the differences in speed *while moving*
are preserved: you can still tell that you cycled on one stretch and walked on
another. Dragging the bar anywhere takes the point at that moment via a **binary
search on the timeline**, never an interpolation over "points played so far"
(which would make dragging jump).

**2) Network fixes no longer throw the position around.**

The native side already had protection (GPS wins, network only as a fallback once GPS
is 20 s stale, anything worse than 150 m discarded) — but there were **two holes**:

1. Android had always been sending `provider` (gps/network/passive) in the event and
   the **Dart side never read it**, so a cell/Wi-Fi fix and a real GPS fix looked
   *identical* to the layer above;
2. **the jump guard's threshold was 30 km** — tuned for "a cached fix in another
   city", while network drift is 200 m – 3 km, i.e. **entirely below the threshold
   and therefore never caught**. System-reported accuracy for Wi-Fi/cell fixes is
   also routinely optimistic (20–40 m reported, hundreds of metres actual), so the
   accuracy gate could not catch it either.

This release judges by **source**, not by accuracy alone:

* **while GPS is fresh, coarse fixes are dropped outright** — GPS flickers in and
  out in urban canyons, and the coarse fix pulls the marker away and back in the
  gap; that *is* the "jumping around";
* a coarse fix is only allowed as a fallback once GPS has been stale for **2 minutes**
  (not 20 s) — better to sit still for two minutes than to jitter;
* a coarse fix that jumps more than **8 km** on its own is not even a fallback, it is
  dropped (that is a new Wi-Fi hotspot, not you moving);
* a coarse fix **never** enters the stationary-debounce window, **never** advances
  the jump-guard reference, **never** reaches the track or the history ledger, and
  does **not** update speed or course (cell positioning has no Doppler; speed and
  bearing are 0 or stale);
* the UI now honestly labels it **"Network fix (coarse)"**, and the accuracy display
  has a 150 m floor — the raw system value would draw an accuracy circle as small as
  a GPS one, which is more misleading than drawing none.

"Settings → Location → Location mode" no longer claims "Network-assisted, faster
fix"; it now says "Network is a fallback only (when GPS goes stale); coarse fixes are
never written to the track", with an explanatory hint underneath — if it is not
stated, users reasonably conclude that the app is broken.

**3) Checker.**

`tool/check_pos_quality.py` gained 11 assertions locking the behaviour above (both
coarse gates, no track writes, no debounce window, no reference advance, the accuracy
floor, status-string registration, …). As usual, each new check was **verified to go
red with a regression sample**: removing the gates, allowing coarse fixes into the
track, and not parsing `provider` — all three went red, and md5 confirmed the sources
were restored byte-for-byte.

## [1.6.149] - 2026-09-22

### 🌟 四条反馈一次落地：去聚合、轨迹打点更准、去掉「无台站」提示、个人历史轨迹 / Four requests in one release: no clustering, better track points, no "no stations" pill, personal track history

**一、去掉台站聚合**

聚合（把屏幕距离接近的台站并成一颗「N」球）与热力图**本来就是同一件事的两种
画法**，两个开关叠在一起，用户还得先猜「我现在看到的是球还是热力图」。按反馈
**直接去掉聚合**：矢量地图与自绘地图都回到「一台站一个标记」，工具列少了那颗
聚合按钮；低缩放时的密度信息交给热力图（它的开关保留）。代码层面把
`map_page.dart` 的 `_buildClusteredMarkers` / `_clusterStations` / `_clusterMarker`
与 `vector_map.dart` 的聚簇整段删掉 —— 不是藏起来，避免以后又被「顺手打开」。

**二、轨迹打点更准：加入加速度计与指南针（Android）**

这是「看看能不能做到精确打点」的答案：能，但要**各管各的短板**，而不是做一个
「融合算法」把两个噪声源混在一起。

* **指南针补航向**：GPS 在低速/静止时给的 course 是垃圾（多普勒解不出方向，
  常为 0 或不更新）。步行、推车、慢骑时屏幕上的航向会乱指。现在速度低于
  3 km/h 且**确实在动**时，用磁北航向补正；正常行驶仍用 GPS —— 磁力计在城里
  靠近铁/电机时会被干扰，高速下反而是 GPS 更可靠。
* **加速度计判「在不在动」**：GPS 静止时会飘，只看 GPS 速度容易把「站着不动」
  判成移动。加速度计把重力低通滤掉后看线性加速度的 RMS，能直接回答「设备有没
  有在动」。它只用来**提前退出静止**（GPS 速度偶尔为 0 时不被粘在旧点上），
  绝不反过来把「传感器说静止」当成不进静止判定的理由 —— 坏传感器不该把防抖
  整个废掉。

实现上没有引第三方传感器插件：Android 侧加了一个 `MotionManager`（旋转矢量 +
加速度计 + 磁力计），Dart 侧在每次定位回调里**拉取**一次采样，不做持续事件流，
退出定位立刻注销监听。其它平台没有这套数据源，开关无效、行为与以前完全一致
（接口按「没有传感器」返回）。默认开启，可在「设置 → 信标 → 定位」里关掉。

**三、去掉「视野内无台站」提示**

那条「该区域暂无台站 · 点击查看帮助」的浮条（以及点开的帮助面板）删掉了。
地图上本来就有信息条、工具列与空地图本身，再挂一条提示只会挡住内容；真的没
台站时，用户需要的是「换个地方看」而不是一段解释。

**四、个人历史轨迹（按天保存，设置页查看）**

设置页新增「历史轨迹」入口。它和地图上那条「我的轨迹」**刻意分开**：

* 屏幕轨迹只服务这一次显示 —— 只留最近 N 个点、确认位置跳变时整条清空、退出
  就没了；
* 台账按**本地日期**落盘（`<应用支持目录>/tracklog/YYYY-MM-DD.json`），记录
  每个点的经纬度、速度、航向、海拔、精度，退出重进还在。每天一屏：总里程、
  平均速度、最高速度、移动时长、轨迹点，外加一张极简的点列预览。可按天删除、
  可一键清空全部。

落盘做了三件必要的事：**写盘节流**（攒着最多每 8 秒落一次，不给定位回调添
存储抖动）、**跨天切分**（0 点后第一个点封存昨天并开新档）、**先写临时文件再
改名**（原子替换，进程被杀不会留下半截 JSON 把整天读没）。读盘逐文件容错：
一天的文件坏了只丢那一天。

统计口径写在代码注释里：**移动时长**只累计「这一段确实在动」（段均速 >
1.5 km/h）的间隔 —— 用「末点 − 首点」会把中途停下来吃饭的两小时算进去，平均
速度就被稀释成没有意义的数字。

---

**1) Clustering is gone.** Clustering (merging nearby stations into an "N" bubble)
and the heatmap were two drawings of the same idea, stacked behind two toggles —
users had to guess which one they were looking at. Per feedback, **clustering is
removed**: both the vector map and the self-drawn map are back to one marker per
station, the cluster button is gone from the toolbar, and low-zoom density is the
heatmap's job (its toggle stays). The clustering code in `map_page.dart` and
`vector_map.dart` was **deleted**, not hidden, so it cannot quietly come back.

**2) More accurate track points, with the accelerometer and compass (Android).**
This is the answer to "can we make point plotting precise?": yes, but by letting
each sensor cover the other's blind spot rather than blending both noise sources
into one "fusion algorithm".

* **Compass fixes the heading**: at low speed GPS course is garbage (Doppler cannot
  resolve a direction, so it reports 0 or stops updating) and the on-screen heading
  wanders while walking or pushing a bike. Below 3 km/h, and only while genuinely
  moving, the magnetic-north heading is used; at normal speed GPS still wins —
  magnetometers are disturbed near iron and motors in cities, and GPS is the more
  reliable source at speed.
* **Accelerometer decides "am I actually moving"**: GPS drifts when stationary, and
  GPS speed alone misreads "standing still" as movement. After low-passing gravity
  away, the RMS of linear acceleration answers the question directly. It is used
  **only to leave the stationary state early** (so a brief GPS speed of 0 cannot
  glue you to the old point); a sensor reporting "still" never blocks entering the
  stationary state — a broken sensor must not disable the debounce entirely.

No third-party sensor plugin was added: Android gets a `MotionManager` (rotation
vector + accelerometer + magnetometer) and Dart **pulls** one sample per location
callback instead of subscribing to a stream, unregistering the listeners the moment
positioning stops. Other platforms have no such source; the switch is inert there
and behaviour is exactly as before. It is on by default and can be turned off in
Settings → Beacon → Location.

**3) The "no stations in view" pill is gone.** The pill (and the help sheet it
opened) was removed. The map already has an info chip, a toolbar and the empty map
itself; one more overlay only covers content, and when there really are no stations
the user needs to look elsewhere, not read an explanation.

**4) Personal track history, saved per day and viewable in Settings.** A new
"Track history" entry in Settings. It is **deliberately separate** from the "my
track" line on the map: the on-screen track serves this one session (it keeps only
the last N points, is cleared on a confirmed position jump, and is gone on exit),
while this ledger is written to disk per **local day**
(`<app support>/tracklog/YYYY-MM-DD.json`) with lat/lng, speed, course, altitude and
accuracy for every point, and survives restarts. Each day shows total distance,
average and max speed, moving time and point count, plus a minimal polyline preview;
days can be deleted individually or all at once.

Persistence does three necessary things: **write throttling** (at most one flush
every 8 s, so location callbacks do not thrash storage), **day rollover** (the first
point after midnight seals yesterday and opens a new file), and
**write-temp-then-rename** (an atomic replace, so a killed process cannot leave a
half-written JSON that blanks the whole day). Reading is per-file tolerant: one bad
file loses only that day.

The stats' definitions live in code comments: **moving time** only accumulates
intervals that were genuinely moving (segment speed > 1.5 km/h). Using
"last − first" would count a two-hour lunch stop as moving and dilute average speed
into a meaningless number.

## [1.6.148] - 2026-09-21

### 🐛 修面板「拖动卡 + 一拖就变白」；连接按钮改成带动词文字 / Fixing sheet drag jank and the white flash; a clearer connect button

两条用户反馈，而第一条是我上一版「治卡」的手法自己造出来的另一半问题。

**一、拖动卡 + 莫名其妙变白：根因是「面板高度每帧在变」**

`BackdropFilter` 的代价与它的**几何**直接相关。上一版为了让展开动画不卡，做法是
动画/拖动期间**关掉模糊**——而关掉模糊就**必须**同时把填色换成不透明的白
（半透明不糊会直接透出地图，比卡更难看）。于是每次拖动面板都会从
「58% alpha 的磨砂」跳成「纯白」：用户看到的就是「一拖就变白」，而那两步其实是
同一处设计的两个面 —— 它把「卡」换成了「白」。

**正确的解法在几何，不在开关**：让面板**自身固定为最高档高度**，只裁出可视区。
这样模糊层的几何在拖动/动画中**完全不变**，叠加地图那侧的冻结（底图不变 →
模糊结果可复用），就能**一直开着模糊**：既不变白，也不再每帧重做整屏模糊。

因此把 `MaterialSurface(blurWhen:)` 这个开关**删掉**了，并在它的位置留一段说明：
**谁要用模糊，谁就得保证自己的几何是稳定的** —— 不留这个开关，就不会有人再走
「关模糊 + 换实白」这条回头路。

**二、连接按钮：状态与动作彻底分开**

上一版把未连接做成**实心蓝**圆钮，本意是「看成主操作」。但它同时被读成了状态灯：
**实心**在图形界面的惯例里意味着「已开启」，于是看到的正好相反（填满时反而是断开）；
而连上之后同一位置又变成「断开」，来回换含义。

现在：**状态只由左边的胶囊表达**（● 来源 · 已连接 / 未连接 / 只收不发）；
**按钮只表达「点了会发生什么」** —— 一律带动词文字（连接 / 断开连接）、一律淡底。
顺手把来源名改短（`APRS-IS` / `TNC` / `音频` / `PKWDWPL`）：设置页那套完整说法
放进胶囊会把顶部那一行撑爆。

---

**Two reports from users — and the first one was the other half of a problem my own previous
“fix for jank” created.**

**1) Sheet dragging stuttered and flashed white. The root cause is that the sheet's height changed
every frame.** A `BackdropFilter`'s cost is tied directly to its **geometry**. The previous release
avoided animation jank by turning the blur **off** while animating/dragging — and turning a blur off
*forces* you to switch the fill to opaque white (translucent-but-unblurred shows the map straight
through, which looks worse than stutter). So every drag jumped from “58% alpha frosted” to “pure
white”: that is the white flash, and the two reports are two faces of one design that traded jank
for whiteness.

**The fix belongs in the geometry, not in a switch**: the sheet now lays itself out at its **maximum
height** and merely clips to the visible area. The blur layer's geometry therefore never changes
while dragging, and combined with the frozen map behind it (unchanged backdrop ⇒ reusable blur
result) the blur can simply **stay on** — no white flash, and no full-screen blur recomputed every
frame.

So `MaterialSurface(blurWhen:)` was **removed**, replaced by a note in its place: **whoever wants a
blur owns keeping their geometry stable.** With no switch to reach for, nobody can take the
“disable blur, swap in solid white” road again.

**2) The connect button: state and action are now cleanly separated.** The previous release drew the
disconnected state as a **solid blue** round button, intending it to read as “the primary action”.
But it also read as a status light: in GUI convention **solid** means *on*, so it said the opposite
(filled = disconnected). And once connected, the same spot turned into “disconnect”, changing
meaning back and forth. Now **the pill on the left carries the state** (● source · connected /
not connected / receive-only) and **the button carries only what tapping does** — always a verb
(Connect / Disconnect), always a light fill. Source names were also shortened (`APRS-IS` / `TNC` /
`Audio` / `PKWDWPL`), because the settings-page wording would burst that row on narrow screens.

---

## [1.6.147] - 2026-09-21

### 🧹 按反馈撤掉接收侧那套「防抖」；修浮动面板展开卡顿；横屏改成一整块工作区 / Dropping the receiver-side debounce; fixing sheet-open jank; a single landscape workspace

三条都来自使用反馈。第一条是**我上一版做错了方向**，先认这个。

## 一、接收台站的「位置质量层」全部撤掉（v1.6.145 加的）

原话是「不要给别人加防抖，浪费」—— 这个判断是对的，而且**浪费是能算出数的**。
那一整套里真正占资源的不是"每包算一次"的判据，而是**绘制期**的东西：

* 轨迹平滑（`smoothForDraw`）：**每次重绘都重新分配整条列表**，每个点还要算 1~2 次
  haversine；地图一拖动/缩放就是每帧一次；
* 推测位置（`coastOf`）：**每秒对每个可见台站**算 sin/cos/atan（上限 120 个），
  而绝大多数台站是静止或离线 —— 算了完全用不上；
* 那一层还**每秒强制重绘**，而它就叠在磨砂面板的离屏模糊之上（见第二条）。

于是接收侧**整体回到朴素行为**：收到就更新，位移超过 20m 记一个轨迹点。
一并删掉的：报文指纹去重、位置时间戳判旧帧、速度门控、模糊位置的不确定圈、
自适应抽稀。`Station` 上的 `fixTime` / `ambiguity` 与它们的持久化也删了。

**保留的是「自己」那一侧**（每天看得见的东西，且成本可忽略）：静止防抖（站着不动时
标记不再原地哆嗦）、按速度自适应的轨迹抽稀、定位精度显示与精度圈。

以后想给接收侧再加回来，`tool/check_pos_quality.py` 会拦住 ——
它现在对接收侧那些调用是「**必须不存在**」的断言。要加，先回答「它能省下多少帧」。

## 二、面板一动，地图就**冻住**（不再渲染新帧）

按「触发其他面板之后地图不再渲染？固定？」这条建议做的 —— 它是这一轮里最有效的一条。

关键是分清两种「不画」：

* `isActive = false` → 整块地图换成 `SizedBox.shrink()`，**真的不画了**；
* `frozen = true` → **继续画**，但不再产出新的帧。

后者才是对的：面板开着做磨砂时，`BackdropFilter` 要把**背后已经画好的内容**
离屏重绘一遍 —— 地图一旦不画，模糊背后只剩页面底色，那不叫优化，那叫把磨砂弄坏。

冻结做了三件事：

* 停掉脉冲动画（`_pulse.repeat()` 是地图这边**唯一的每帧**重绘来源，它驱动所有
  移动台站的扩散圈逐帧重建）；
* **数据**变化不再重建标记（面板开着期间收到的新台站/新位置先攒着）；
* 传给地图的 `bottomInset` 改用**吸附目标值**而不是逐帧中间值 —— 否则每帧一个新
  inset，地图就每帧重排重绘一次，正好把上面两条抵消掉。

**视图变化仍然跟随**：拖地图、缩放、点台站都会立即重建标记。这条不能省 ——
否则在那个状态下拖地图，标记会僵在原地，比卡更难接受。解冻时再补一次重建
（`didUpdateWidget`），避免短暂显示冻结前的旧标记。

效果：地图内容在面板开着期间不变 → 它自己那层 `RepaintBoundary` 的光栅化结果被
Flutter 复用 → 面板的模糊从「每帧把整张地图重新光栅化」变成**采样一张缓存纹理**。

## 三、浮动面板展开卡顿：另外三条一起改


根因是**叠加**出来的，不是单一原因：

1. **展开动画每帧都在做整屏离屏模糊。** 面板壳里的 `BackdropFilter` 每帧都要把
   「背后已经画好的地图」离屏重绘一遍（`material.dart` 里早就写明了这笔账），而
   展开动画 260ms 里外壳每帧 `setState`、面板高度每帧在变 —— 于是动画的十几帧
   里每一帧都在对整张地图做一次全屏模糊。
   → 新增 `MaterialSurface(blurWhen:)`：**动画/手拖期间不做模糊**，同时换成不透明
   合成色（半透明但不糊会直接透出地图，比卡更难看）。动画结束再 `setState` 一次
   把磨砂恢复 —— 少了这一下，面板会一直停在「没有磨砂」，用户会以为材质坏了。
2. **展开动画每帧重建四个页面。** `_content()` 每次都新建 `IndexedStack` 与
   台站/消息/数据包/设置四页 → 动画每帧把它们全重建一遍。改成**缓存 widget 实例**，
   只有页签变化才失效；Flutter 见到同一实例会跳过这棵子树的 rebuild。
3. **少一层模糊**：横屏原来「竖条 + 面板」是两张独立卡（两层 `BackdropFilter`），
   见第三条 —— 现在是一张。

## 四、横屏：一整块工作区

原来横屏是两张**独立的**圆角卡：竖条是 `MainAxisSize.min`（只有内容高、贴顶），
内容面板却占满整高 —— 两块并排**高度不齐**，上沿都从安全区起、下沿一个到屏幕底
一个不到，看着就是「没收拾过」。

现在合并成**一张卡**：左竖条 + 细分隔 + 右内容。高度天然一致、间距只有一处，
而且少一层离屏模糊。选「地图」页（内容为空）时只留竖条卡并**垂直居中** ——
贴顶会显得像掉在上面。竖条也套了 `SingleChildScrollView`：极矮横屏（手机横放常
不足 400dp）下 5 个导航项会溢出成黄条纹。

## 五、顺带修掉一个「检查器自己的 bug」

`tool/check_material_coverage.py` 里 `return 1` 写在了打印**之前**，于是它一旦
发现真问题就**报红但不说哪里红**（后面那段打印是死代码）。一个不告诉你问题在哪的
检查比没有检查更费时间 —— 这轮它真报红时才发现，已修好并把顺序写进注释。

---

**All three items come from user feedback. The first one is me having gone the wrong way in
the previous release, so that comes first.**

**1) The receiver-side "position quality layer" (added in v1.6.145) is gone.** The feedback was
"don't add debounce for other people, it's a waste" — and that judgement is right, with the waste
being **quantifiable**. What actually cost resources was never the once-per-packet checks but the
**per-frame** work: track smoothing (`smoothForDraw`) **reallocated the entire list on every
repaint** and ran one or two haversines per point, i.e. once per frame while the map is being
dragged or zoomed; estimated position (`coastOf`) computed sin/cos/atan **for every visible
station every second** (up to 120), even though most stations are stationary or offline, so the
result was almost never used; and that layer also **forced a repaint every second**, right on top
of the sheet's backdrop blur (see item 2). The receiver side is therefore back to plain behaviour:
update on receipt, append a track point when the station moved more than 20m. Also removed: packet
fingerprint dedupe, position-timestamp staleness rejection, kinematic gating, ambiguity circles,
and adaptive decimation — along with `Station.fixTime` / `Station.ambiguity` and their
persistence. **What stays is the "my own position" side** (the part you see every day, at
negligible cost): stationary debounce, speed-adaptive track decimation, and the accuracy display
and accuracy ring. If anyone wants the receiver side back, `tool/check_pos_quality.py` will stop
them — those calls are now asserted to be **absent**. To add them back, first answer "how many
frames does it save".

**2) While a panel is open the map is frozen — it keeps painting, but stops producing new
frames.** This came from the suggestion "after triggering another panel, can the map stop
rendering? fixed?" and it turned out to be the most effective change of the round. The key is
telling two kinds of "not painting" apart: `isActive = false` replaces the whole map with
`SizedBox.shrink()` — it really stops painting; `frozen = true` **keeps painting** but stops
producing new frames. The latter is the correct one, because with frosted material the
`BackdropFilter` re-renders everything already painted behind it — if the map stops painting, the
blur has nothing but the page background behind it, which is not an optimisation, it is breaking
the frosted effect. Freezing does three things: it stops the pulse animation (`_pulse.repeat()` is
the map's **only** per-frame repaint source, driving the expanding rings on every moving station),
it stops rebuilding markers on **data** changes (new stations and positions received while a panel
is open simply accumulate), and it passes the map a `bottomInset` based on the **snap target**
instead of the per-frame intermediate value — otherwise every frame brings a new inset, the map
re-lays-out and repaints every frame, and the first two wins are cancelled out. **View changes are
still followed**: panning, zooming and tapping a station rebuild markers immediately, and this
cannot be dropped — without it, dragging the map in that state leaves the markers stuck, which is
worse than jank. A final rebuild on unfreeze (`didUpdateWidget`) avoids briefly showing the
pre-freeze markers. The effect: the map's content does not change while a panel is open, so the
rasterised result of its own `RepaintBoundary` is reused by Flutter, and the panel's blur goes from
"re-rasterise the whole map every frame" to **sampling a cached texture**.

**3) Sheet-open jank: the other three fixes, at once.**
 The root cause was additive. First, the open
animation was doing a full-screen offscreen blur **every frame** — the `BackdropFilter` in the
sheet shell re-renders everything already painted behind it each frame (`material.dart` has
always documented that cost), while the open animation setState-s every frame with a changing
height, so a dozen-plus frames each blurred the entire map. `MaterialSurface` now takes
`blurWhen:`: **no blur during animation or finger-dragging**, with an opaque blended fill in the
meantime (translucent-but-unblurred would show the map straight through, which looks worse than
jank); a final `setState` when the animation completes restores the frosted look — without it the
sheet would stay blur-less forever and users would think the material broke. Second, the animation
rebuilt all four pages every frame: `_content()` built a fresh `IndexedStack` with the stations,
messages, packets and settings pages on each call. The widget instance is now cached and only
invalidated when the tab changes, so Flutter skips that subtree entirely. Third, one fewer blur
layer: landscape used to be two separate cards (two `BackdropFilter`s), now one.

**4) Landscape: a single workspace.** Previously landscape had two **independent** rounded cards —
the rail was `MainAxisSize.min` (content-height only, pinned to the top) while the content pane
filled the full height, so the two sat side by side with **mismatched heights** and different
bottom edges. It is now **one card**: rail, hairline divider, content. Heights match by
construction, spacing lives in one place, and there is one less offscreen blur. On the map tab
(no content) only the rail card remains, **vertically centred** — pinned to the top it looked like
it had fallen there. The rail is also wrapped in a `SingleChildScrollView`, because at very short
landscape heights (phones rotated are often under 400dp) five nav items overflowed into the
yellow-and-black stripes.

**5) Also fixed a bug in one of the checkers themselves.** `tool/check_material_coverage.py` had
its `return 1` **before** the printing block, so whenever it actually found a problem it went red
**without saying where** (the reporting code was dead). A check that does not tell you where the
problem is costs more time than no check at all; this round's first real failure exposed it.
Fixed, with the ordering requirement written into the comment.

## [1.6.146] - 2026-09-21

### 📍 自己的定位加「静止防抖」：站着不动时，标记不再原地哆嗦 / Stationary debounce for your own GPS

上一版治的是「接收到的台站」，自己这一侧其实只有**粗筛**：精度超过 150m 的点丢掉、
网络点只在 GPS 停更 20 秒后才兜底、系统缓存位置只在还没定位时用。这些都是「不合格就
扔掉」，而**「合格但抖」的点从来没管过** —— 静止时 GPS 在 ±30m 内飘是常态，于是轨迹被
画成一小团毛线球，信标上报的坐标也跟着一起哆嗦（aprs.fi 上看自己的点会在原地跳）。

## 一、精度这个值，原生算了却没人读

Android 侧 `LocationService.kt` 一直在发 `"accuracy"`、iOS 侧 `LocationPlugin.swift`
一直在发 `horizontalAccuracy` —— 但 Dart 侧解析事件时**从来没读过**，回调签名里也没这个
参数，等于白算。现在接回并落库，这是三件事的前提：如实显示「±40 m」、太差的点不写轨迹、
给自己画不确定圈。**IP 定位现在如实标 50km（城市级）** —— 以前它和手机 GPS 点在界面上
长得一模一样，用户无从知道眼前这个点差了多远。

## 二、静止防抖：滑动窗口中位数 + 四个关键决定

算法是 `lib/pos_quality.dart` 里的 `SelfFixFilter`，参数**不是拍脑袋定的**，是用
`tool/sim_selffix.py` 的场景仿真跑出来的（脚本已进仓库，注释里的数字都能复现）：

| 场景 | 反向跳（稳态） | 跳变 >20m | 输出游走总长 |
|---|---|---|---|
| 静止 σ30m | 106 → **10** | 206 → **10** | 11691m → **2311m** |
| 静止 σ60m（弱信号） | — | 233 → **11** | 23382m → ~4000m |
| 静止 + 一次 200m 漂移 | 108 → **11** | 207 → **10** | 12103m → **2358m** |
| 步行 4.5km/h | 75 → **75** | 156 → **156** | 不变 |
| 开车 60km/h | 0 → **0** | 239 → **239** | 不变 |

四个决定，每个都是先写错、被仿真打回来才改对的：

* **判据用「窗口前后两半中位数之差」，不是「离当前点的最大距离」。** 第一版就是后者：
  5 个 σ=30m 的噪声点离当前点最远常到 60~90m，于是「进入静止」**永远不成立** ——
  仿真里静止场景 `still=0%`，两条曲线完全一样，**功能等于没上**。两半中位数之差才对
  噪声不敏感（各半中位数各有 ≈0.7σ 误差）、对真实位移敏感。
* **静止时取中位数，不是均值。** 均值会被一个漂出去很远的点拉偏，而「漂出去很远」恰好是
  GPS 最常见的失效模式（隧道口、出地库、多路径反射）。仿真里那个 200m 单点漂移，
  中位数完全不受影响。
* **进出都要时间滞回**：进入要连续 3 次成立、退出要连续 3 次不成立，但速度达到 5km/h
  （明显在动）**当帧退出**。只做阈值滞回不做时间滞回，阈值边缘就会反复切换，位置忽跳 ——
  那正是「反复横跳」。
* **输出死区 12m + 每帧限速 15m**：中位数没漂出 12m 就**完全不动**（挡住中位数自身的
  ±10m 游走，实测把稳态反向跳从 30 次降到 10 次），要动也每帧最多 15m。于是「进静止」
  「出静止」都不会有突兀一跳。

**移动时不做任何平滑**：移动中 GPS 本身准，平滑只会引入滞后（轨迹甩到弯道外侧）。
仿真里步行与开车场景的输出与未滤波**逐帧完全相同**，就是这条的证明 —— 这是「宁可不平滑，
也不要让位置追不上车」的取舍。已知局限也如实写进了类的注释：若设备上报的**速度不可信**
（在 0~4km/h 之间乱跳），滤波器基本不生效（still 仅 20%）—— 那种情况下输出与改动前一致，
至少不会变差。

## 三、自己的轨迹与展示

* **静止不写轨迹点**、精度差于 100m 不写、抽稀门限按速度自适应（原来固定 20m）——
  毛线球的三个来源逐个堵掉。
* 定位状态多一个「**静止**」（6 语言 + 白名单登记，非中文界面不会漏出中文）。
* 「我的位置」面板新增「位置精度 ±40 m」；地图上给自己画不确定圈（蓝虚线），
  与台站的模糊圈同一种画法。
* 修掉一个本版引入的 bug：`filterLng` 误写成原始经度，会让 APRS-IS 过滤中心拿
  「平滑纬度 + 未平滑经度」去算，两轴不同步。

## 四、还会不会「跳回初始点」？—— 又查出两条路，都封死了

顺着「谁还能把标记拉回旧点」把整条链路重走了一遍，剩下两条：

* **缓存位置（`getLastKnownLocation`）在原生服务重启后会再次放行。** 原生侧在服务
  运行期间确实会挡缓存点（Android 的 `hasLiveFix`），但**前台服务被系统回收、切回
  前台重连之后那个标记会归零**，于是它可能再放行一个几分钟前的缓存位置 —— 而上层
  照收就会把标记拉回旧位置，症状正是用户报过的「轨迹跳回初始点」。现在 Dart 侧自己
  记住「已经有过实时定位」，此后的缓存点**连标记都不再改**（只保证有东西可显示）。
* **跳变守卫的参照点原本是「上一个轨迹点」——这条是我这版改动引入的回归。**
  因为静止时不再写轨迹点了，`myTrack.last` 可能已经是几小时前的点，于是
  `gapSec` 必然超窗、**守卫整个失效**；而 `myTrack` 为空时（刚启动、清空数据后、
  刚确认过一次跳变）原本完全没有守卫。参照点改成「**上一次被接受的实时定位**」，
  这两处一起解决 —— 顺带 `myTrack.clear()` 现在只在确认跳变时发生。

顺手补上：`clearAllData()` 以前不清自己的轨迹（`myTrack` 不在 `stations` 里），
点「清空数据」后地图上仍残留一条自己的线；现在一并清掉并复位定位状态。

## 五、绘制开销：不确定圈改成「算一次、缩放复用」

三层虚线圈都是新加的，顺手把它做便宜了。要点是**硬件加速不等于免费**：

* Android（`hardwareAccelerated="true"`，Impeller/Skia 走 GPU）、iOS（Metal）、
  Windows（ANGLE → D3D11）确实是 GPU 绘制 —— 但这只说明 `drawPath` 由 GPU 光栅化，
  **虚线本身是 CPU 算的**：Skia / Impeller 都不在 GPU 上做路径虚线。
* 原来的写法是「每个圈每帧跑 `Path.computeMetrics()` + `extractPath()` 逐段切」：
  半径 100px 的圈 ≈ 57 段、500px ≈ 285 段，而圈数上限 120 → 最坏一帧约 **6800 次**
  切段 + 绘制。而 `maxStations` 默认是**无上限**的，这个上限真的会被撞到。
* 现在改成预先只构造一个「单位虚线圆」（半径 1、48 段），画的时候 `canvas.scale(r)`
  复用（线宽除以 r 抵消缩放）—— 每个圈只剩 **1 次** `drawPath`，
  **与半径无关**，也不再有任何逐帧路径计算。
* 另外两条：接近整屏的圈（> 1.5 倍屏幕长边）直接不画（没有信息量却要光栅化一大片）；
  这一层套 `RepaintBoundary` 隔离，它每秒重绘一次时不会连累瓦片与其它浮层。

## 六、两条新增的 CI 检查（本机跑不了 analyze，只能靠它们）

* `tool/sim_selffix.py --check`：既是仿真也是回归 —— 校验 Dart 常量与仿真**逐项一致**
  （两处漂移就等于在验证另一个算法），并断言「静止不许反复横跳 / 单点漂移不许漏出去 /
  **步行开车不许被平滑**」。
* `tool/check_pos_quality.py` 增加五条断言：accuracy 是否真的从原生接回来、
  `locStatus` 的每个状态串是否都在白名单里登记过（漏登记会让英文界面漏出中文）、
  缓存位置闸门与「守卫参照点不是 myTrack.last」这两条不许回退、以及
  `clearAllData()` 必须清 myTrack。

回归样本都验证过**会报红**，其中两条正是上面这两条路径被改回去 ——
另外一条是「keep 阈值落在步行区间 → 走路被粘住」。

---

**The previous release fixed received stations; your own position only had coarse filters
(drop fixes worse than 150m, fall back to network only after GPS goes quiet for 20s, use the
cached last-known fix only before the first fix). Those are all "throw it away if it is bad" —
and a fix that is **good but noisy was never handled at all**. A stationary GPS wanders within
±30m as a matter of course, so the track was drawn as a little ball of wool and the beacon
coordinates jittered along with it (your own dot visibly hops around on aprs.fi).**

**1) The accuracy value was computed and then never read.** Android's `LocationService.kt` has
always sent `"accuracy"`, and iOS's `LocationPlugin.swift` has always sent `horizontalAccuracy`
— but the Dart side never parsed it and the callback signature had no such parameter. It is now
plumbed through and stored, which is the prerequisite for three things: showing "±40 m"
truthfully, refusing to write very poor fixes into the track, and drawing an uncertainty circle
around yourself. **IP geolocation is now honestly labelled 50km (city-level)** — previously it
looked exactly like a phone GPS fix, leaving users no way to tell how far off the dot was.

**2) Stationary debounce: a sliding-window median with four key decisions.** The algorithm is
`SelfFixFilter` in `lib/pos_quality.dart`, and its parameters are **not guesses** — they come
from scenario simulations in `tool/sim_selffix.py`, which is committed so every number in the
comments is reproducible:

| Scenario | Reversals (steady) | Jumps >20m | Output wandering |
|---|---|---|---|
| Stationary, σ30m | 106 → **10** | 206 → **10** | 11691m → **2311m** |
| Stationary, σ60m (weak signal) | — | 233 → **11** | 23382m → ~4000m |
| Stationary + one 200m outlier | 108 → **11** | 207 → **10** | 12103m → **2358m** |
| Walking, 4.5 km/h | 75 → **75** | 156 → **156** | unchanged |
| Driving, 60 km/h | 0 → **0** | 239 → **239** | unchanged |

Four decisions, each of which was wrong first and corrected after the simulation pushed back:

* **The criterion is the distance between the medians of the window's two halves, not the
  maximum distance from the current point.** The first version used the latter: five samples at
  σ=30m are routinely 60–90m from the current point, so "entering the stationary state" **never
  happened at all** — the simulation showed `still=0%`, the two curves were identical, and the
  feature was effectively not shipped. The half-to-half median distance is insensitive to noise
  (each half's median carries ~0.7σ of error) yet sensitive to real movement.
* **Stationary output is a median, not a mean.** A mean is dragged by one far-away sample, and
  "far away" is exactly how GPS most often fails (tunnel mouths, leaving a garage, multipath).
  In the simulation the single 200m outlier leaves the median completely undisturbed.
* **Time hysteresis in both directions**: three consecutive good samples to enter, three
  consecutive bad ones to leave — but a speed of 5 km/h (clearly moving) exits **on that frame**.
  Threshold hysteresis without time hysteresis makes the state flap at the boundary, and each
  flap moves the position; that *is* the "jumping back and forth" failure mode.
* **A 12m output deadband plus a 15m-per-frame slew limit**: if the median has not drifted beyond
  12m the output **does not move at all** (this suppresses the median's own ±10m wander and took
  steady-state reversals from 30 down to 10); when it does move, it moves at most 15m per frame.
  Neither entering nor leaving the stationary state produces a visible jump.

**No smoothing whatsoever while moving.** GPS is accurate when you are moving; smoothing there
only adds lag and swings the track onto the outside of corners. In the simulation the walking and
driving outputs are **frame-for-frame identical** to the unfiltered ones, which is the proof. It
is a deliberate trade: better to skip smoothing than to have the position unable to keep up with
the car. The known limitation is written into the class documentation as well: if a device
reports an **unreliable speed** (jumping around between 0 and 4 km/h), the filter largely does
not engage (still only 20%) — and in that case the output is identical to before, so it is never
worse.

**3) Your own track and its presentation.** Stationary fixes, fixes worse than 100m, and the
adaptive decimation threshold (formerly a fixed 20m) — the three sources of the ball of wool, each
plugged. A new "**stationary**" location status (in all six languages and registered in the
whitelist, so non-Chinese interfaces never leak Chinese). The "my location" panel now shows the
accuracy as "±40 m", and an uncertainty circle is drawn around your own dot on the map, in the
same style as the ambiguity circles for other stations. Also fixed a bug introduced in this
release: `filterLng` was assigned the raw, unsmoothed longitude, which made the APRS-IS filter
centre combine a smoothed latitude with an unsmoothed longitude.

**4) Can it still jump back to the initial point? Two more paths were found, both now
closed.** Walking the chain again asking "what can still drag the marker back to an old
position" turned up two:

* **The cached location (`getLastKnownLocation`) can be released again after a native service
  restart.** The native side does suppress cached fixes while the service runs (Android's
  `hasLiveFix`), but **that flag resets when the foreground service is reclaimed and reconnects**,
  so a cached position from a few minutes ago can be emitted again — and accepting it drags the
  marker back to the old position, which is exactly the "track jumps back to the initial point"
  symptom users reported. The Dart side now remembers that it has already had a live fix, and
  cached fixes after that **do not even move the marker** (they only guarantee something is
  displayed).
* **The jump guard's reference point used to be "the previous track point" — a regression
  introduced by this very release.** Since stationary fixes are no longer written to the track,
  `myTrack.last` can be hours old, so `gapSec` always exceeds the window and **the guard stops
  working entirely**; and when `myTrack` is empty (just started, after clearing data, right after
  a confirmed jump) there was no guard at all. The reference is now "**the last accepted live
  fix**", which fixes both cases at once.

Also fixed along the way: `clearAllData()` never cleared your own track (`myTrack` is not inside
`stations`), so a line of your own survived "clear all data"; it is now cleared along with the
location state.

**5) Drawing cost: the uncertainty rings now compute once and scale.** All three dashed-ring
overlays were new, so they were made cheap while we were there. The point is that **hardware
acceleration does not mean free**: Android (`hardwareAccelerated="true"`, with Impeller/Skia on
the GPU), iOS (Metal) and Windows (ANGLE → D3D11) do render on the GPU — but that only means
`drawPath` is rasterised by the GPU. **The dashes themselves are computed on the CPU**: neither
Skia nor Impeller dashes paths on the GPU. The original code ran `Path.computeMetrics()` plus
`extractPath()` per ring per frame — about 57 segments for a 100px ring and 285 for a 500px one,
with a 120-ring cap, so up to roughly **6800** segment-and-draw calls in the worst frame; and
`maxStations` is unlimited by default, so that cap really can be reached. Now a single
"unit dashed circle" (radius 1, 48 segments) is built once and reused via `canvas.scale(r)` (with
the stroke width divided by `r` to cancel the scale), leaving **one** `drawPath` per ring,
independent of radius, with no per-frame path work at all. Two more: rings approaching the size of
the screen (beyond 1.5× its longest side) are skipped entirely, since they carry no information
while forcing a large rasterisation; and the layer is wrapped in a `RepaintBoundary` so its
once-a-second repaint does not drag the tiles and other overlays into re-rasterising.

**6) Two new CI checks** (this machine cannot run analyze, so these are the only safety net):
`tool/sim_selffix.py --check` is both simulation and regression — it verifies that the Dart
constants match the simulation **term by term** (any drift means the simulation is validating a
different algorithm), and asserts that stationary output never jumps around, that a single-point
outlier never leaks out, and that **walking and driving are never smoothed**. `check_pos_quality.py`
gained five assertions: that accuracy is really plumbed back from the native side, that every
`locStatus` string is registered in the whitelist, that the cached-location gate and the "guard
reference is not myTrack.last" invariant cannot regress, and that `clearAllData()` clears `myTrack`.
Every regression sample was verified to go **red** — two of them are exactly the two paths above
being reverted, and another is "the keep threshold landed inside the walking range, so walking got
stuck".

## [1.6.145] - 2026-09-21

### 🎯 「打点算法」重做：旧帧、重复帧、错包与模糊位置都不再骗人 / A rebuilt position-quality layer for plotting stations

台站位置有三个来源（APRS-IS / TNC / 音频解码），共用同一条解析管线；而同一帧还会经多条
路径重复到达。在此之前 `_upsertStation` 是「收到就覆盖坐标、位移超过 20m 就记一笔」，
于是地图上会出现四类假东西。这一版加了 `lib/pos_quality.dart`（打点质量层）逐条处理，
并且**把不确定度如实画出来**—— 一个诚实标着 ±13km 的点，比一个假装精确的点有用得多。

## 一、迟到的旧帧 / 重复帧：不再回拉、不再重复打点

* **位置包的时间戳以前解析出来就丢掉了**，这是最直接的漏。APRS-IS 不保证有序，一个
  几十秒前、几百米外的旧帧会把台站「拉回去」，轨迹上出现折返。现在 `/`、`@` 包的
  7 字符时间戳（`DDHHMMz` / `HHMMSSh` / `DDHHMM/`，一律归一到 UTC）真正参与判断：
  比已知位置旧 60 秒以上的帧**不覆盖位置、不追加轨迹**，只刷新「听到」。发送方时钟
  超前 2 小时以上时忽略该时间戳（免得因为对方时钟错就整条丢掉）。
* **同一帧的往返重复**：同时开着 APRS-IS 与射频、或经多个 iGate 时，同一帧会到两次。
  现在按「呼号 + 正文」指纹去重（**不含转发路径** —— 两条副本只有路径不同），
  20 秒窗口内只刷新「听到」，不打点也不记轨迹。

## 二、错包：不再画出横跨城市的假线

以前只有「自己」的位置有跳变守卫，接收到的台站没有 —— 一个错包就能让台站瞬移几十公里，
轨迹上留一条假线。现在每个台站都有**速度门控**：

* 按 APRS 符号估一个这类台站不可能超过的地速（飞机/卫星 2000、步行 15、默认 250 km/h），
  用「距离 > 速度 × 时间 × 1.5 + 500m」判定物理上不可能；
* 单点可疑**只保留旧位置**（不动标记、不记轨迹，只刷新「听到」），**连续 3 次都物理
  不可能**才认账 —— 认账后清空轨迹从新位置重画，而不是画一条横跨两地的假线；
* 为什么不能一次就否决：**真实的飞机 / ISS 每一帧都「物理不可能」**，一次否决会把它们
  永久冻在地图角落。ISS 这类呼号直接豁免，报文自带速度时也会放宽上限。

## 三、模糊位置：不再假装精确

`posAmbiguity`（模糊位数）以前解析出来**全项目没有一处使用**。可它意味着真实误差是
±0.13km / ±1.3km / ±13km / ±78km（对应 1′ / 10′ / 1° 的方格）。这些点以前被画得和精确点
一模一样 ——「看着很准，其实差几十公里」，这是最伤专业用户信任的一种错。

现在地图上按方格半对角画**不确定圈**（虚线），台站详情页多一行「位置精度」，
写明 `±1.3 km（模糊 2 位）`。

## 四、轨迹：抽稀按速度自适应、绘制前限幅平滑

* 抽稀门限从「固定 20m」改成按速度自适应：步行 15m（下限，低于 GPS 噪声没有意义）、
  汽车约 60m、飞机封顶 250m。固定值在步行时太粗、在高速时又太细（抖动被画成锯齿）。
* 绘制前做一次三点加权平滑，但**每个点最多挪 25m** —— 抖动能抹掉，真实急弯抹不动。
  瓦片地图与矢量地图走同一条平滑路径，两种底图不会长得不一样。

## 五、推测位置：安静下来的移动台站，外推「现在大概在哪」

移动台站安静 60 秒以上后，按最后的速度/航向外推位置：地图上画虚线鬼影 + 随时间扩大的
不确定圈，详情页给出「± 不确定度 · x 分钟前最后定位」。只对**仍算在线**的台站外推 ——
给一个已经离线的台站画推测位置只会更误导。这一层跟着地图的「轨迹」开关一起显示。

## 六、顺带：两条本机查不了、只能进 CI 的检查

* `tool/check_l10n_sync.py`：arb（真源）↔ 提交进 git 的 gen-l10n 产物。CI 会按 arb
  重新生成产物，于是「产物没 regen」会被掩盖 —— 但本机开发时会报 undefined_getter，
  也就是「我这儿有错、CI 却是绿的」，最耗人。这条按未生成产物的视角校验。
* `tool/check_pos_quality.py`：打点质量层的**接线**检查。算法写好了但忘了在某条路径上
  调用，编译与 analyze 都不会报错，功能只是悄悄不生效 —— 这条把「哪个文件必须调用哪个
  入口」变成断言，含「固定 20m 门限不许回来」这条回归守卫。

两条检查都按「必须会报红」的规矩用回归样本验证过。

---

**Station positions arrive from three sources (APRS-IS, TNC, decoded audio) through one shared
pipeline, and the same frame often arrives over several paths. `_upsertStation` used to just
overwrite the coordinates and append a track point whenever the station moved more than 20m —
which put four kinds of fiction on the map. This release adds `lib/pos_quality.dart`, a position
quality layer that handles each of them and **draws the uncertainty honestly**: a point labelled
±13km is far more useful than one pretending to be exact.**

**1) Late and duplicate frames.** The position packet's timestamp was parsed and then thrown away.
APRS-IS does not guarantee ordering, so a frame from a minute ago, a few hundred metres away, could
drag a station backwards and leave a fold in its track. The 7-character timestamps of `/` and `@`
packets (`DDHHMMz` / `HHMMSSh` / `DDHHMM/`, normalised to UTC) now take part in the decision: a
frame more than 60 seconds older than the known fix does not move the station and does not append
to the track — it only refreshes "last heard". Timestamps more than two hours in the future are
ignored so a sender's broken clock does not throw the whole packet away. Duplicates — the same
frame seen via APRS-IS and RF, or via several iGates — are dropped by a callsign+payload
fingerprint that deliberately excludes the digipeater path, since that is the only part that
differs between copies.

**2) Bad packets no longer draw lines across the country.** Only your own position had a jump
guard; received stations had none, so a single corrupt packet could teleport a station tens of
kilometres and leave a fake line. Every station now has kinematic gating: a plausible top ground
speed chosen from its APRS symbol (2000 km/h for aircraft and satellites, 15 for pedestrians, 250
by default), with "distance > speed × time × 1.5 + 500m" as the impossibility test. A single
suspicious fix only keeps the old position (marker untouched, no track point, "last heard" still
refreshed); three consecutive impossible fixes are accepted, and the track is then cleared and
redrawn from the new position rather than connected across the gap. The reason not to reject on
the first strike: a real aircraft or the ISS looks "physically impossible" on every single frame,
and one-strike rejection would freeze them in a corner of the map forever. ISS callsigns are
exempt outright, and a declared speed relaxes the limit.

**3) Ambiguous positions stop pretending to be exact.** `posAmbiguity` was parsed but never used
anywhere. It means a real error of ±0.13km / ±1.3km / ±13km / ±78km (a 1′ / 10′ / 1° cell), yet
those points were drawn exactly like precise ones. The map now draws a dashed uncertainty circle
at the cell's half-diagonal, and the station detail page gained a "position accuracy" row reading
e.g. `±1.3 km (ambiguous to 2 digits)`.

**4) Tracks: speed-adaptive decimation and capped smoothing.** The decimation threshold is no
longer a fixed 20m — it scales with speed (15m floor, ~60m for a car, 250m cap for an aircraft),
because a fixed value is too coarse when walking and too fine at speed (jitter becomes a saw
tooth). Before drawing, a 1-2-1 weighted average is applied, but **each point may move at most
25m**: jitter is erased, real corners are not. Tile and vector maps share the same smoothed path
so they never look different.

**5) Estimated position.** Once a moving station has been quiet for 60 seconds, its last
speed/course is used to extrapolate where it probably is now: a dashed ghost marker with a growing
uncertainty circle on the map, and an "± uncertainty · last fix x minutes ago" row in the detail
page. Only stations still considered online are extrapolated — guessing for one that is known
offline is simply more misleading. This layer follows the map's existing track toggle.

**6) Two new CI-only checks.** `tool/check_l10n_sync.py` verifies the ARB files against the
committed gen-l10n output: CI regenerates that output from the ARB, which hides a stale copy, but
a local build then fails with undefined_getter — "my machine shows an error while CI is green",
the most expensive kind of mismatch. `tool/check_pos_quality.py` verifies the wiring of the quality
layer: an algorithm that compiles but is never called fails silently, so "which file must call
which entry point" is now an assertion, including a regression guard that the fixed 20m threshold
cannot come back. Both checks were verified to go red using regression samples.

## [1.6.144] - 2026-09-21

### ✨ 「满血磨砂玻璃」档；2.0 横屏改左侧竖条；修下拉/返回手势冲突 / A "full" frosted-glass tier; a new landscape layout; gesture fixes

四件用户反馈。其中两件是我上一版引入的 bug，先列出来。

## 一、修「消息页往下拉，面板就缩下去」（我上一版引入的）

消息页的会话/聊天列表是 `reverse: true`（最新消息在底部，往上滑看历史）。在反向列表里
用户「往下拉」是朝**最新消息**方向，却被我的 `OverscrollNotification` 监听当成了
「滚到顶还想再拉」→ 收面板。

现在加**方向门控**：只有正向竖向列表（`AxisDirection.down`）才允许「滚到顶继续下拉 →
收面板」；反向列表（消息页）与横向列表（筛选芯片那一行）一律不参与。

## 二、修「从会话详情按返回，一下跑到地图去了」（我上一版引入的）

根因是 Flutter 的语义：`ModalRoute.popDisposition` **遍历**所有 PopScope，只要有一个
`canPop == false` 就整体不弹；而 `onPopInvokedWithResult` 是对**每一个**逐个调用 ——
**同一个 route 上的多个 PopScope 回调会全部触发，没有优先级**。外壳（返回→回地图）与
消息页（返回→回会话列表）各有一个，于是两者同时发生，后者把前者盖掉。

新增 `lib/back_router.dart`：内层页面在需要接手返回时**登记意愿**，外壳先问一句，
有人接手就不插手。用登记而不是「让外壳去猜内层状态」——内层最清楚自己拦不拦，
外壳去推演（哪个 tab、窄屏还是宽屏、是否在详情里）必然漏一种。

顺带修正：给消息页传的 `isActive` 原先写死 `true`，而它是「页面是否在前台」的语义
（同时决定是否拦返回、以及「正在看的会话」要不要算未读）；写死 true 会让消息页在
别的页签上也拦返回。

## 三、「满血磨砂玻璃」——小浮层也有磨砂

原因很具体：原来的**磨砂玻璃**档给工具钮、图例这类**小浮层**只上 **12** 的轻磨砂
（半径给大反而会把 38px 的边缘糊成一团灰），所以小东西看着像「没开材质」。

新增第四档：透明度 **0.42**（最透）、模糊 **40**（最强），而且**小浮层用与大面板
同一档的强模糊**。代价照实说：这一档**不省显卡**（每个小浮层都按大半径重绘一次
离屏）—— 是明确要的重观感，所以做成**独立一档**，没有改掉原来的玻璃档。

## 四、2.0 横屏：左侧「导航竖条 + 内容面板」

横屏的**高度**很小（手机横放常不足 400dp），底部面板一展开就吃掉大半高度、地图基本
看不见——而这一版的前提是「地图是底」。所以横屏把导航与内容一起挪到**左侧**：宽绰的
那一维给内容，地图占满右侧，互不遮挡。

* 导航竖条与底部导航**同一个数据源、同一套选中色**，只是排成竖的。
* 内容面板宽 = min(屏宽 40%, 屏宽 − 竖条 − 260)，夹在 300~560，保证地图不被挤没。
* 横屏**刻意不做拖拽**：竖向空间本来就紧，拉高拉低没意义；点导航切换、选「地图」收起。
* 地图在横屏仍是**全尺寸**绘制（不是被压扁的窄条），只是左侧被面板遮住一部分。

---

**Four items of feedback; two of them are regressions I introduced in the previous release, so
those come first.**

**1) Fixed: pulling down on the messages page collapsed the sheet.** The conversation/chat
lists there are `reverse: true` (newest at the bottom, swipe up for history). In a reversed list,
pulling *down* moves toward the newest message — but my `OverscrollNotification` listener read it
as “already at the top and still pulling”, and collapsed the sheet. There is now an **axis
gate**: only a forward vertical list (`AxisDirection.down`) may collapse the sheet by
over-scrolling; reversed and horizontal lists never do.

**2) Fixed: pressing back from a chat jumped to the map.** This is Flutter's semantics, not a
guess: `ModalRoute.popDisposition` **iterates** every registered `PopScope` (any one with
`canPop == false` makes the whole route refuse to pop), while `onPopInvokedWithResult` is called
on **each** of them — so **multiple PopScopes on one route all fire, with no priority**. The shell
(back → map) and the messages page (back → conversation list) each had one, so both happened and
the latter overwrote the former. A shared `lib/back_router.dart` now lets an inner page *register*
that it wants the back gesture; the shell asks first and stands down if someone claims it.
Registering beats the shell trying to infer the inner state — the inner page is the only one that
knows, and any inference (which tab, narrow or wide, in a detail view or not) will miss a case.

**3) A “full frosted glass” tier, so small overlays are frosted too.** The reason small widgets
looked unfrosted is specific: the existing frosted-glass tier blurs small overlays (map tool
buttons, legend, hint pills) by only **12** — a large radius would smear a 38px button's edges to
grey. The new fourth tier uses opacity **0.42** and blur **40**, and gives small overlays the
**same strong blur as large panels**. Stated plainly: this tier does **not** save GPU time (every
small overlay is redrawn offscreen at a large radius). It is a separate tier rather than a change
to the existing one, precisely because that cost is a deliberate choice.

**4) A landscape layout for 2.0: side rail plus a left panel.** Landscape height is small (often
under 400dp), so a bottom sheet eats most of the map — and the premise of this design is that the
map is the base. So in landscape the navigation and content move to the **left**: the generous
dimension holds content, the map fills the right, and they no longer overlap. The side rail shares
the bottom navigation's data source and accent colours, just stacked vertically; the panel width is
`min(40% of width, width − rail − 260)` clamped to 300–560 so the map is never squeezed out;
landscape deliberately has **no dragging**; and the map is still drawn at **full size** (not a
squashed strip) with only its left part covered by the panel.

---

## [1.6.143] - 2026-09-21

### ✨ 小按钮恢复磨砂；连接提示重做；面板把手加大且「整页都能拖」 / Frosted small buttons restored; a clearer connection indicator; a bigger grab handle and full-page dragging

三件用户反馈。另外顺手修了一个一直存在的布局 bug。

## 一、小按钮恢复磨砂（轻档）

上一版为性能把小组件的磨砂关掉了，这次加回来 —— 但不是简单回退，而是做成**两档材质**：

| 档 | 元素 | 半径 | 填色 |
|---|---|---|---|
| 小浮层 | 工具钮 / 图例 / 提示胶囊 / 信标横杠 / 顶栏那一簇 | **12** | 半透明 0.72 |
| 大面板 | 底面板 / 侧栏 / 顶栏 / 导航胶囊 / AppBar | 材质默认（玻璃 24 / 云母 16） | 半透明 |

小浮层给 12 而不是默认半径：它们**面积本来就小**（38px 按钮 1.4k px²，底部面板 196k），
代价低；但半径给大反而把边缘糊成一团灰、像没画好。真正的性能问题不是半径，
而是**同时存在的层数**与**重建频率**——那条已在上一版修掉。

## 二、连接提示重做（原来确实不明确）

原胶囊显示「37 在线」—— 那是**台站数**，不是连接状态；而台站数在地图信息条里
已经显示了。最糟的是「离线」这个词：`connected` 的真实含义是**发射链路可用**，
与「有没有台站在线」完全是两件事，同一个词同时暗示两件事。

现在如实拆开成 **来源 · 状态**：`APRS-IS · 已连接`（绿）/ `TNC · 未连接`（灰）/
**`PKWDWPL · 只收不发`（青）**。最后那一档单列：只启用只读来源时「没有发射链路」
是正常的，画成「未连接」会让人白去点连接、白去查设置。点一下进连接设置
（原来只有 tooltip 提示，而 tooltip 在手机上根本看不到）；tooltip 里还给出
**具体连到哪儿**（服务器地址 / 设备名 / 采样率）。连接按钮也改成**未连接时实心蓝**
（主操作的样子），已连接仍是红色（断开语义）。

## 三、把手加大到 44px，并让「整页都能拖」

- **把手**：触摸区 22px → **44px**（药丸本身仍是 40×5）。22 是用户抱怨「很难活动」的直接原因。
- **整页拖动**：不能靠给内容加手势 —— Flutter 的手势竞技场里内层 `Scrollable`
  总是赢。所以换两条路：**内容滚到顶后继续下拉**（监听 `OverscrollNotification`）
  即可收起面板；**内容不可滚动时**外层手势接管，整页上下拖都成立。另外**底部导航条
  也能拖**（它紧贴面板下方、又高又宽，竖直拖动原本什么都不做）。
- **诚实的边界**：内容可滚动且已在中间时，向上拖仍然是滚动列表（与系统底部面板一致）。

## 四、顺手修一个一直存在的布局 bug

内容原来按**当前的**面板高度布局，而可视区只有「面板 − 把手高」：底部被裁掉
**一整个把手的高度**，而且因为滚动视图自身就那么高，那一条**永远滚不到**；
拖动时高度每帧都在变 → **内容逐帧重新布局**（正是这套设计要避免的事）。
现在固定按「展开到最大时的可视高度」布局：拖动期间不重排，展开到最大时不裁。

---

**Three pieces of feedback, plus one long-standing layout bug fixed along the way.**

**1) Frosted small buttons are back — as a lighter tier.** The previous release turned frosting
off for small widgets to save GPU time; that is reverted, but not as a plain rollback — there are
now two tiers: small overlays (map tool buttons, legend, hint pills, beacon bar, the top-right
cluster) get a **12px** radius with 0.72 opacity; large panels (bottom sheet, side rail, top bar,
navigation pill, app bars) keep the material default (glass 24 / mica 16). Small overlays keep 12
because they are *small* — a 38px button is 1.4k px² against a 196k px² panel — so they are cheap,
while a large radius would smear their edges into grey mush. The real cost was never the radius but
the **number of simultaneously live layers** and **rebuild frequency**, both addressed previously.

**2) The connection indicator was genuinely unclear.** It used to read “37 在线” — that is the
**station count**, not the connection state (and the map’s info chip already shows it). Worse was
the word “offline”: `connected` actually means **the transmit link is up**, which is a different
question from “are any stations being heard”, and one word implying both leaves the user unable to
tell which problem they have. It now reads **source · state** — `APRS-IS · Connected`,
`TNC · Not connected`, and **`PKWDWPL · Receive-only`** as its own state (having no transmit link
is normal for a read-only source; calling it “not connected” sends people hunting for a problem
that does not exist). Tapping opens connection settings, and the tooltip names what it is actually
connected to — server address, device name, or sample rate. The connect button is now **solid blue
when disconnected** (it looks like the primary action it is) and red when connected.

**3) The grab handle is 44px and the whole page drags.** The handle's touch target went 22px →
**44px** (the pill itself stays 40×5). Full-page dragging cannot be done by wrapping the content in
a gesture — in Flutter's gesture arena the inner `Scrollable` always wins — so it takes two routes:
**pull down past the top of the content** (`OverscrollNotification`) collapses the sheet, and when
the content **cannot scroll** the outer gesture takes over so the whole page drags. The bottom
navigation bar drags too (it sits right under the sheet, is large, and previously did nothing in
that direction). **Stated plainly**: when the content *can* scroll and is mid-list, dragging up
still scrolls the list — same as every system bottom sheet.

**4) A long-standing layout bug.** The content was laid out at the *current* sheet height while its
viewport was that height minus the handle: the bottom strip was cut off by a full handle height and
could never be scrolled to, and every drag frame re-laid out the content (exactly what the
fixed-height/clip-only design exists to avoid). It is now laid out at the maximum expanded viewport
height: no relayout while dragging, and nothing clipped when fully expanded.

---

## [1.6.142] - 2026-09-21

### 🐛 修「自身轨迹横跳」；磨砂玻璃性能优化 / Fixing the jumping self-track; frosted-glass performance

两个用户反馈，一个比一个难查。

## 一、自身轨迹横跳：跳回旧点再画一次，反复横画

现象：轨迹每隔一会儿跳回初始点、再画一次当前位置，来回横画，但**实际发出去的位置是对的**。

根因在 Android 原生侧，**不是算法**：`LocationService` 里有个 10 秒轮询会调
`reportLastKnown()`，而它取的是 `getLastKnownLocation()` —— **系统缓存的「上次已知位置」**
（可能几小时前、甚至在另一个城市）—— 它走的是**和实时定位完全相同**的判断函数，
于是每 10 秒被当成一次正常定位上报：旧点写进轨迹 → 真实点又写一次 → 反复。
这也解释了为什么**只有部分手机**出现（取决于缓存位置离当前位置多远）。

顺带一个连带 bug：那个缓存点会推进「最近 GPS 时间」，让代码误以为 GPS 刚更新过，
**反而把真正的网络兜底压掉 20 秒**。

**三层修法**：

- **原生（根因）**：缓存位置只在「还没有实时定位」时用于快速出图（且年龄 ≤ 5 分钟），
  收到实时定位后一律丢弃；GPS 时间戳只由实时定位推进。
- **不写轨迹**：定位回调新增 `lastKnown` 标记，缓存位置只更新地图上的「我」、不写轨迹；
  IP 网络定位也归入此类（一次性的粗点）。
- **跳变守卫（兜其它来源）**：**10 分钟内位移超过 30km** 才算可疑（只看距离会误伤
  「停车几小时后开出去」这种合法位移），可疑点先只更新标记、不写轨迹，连续 **3 次**
  落在同一处才认账 —— 认账后**清空轨迹从新位置重画**，而不是画一条横跨两地的
  假线（那比没有轨迹更误导）。

## 二、磨砂玻璃卡

`BackdropFilter` 每帧都要把背后的内容离屏重绘一遍，代价 ≈ 面积 × 半径，
且**每个实例各付一次**。量下来三个真凶：

1. **2.0 外壳每秒被重建数次** —— 状态每秒 tick、每次收包也 notify，而外壳原来无条件
   `setState`，那些模糊层跟着一起重建。现在只在「外壳真正显示的值」变化时重建。
2. **小浮层也在模糊** —— 全仓库 48 处 `MaterialSurface`，光地图页就 12 处，其中 8 个是
   **38px 的工具钮**；这类浮层根本看不出模糊（能看见的是填充色），却各自付一次整屏
   离屏重绘；「跟随鼠标的信息窗」更是每次悬停都重算。现在按「小浮层实心、大面板磨砂」
   分档（也是 iOS/Android 的做法）。
3. **半径**：玻璃 34→24、云母 22→16。

一个失败的设计也记在代码里：第一版想用 `LayoutBuilder` 按面积自动判断，但地图上的
小浮层**全是 `Positioned` 包着的**，约束是整个 Stack 的尺寸而不是自身尺寸 ——
38px 的按钮被量成整屏，自动规则恰好在最需要它的地方**静默失效**，所以改成显式。

---

**Two reports from users, the first one considerably harder to find.**

**1) The self-track jumped back to an old point and redrew the current position, over and over** —
while the positions actually being transmitted were correct. The cause was not the algorithm but a
wiring bug on the Android side: `LocationService` runs a 10-second poll calling
`reportLastKnown()`, which reads `getLastKnownLocation()` — the **system's cached last-known
position**, possibly hours old or in a different city — and feeds it through **the very same**
decision function as live fixes. So every ten seconds the stale point was reported as a normal fix:
written into the track, then the real fix written again, back and forth. It also explains why only
*some* phones show it: it depends on how far the cached position is from the current one. A related
bug: that cached point advanced the “last good GPS” timestamp, which **suppressed the legitimate
network fallback for 20 seconds**.

Fixed in three layers: **the native side** (cached positions are only used for a quick first draw
before any live fix, and only if under 5 minutes old; the GPS timestamp is advanced only by live
fixes); **no track entries** from cached fixes (the callback now carries a `lastKnown` flag, and IP
geolocation counts as one too); and a **jump guard** for any other source — a move of more than
**30 km within 10 minutes** is treated as suspect (distance alone would wrongly punish “parked for
hours, then drove off”), such points update the marker but not the track, and only after **3
consecutive** readings in the same place is it accepted — at which point the track is **cleared and
restarted from the new position** rather than drawing a fake line across the gap.

**2) Frosted glass felt sluggish.** A `BackdropFilter` re-renders what is behind it offscreen every
frame — cost ≈ area × radius, **paid per instance**. Three culprits: the 2.0 shell was rebuilt
several times a second (so its blur layers were too — now it only rebuilds when a value it actually
displays changes); **small overlays were being blurred at all** (48 `MaterialSurface` uses, twelve
on the map page alone, eight of them **38px tool buttons** — invisible blur, paid in full; a hover
info window recomputed a blur on every hover) — now “solid small overlays, frosted large panels”,
as iOS and Android do it; and the radii came down (glass 34→24, mica 22→16).

One failed design is documented in the code: the first attempt used `LayoutBuilder` to decide by
area — but the map's small overlays are all wrapped in **`Positioned`**, whose child receives the
*stack's* constraints rather than its own size, so a 38px button measured as full-screen and the
rule failed silently exactly where it mattered most. Hence: explicit.

---

## [1.6.141] - 2026-09-21

### 🔧 2.0 收尾：去掉顶部搜索框、返回键回地图、补回天气与一键连接 / 2.0 finishing touches: no more top search bar, back returns to the map, weather and connect restored

三条用户反馈 + 我自己审计出的一处功能缺失。

**一、2.0 顶栏不再有搜索框**

- **台站页自己就有搜索框** —— `StationsPage._query` 的优先级是「本页优先」，
  外壳那个只在它为空时才起作用，对台站页基本是重复的；
- 「一整条浮在地图上的浅色横条」本身就压视觉重量。

现在只留右上角一簇悬浮胶囊。**取舍说明**：2.0 的地图页不再有全局搜索
（1.0 经典布局的顶栏搜索**未动**），地图仍可用图层/类型筛选，搜索在台站页里。

**二、返回键在「其他页」时回到地图页**

`PopScope(canPop: _tab == 0)`：在地图页交给系统（正常退出），在其他页则回到地图
并收起内容面板。放在外壳而非各页（导航本来就是外壳的事），push 出来的子页
（设置子页、底部面板）各自是独立路由，不受影响。

**三、补回天气组件 —— 这是我漏的**

用户问「还有个天气组件在哪了」：`shell2.dart` 里**根本没有天气**，
`WeatherBadge` 从未被引进去。已补在那一簇的最左（与 1.0「在线数左侧」一致），
仍由「设置 → 显示 → 顶栏天气组件」控制。

顺便把 1.0 外壳的功能逐项对了一遍，又找出一处**功能**缺失：

| 功能 | 1.0 | 2.0（改前） |
|---|---|---|
| 天气组件 | 顶栏在线数左侧 | **无** |
| 一键连接/断开 | 侧栏 + 未连接横幅 | **无**（只能进设置页） |
| 未连接横幅 | 有 | 无 |

前两项已补。第三项**未擅自加**：那条横幅会给地图再添一块浮层，而用户刚反馈过
「嫌乱」；它的独有信息（当前是哪种来源、为什么没连上）已在状态胶囊与连接设置页里。

**四、又一个只有 analyze 能发现的错，以及为此新增的检查**

写连接按钮时写了 `const Padding(... color: C.blue)` —— `C.blue` 是 **static 字段
（非常量）**，`const` 构造里不能引用，报 `invalid_constant`。这是仓库里**早就踩过**
的坑（`station_detail.dart` 还留着注释记着它）。

这是同一类「本机语法解析放行、只有 analyze/编译能发现」的错误第四次漏到 CI。
但这一种的判据是**完全确定**的，所以新增 `tool/check_const_colors.py` 并接进 CI。
现在 CI 里有六个静态检查：备份键、Android 资源、材质覆盖、跨层导入、
`widget.X` 声明、`const` 颜色 —— 每一个都对应一类实际犯过的错。

默认仍是 1.0 经典布局；2.0 在「显示设置 → 界面布局」里切换。

---

**Three pieces of user feedback plus one feature gap I found while auditing my own work.**

**1) The 2.0 top bar no longer has a search field.** The stations page already has its own
search box, and `StationsPage._query` prefers the local one — the shell's only mattered when
that was empty. On top of that, a full-width translucent strip floating over the map carries a
lot of visual weight. What remains is a small cluster of pills at the top right. **Trade-off,
stated plainly**: in 2.0 the map page no longer offers a global search (the classic 1.0 layout's
search is **unchanged**); the map still has layer/type filters, and search lives on the
stations page.

**2) Back returns to the map** when you are on any other page: `PopScope(canPop: _tab == 0)` —
on the map page the system handles it (normal exit), everywhere else it goes back to the map and
collapses the content sheet. It lives in the shell rather than in each page, because navigation
is the shell's business; pushed child routes (settings sub-pages, bottom sheets) are separate
routes and are unaffected.

**3) The weather widget is back — that one was my omission.** A user asked where it went:
`shell2.dart` had **no weather at all**, `WeatherBadge` was never wired in. It is now the
leftmost item in that cluster (matching 1.0, where it sat left of the online count) and is still
controlled by Display settings → top-bar weather widget. While auditing, I compared the whole
1.0 shell feature by feature and found one more **functional** gap: 2.0 had **no one-tap
connect/disconnect** (you had to open connection settings), which is now restored. The
“not connected” banner was deliberately **not** re-added — it would put yet another overlay on
the map, and the user had just complained about clutter; its unique information already lives
in the status pill and the connection settings page.

**4) One more mistake only analyze could catch — and a new check for it.** While writing the
connect button I wrote `const Padding(... color: C.blue)`; `C.blue` is a **non-const static
field**, so that is `invalid_constant`. The repository had hit this before (there is a comment
in `station_detail.dart` about it). This was the fourth time a mistake of the class “dart format
is happy, only analyze/compile complains — and analyze cannot run on the maintainer's machine”
reached CI. This one, however, has a **fully deterministic** test, so `tool/check_const_colors.py`
is now the sixth static check in CI: backup keys, Android resources, material coverage,
cross-layer imports, `widget.X` declarations, and const colours — each one earned by a real
mistake.

The default is still the classic 1.0 layout; 2.0 is switchable under Display settings → UI
layout.

---

## [1.6.140] - 2026-09-21

### 🎨 重做 UI 2.0 的底部（导航固定、面板只装内容）；收拾全局「视觉杂」 / Redesigned the bottom of UI 2.0 (fixed navigation, content-only sheet); general visual clean-up

上一版（1.6.139）的 2.0 把 5 个页签放进了**可拖拽卡片的头部** —— 卡片一展开，
导航就升到屏幕中间，底部还叠了两套 chrome（把手 + 页签约 80px）。这次是**重新设计**：

**三层，职责单一**

- **地图整屏**：它才是底，不再是一个页签；切到任何页都不会销毁它。
- **底部悬浮导航**：5 个页签**永远在同一位置**，胶囊外形 + 背景模糊；选中态是
  **一个滑动的指示胶囊**，而不是 5 块固定色底。
- **内容面板**：只装内容、**不再包含导航**；头部只剩一根 22px 细把手。
  拖两个档位（半屏 / 近全屏），**向下拖过阈值即收起**回到地图 ——
  选「地图」就是地图真正全屏。

**顺手把三处几何算错改对**（都是按真实数值画出来对照后发现的）

- 面板展开时**以前会盖住顶栏**（搜索框、连接状态、定位按钮全被吞掉）：
  原先最大档写死 0.86，在小屏上正好重合；现在按「屏高 − 导航 − 面板下边距 −
  顶栏占位」算，两边各留 8px。
- 地图贴底的比例尺/坐标条**以前会漂出一段空隙**：`bottomInset` 的口径含糊，
  等于把「导航占用」与「安全区」重复算了一遍（实测差了 46px）。现在口径明确为
  「底部被占用的边界（不含安全区）」，贴底控件永远落在占用区上方 14px。
- 非搜索页的顶栏**不再重复导航的信息**：导航已高亮当前页，顶栏再写一遍标题是
  重复的；改成右上角一小簇胶囊（连接状态 + 定位），地图因此多露一截。

**全局「视觉杂」收拾**（1.0 与 2.0 都受益）

| 项 | 之前 | 之后 |
|---|---|---|
| 圆角取值 | **12 种**（10/11/12/13/14/15/16/18/20/22…） | **7 档**：2/6/8/12/16/24/999 |
| 字号取值 | **25 种**（含 8.5/9.5/10.5/11.5/12.5/13.5/14.5 等小数档） | **8 级**：9/10/11/12/13/16/20/26 |
| 阴影取值 | **19 种** (blur,y,alpha) 组合 | **3 级**：elev1/elev2/elev3 |
| 「框套框」 | 顶栏与圆形工具钮同时画描边 + 投影 | 只留投影 |

分档语义：6 小徽标、8 小控件、**12 按钮/输入/列表行/工具钮**、16 卡片面板、
24 底部面板、999 胶囊。同类元素现在长得一样，才有节奏。

**新增一个本机可跑的静态检查**（`tool/check_widget_members.py`，已进 CI）

「State 里用到的 `widget.X` 必须在同文件有声明」。起因是同一类错误撞了三次
（漏 import、字段重复声明、改文档时把中间的字段声明一起吞掉）—— 它们都只在
analyze/编译时报错，而本机唯一能跑的语法检查一律放行。这个守卫双向验证过：
仓库现状 0 报错，故意删掉一个字段能精确报出文件与行号。

默认仍是 1.0 经典布局；2.0 在「显示设置 → 界面布局」里切换，两套设置各自保留。

---

**In 1.6.139 the 2.0 layout put its five tabs inside the draggable card's header** — so the
navigation climbed into the middle of the screen whenever the card expanded, and the bottom
stacked two layers of chrome (handle + tabs, about 80px). This release **redesigns it**:

* **The map is full-screen and is the base** — no longer a tab, and it is never destroyed when
you switch pages.
* **A floating bottom navigation** whose five tabs **never move**, shaped as a pill with a
backdrop blur. The selection is **a single sliding indicator pill** instead of five tinted
blocks.
* **A content sheet that holds content only** — no navigation inside it, just a 22px handle.
Two detents (half / near-full); **drag down past the threshold to dismiss** back to the map.
Choosing “Map” gives you a genuinely full-screen map.

**Three geometry errors fixed along the way** (all found by drawing the layout to scale and
looking at it): the expanded sheet used to **cover the top bar** (search, connection state and
the locate button were swallowed — the old 0.86 hard-coded detent coincided with it on small
screens); the map's bottom controls **drifted away from the navigation** because `bottomInset`
was ambiguous and counted the safe area twice (46px off); and the top bar **no longer repeats
what the navigation already shows** — on non-search pages it collapses to a small cluster of
pills at the top right, letting the map show more.

**General visual clean-up** (benefits both layouts): corner radii went from **12 distinct
values** down to **7 steps** (2/6/8/12/16/24/999), font sizes from **25** down to **8 levels**
(9/10/11/12/13/16/20/26), shadows from **19** ad-hoc (blur, y, alpha) combinations down to
**3 elevations**, and surfaces that drew both a border and a shadow (the top bar, the round map
buttons) now rely on the shadow alone.

**A new local static check** (`tool/check_widget_members.py`, wired into CI) verifies that every
`widget.X` used by a State has a declaration in the same file. It exists because the same class
of mistake — invisible to `dart format`, only caught by analyze/compile, which cannot run on the
maintainer's machine — was hit three times.

The default is still the classic 1.0 layout; 2.0 is switchable under Display settings → UI
layout, and each layout keeps its own settings.

---

## [1.6.139] - 2026-09-21

### ✨ UI 2.0：以地图为基底的布局（显示设置里可切换）/ New map-first layout (switchable in Display settings)

显示设置新增「界面布局」两档：**经典布局（1.0，默认）/ 地图为基底（2.0）**。
它与「界面材质」（磨砂玻璃 / 云母）是**两个独立的开关**，可以任意组合（2.0 + 云母、
1.0 + 磨砂玻璃都成立），切完立即生效。

**2.0 长什么样**

- **地图常驻整屏**：它不再是一个页签，而是整个界面的底（所以在地图之外的页面
  也能一眼看到自己与台站的位置关系）；
- **底部可拖拽卡片**：台站 / 消息 / 数据包 / 设置装进来，卡片顶部就是导航行 ——
  「切页」和「这页在卡片里」是同一件事。上滑或点把手展开，收起只留导航行；
- **浮在地图上的顶栏**：搜索、在线数、连接状态、定位入口；点连接胶囊可直接进
  连接设置（2.0 没有侧栏，得给它一个入口）；
- **地图页签的卡片内容**：抬起卡片时看的是「我这台电台」—— 呼号、网格、速率、
  定位状态、信标会不会真的发出去（带手动上报）。收起卡片就是看地图。

**三个实现上的取舍（都写进了代码注释）**

- **卡片内容永远按「展开高度」布局，只裁显示区**（`OverflowBox + ClipRect`）。
  卡片收起到只剩导航行时可视高度只有几十像素，把页面直接塞进这么高的盒子会让
  页面内部的 `Column` 立刻溢出（黄黑斜纹），而且拖动时高度每帧都变、布局每帧重做。
  现在拖动零重算、不溢出，五页的滚动位置与状态全部保留。
- **拖动只认把手与导航行，不抢列表的手势**。`DraggableScrollableSheet` 要求把它的
  滚动控制器交给内部滚动体，那等于让外壳接管五个页面的列表（下拉刷新、横向列表
  都会变脆）。代价是「列表滑到顶再上滑展开卡片」这种联动没有 —— 换来五页滚动
  行为零改动。
- **最矮那档按头部高度算出来**，不是写死比例：窄屏 / 大字号下写死的比例会把
  导航行切掉一半（看起来像「导航行缺了一块」）。

**与地图的接口**：`MapPage` 新增 `bottomInset` —— 2.0 下地图要让开卡片的高度，
否则它贴底的比例尺/坐标条与上报横杠会被卡片压住（表现是「2.0 里这些控件不见了」）。

**兼容**：默认仍是 1.0，界面与以前逐像素一致；两套布局的设置各自保留，
随时可以切回去。

新增偏好键 `uiLayout`（空 = 1.0，认不出的值一律回落 1.0；布局选错比颜色错严重
得多），已归入备份的「设置」分组；新增 7 个文案键 × 6 语言。

---

**Display settings has a new “UI layout” entry with two options: Classic (1.0, default)
and Map-first (2.0).** It is an **independent switch** from “UI material” (frosted glass /
mica) — any combination works — and changes take effect immediately.

- **The map is always full-screen**: it is no longer a tab but the base of the whole UI,
  so the spatial relationship between you and the stations stays visible from every page.
- **A draggable card at the bottom** holds stations / messages / packets / settings, and the
  card's own header *is* the navigation — switching pages and “this page lives in the card”
  are the same gesture. Swipe up or tap the handle to expand; collapsing leaves just the nav row.
- **A floating top bar** carries search, the online count, connection state and a locate button;
  tapping the connection pill opens connection settings (2.0 has no side rail, so that entry
  point has to exist somewhere).
- **The map tab's card content** is “my station”: callsign, grid, rate, fix status, and whether
  the beacon will actually go out (with a manual-beacon button). Collapse the card to see the map.

**Three deliberate trade-offs** (documented in code): the card's content is always laid out at
its *expanded* height and merely clipped (`OverflowBox + ClipRect`) — otherwise a 50-pixel-tall
card would make inner `Column`s overflow and relayout on every drag frame; dragging is limited to
the handle and nav row instead of using `DraggableScrollableSheet`, whose scroll controller would
have to drive five pages' lists; and the lowest detent is computed from the header height rather
than hard-coded, which would clip the nav row on narrow screens or at large text sizes.

`MapPage` gained a `bottomInset` so the map can move its bottom controls (scale/coordinate bar,
beacon bar) out from under the card. The default stays 1.0 and is pixel-identical to before; both
layouts keep their own settings and you can switch back at any time.

New preference key `uiLayout` (empty = 1.0, unrecognised values fall back to 1.0 — picking the
wrong layout is far worse than the wrong colour), filed under the backup “settings” group, plus
7 new localised strings × 6 languages.

---

## [1.6.138] - 2026-09-20

### ✨ 界面材质：磨砂玻璃与云母，显示设置里可切换 / New UI materials — frosted glass and mica, switchable in Display settings

显示设置里新增一项「界面材质」，三档：**关闭（默认）／磨砂玻璃／云母**。

**这三档各自是什么**

- **磨砂玻璃**：更透（表面不透明度 0.55）、模糊更强，接近 Windows 11 的亚克力（Acrylic）；
- **云母**：更实（0.78）、模糊较轻，带一层从主色混出来的色，接近 Windows 11 的云母（Mica）；
- **关闭**：与旧版**逐像素一致** —— 这是默认值，也是兼容底线：老用户升级后界面不会被改掉。

**实现上的三处取舍（都写进了代码注释，因为下次改动会再碰到）**

- **底是一次性画好的**：材质开启（且主题没设背景图）时，应用在最底层画一张从主色混出来的
  柔和渐变当「壁纸」，页面底色随之透明 —— 半透明表面背后得有东西可透，否则磨砂玻璃看起来
  只是「变淡了」，用户只会以为开关没生效。
- **只有压在内容上的表面做真模糊**：顶栏、侧栏、底部导航、各页 AppBar、地图浮层、
  地图/站点/群组面板用 `BackdropFilter` 真模糊，因为背后是地图瓦片或正在滚动的列表，
  不模糊就会糊成一片。**卡片不套模糊** —— 它们背后只是那张已经画好的底，再模糊一次是纯浪费，
  而每个 `BackdropFilter` 都是一次整屏 `saveLayer`：一屏十几张卡片就是十几层，低端 Android 上直接掉帧。
- **材质与主题不打架**：表面不透明度 = 材质档位 × 用户自己调的 `surfaceAlpha`（相对默认 0.85 的比例），
  所以「玻璃永远比云母透」和「滑杆往哪边拉就真往哪边去」两件事同时成立。
  主题已设**背景图**时不再叠材质壁纸（在他自己挑的图上再叠一层渐变只会变成脏颜色），
  只把顶栏与浮层做成磨砂，设置页里也会说明这一点。

**设置页里每一档都配了小样**（渐变底 + 三条色带，再盖上该档的磨砂层）。
小样用的是与真实材质**同一对颜色、同一组数字**（`uiMaterialAlphaOf` / `uiMaterialBlurOf`），
预览和实际效果不会各走各的 —— 那种漂移只有截图对比才看得出来，也就是没人会发现。

**边界**：这是应用内的材质，不是系统窗口透明（Windows 的 Mica/Acrylic 窗口效果要额外插件，
而 Android 上没有对等物，那会变成「这档设置在手机上点了没反应」）。模糊要占显卡：旧机型上
可能不如「关闭」顺滑，设置页里也照实说了。

新增偏好键 `uiMaterial`（字符串，空 = 关闭，认不出的值一律回落关闭），已归入备份的「设置」分组，
换机后材质设置跟着走；新增 11 个文案键 × 6 语言。

---

**Display settings has a new “UI material” entry with three options: Off (default) / Frosted glass / Mica.**

- **Frosted glass** — more transparent (surfaces at 0.55) with a stronger blur, close to Windows 11 Acrylic.
- **Mica** — more solid (0.78) with a lighter blur and a tint mixed from your accent colour, close to Windows 11 Mica.
- **Off** — pixel-identical to previous versions. It is the default, and that is the compatibility promise: an
  existing user upgrading must not find their UI changed underneath them.

**Three deliberate trade-offs (documented in the code, because the next change will hit them again)**

- **The backdrop is painted once.** With a material on (and no background image in the theme), the app paints a
  soft gradient mixed from the accent colour as a wallpaper and makes page fills transparent — a translucent
  surface needs something worth showing through, otherwise “frosted glass” just looks slightly faded and users
  conclude the switch does nothing.
- **Only surfaces that sit *on top of content* get a real blur**: top bar, side rail, bottom navigation, page
  app bars, map overlays and the map/station/group panels. What is behind them is map tiles or a scrolling list,
  so without a blur the text would smear into them. **Cards are deliberately not blurred** — the only thing behind
  a card is that already-painted backdrop, so blurring again buys nothing while every `BackdropFilter` costs a
  full-screen `saveLayer`; a dozen cards on screen means a dozen layers and visible frame drops on low-end Android.
- **Materials and themes do not fight each other**: surface opacity = the material's base × the user's own
  `surfaceAlpha` (as a ratio against the 0.85 default), so “glass is always more transparent than mica” and
  “the slider really moves things” hold at the same time. When the theme already has a **background image**, the
  material wallpaper is skipped (stacking a gradient over a picture the user chose only makes mud) and only the
  bars and overlays get frosted — the settings page says so as well.

**Every option in settings comes with a small swatch** (gradient backdrop, three colour bars, then that
option's frosting). The swatch uses the very same colours and numbers as the real thing
(`uiMaterialAlphaOf` / `uiMaterialBlurOf`), so the preview cannot drift away from the result — that kind of drift
is only visible when someone compares screenshots, which means nobody ever finds it.

**Scope, stated honestly**: this is an in-app material, not window transparency. (Real Windows Mica/Acrylic
windows need an extra plugin, and Android has no equivalent — that would have turned this switch into “nothing
happens on my phone”.) Blur costs GPU time, so on older devices it may feel less smooth than Off; the settings
page says that too.

New preference key `uiMaterial` (string, empty = off, unrecognised values fall back to off), filed under the
backup “settings” group so it travels with a device change, plus 11 new localised strings × 6 languages.

---

## [1.6.137] - 2026-09-19

### 🛠 修「网关传递统计一直是 0」：先把 0 说清楚，也别自己制造 0 / Fixing “the iGate counters are always 0” — explain the zero, and stop creating one

用户报：网关传递统计一直是 0。逐层查下来，计数逻辑本身是好的（判据与改写都是
纯函数 `Igate`，有测试），真正的问题是这个 `0` **四个含义长得一模一样**：

① 射频根本没收到报文（TNC 没连上 / 线速不对）→ 链路问题；
② 收到了，但 APRS-IS 没连上（没有可转递的目标）→ 网络问题；
③ 收到了，但全被环路防护拒收（报文来自互联网）→ 其实**在正确工作**；
④ 真的什么都没转。

而界面上只有一串 0，四种情形的显示完全一样 —— 排查只能靠猜。这一版把它拆开。

**新增两个数，把「没流量」和「没转递」分开**

- **射频收到（条）**：**只要射频在收就计，与网关开不开、APRS-IS 通不通无关**。
  它是唯一能自证的数字 —— 有了它，「射频到底有没有东西进来」不再需要靠日志猜。
- **环路拒收（条）**：原先只在日志里且还按节流（20 条才打一行）。它一直涨，
  「已转递 = 0」就是有原因的，得让人直接看见。

**「不涨」时界面直接说缺哪一项**（这四种情形分开说，不合并成一句「不能用」）

- 没勾射频来源 → 去勾 TNC / 音频；
- 勾了但链路没连上（线速不对 / 设备没开机）→ 去查设备页，**而不是怀疑网关**；
- APRS-IS 没连上 → 没有可转递的目标网络，等它连上数字才会涨；
- 条件全齐、却一条都没收到 → 明说「这不是网关的问题，报文根本没进来」，
  并指出上游该查什么（音量/静噪、天线、对方是否真的在发射）。
- 全被环路防护拒收 → 说明这是**在正确工作**（那些报文本来就从互联网来，
  再送回去会让同一条报文无限增殖），不是故障。

**顺手修两个「由统计自己制造出来的 0」**

它们比缺字段更隐蔽，因为表现和「一切正常但没流量」一模一样：

- **开关一关一开就把统计清零**。而「数字不涨 → 关掉再打开」正是用户的第一反应，
  于是数字立刻归零、再开回来也永远看不到它曾经涨过 —— 诊断路径被自己的界面堵死。
  现在清空统计只认「清空统计」这个按钮（切换数据来源时也清，那是换了一套配置）。
- **射频链路已经断了还在计「射频收到」**。链路是断的却还在冒数，只能说明有别的链路
  在往同一条管线里灌（同时绑了同一台设备、APRS-IS 被当成射频…）。那时这个数就是假的 ——
  而**假的自证数字比没有数字更糟**：用户会拿它去证明「射频没问题」，然后往错的方向查。

**真正的功能 bug：串口线速被静默复位成 9600**

`TncConfig._copy()` 是一段**手写的逐字段拷贝**，而**真正读配置走的就是它**
（`TncLink.load()` → `_copy()`）。它漏抄了 `serialBaud` —— 于是串口 TNC 设了 38400，
重启后又按 9600 打开，**一个字节都收不到**，症状正是「台站不上图、网关统计恒为 0」，
而界面上任何地方都看不出线速变了。

`toJson` / `fromJson` 都带着 `serialBaud`，测试也只验了 JSON 往返，所以看起来「早就修好了」——
但那条路根本没人走。补上的同时还钉了一条**直接调 `load()`** 的回归测试，
并把同一段拷贝里其它射频参数（`path` / `initString`）一起盯住：**漏字段 = 静默复位，
与「没持久化」完全等价**。

**顺带**：切换射频来源（换设备 / 线速 / 频段）时清掉去重表与「听到过」列表 ——
旧表会把新链路上的**首包**当成重复丢弃，表现也是「网关统计一直是 0」（连「重复丢弃」
都不涨时最难查）；但**统计不清**，用户正需要它来对比换配置前后。

新增 6 条网关统计回归测试（`test/igate_state_test.dart`，含 `rf-down` 不计数、
开关不清统计、切来路清表不清数、以及「解码器产物不被判成畸形」的接缝测试），
新增 2 个文案键 ×6 语言。

---

**The iGate relay counters were always 0.** Layer by layer, the counting itself was fine
(`Igate` is a pure function with its own tests); the real problem was that a single `0` had
**four indistinguishable meanings**:

① nothing was ever heard on RF (TNC down / wrong baud) — a link problem;
② packets arrived but APRS-IS was down (nowhere to relay to) — a network problem;
③ packets arrived but all were rejected by loop protection (they came from the internet) —
the gateway **working correctly**;
④ genuinely nothing was relayed.

The UI showed the same row of zeros for all four, so troubleshooting was guesswork.

**Two new counters to separate “no traffic” from “no relaying”**

- **Heard on RF**: counted **whenever RF is receiving, regardless of whether the gateway is on
  or APRS-IS is up**. It is the one self-proving number: “is anything at all arriving on RF”
  no longer has to be inferred from the log.
- **Loop-protection rejects**: previously log-only and throttled (one line per 20 packets).
  If it keeps climbing, “relayed = 0” has a reason, and that reason should be visible.

**When nothing is moving, the UI now names the missing piece** (four separate cases, not one
vague “not available”)

- No RF source ticked → tick TNC / audio.
- Ticked but the link is not up (wrong baud, device off) → look at the device page,
  **not at the gateway**.
- APRS-IS not connected → there is nowhere to relay to; the numbers start moving once it is up.
- Everything ready but not a single packet heard → it says plainly that this is not a gateway
  problem and tells you what to check upstream (volume/squelch, antenna, whether anyone is
  actually transmitting).
- All rejected by loop protection → explained as **working correctly** (those packets came from
  the internet; sending them back would multiply the same packet forever), not a fault.

**Two “zeros the statistics created themselves”**

These are sneakier than a missing field, because they look exactly like “everything is fine,
just no traffic”:

- **Toggling the gateway off and on used to wipe the counters.** And “it isn’t moving → turn it
  off and on” is the user’s first reflex, so the numbers reset instantly and never show history
  again — the UI sabotaged its own diagnostic path. Clearing is now only done by the
  **“Clear statistics”** button (plus when switching data sources, i.e. a genuinely new setup).
- **The RF link being down no longer counts as “Heard on RF”.** If the RF link is down and the
  counter still climbs, something else is feeding the same pipeline (a shared device, APRS-IS
  mistaken for RF…), and the number is a lie — and **a lying self-proof is worse than none**:
  users use it to prove “RF is fine” and then search in the wrong direction.

**The real functional bug: serial baud silently reset to 9600**

`TncConfig._copy()` is a **hand-written field-by-field copy**, and it is exactly what the
config-loading path uses (`TncLink.load()` → `_copy()`). It never copied `serialBaud` — so a
serial TNC configured for 38400 was reopened at 9600 after a restart and **received not a
single byte**, whose symptoms are precisely “stations never appear on the map and the iGate
counters stay at 0”, with nothing in the UI to hint that the baud rate had changed.

`toJson` / `fromJson` both carry `serialBaud`, and the tests only covered the JSON round trip,
so it looked long fixed — but that path was never taken. Along with the fix, a regression test
now calls `load()` directly and pins the other RF parameters in the same copy block
(`path`, `initString`): **a missed field is a silent reset, exactly equivalent to never
persisting it at all**.

**Also**: switching the RF source (new device / baud / band) now clears the dedupe window and
the “heard” list, because a stale window makes the **first** packet on the new link look like a
duplicate — another way for the counters to sit at 0 (and the hardest to spot, since not even
“duplicates dropped” moves). The statistics, however, are **not** cleared: comparing before and
after the change is exactly what the user needs them for.

Six new regression tests for the gateway counters (`test/igate_state_test.dart`, covering
`rf-down` not counting, the switch not wiping stats, clearing tables but not numbers when the
source changes, and the seam test that decoder output is never judged malformed), plus two new
string keys ×6 languages.

## [1.6.136] - 2026-09-19

### 🔌 新增「硬件串口」：Android 支持 USB-OTG 串口线，桌面串口可设波特率 / New “hardware serial”: USB-OTG serial on Android, settable baud rate on desktop

Android 侧此前只有蓝牙 SPP —— 插一根 USB-OTG 转串口线（CH340 / CP2102 / FTDI）
或电台自带 USB 口时**完全用不了**，而这类线恰恰最便宜、延迟最低、最不会被系统
限流。桌面串口更早就存在，但**没有波特率设置**（代码注释写的是「由系统决定」），
Windows 上 COM 口还是独占设备、开两个句柄会失败 —— 等于那条路根本没通。

- **Android USB 串口**（新增 `UsbSerialManager.kt`，零新增依赖）：`UsbManager`
  枚举 + 批量传输搬字节，系统弹一次授权即可（无需存储权限）。
  - **芯片适配**：CDC-ACM（标准 SET_LINE_CODING，电台自带 USB 口与 Arduino 类）、
    CH34x（厂商私有初始化 + 分频写寄存器）、CP210x（含旧固件兼容路径）。
    FTDI / PL2303 的私有序列**本版未实现** —— 设备仍可打开收发（很多模块出厂就是
    9600/38400），但改不了它的线速，且会在日志里明确说明，不假装成功。
  - **热插拔**：支持 USB_DEVICE_ATTACHED 广播 + `usb_device_filter.xml` 过滤表，
    插上线时系统能直接列出本应用。
  - **枚举不按 VID 白名单**：USB 转串口线的 VID/PID 组合极多（还有大量白牌），
    按白名单会把能用的线判成「不支持」；这里按**端点形状**判断（有批量 IN+OUT
    即串口设备），展示名里带 VID:PID 供用户认线。
- **桌面串口补上波特率**：Linux `stty -F` / macOS `stty -f` / Windows `mode COMx:`，
  先设参数再开句柄（tty 参数留在设备节点上，两个句柄自然继承）。设不上会如实
  写进链路日志 —— 「没设上却以为设上了」比报错难查得多。
- **蓝牙 / USB 自动选路**（新增 `TncAutoTransport`）：绑定的设备是持久化的，
  用户下次启动直接点「连接」，那一刻没人会问「这是蓝牙还是 USB」—— 选路必须由
  传输层按设备类型完成。同一时刻只保持一条链路（两条同时开会把接收字节流瓜分，
  症状正是「能发不能收」）。
- **线速放在设备页**（`TncConfig.serialBaud`，默认 9600，随配置持久化）：
  USB 串口线与电台数据口必须同速，否则一个字节都收不到。蓝牙设备下这一项
  会明确提示「不生效」（SPP 没有波特率概念），而不是静默忽略。
- **顺手修掉一个真缺陷**：原生早就在发 `txok` / `txfail` 事件，但 **Dart 侧从未
  监听** —— 于是「发射自检」的写出确认从来收不到回应，每次都退化成
  「已入队但未收到写出确认」（看起来像没确认，实际是根本没人听）。现在蓝牙与
  USB 共用同一条事件解析，两条链路都真正拿得到写出确认。
- 界面文案随之更新（扫描按钮 / 空列表 / 权限提示不再只说蓝牙）。新增 16 条
  回归测试（选路、线速传递、切路、断开语义）。

Android previously had only Bluetooth SPP — plugging in a USB-OTG serial cable
(CH340 / CP2102 / FTDI) or a radio's own USB port **did nothing**, even though those
cables are the cheapest, lowest-latency and least-throttled option. Desktop serial
had existed for longer but with **no baud rate setting** (the code comment said “decided
by the system”), and a Windows COM port is exclusive so the second handle fails — in
practice that path was never usable.

- **USB serial on Android** (new `UsbSerialManager.kt`, no new dependencies):
  enumeration via `UsbManager` and byte-pumping with bulk transfers, plus a one-time
  system permission prompt (no storage permission).
  - **Chip support**: CDC-ACM (standard SET_LINE_CODING — radios with a built-in USB
    port and Arduino-class boards), CH34x (vendor init + divisor registers) and CP210x
    (with a legacy-firmware path). FTDI / PL2303 vendor sequences are **not implemented
    in this version** — those devices still open and transfer (many modules ship at
    9600/38400), but the baud rate cannot be changed, and that is stated plainly in the
    log instead of pretending it worked.
  - **Hot plug**: `USB_DEVICE_ATTACHED` plus a `usb_device_filter.xml` table, so the
    system can offer this app when the cable is plugged in.
  - **Enumeration is not a VID allow-list**: USB-serial VID/PID pairs are numerous
    (including many white-label cables), and an allow-list would call a working cable
    “unsupported”. Detection is by **endpoint shape** (bulk IN + OUT means a serial
    device), and the VID:PID is shown in the name so the user can identify the cable.
- **Baud rate for desktop serial**: Linux `stty -F`, macOS `stty -f`, Windows
  `mode COMx:` — parameters are applied before the handles are opened (tty settings
  live on the device node, so both handles inherit them). Failures go into the link
  log verbatim: “thought it was set but it wasn't” is far harder to diagnose than an
  error message.
- **Automatic routing between Bluetooth and USB** (new `TncAutoTransport`): the bound
  device is persisted, so the next launch just taps “connect” — at that moment nobody
  asks “Bluetooth or USB?”, and routing has to happen in the transport layer based on
  the device type. Only one link is kept at a time (two at once split the received byte
  stream, which shows up exactly as “transmits but receives nothing”).
- **The baud rate lives on the device page** (`TncConfig.serialBaud`, default 9600,
  persisted with the config): the USB cable and the radio data port must agree, or not a
  single byte gets through. With a Bluetooth device the field says plainly that it has
  no effect (SPP has no baud rate) instead of silently ignoring it.
- **A real defect fixed along the way**: the native side had been emitting `txok` /
  `txfail` events all along, but **nothing on the Dart side ever listened** — so the TX
  self-test's write acknowledgement never arrived, and every run degraded to “queued but
  no write confirmation” (which looks like “unconfirmed” when in fact nobody was
  listening). Bluetooth and USB now share one event parser, so both links really do get
  their write acknowledgements.
- UI wording follows (scan button / empty list / permission hint no longer say Bluetooth
  only). 16 new regression tests cover routing, baud propagation, switching and
  disconnect semantics.

## [1.6.135] - 2026-09-19

### 📻 修「音频发射对方解不出」：Android 发射期间拉满音量、暂停麦克风、并给出接线与电平提示 / Fixes “on-air audio cannot be decoded by other software”: full media volume, mic paused during TX, plus wiring and level hints

用户报告：**实时发射**（手机接电台 / 对着电脑上的 Direwolf）对方解不出。
先把软件层排除干净 —— 我用一份**独立实现**（非本项目代码）解调「音频」页真实发射
路径产出的音频，按规范（mark=1200Hz、NRZI 1=不变）能解出完整帧、FCS 正确。
**所以波形与协议没问题，问题在「音频怎么送到对方」这一段。** 这一段此前
完全没被照顾：

- **发射期间把媒体音量拉到最大**（结束后原样恢复），并申请瞬时音频焦点。
  手机媒体音量偏低时对端信噪比不够，整帧都解不出；而「别的应用正在放音乐」
  会和 FSK 混在一起 —— 混音等于加噪声，波形直接毁掉。
- **发射期间真正暂停麦克风采集**（半双工）。此前只是「收上来再丢掉」，
  AudioRecord 仍开着：一边录音一边播放时，部分机型会把播放路由到听筒、
  或叠加 AEC/降噪 —— 本机自检全过，电台却解不出，正是这个形状。
- **发射体检进日志**：峰值%、时长、前导 flag 数。削顶（≥99.9%）与电平偏低
  （<15%）都会明确报警 —— 这两种情况自检都「通过」，只有对方解不出，
  是最难查的一类。
- 音频页新增「接线提示」：接电台请走音频线；**手机扬声器在 2200Hz 衰减很大**，
  对着麦克风很难解出。对端是电脑上的 Direwolf 时，先用导出的 WAV 验证一遍 ——
  能解出就说明问题在音频通路，而不是协议。

Reported: **live TX** (phone into a radio, or aiming at Direwolf on a PC) could not be
decoded by the other end. I first ruled the software layer out — an **independent
implementation** (not this project's code) decodes audio captured from the real TX path
with correct FCS and legal addressing, so **the waveform and protocol are fine; the
problem is in how the audio reaches the other end.** That part had no handling at all:

- **Media volume is raised to maximum for the transmission** (restored afterwards) and
transient audio focus is requested. At low media volume the far end's SNR is too poor to
decode a whole frame, and music from another app mixes with the FSK — mixing is just
noise, and it destroys the waveform.
- **Microphone capture is actually paused during TX** (half duplex). Previously samples
were merely dropped after capture, with AudioRecord still running; when recording and
playback run together some devices route playback to the earpiece or stack AEC/noise
suppression on it — the app's self-test passes while the radio cannot decode.
- **TX diagnostics in the log**: peak %, duration, preamble flag count. Clipping (≥99.9%)
and low level (<15%) are called out explicitly — both pass the self-test and only fail at
 the far end, which is the hardest class of problem to find.
- The audio page now shows **wiring hints**: use an audio cable into the radio;
**a phone speaker rolls off badly at 2200 Hz**, so decoding it over the air from the
speaker is very hard. When the far end is Direwolf on a PC, first verify with an exported
WAV — if that decodes, the problem is the audio path, not the protocol.

### 💾 修「导出路径」：不再要求手打路径，导出前自解一遍 / Fixes the export path: no more typing paths, and the file is decoded before it is written

- **Android 导出改走系统「保存到下载目录」**（MediaStore，免存储权限）：
  落到 `下载/APRSlocusAudio`，弹窗直接给出**真实路径**并可一键复制 ——
  拷到电脑就能喂给 Direwolf。此前要用户手打路径，而 Android 应用**本来
  就写不了任意目录**，私有目录用户又看不见 —— 这个入口在语义上就是坏的。
- **导入改用系统文件选择器**（不再手打路径）；桌面端保留路径输入框
  （桌面用户本来就习惯填路径）。
- **导出前在内存里自己先解一遍**：解不出就直接报错，宁可不写，
  也不给用户一个拿到对端反复试的坏文件。
- **二进制走独立的原生通道**：文本导出按 UTF-8 写，WAV 是二进制 ——
  沿用同一条通道会把文件写坏，而「坏了却显示成功」是最难查的一种。
- 文件名带呼号与时间戳（`APRSlocus_<呼号>_<时间>.wav`）：下载目录会累积
  多个导出，同名只能被系统加 `(1)(2)`，之后谁也分不清哪个是哪个。

- **Android export now goes through the system “save to Downloads”** (MediaStore, no
storage permission needed): files land in `Downloads/APRSlocusAudio`, and the dialog
shows the **real path** with a one-tap copy — move it to a PC and feed it to Direwolf.
Previously the user had to type a path, but an Android app **cannot write arbitrary
directories** and its private directory is invisible — that entry point was broken by
design.
- **Import uses the system file picker** (no more typing paths); desktop keeps the path
field, since desktop users expect to type paths.
- **The WAV is decoded in memory before it is written**: if it does not decode the export
fails outright — better to write nothing than to hand the user a broken file to retry at
the far end.
- **Binary goes through its own native channel**: text export writes UTF-8, while a WAV is
binary — reusing that channel corrupts the file, and “corrupted but reported as success”
is the hardest kind to notice.
- Filenames carry the callsign and a timestamp (`APRSlocus_<call>_<time>.wav`): the
Downloads folder accumulates exports, and identical names only get `(1)(2)` suffixes,
after which nobody can tell which is which.

### 📦 修「数据包控制台」：手动注入在 TNC / 音频下点了没反应 / Fixes the packet console: manual inject did nothing under TNC / audio

射频（TNC / 音频）下手动注入一条报文，界面**既没有成功提示也没有失败提示** ——
实为静默失败，三件事叠在一起：

- **发送前先校验格式**：漏了 `>` 或 `:` 直接拦下并提示，不再「显示已发送、
  其实对端什么都没收到」。
- **未连接时如实返回 `not-connected`**，而不是照旧自增发包数 ——
  计数从此只在真的交给链路后才增加。
- **界面给出结果反馈**：成功弹绿条、失败弹红条（5s，够读完），
  且**失败时保留输入**，改一个字符就能重发。
- 输入框下方新增**上下文提示**：当前链路、整包字节数与上限
  （射频按 AX.25 单帧上限、APRS-IS 按 512 字节整行）、当前路径，
  含 `TCPIP*` 时提醒「射频上会被自动剔除」。

Under RF (TNC / audio), injecting a packet produced **neither a success nor a failure
message** — a silent failure, caused by three things stacking up:

- **Format is validated before sending**: a missing `>` or `:` is rejected with a message
instead of “shown as sent” while the far end receives nothing.
- **`not-connected` is returned honestly** instead of incrementing the TX counter anyway —
the counter now only advances once the packet is actually handed to a link.
- **The UI reports the result**: a green bar on success, a red one on failure (5 s, long
enough to read), and **the input is kept on failure** so one character can be fixed and
resent.
- A **context line** under the input shows the current link, the packet byte count and
limit (AX.25 single-frame limit on RF, the 512-byte APRS-IS line limit), the current path,
and a warning when `TCPIP*` is present.

## [1.6.134] - 2026-09-19

### 🔧 修 v1.6.133 把 4×2 弄没了：`minResizeHeight` 不能大于 `minHeight`

装了 v1.6.133 之后 4×2 落不下来、或被强行撑大。根因是我在 widget_info 里写了一组
**自相矛盾**的尺寸：

| | `minHeight`（默认尺寸） | `minResizeHeight`（我写的） |
|---|---|---|
| 短波 | 110dp | **150dp** |
| 系统状态 | 110dp | **125dp** |
| 天气（一直正常） | 110dp | 60dp |

`minResizeHeight` 的语义是「用户**最少**能拖到多小」。把它写成比组件自己的默认高度
还大，等于宣告「默认的 4×2 低于下限」—— 启动器只能拒绝落到 4×2、或强行撑到那个下限。
**约束是 `minResize* ≤ min*`，我把方向搞反了。**

现在两个组件都取 105dp（略低于默认 110dp），4×2 始终可达。宽度下限不变
（短波 200dp / 系统状态 170dp）—— 那是「再窄就先牺牲波段名」的位置。

**顺带修掉判档阈值。** 原来按「≥3 格」判加高布局，而格子数是按 `74 × n − 16` 这个
**标称**公式反推的 —— 实际每格多高随启动器与屏幕差很多，用它判档时 4×2 在部分启动器上
被算成 3 格，直接套上了 232dp 的加高布局而溢出（表现同样是「4×2 坏了」）。
现在改成**直接比 dp**：≥240dp 才换加高档。理由很直白 —— 加高布局放不放得下本来就是
个 dp 事实（内容 232dp / 215dp），而 3 格标称只有 206dp，它本来就装不下。

---

**Fixes the 4×2 regression from v1.6.133: `minResizeHeight` must not exceed `minHeight`.**

After v1.6.133 the 4×2 size could no longer be placed, or was forced larger. The cause was a
**self-contradictory** set of size declarations in the widget infos:

| | `minHeight` (default size) | `minResizeHeight` (what I wrote) |
|---|---|---|
| HF | 110dp | **150dp** |
| System status | 110dp | **125dp** |
| Weather (never broken) | 110dp | 60dp |

`minResizeHeight` means "the smallest size the user may drag to". Declaring it *larger* than the
widget's own default height announces that the default 4×2 sits below the floor — so the launcher
either refuses to place it at 4×2 or forces it up to that floor. The constraint is
**`minResize* ≤ min*`**, and I had it backwards.

Both widgets now use 105dp (just under the 110dp default), so 4×2 is always reachable. The width
floors are unchanged (200dp / 170dp) — the point where a narrower widget starts sacrificing the
band name.

**The tier threshold is fixed as well.** It used to switch to the tall layout at "3 cells or more",
where cells come from the **nominal** `74 × n − 16` formula. Real cell heights vary widely with
launcher and screen, so on some launchers a 4×2 was computed as 3 cells and received the 232dp tall
layout, which overflowed — and that reads as "4×2 is broken" too. It now compares **dp directly**:
the tall layout only applies at 240dp or more. The reasoning is plain — whether the tall layout fits
is a dp fact (its content is 232dp / 215dp), and a nominal 3 cells is only 206dp, so it never fit
in the first place.

## [1.6.133] - 2026-09-19

### ↔️ 短波与系统状态组件支持缩放了；拉高自动换「加高档」

三个桌面组件里，只有**天气**原来能拖拽缩放，**短波**与**系统状态**是
`resizeMode="none"`（固定尺寸）。这一版把它们也打开，并各多做一个
**「加高档」布局**。

**为什么是「分档」而不是真的按比例缩放**

RemoteViews 没有百分比布局，能按比例设高的 `setViewLayoutHeight` 又要 API 31+
（本项目 minSdk=24）—— 所以只能像天气组件那样分档。这不是偷懒，是平台限制。

**横向：本来就能自适应**

两条进度条用的是 `weight`（等分），所以拖宽时它们自己就跟着变宽，无需第二套
代码。真正要防的是「拖太窄」：波段名 56dp + 两段 + 档位块 48dp 一旦挤不下，
最先被牺牲的就是波段名 —— 所以最小宽度卡在内容放得下的地方：
短波 200dp、系统状态 170dp。

**纵向：高度够时换「加高档」**（判档见 v1.6.134 的修正）

| | 标准档（4×2） | 加高档（4×3+） |
|---|---|---|
| 短波 | 157dp，条高 18dp，提示 1 行 | 232dp，条高 24dp、字号上一档、提示 **2 行** |
| 系统状态 | 138dp | 215dp，字号上一档、状态点变大、各区块拉开 |

两档的差别不是「把所有间距乘个倍数」（那样只会显得松散）：
- **短波**把多出来的高度都用在**信息量**上 —— 条变粗、提示多一行；
- **系统状态**没有「可以多给的内容」（它四段各自独立，硬塞新内容会变成另一张表），
  所以把高度用在**可读性**上。

**最小尺寸**

> ⚠ 这里原来写的是「卡在内容放得下的下限」（短波 150dp / 系统 125dp）——
> **那是错的，而且直接把 4×2 弄没了**：`minResizeHeight`（用户最少能拖到多小）
> 被写成比组件自己的默认高度（`minHeight` 110dp）还大，等于宣告「默认的 4×2
> 低于下限」，启动器于是拒绝落位、或强行撑大。**已在 v1.6.134 修正**，见该条。

**实现上只改了一处**

两档布局**共用同一套 id**（只有 dp 值不同）—— 所以 Provider 只换一个 layout
资源，ResId 表两档通用。少一张表就少一处「改了一档忘了改另一档」。

顺带把「波段名放得下」的回归测试扩到**两档都查**：加高档字号 10.5sp、列宽 68dp，
只查标准档是不够的 —— 而它的表现同样是「波段名被截掉」。

---

**The HF and system-status widgets can now be resized, with a taller layout when you drag them bigger.**

Of the three widgets only **weather** could be dragged to a different size; **HF** and **system status**
were `resizeMode="none"` (fixed). This release opens them up and adds a **tall layout** to each.

**Why tiers rather than true proportional scaling**

RemoteViews has no percentage layout, and `setViewLayoutHeight` (which could scale a height
proportionally) requires API 31+ — this project's minSdk is 24. So tiers are the only option, exactly as
the weather widget already does it.

**Horizontal: it already adapts**

The two progress bars use `weight`, so they widen on their own when the widget does. What actually
needs guarding is dragging it *too narrow*: band name 56dp + two segments + a 48dp level block —
when that stops fitting, the band name is the first thing sacrificed. The minimum widths are therefore
pinned to what the content needs: 200dp (HF) and 170dp (system status).

**Vertical: switches to the tall layout when there is enough height** (threshold fixed in v1.6.134)

| | standard (4×2) | tall (4×3+) |
|---|---|---|
| HF | 157dp, 18dp bars, one tip line | 232dp, 24dp bars, type up a step, **two** tip lines |
| System status | 138dp | 215dp, type up a step, larger status dots, sections spread out |

The difference is not "multiply every gap by some factor" (that just looks loose): HF spends the extra
height on **information** (thicker bars, a second tip line), while system status has no extra content to
show — its four sections are already distinct, and forcing more in would make it a different widget —
so it spends the height on **legibility**.

**Minimum size**

> ⚠ This originally read "pinned to what the content needs" (150dp for HF, 125dp for system
> status) — **that was wrong, and it removed the 4×2 size entirely**: `minResizeHeight` (the
> smallest the user may drag to) was declared *larger* than the widget's own default height
> (`minHeight`, 110dp), announcing that the default 4×2 sits below the floor, so the launcher
> refused to place it there or forced it larger. **Fixed in v1.6.134** — see that entry.

**Only one thing changed in the implementation**

The two layouts **share the same set of ids** (only the dp values differ), so the provider just swaps one
layout resource and the ResId table serves both tiers. One less table means one less "updated one tier,
forgot the other".

The regression test for "band names fit" now checks **both tiers**: the tall one uses 10.5sp type and a
68dp column, and checking only the standard tier is not enough — it fails the same way (a truncated
band name).

## [1.6.132] - 2026-09-18

### 📊 短波组件：**亮的是白天、暗的是晚上**；图标进条、条加高

改三件事，都来自一个反馈：「亮暗反了，而且条看着太瘦」。

**① 亮度改回表达「时段」，不再表达「现在」**

上一版是「当前时段实色、另一段淡底」—— 于是**夜里那一段反而最亮**，
而白天段是淡的。这确实反直觉：人对亮暗的第一反应是「日/夜」，不是「现在」。

现在：**白天段恒亮（满色）、夜晚段恒暗（压暗）**。「现在」改由段内顶部
的小白点表出（每行两个点，只亮当前那一个）。

把「白点」与「明暗」拆开还有一个实际好处：以前的 drawable 要同时编码
「档位 × 昼夜 × 是否当前」（4×2×2 = 16 张/主题），现在只编码「档位 × 昼夜」
（4×2 = 8 张），白点交给一个独立 ImageView 控可见性。

**② 太阳 / 月亮搬进条里**

原来两个图标贴在条外侧，白占宽度、还要在运行时染色（`setColorFilter`）。
搬进条内之后：宽度让给了条本身，而底色是满色或压暗色，**白图在两者上都够清楚，
于是不再需要染色** —— 少两个颜色资源、少两处只在运行期才爆的 `setInt`。

**③ 条高 13 → 18dp**

原来四行加起来只有 52dp，整块显得空。提到 18dp（四行 72dp），
再把几处 4/3dp 的间隔各收 1dp —— 总高 157dp，仍在 4×2 的内容预算内。

**顺带**

- 右端的「当前档位」块与 6m 格改用**压暗底 + 白字**。它们在语义上是**读值**
  而不是「时段」，所以不跟昼夜明暗走；而亮底上的白字对比度不够
  （fair 的橙 #D97706 只有约 2.9:1），压暗底 + 白字对四个档位都稳。
- 生成器新增一条**语义自检**：按 BT.601 算亮度，**白天段必须比夜晚段亮 24 以上**。
  写反了会直接报错，而不是等装到真机才发现又反了（已反向验证过会报红）。
- 删除已死的 `aw_seg_*` / `aw_segnow_*` / `aw_sun` / `aw_moon`。

---

**HF widget: bright means day, dark means night; icons moved inside the bars; bars are taller.**

Three changes, all from one piece of feedback: "the bright/dark is backwards, and the bars look too thin."

**① Brightness now encodes the *time slot*, not *now***

The previous version made the *current* slot solid and the other one pale — which left the **night
segment as the brightest thing on the card** while the day segment was washed out. That is backwards:
peoples' first reading of light vs dark is day vs night, not "now".

Now the **day segment is always bright (full colour) and the night segment always dark (dimmed)**.
"Now" moved to a small white pip at the top of whichever segment applies (two pips per row, only one lit).

Separating the pip from the shading also pays off concretely: the drawables used to encode
*level × slot × is-now* (4×2×2 = 16 per theme) and now encode only *level × slot* (4×2 = 8), with the pip
handled by a separate ImageView whose visibility the widget controls.

**② Sun and moon moved inside the bars**

They used to sit outside, taking width and needing a runtime tint (`setColorFilter`). Inside the bar they
no longer consume outside width, and because the fill is either full colour or dimmed, **white glyphs are
legible on both — so the tint is gone**, along with two colour resources and two runtime-only `setInt` calls.

**③ Bars grew from 13dp to 18dp**

Four rows used to total only 52dp, which left the card looking empty. At 18dp they total 72dp, with a few
4/3dp gaps trimmed by 1dp each — 157dp overall, still inside the 4×2 content budget.

**Also**

- The right-hand "current level" block and the 6m cell now use a **dimmed fill with white text**. They are
  readings rather than time slots, so they deliberately do not follow the day/night shading; and white on a
  bright fill does not have enough contrast (fair's orange #D97706 is about 2.9:1), whereas a dimmed fill is
  safe across all four levels.
- The generator gained a **semantic check**: luminance (BT.601) of the day segment must exceed the night one
  by at least 24. Getting it backwards now fails the build instead of shipping and being noticed on the
  device (verified by deliberately inverting it — it does fail).
- Dead `aw_seg_*` / `aw_segnow_*` / `aw_sun` / `aw_moon` removed.

## [1.6.131] - 2026-09-18

### 🧩 三块桌面组件都不再「下面空空的」；天气主区不再挤

三块组件各自补上一行真正有用的信息，顺带把天气主区「上挤下空」的成因修掉。

**① 短波组件：底部加「通联提示」**

读完「哪个波段好」之后的下一步是「那我该干什么」，所以表下加一行提示：
圆点 + 级别图标 + 级别 + 一句话。文案**复用 `hfTips()`**（与 App 内面板的
「业余无线电建议」同一个来源）—— 组件上一眼看到的那句话，点进 App 也找得到；
两处各写一份文案，迟早会出现「组件说 A、面板说 B」。

取**排序后的第一条**（`hfTips` 内部已按「安全警示 > 注意 > 通联机会 > 操作提示」
排好）：4×2 只放得下一行，而再挤就要从波段表里拿地方，而波段表是这个组件的主语。

颜色用**基准色**而不是给天气组件用的提亮色 —— 提亮 35% 是「压在彩色渐变上」的
补偿，本组件是白底，提亮色会淡到看不清。此刻没有值得说的时候**整行收起**。

**② 天气组件：修「上部分挤、下部分空」**

根因是天气主区与 3 格指标**并排**：主区只拿到约一半宽，而 `hero()` 内部本来就是
按「占满整行」设计的（温度 + 弹性空隙 + 靠右的天气现象/高低温）—— 被压到一半宽
之后，现象与高低温紧贴在温度右边，右半边又竖着三格指标，整块看上去就是「上面挤」。

改成**主区独占一行、指标单独一行**后：温度与现象分列两端，指标三格摊平到
整行宽度，下半部分也不再空。代价是多花约 17.5dp，从几处 6dp 间隔里收回，
实测总高 148dp（预算 160dp）。

**③ 系统状态组件：底部加「最近收到」**

原来底部只有「收 N / 发 N / 信标 / 台站」这排计数，下面空一截。补的一行是
「最近收到 <呼号> …… 多久前」。

为什么是这一行而不是再堆一个计数：**它比「收 N」更直接地回答「还在收吗」**——
计数只说明「一共收过多少」，链路卡住时计数是不动的，用户从计数上看不出异常；
而「最近收到谁、多久前」说明此刻还在不在收。没有台站时**整行收起**，
不留一个「最近收到 · 」的空壳（空壳会让人以为组件坏了）。

「多久前」复用仓库既有的 `secondsAgo / minutesAgo / hoursAgo / daysAgo`，
**与 `packets_page.dart` 同一套分档** —— 同一个时间在两个界面上说法不同
（「45分前」与「0小时前」并存）是最容易被截图吐槽的。

**共同项**

- 「现在」时段仍由原生按本机时钟判断（阈值随快照下发），不受组件 30 分钟
  自刷新周期的限制；
- 圆点与级别图标都是 ImageView + `setColorFilter` 染色 —— 该方法**只存在于
  ImageView**（v1.6.114 的线上事故就是把 TextView 当圆点用）；
- 三块组件的内容高实测：天气 148dp、短波 153dp、系统状态 129dp，均在 160dp 预算内。

---

**All three desktop widgets now put something useful in the space they were wasting, and the weather widget's cramped top half is fixed.**

**① HF widget: a propagation tip under the band table**

After "which band is good", the next question is "so what do I do" — hence one line with a dot,
a level icon, the level, and a sentence. The text **reuses `hfTips()`**, the same source as the
in-app panel's "amateur radio advice", so the line you see on the widget is the same one you can
find inside the app. Two copies of that copy would eventually drift into "the widget says A, the
panel says B". The **first tip after sorting** is used (`hfTips` already orders them
safety warning > caution > opportunity > operating note): a 4×2 fits one line, and squeezing in more
would take space from the band table, which is this widget's subject.

Colours use the **base** values rather than the lightened ones used by the weather widget — that
+35% lightening compensates for sitting on a coloured gradient, and on this widget's white ground it
would be too pale to read. When there is nothing worth saying, the **row is hidden entirely**.

**② Weather widget: the cramped top half**

The cause was that the hero area and the three metrics sat **side by side**: the hero got only about
half the width, while `hero()` is internally designed to span the whole row (temperature, a flexible
spacer, then condition/high-low right-aligned). Squeezed into half a row, the condition and high/low
hugged the temperature while three stacked metrics occupied the right half — which reads as a
cramped top. Splitting them into **a hero row and a metrics row** puts the condition at the opposite
end of the temperature and spreads the metrics across the full width, so the bottom half is no longer
empty either. It costs about 17.5dp, clawed back from several 6dp gaps; the real content measures
148dp against a 160dp budget.

**③ System status widget: a "last heard" row**

Previously the bottom held only the counters (Rx / Tx / beacon / stations), leaving a stretch of
empty space. The added row reads "last heard <callsign> … <how long ago>".

Why this and not another counter: **it answers "am I still receiving?" far more directly than
"Rx N"**. A counter only says how many have arrived in total, and when a link stalls the counter
simply stops moving — you cannot tell from it. "Who was heard most recently, and how long ago"
does tell you. With no stations yet the **row hides entirely** rather than showing an empty
"last heard ·" shell, which would look like a broken widget.

The relative time reuses the existing `secondsAgo / minutesAgo / hoursAgo / daysAgo`, **the same
buckets as `packets_page.dart`** — the same interval described differently on two screens ("45 min
ago" next to "0 h ago") is the kind of thing that gets screenshotted.

**In common**

- The current day/night slot is still resolved natively from the device clock (thresholds downlinked
  in the snapshot), so it is not limited by the widget's 30-minute self-refresh.
- The dots and level icons are ImageViews tinted with `setColorFilter`, which **only exists on
  ImageView** (the v1.6.114 outage was a TextView used as a dot).
- Measured content heights: weather 148dp, HF 153dp, system status 129dp — all within the 160dp budget.

## [1.6.130] - 2026-09-18

### 📊 短波组件再重做：每个波段一条「日 → 夜」进度条，一眼看出**现在**该用哪段

上一版（条件色带）虽然解决了同形状药丸堆叠的问题，但还剩两件要用户自己做的事：
**① 波段名被挤掉** —— 列宽 46dp 放不下 9sp 加粗的 `12m/10m`（实测 42.0dp），平时
刚好、系统字体一放大（Android 上限 1.3 倍 → 需 55.3dp）就被截成 `12m/1…`；
而「这是哪个波段」是整块的**前置信息**，它没了其余都白搭。
**② 还得心算「现在该看日间那列还是夜间那列」** —— 而「现在」正是这个组件要回答的问题。

**新结构：每波段一条两段条，左 = 日间、右 = 夜间（顺序即时间顺序）**

`[波段名 56dp][☀][日间段][夜间段][☾][当前档位]`

- **当前时段那一段是实色 + 顶部一颗小白点**，另一段是淡底 —— 三重提示（色调 + 白点
  + 右端档位）都落在「现在」上，不靠用户读字；
- 两端用**太阳 / 月亮图标**标注时段语义（图标用 `setColorFilter` 染色 —— 那是
  ImageView 才有的方法，v1.6.114 的事故就是把 TextView 当圆点用）；
- 右端档位块给的是**当前时段**的档位（好 / 一般 / 差），不再需要横向对照两列；
- 顶栏标题右侧直接写「**现在 日间 / 现在 夜间**」。

**「当前时段」由原生按本机时钟判断**（阈值随快照下发：`dayFrom` / `dayTo`）

组件每 30 分钟自刷新时只重绘已存的快照。若把「现在算日间还是夜间」在 Dart 侧**算死**，
用户一整天不开 App 就会出现「19:00 之后组件还指着日间」。所以规则只在 Dart 定义一处
（`hfIsDaytime()` + `kHfDayFromHour/ToHour`），Kotlin 只用不猜。

这次顺带把它收成了**唯一判据**：此前 `07:00–19:00` 这个表达式在文件里抄了**两遍**
（`bestBandAt` 与建议生成各一份），多一个调用方就多一处漂移的地方 —— 而漂移的表现是
「面板说 20m 好、组件游标却指在日间」，最难解释的那种不一致。

**回归护栏**

- `波段名放得下，且留出系统字体放大（1.3 倍）的余量` —— 这条盯的正是上面那个 bug。
  预览工具画文字**不裁切**，所以那版预览看不出来，只能靠断言；
- `level 名落在 Kotlin 认识的集合里`：契约是**等级名**而不是色值，认不出会回退灰底；
- 跨语言契约测试新增 `nowPrefix` / `dayFrom` / `dayTo` —— 少了任一个，组件会渲染成
  「 夜间」（前缀空）或永远算作日间；
- 真布局内容高度 **135.00dp**，比上一版（158.67dp）还矮 23.67dp，不会溢出。

**顺带**：新增 `hfNow` 文案（6 种语言）；`aw_track_*` 等上一版的条件色带资源已随本版删除。

---

**The HF widget was rebuilt again: one 「day → night」 bar per band, so you can see at a glance which half applies *now*.**

The previous version (condition tracks) fixed the eight-identical-pills problem but left two things to the user:
**① band names were truncated** — the 46dp column could not hold `12m/10m` at 9sp bold (measured 42.0dp);
that fits at the default font size, but Android allows up to 1.3× scaling (→ 55.3dp needed), which clipped it
to `12m/1…`. "Which band is this" is the widget's *premise*, so losing it makes the rest useless.
**② you still had to work out whether to read the day or the night column** — and "now" is precisely the
question this widget exists to answer.

**New structure: one two-segment bar per band, left = day, right = night (the order is chronological)**

`[band name 56dp][☀][day segment][night segment][☾][current quality]`

- **The segment for the current part of the day is solid with a small white pip at its top**, the other is a
  pale fill — three cues (tint, pip, and the right-hand block) all point at "now", none of which requires
  reading text.
- **Sun / moon icons** at the two ends carry the time-of-day semantics (tinted via `setColorFilter`, which
  only exists on ImageView — the v1.6.114 outage was a TextView used as a dot).
- The right-hand block shows the quality of the **current** slot only, so there is no more scanning two
  columns against each other.
- The header states 「现在 日间 / 现在 夜间」 ("now: day/night") right next to the title.

**The current slot is resolved natively from the device clock** (thresholds downlinked in the snapshot as
`dayFrom` / `dayTo`). The widget redraws the stored snapshot every 30 minutes, so if Dart decided "day or
night" up front, a user who never opens the app would see the widget still pointing at daytime after 19:00.
The rule is therefore defined in exactly one place in Dart (`hfIsDaytime()` with
`kHfDayFromHour`/`kHfDayToHour`) and Kotlin only consumes it.

This change also collapses it into the **single predicate** it should always have been: the `07:00–19:00`
expression had been duplicated (once in `bestBandAt`, once in tip generation), and every extra caller is
another place to drift — drift that shows up as "the panel says 20m is good while the widget's pip points at
daytime", the least explicable kind of inconsistency.

**Regression guards**

- `band names fit, with headroom for 1.3× system font scaling` — this targets exactly the bug above. The
  preview tool does not clip text when drawing, so that version's preview could not reveal it; an assertion
  can.
- `level names fall inside the set Kotlin knows`: the contract is the *level name*, not a colour value, and
  an unknown level falls back to grey.
- The cross-language contract test now also covers `nowPrefix` / `dayFrom` / `dayTo` — missing any one of them
  makes the widget render " night" (empty prefix) or treat every hour as daytime.
- The real layout measures **135.00dp** tall, 23.67dp *shorter* than the previous version (158.67dp), so there
  is no overflow.

**Also**: new `hfNow` string in six languages; the previous version's `aw_track_*` resources are removed.

## [1.6.129] - 2026-09-18

### 🎛️ 短波桌面组件重做：从「八个药丸」改为「条件色带」

短波组件的逐波段表重新设计。上一版（淡色 tonal chip）的问题集中在一处：**8 个同形状、
同大小的淡色药丸**——而「一般」一行内出现 3 次、「差」4 次，重复的图形不承载额外信息，
只堆噪声；加上 4 行完全同构、没有层次，整块看起来像把一张表直接倒上去，
波段名与第一个色块之间还横着约 40dp 空档，横向扫视要跨很远。

**新结构：每行一条「条件色带」**

- 色带**横贯整个日/夜列**（行的宽度就是列宽）——中段空档消失，扫视距离降到最短；
- 颜色集中到色带**左端一道 2.5dp 色标**：四行扫下来是一条竖线，像仪表的指示列，
  而不是 8 个孤立色块；
- 档位文字就在色带内**左端**（紧挨色标），颜色与它说明的对象在同一处，不用跨空档去对；
- 「日间 / 夜间」列头与色带左边缘**同一条竖线**（靠等分列实现，不靠调 margin）。

**6m 段一起收拾**

原来 6m 在「没有开通」时整格隐藏。改成**常驻**：没有开通时显示一个灰色的 `--`，
并在前面补上「6m」这个说明文字。理由有两条：

1. 「6m 没开通」本身就是**常态且有信息量**（开通是例外），隐藏等于把这个信息也藏了；
2. 一个时有时无的格子在组件里会造成**宽度跳变**，反而更显眼。

格子同时从 44dp 放宽到 46dp —— 原来容不下最长的档位词（印尼语的 `Tertutup` 约 38dp），
会被省略号截掉。

**实现：色带是一张 layer-list，每格仍只是一个 TextView**

色带 = 淡色圆角底（14%）+ 左端实色竖标，两层合成一张 `layer-list` drawable
（`aw_track_{good,fair,poor,closed}`）。这样每格仍然只是**一个 TextView**，
靠 `setBackgroundResource` 换色带、`setTextColor` 换字色 —— 两个方法在
`View`/`TextView` 上都确实存在。

若改成「淡底容器 + 一个 2.5dp 的子 View」，就要多一个控件、多一个 id、多一行
`setBackgroundResource`，而 RemoteViews 不允许原生 `<View>`（色标只能用
TextView/ImageView 冒充）——每个都是**只在运行期才爆**的地方。

夜间档的淡底从 14% 提到 22%：深底上 14% 几乎看不见。这一条现在是**生成时自检**：
夜间不透明度必须大于白天，写反了会直接报错，而不是等你到夜间模式才发现色带隐形。

**顺带修掉一个只在夜间第一帧出现的问题**

`drawable-night/aw_bg_white.xml` 此前**不存在**（只有浅色版）。组件在夜间模式的
第一帧（`initialLayout`）会退落到默认主题底色，约 200ms 后才被推送的渐变盖住。
影响很小，但既已发现就补上，免得以后有人把它当「night 目录里都有一份」的前提去用。

**预览工具：这一档的高度数字此前并不对应真机**

短波组件按真布局逐项累加是 **162dp**，而预览工具一路报的是 **126.3dp** —— 它按自己
理想的尺寸算，既没算顶/底内边距，也把色块高度取成了 14dp（真布局是 13+3+3=19dp）。
也就是说这一档的「余 3.7dp」是个**看上去很安全、其实无从对应**的数字。

现在改为按真布局的几何累加，并把判据换成**相对基线**：内容不得高于已发布版本
（162.00dp）。因为 4×2 表类组件实际能拿到多少高度取决于启动器，拿固定值当阈值只会
产生误报，而误报会让人干脆放宽规则。新布局实测 **158.67dp**，比线上版本还矮 3.33dp。

---

**The HF desktop widget was rebuilt: eight pills became condition tracks.**

The previous version (pale tonal chips) had one dominant problem: **eight pills of identical
shape and size** — with 「一般」 appearing three times and 「差」 four times, the repeated shapes
carried no extra information, only noise. Combined with four identical rows and no hierarchy,
the whole thing read as a table dumped onto the widget, and there was a ~40dp gap between a band
name and its first chip, so scanning meant travelling a long way sideways.

**New structure: one condition track per row**

- The track spans **the full day/night column** (row width = column width), so the mid-row gap is
  gone and the scan distance is minimal.
- Colour is concentrated into a **2.5dp bar at the track's left edge**: across four rows that reads
  as a single vertical indicator line rather than eight isolated blocks.
- The condition text sits at the **left inside the track**, right next to the bar, so the colour and
  the thing it describes are in the same place.
- The day/night column headers share **the same x** as the track's left edge (via equal-weight
  columns, not by tuning margins).

**The 6m cell was reworked too**

It used to hide entirely when 6m was closed. It is now **always present**, showing a grey `--` when
closed, with a 「6m」 label in front. Two reasons: "6m is closed" is itself the common case *and*
informative (being open is the exception), so hiding it hides information; and a cell that comes and
goes makes the row width jump, which draws more attention, not less. The cell also grew from 44dp to
46dp — 44dp could not hold the longest condition word (Indonesian `Tertutup`, ~38dp) and truncated it.

**Implementation: the track is one layer-list; each cell is still a single TextView**

A track is a pale 14% rounded fill plus a solid bar at the left edge, combined into one
`layer-list` drawable (`aw_track_{good,fair,poor,closed}`). Each cell therefore remains **one
TextView**, recoloured with `setBackgroundResource` and `setTextColor` — both of which really do
exist on `View`/`TextView`. The alternative (a pale container plus a 2.5dp child View) would need
another control, another id and another call, and RemoteViews forbids a native `<View>` (the bar
could only be a TextView/ImageView stand-in) — each of those is a **runtime-only** failure mode.

The night variant's fill goes from 14% to 22%, since 14% is nearly invisible on the dark surface.
That is now a **generation-time check**: night opacity must exceed the day value, so getting it
backwards fails the build instead of only showing up when the user switches to dark mode.

**A bug that only appeared in night mode's first frame**

`drawable-night/aw_bg_white.xml` did not exist (only the light version did). In night mode the
widget's first frame (`initialLayout`) fell back to the default theme colour for ~200ms until the
pushed gradient replaced it. The impact is small, but since it was found it is fixed, rather than
leaving a "the night folder has a copy of everything" assumption for someone else to trip over.

**The preview tool's height figure for this size never matched the device**

Accumulating the real layout gives **162dp** for the HF widget, while the preview tool kept
reporting **126.3dp** — it summed its own ideal sizes, ignoring the top/bottom padding and taking
the chip height as 14dp (the real layout is 13+3+3=19dp). So this size's "3.7dp to spare" was a
number that **looked safe but corresponded to nothing**. The tool now accumulates the real layout's
geometry and judges against a **relative baseline** instead: the content may not exceed the
previously released version (162.00dp). How much height a 4×2 table widget actually receives
depends on the launcher, so a fixed threshold only produces false alarms — and false alarms are
what make people stop trusting the check. The new layout measures **158.67dp**, i.e. 3.33dp shorter
than the released one.

## [1.6.128] - 2026-09-18

### 🗺️ 离线地图：按区域下载瓦片，断网也能看

新增「离线地图」：**所见即所得地框选一片区域 → 一次把该区域的瓦片下到本机 → 之后断网、无信号也能看这片地图**。入口在「设置 → 显示 → 离线地图」（数据设置页也有入口）。

**下载**

- **下载范围 = 当前视图**：不画可拖拽的矩形框，而是把屏幕上看得见的那一屏当作下载范围（带边框提示）。
  这样就没有「框选坐标系」与「下载坐标系」两套真值，不会出现「框选范围和实际下到的范围差半屏」这种最难解释的错。
- 可调图源与层级范围（0–19 级），实时显示**张数与估算体积**；
- 单区域上限 **20 万张瓦片**（约 3 GB）。超限直接拒绝并提示缩小范围 —— 这不是防呆：
  再大一次要跑几小时，中途失败的概率比成功高；
- **断点续传**：已存在的瓦片直接跳过，任何时刻中断（含被系统杀掉）都能接着下；
- 并发 6 张、限速 20 张/秒；命中 429/503 时按失败次数**退避**（上限 30 秒）。
  限速是必需的：被限流之后的重试会让请求速率更高，这是个正反馈，必须从源头掐住；
- 暂停 / 取消在**每张瓦片之间**生效，点下去立刻停，不用等几百张；
- 同时只跑一个区域。瓦片下载的瓶颈是共享的图源与带宽，并行下多个区域只会每个都变慢，
  还会让「暂停」的语义变得含糊。

**离线显示的四级降级**

在线瓦片与离线瓦片走**同一份**图源定义与 URL 构造函数（`lib/map_math.dart`）。两处各写一份迟早会
漂移成「下载得到的和显示要的不是同一张图」——这是「下好了却离线看不到」最常见的成因。渲染时按
以下顺序取图：

1. **缓存**（下过离线区域，或之前浏览过）→ 断网也能看；
2. **在线**（顺带写缓存）；
3. **祖先瓦片放大**：只下到 z16、现场缩到 z17 时，用最近的祖先瓦片**按象限裁切**放大顶替。
  裁切是必须的：整张祖先图直接铺进本格会看到**邻居**的地图，位置全错，比空白更糟；
4. **其它同坐标系图源的缓存** → 再不行就透出内置自绘底图，地图仍可看可点。

在线降级候选（当前图源 → Carto → OSM）**只接受同坐标系的图源**：拿 WGS-84 的图去填 GCJ-02 的瓦片
会整整偏出 500 米，比留白更容易把人带错路。

**几个不写就会出事的地方**

- **缓存键含图源**。同一组 z/x/y 在不同图源下是不同内容的图；共用一份缓存会让「切换图源」静默显示
  上一个图源的瓦片；
- **命中也要认字节**：只接受已知图片魔数（PNG/JPEG/GIF/WebP/BMP），挡掉 status 200 的 HTML/JSON
  错误页；小于 300 B 的响应按「占位图」判失败不入库 —— 有的图源对不存在的瓦片返回一张很小的
  全透明 PNG，存下来会让这块区域**在线时也一直空白**，比不缓存更坏；
- **国内图源是 GCJ-02 瓦片**：下载范围必须先把 WGS-84 转成 GCJ-02 再算瓦片编号，否则整片偏移 500 米以上；
- **元数据与瓦片分家**：区域记录（KB 级）存偏好设置，瓦片（几十 MB 的二进制）只存文件系统。
  瓦片塞进偏好设置一开始能用，攒到几百 MB 时会以「读设置越来越慢」的形式表现出来，最后写不进去直接丢新记录；
- **进度落盘要节流**（2 秒 / 3 秒一次）。一张瓦片写一次等于在一次下载里做几万次磁盘写 + JSON 编码；
- 写盘走**临时文件 + 改名**，下载途中断电不会留下半张能被解码一半的坏图；
- 删除某个区域时**逐张删**它范围内的瓦片，不按「图源/层级」整目录删 —— 后者会顺手删掉邻居区域
  已下载的瓦片，属于「删一个区域、坏另一个区域」的隐形破坏。

**开关**

- **浏览时缓存瓦片**（默认开）：关掉后浏览完全不落盘；
- **仅离线模式**（默认关）：只用已缓存/已下载的瓦片，一个网络请求都不发（野外省流量），界面上会明确提示。
- 占用统计与「清空缓存」；区域可「删除记录但保留瓦片」或「连瓦片一起删」。
- **Web 版不提供离线下载**：浏览器没有稳定的应用可写目录，整条链路安全降级为不可用（入口隐藏、
  读取一律未命中回落到在线瓦片），而不是抛错让地图整块白屏。
- 区域记录随「设置」分组进备份；瓦片本体不随备份走（几十 MB 级），换机后记录还在，点「继续」即可重新下。

**顺带修复**

6m（六米波）在中文界面里露英文：短波面板的三条通路与桌面组件下发的是图源**原始串**
（`Band Closed` / `Good`…），漏了本地化这一步 —— 而 `Band Closed` 恰是 6m 最常见的取值，
等于长期露英文。现已统一过 `hfQualityLabel`。同时：**三条通路全为「未开通」时不再连列三行同一个词**
（开通是例外、不开通是常态），只在某条开通时才展开细节。

---

**Offline maps: download tiles by region and keep them when the network is gone**

A new "Offline map" screen (Settings → Display → Offline map; there is also an entry in Data settings) lets you
**download the tiles of an area once and keep viewing that map with no network at all**.

**Downloading**

- **The download area *is* the current view**: no draggable rectangle — whatever is visible on screen is what
  gets downloaded (with a border to say so). That removes the second source of truth for coordinates, and with it
  the "the box I drew and the area that was downloaded are half a screen apart" class of bug.
- Choose the tile source and the zoom range (0–19) with a live **tile count and size estimate**.
- A single region is capped at **200,000 tiles** (~3 GB). Over that it is refused with a hint to shrink the area:
  such a run takes hours, and failing partway is likelier than finishing.
- **Resumable**: tiles that already exist are skipped, so an interruption at any point (including the process
  being killed) can be resumed.
- 6 concurrent tiles, 20 tiles/second, with **backoff** on 429/503 (up to 30 s). The rate limit matters: retries
  after throttling only raise the request rate — a positive feedback loop that has to be capped at the source.
- Pause/cancel take effect **between tiles**, so they stop immediately instead of after a few hundred more.
- One region at a time. The bottleneck is the shared tile source and bandwidth, so parallel regions would only
  make each of them slower and blur what "pause" means.

**Four-step fallback when rendering**

Online and offline tiles share **one** tile-source definition and URL builder (`lib/map_math.dart`). Two copies
would eventually drift into "what was downloaded is not what is displayed", the most common cause of
"it downloaded but I still can't see it offline". Tiles are resolved as: **cache** (downloaded region, or seen
before) → **online** (also writing to cache) → **upscaled ancestor tile** → **cache of another source with the
same datum** → the built-in vector basemap.

The ancestor step is what makes "downloaded up to z16" usable while viewing z17: the nearest ancestor is
**cropped by quadrant** and upscaled. Cropping is not optional — pasting the whole ancestor into the cell would
show the *neighbour's* map, which is far worse than blank.

Online fallbacks (current source → Carto → OSM) only accept sources with the **same datum**: filling a GCJ-02
tile with a WGS-84 image shifts it by 500 m, which misleads more than a blank tile does.

**Details that break if done differently**

- The cache key **includes the source** (same z/x/y is a different image per source).
- A cache hit still validates the bytes: only known image magic numbers are accepted (PNG/JPEG/GIF/WebP/BMP),
  which rejects `200 OK` HTML/JSON error pages; responses under 300 B count as placeholder images and are not
  stored — some sources answer missing tiles with a tiny fully transparent PNG, and storing it would keep that
  area **blank even online**, worse than not caching at all.
- Chinese sources serve **GCJ-02** tiles, so the WGS-84 area is converted before tile numbering; otherwise the
  whole region is off by more than 500 m.
- **Metadata and tiles are kept apart**: region records (KB) live in preferences, tiles (tens of MB of binary)
  only on the filesystem. Tiles in preferences appear to work at first, then surface as "settings get slower"
  once a few hundred MB have accumulated, and finally fail to save, silently dropping new records.
- Progress saving is **throttled** (every 2–3 s); one write per tile means tens of thousands of disk writes and
  JSON encodings per download.
- Writes go through a **temp file + rename**, so a power loss mid-download cannot leave a half-decodable image.
- Deleting a region deletes **its own tiles one by one**, never the whole `source/zoom` directory, which would
  silently damage neighbouring regions.

**Switches**

- *Cache tiles while browsing* (on by default); when off, browsing writes nothing to disk.
- *Offline only* (off by default): use cached/downloaded tiles exclusively and send no requests at all
  (saves data in the field), clearly indicated in the UI.
- Usage statistics, "clear cache", and per-region *remove record but keep tiles* / *delete tiles too*.
- **No offline download on Web**: browsers have no stable writable app directory, so the whole chain degrades
  safely (entry hidden, lookups miss and fall back to online) instead of throwing and blanking the map.
- Region records travel with the *settings* backup group; the tiles themselves do not (tens of MB), so after
  switching devices the records are still there and "Resume" re-downloads them.

**Also fixed**

6 m band text leaked English into non-English UIs: the HF panel's three paths and the desktop widget shipped the
**raw** source strings (`Band Closed`, `Good`, …) without localisation — and `Band Closed` is by far the most
common 6 m value, so it leaked permanently. They now go through `hfQualityLabel`. In addition, when all three
paths are closed they are no longer listed as three rows of the same word (closed is the norm, open the
exception); the details expand only when something is open.

## [1.6.127] - 2026-09-18

### 🎛️ 更高自定义：更多令牌、界面松紧与字体、分页签强调色、背景对齐缩放

上一版把「颜色 / 图标 / 文字 / 背景图」都开放了，但界面里还有一批**写死**的东西：
次级面板底色、较重的描边、弹窗遮罩、8 张设置入口卡片各自的渐变、卡片表面
不透明度、每张卡片的留白 —— 改完主色后仍会看到「有些地方还是原来的样子」。
这一版把这些也交出来，并给皮肤补上身份信息。

**① 新增 5 个颜色令牌（共 17 个）**

`surfaceAlt`（次级面板底色）、`dividerStrong`（较重描边）、`scrim`（遮罩）、
`accentFrom` / `accentTo`（强调渐变）。

**② 8 张设置入口卡片的渐变不再写死**

原先每张卡片自带一组渐变（8 组互不相同）。现在皮肤可以打开「统一入口卡片配色」，
把它们换成同一套 from→to；**默认关闭**，所以不装皮肤的界面与旧版逐像素一致。

实现上只把 6 处写死渐变换成 `C.accentDeco(fallback: …)`：`fallback` 就是该卡片
原本的配色，未开启统一时原样使用。这样「默认零回归」是结构性保证，而不是靠人工核对。

开启统一但没给渐变时，强调色**跟随主色**推导 —— 否则用户刚把主色改成绿色，
卡片却仍是内置的蓝。

**③ 卡片表面不透明度可调（0.3 ~ 1.0）**

原来写死 0.85。下限卡在 0.3：再低就等于把内容交给背景图了。没有背景图时，
这一项下面会说明「暂时看不出效果」，而不是让用户以为坏了。

**④ 界面松紧与字体**

- **松紧**：紧凑 0.85 / 标准 1.0 / 宽松 1.2，作用于共用辅助函数算出来的留白
  （卡片内边距）；
- **字体**：跟随系统 / 系统界面字体 / Segoe UI / PingFang SC / Microsoft YaHei /
  Noto Sans / 等宽。

字体**只用系统已装的**：内置一款中文字体动辄 5~10MB，而本应用的包体已经因为
图标库与 SVG 涨过一轮。因此选项里标注了它依赖的字体名，并明确写了「缺失时自动回退」——
Flutter 找不到字体族会正常回退，不会出现方框或乱码。

两处都如实说明了作用范围：密度「只改卡片内边距，没变的说明那处是单独写死的」、
字体「某台设备没装就回退」。含糊其辞比范围小更糟 —— 用户会以为功能没生效。

**⑤ 每个页签可以有自己的强调色**

底部/侧栏 5 个页签的颜色可以逐个指定（未指定时显示「跟随主色」，而不是摆一个
假颜色让人以为已改过）。侧栏的选中底色也跟着走。

**⑥ 皮肤的身份信息**

新增「作者」「说明」两个字段，可编辑、随皮肤一起导出；列表里也能直接改名
（复制出来的皮肤默认叫「默认 2」，不改名列表全是一串后缀）。

**⑦ 内置皮肤从 6 套扩到 10 套**

新增**石墨**（深色 + 青强调）、**樱花**（粉、大圆角）、**终端**（深绿、方角）、
**琥珀**（暖棕）。新增的这套都开启了「统一强调」，作为皮肤的样板。

**⑧ 一个被测试抓到的真 bug**

`uniformAccent` 的序列化条件写反了（`if (!uniformAccent) 'uniformAccent': false`），
导致**打开统一强调后保存/导出会丢掉这个开关**——而且是静默的，重开界面就变回关闭。
是「新字段往返」这条测试把它揪出来的：这类「写入时条件写反」的错，靠肉眼看 JSON
很难发现，因为文件里确实**没有**那一行（看起来只是「用了默认值」）。

`test/theme_test.dart` 53 → 66 条，新增的 13 条覆盖：新字段往返、分页签色白名单、
未知密度/字体回退、表面不透明度与背景对齐缩放夹取、预览色板最多 5 个且滤非法色、
`copy()` 深拷贝、`isEmpty` 判定包含新字段、内置皮肤 id 不重复且令牌都在白名单内、
统一强调跟随主色、密度字体同步与复位、分页签色取值。

---

**Feature**: more customisation — extra colour tokens, UI density and font, per-tab accent
colours, background alignment and zoom.

The previous release opened up colours, icons, text and the background image, but a batch of
things in the UI were still **hard-coded**: the secondary panel fill, the heavier stroke, the
dialog scrim, the eight settings entry cards' individual gradients, the card surface opacity,
and each card's padding. After changing the primary colour you would still see "some corners
look unchanged". This release hands those over too, and gives skins an identity.

**① Five new colour tokens (17 total)**

`surfaceAlt` (secondary panel fill), `dividerStrong` (heavier stroke), `scrim` (dialog veil),
`accentFrom` / `accentTo` (accent gradient).

**② The eight settings entry cards' gradients are no longer hard-coded**

Each card used to carry its own gradient (eight different pairs). A skin can now enable
"unify entry-card colours" to replace them with one from→to pair; it is **off by default**, so
without a skin the UI is pixel-identical to before.

Only six hard-coded gradients changed, into `C.accentDeco(fallback: …)` where `fallback` is the
card's original pair. "Zero regression by default" is therefore structural rather than something
to verify by eye.

When unification is on but no gradient is given, the accent is derived from the **primary**
colour — otherwise a user who just turned the primary green would still see the built-in blue
cards.

**③ Card surface opacity is adjustable (0.3–1.0)**

Previously fixed at 0.85. The floor is 0.3: any lower hands the content over to the background.
With no background image the row explains that it has no visible effect yet, rather than looking
broken.

**④ UI density and font**

- **Density**: compact 0.85 / normal 1.0 / comfortable 1.2, applied to padding computed by the
  shared helpers (card padding);
- **Font**: system default / system UI / Segoe UI / PingFang SC / Microsoft YaHei / Noto Sans /
  monospace.

Fonts use **system-installed families only**: bundling a CJK font costs 5–10 MB, and this app's
bundle already grew once for the icon library and SVG. Each option therefore names the family it
depends on, and the hint states plainly that a missing family falls back automatically — Flutter
degrades gracefully here, no tofu boxes.

Both settings state their own scope: density "changes card padding only; if something looks
unchanged its spacing is fixed individually", font "falls back when not installed". Being vague
is worse than a narrow scope — users conclude the feature does not work.

**⑤ Per-tab accent colours**

The five bottom/sidebar tabs can each have their own accent (when unset the row reads "follows
primary" instead of showing a fake colour that implies it was already changed). The sidebar's
selected background follows along.

**⑥ Skins have an identity**

New "Author" and "Description" fields, editable and exported with the skin; the list also allows
renaming directly (a duplicated skin is called "Default 2" otherwise, leaving a list of suffixes).

**⑦ Built-in skins grew from 6 to 10**

Added **Graphite** (dark + cyan accent), **Sakura** (pink, large radii), **Terminal** (dark green,
square corners) and **Amber** (warm brown). The new ones all enable "unify accent", as templates
for what a skin can be.

**⑧ A real bug the tests caught**

`uniformAccent`'s serialisation condition was inverted
(`if (!uniformAccent) 'uniformAccent': false`), so **enabling unified accents was silently lost
on save/export** — reopening the UI showed it off again. The "new fields round-trip" test caught
it. This class of "condition inverted on write" mistake is nearly invisible by eye, because the
file genuinely does **not** contain the line (it just looks like a default).

`test/theme_test.dart` went from 53 to 66 tests; the 13 new ones cover new-field round-trips, the
per-tab colour whitelist, unknown density/font falling back, clamping of surface opacity and
background alignment/zoom, preview swatches capped at 5 with invalid colours filtered, `copy()`
deep-copying, `isEmpty` accounting for the new fields, built-in skins having unique ids and only
whitelisted tokens, unified accent following the primary, density/font application and reset, and
per-tab accent lookup.

## [1.6.126] - 2026-09-18

### 📦 主题导出可以带上图片了：换机/分享不再是一套「没有图」的主题

上一版的主题只存**引用**（`file:bg_xxx.png`），图本身在应用目录里。
于是换机恢复、或把主题发给别人，对方拿到的是一套缺背景、缺自定义图标的东西 ——
界面不会坏，但用户会以为主题做坏了。

这一版把图片本体（base64）也能打进 JSON 里。

**① 主题页：「导出时包含图片」开关（默认开）**

开关下面直接写着这次会多大（例如「约 3.2 MB」），并提示「文件因此不再适合手工编辑」。
用户导出主题的意图本来就是「把这套东西搬走」，所以默认带上；但代价必须说清楚，
不能替他默默决定。

没有引用任何图片时，这里显示的是另一句话（「导出文件只含配色与文字」），
而不是一个「约 0 B」的开关 —— 后者只会让人怀疑功能坏了。

**② 图片太大时，剪贴板导出的按钮会被禁用并说明原因**

base64 让文本膨胀 33%，几 MB 的图过剪贴板在多数平台上会被截断或直接失败。
与其让用户粘出一段坏 JSON（然后以为是主题文件坏了），不如禁用那个按钮、
并指向「导出全部主题」保存为文件。

**③ 「备份与恢复」也能带图片（默认开）**

只有主题页能带图是不够的：备份恢复是**换机**的主路径。不把图嵌进备份，
恢复后主题照样缺图。勾了「主题」分组时会出现同一个开关，
关掉时提示会明确说「换机恢复后主题会缺少背景与自定义图标」。

**④ 导入侧：先落盘、再重定向引用**

导入顺序不能颠倒：

```
解出嵌入的图片 → 逐张按内容哈希落盘 → 拿到「原文件名 → 本地文件名」映射
              → 解析主题时用该映射重写 background 与 icons 的引用
```

先解析的话，主题会短暂指向一批不存在的文件（用户会看到「图标变成问号」一闪）。

**⑤ 三道防线（嵌入内容是**不可信输入**）**

- **总预算 24MB**：超过就丢弃多余的那几张并计数。不设预算的话，一份损坏/伪造的
  文件能带几百 MB base64 进来，解码那一刻直接把内存吃爆 —— 而这只需要双击一个文件；
- **逐张魔数校验**：复用选择器那条路径的 `_detectFormat`，扩展名与实际格式不符的、
  或压根不是图片的，一律不落盘；
- **文件名形状校验**：`../../etc/passwd` 这类在解包前就被丢掉。

被跳过的张数会如实告诉用户（「有 N 张图片未导入（过大或格式不支持）」）——
用户据此才知道是要换个图、还是换台设备重导。

**⑥ 偏好里不会长期躺着 base64**

如果偏好里出现带嵌入图片的主题包（例如刚从备份恢复），`load()` 会把它解开落盘、
把引用改指本地文件、**再把 base64 剥掉写回**。

这一条容易漏：即使一张图都没落成（全部被跳过），也要剥掉 ——
否则那几 MB 会永远留在 SharedPreferences 里，而且每次保存主题都要整串搬一遍，
看起来「能用」，实际是在持续为一次失败的导入付存储与性能成本。

**⑦ 一个真实踩到的坑：store 必须保持平台中立**

我在 `theme_store.dart` 里用 `Platform.pathSeparator` 算本地文件名时，
忘了它必须能在 Web 上编译（`import 'dart:io'` 会直接废掉 Web 构建）。
改成由 IO 层算好映射再返回。这类错误 `flutter analyze` **发现不了** ——
它只解析非 Web 那一支，而 CI 不构建 Web。

`test/theme_test.dart` 43 → 53 条，新增的 10 条覆盖：attach/extract 往返、
无图片时不写空字段、奇怪输入不抛异常、非法条目（路径穿越等）被丢掉、
stripImages 保留其余内容、remapRef 只改 `file:` 引用、导入时背景与图标引用
被正确重定向、不传 remap 时引用不被改坏、以及预算上限的合理性。

---

**Feature**: theme export can now carry the images themselves, so moving to a new
device (or sharing a theme) no longer produces a theme with missing art.

The previous version stored only *references* (`file:bg_xxx.png`) while the images
lived in the app directory, so restoring on another machine or sending a theme to
someone else gave them one without the background or custom icons. Nothing broke —
it just looked like the theme had been built wrong.

**① "Include images in the export" switch on the Theme page (on by default)**

The hint below it states the resulting size (e.g. "about 3.2 MB") and warns the file
is no longer hand-editable. Exporting a theme means "move the whole thing", so images
are included by default — but the cost has to be visible rather than silently decided.

When no images are referenced, a different sentence appears ("only colours and text")
instead of a switch reading "about 0 B", which would just look broken.

**② When the images are large, the clipboard button is disabled with the reason**

base64 inflates text by 33%, and a few MB through the clipboard gets truncated or fails
on most platforms. Rather than let users paste a broken JSON (and conclude the theme file
is corrupt), the button is disabled and points at "Export all themes" for a file instead.

**③ "Backup & restore" can carry images too (on by default)**

Theme-page export alone is not enough: backup/restore is *the* device-migration path.
Without embedding, a restored theme still lacks its art. Selecting the "Theme" group now
reveals the same switch, and turning it off warns plainly that the restored theme will be
missing its background and custom icons.

**④ Import: store first, then redirect references**

The order cannot be swapped:

```
extract embedded images → write each by content hash → build "old name → local name" map
                        → parse themes, rewriting background and icons refs through it
```

Parsing first would leave the theme briefly pointing at files that do not exist (a visible
flicker of broken icons).

**⑤ Three guards (embedded content is untrusted input)**

- **24 MB total budget**: excess images are dropped and counted. Without it, a corrupt or
  forged file could carry hundreds of MB of base64 and blow up memory on decode — and all
  that takes is double-clicking a file;
- **Per-image magic-byte check**: reuses the picker path's `_detectFormat`, so anything whose
  extension does not match its bytes, or that is not an image at all, is never written;
- **Filename shape check**: `../../etc/passwd` and friends are dropped before unpacking.

Skipped images are reported honestly ("N image(s) were not imported (too large or
unsupported)") so the user knows whether to re-encode an image or re-export on another device.

**⑥ base64 does not linger in preferences**

If a theme bundle with embedded images ever lands in preferences (e.g. restored from a
backup), `load()` unpacks it, writes the images, repoints the references, and **strips the
base64 back out**.

This is easy to miss: even when *no* image could be written (all skipped), stripping still
has to happen — otherwise those megabytes sit in SharedPreferences forever and every theme
save copies the whole string, which looks "fine" while quietly charging storage and CPU for
a failed import.

**⑦ A trap actually hit: the store must stay platform-neutral**

Computing local filenames with `Platform.pathSeparator` inside `theme_store.dart` ignored
that the file must compile for the web (`import 'dart:io'` breaks a web build outright).
The mapping is now computed in the IO layer and returned. Note that `flutter analyze`
**cannot** catch this class of mistake — it only resolves the non-web branch, and CI does
not build for web.

`test/theme_test.dart` went from 43 to 53 tests; the 10 new ones cover attach/extract
round-trips, no empty `images` field when there is nothing to embed, odd input not throwing
on the export path, invalid entries (path traversal etc.) being dropped, `stripImages`
preserving everything else, `remapRef` only touching `file:` refs, import redirecting both
background and icon references, references staying intact when no remap is passed, and the
sanity of the pack budget.

## [1.6.125] - 2026-09-18

### 🖼️ 主题新增背景图：可以用自己的照片当界面底

**入口**：设置页 → 「主题」→ 「背景图」。

**① 一张图铺满整个界面，四个旋钮**

- **不透明度** 0.05 ~ 0.6；
- **模糊** 0 ~ 30；
- **填充方式**：铺满 / 完整显示 / 拉伸 / 平铺；
- **移除**（回到纯色底）。

支持 PNG / JPG / WebP / GIF / BMP / SVG，单个 ≤ 8MB（图标仍是 2MB —— 两者上限不同，
所以「图太大」的提示会说明是哪一种，否则用户会拿着「超过 2MB」的提示去压缩一张
本来只用到 8MB 的照片）。

**② 背景覆盖所有页面，而不是逐个页面去改**

插入点是 `MaterialApp.builder`：它位于 MaterialApp 之下、Navigator 之上，
所以主页面、设置子页、push 出来的页面全都被盖到。逐个页面改的结果必然是漏几个，
而那几页看起来就像「背景图有时候不生效」。

**③ 三层合成，顺序有讲究**

```
图（按填充方式绘制） → 模糊（ImageFiltered，作用在已画好的像素上）
                    → 遮罩（按深浅模式盖一层底色，浓度为不透明度）
```

模糊放在中间这层有个附带好处：**SVG 也能模糊**，因为它最终也是像素。
遮罩层不能省：没有它，一张中等亮度的照片会让深色/浅色文字之一失效。

**④ 有背景图时，卡片自动变半透明**

这是让背景图不毁掉可读性的关键：卡片表面从纯白变成 85% 白（顶栏/侧栏 93%）。
不这么做的话有两条路都走不通 —— 要么卡片不透明（背景图只从卡片缝隙里露出来，
等于换了个更花的底色），要么卡片透明（内容直接被照片盖住，更不可读）。

实现上只改了 `C.surfaceFill` / `C.pageFill` 两个取值点 + `cardDeco` 的默认色，
21 处 `cardDeco()` 调用与所有 `SoftCard` 一个都没动。页面底色同理由 `C.bg`
换成 `C.pageFill`（有背景时透明），共 10 个页面 —— 不换的话不透明底色会把
背景图整个盖住，用户只会看到「设了图但没变化」。

**⑤ 图只存在本机，主题文件里只有引用**

主题 JSON 里存的是 `file:bg_<内容哈希>.png`，不含图片本身。理由与图标一致：
二进制会把几十 KB 的主题文件撑到几 MB，base64 也没法人工编辑。
所以**把主题分享给别人，对方看到的是没有背景的版本** —— 页面上直接写明了这一点，
不写的话对方只会以为主题是坏的。

背景图与图标共用同一条导入通道（`importPickedImage`）：按魔数判格式、按内容哈希命名、
只接受纯文件名、渲染失败回退。只把「上限 / 目录 / 文件名前缀」做成参数 ——
把「读字节、判魔数、算哈希、写盘」这四步复制两份的结果，通常是其中一份忘了同步修。

**⑥ 顺带验证了一处 CI 覆盖不到的角落**

`dart.library.html` 的条件导入（`theme_icon_io.dart` / `_web.dart`）在
`flutter analyze` 里只解析 **非 Web** 那一支，而 CI 不构建 Web ——
也就是说 Web 分支的签名写错了要等真去构建 Web 才会发现。
这次用一个临时探针文件（以 `theme_store.dart` 里真实的调用形状去调用
**web 变体**）让分析器替我们验了一遍，确认两个分支的公共 API 完全一致；
顺带确认所谓「不一致」的几项其实是各文件内部的私有成员（`_isSafeName` 等），
本来就不需要一致。

`test/theme_test.dart` 从 33 条加到 43 条，新增的 10 条覆盖：背景参数往返、
无背景时不写那三个键、非法引用（路径穿越/未知前缀/`lib:` 前缀/空串）被丢掉、
不透明度与模糊夹取、未知填充方式回退 cover、`copy()` 深拷贝、
以及「有背景图 → 页面底色透明 + 卡片半透明」这条可读性保证。

---

**Feature**: themes gained a background image — use your own photo as the app backdrop.

**Entry point**: Settings → "Theme" → "Background image".

**① One image behind everything, four knobs**

- **Opacity** 0.05–0.6;
- **Blur** 0–30;
- **Fill mode**: cover / contain / stretch / tile;
- **Remove** (back to a solid backdrop).

PNG / JPG / WebP / GIF / BMP / SVG, up to 8 MB each (icons stay at 2 MB — the two limits
differ, so the "too large" message names which one applies; otherwise users would go
compress a photo against a 2 MB figure when only 8 MB was in play).

**② The background covers every page — without touching every page**

It is inserted in `MaterialApp.builder`, which sits below MaterialApp and above the
Navigator, so the home page, settings sub-pages and pushed routes are all covered.
Editing page by page guarantees missing a few, and those pages then look like
"the background sometimes doesn't apply".

**③ Three layers, and the order matters**

```
image (drawn per fill mode) → blur (ImageFiltered, on the already-painted pixels)
                            → veil (a tint per light/dark, strength = opacity)
```

Putting blur in the middle has a bonus: **SVG can be blurred too**, since by that point it
is pixels. The veil cannot be dropped: without it, a mid-brightness photo makes either
dark or light text unreadable.

**④ With a background, cards turn translucent automatically**

This is what keeps a background from destroying legibility: the card surface goes from
solid white to 85% white (bars/rails 93%). Both alternatives fail — opaque cards let the
image show only through the gaps (i.e. you just changed to a busier flat colour), and
fully transparent cards put content straight on top of the photo, which is worse.

The implementation touches only two value sites (`C.surfaceFill` / `C.pageFill`) plus
`cardDeco`'s default colour; none of the 21 `cardDeco()` call sites and no `SoftCard`
changed. Page backdrops likewise moved from `C.bg` to `C.pageFill` (transparent when a
background is set) across 10 pages — without that, an opaque backdrop hides the image
entirely and users just see "I set an image and nothing changed".

**⑤ The image lives on this device; the theme file keeps only a reference**

The theme JSON stores `file:bg_<contenthash>.png`, not the image. Same reasoning as icons:
binary would inflate a few-dozen-KB theme to several MB, and base64 stays uneditable by
hand. So **sharing a theme gives the other person the version without a background** — and
the page says so, because otherwise they would assume the theme is broken.

Backgrounds and icons share one import path (`importPickedImage`): magic-byte format
detection, content-hash naming, bare-filename-only references, fallback on render failure.
Only the size cap, directory and filename prefix are parameters — duplicating the
read/verify/hash/write steps in two places usually means one copy silently misses a later fix.

**⑥ Also verified a corner CI cannot reach**

The `dart.library.html` conditional import (`theme_icon_io.dart` / `_web.dart`) is resolved
by `flutter analyze` **only for the non-web branch**, and CI does not build for web — so a
signature mistake in the web branch would surface only when someone actually builds web.
A temporary probe file (calling the **web variant** with the exact call shapes used in
`theme_store.dart`) let the analyzer check it; the two branches' public APIs match. The
apparent mismatches the first pass reported were private per-file members (`_isSafeName`
and friends), which do not need to match at all.

`test/theme_test.dart` grew from 33 to 43 tests; the 10 new ones cover background parameter
round-trips, the three keys being omitted when there is no background, invalid references
(path traversal / unknown prefix / `lib:` prefix / empty) being dropped, opacity and blur
clamping, unknown fill mode falling back to cover, `copy()` deep-copying the background, and
the legibility guarantee ("background set → transparent page fill + translucent cards").

## [1.6.124] - 2026-09-18

### 🎨 主题：界面的颜色、图标、文字都能自己改，也能导出成 JSON 分享

**入口**：设置页 → 「主题」。

**① 6 套内置预设 + 可自建主题**

「默认 / 海洋 / 森林 / 暗夜 / 日落 / 高对比」。预设**不可直接编辑**，只能「复制为我的主题」
再改 —— 否则用户改了一套预设又想要回原样时，只能靠逐项猜着恢复。每套主题还能
「导出此主题」单独分享。

**② 12 个配色令牌，只覆写你改过的那些**

主色、卡片表面、页面背景、次层背景、主/次/弱化文字、分隔线、成功/警告/危险/信息色。

主题是**覆写**而不是全量快照：升级时应用内置的默认值可以继续演进，用户只锁住自己想改的部分，
导出的 JSON 也就短、可读、可手改。

旧版的「自定义主题色」（单个 hex）**原样保留**：主题没有覆写主色时仍然用它 ——
老用户升级后颜色不变，这是有意的兼容保证。反过来，主题已固定主色时，「显示」页的色板下面
会直接写明去哪儿改，而不是让用户点了没反应以为坏了。

配色刻意**不支持半透明**：半透明与背景叠加后对比度随主题变化，「看着还行」和「看不清」
之间没有可靠判据，与其让用户踩坑不如只给不透明色。也刻意不暴露按字面理解的 `white`
（它在深色模式下其实是深灰），要改表面色请用「卡片表面」。

**③ 卡片圆角**

一个滑杆。范围写清楚了：**只作用于卡片与输入框**，不改徽标那类小圆点 ——
它们用的 2~10px 半径是形状语言的一部分，统一乘系数会把圆点变成菱形。

**④ 13 个图标插槽 + 481 个内置图标**

底部 5 个页签 + 设置页 8 个分类入口，可从内置图标库里搜索改选（显示它所服务的那条文案，
比如「地图」「电台设置」，不必记插槽名）。

图标库是**生成的常量表**（`tool/gen_theme_icons.py`）：Flutter 的图标 tree-shaking 只认字面量，
运行时拼 `IconData` 要么编不过、要么把整套 MaterialIcons（约 1.6MB）打进包。
收录范围 = lib/ 里已在用的 465 个（这些 glyph 本来就在包里，收录零成本）+ 人工挑选的候选。

**⑤ 也能导入自己的图片当图标**

PNG / JPG / WebP / GIF / BMP / SVG，单个 ≤ 2MB（Android：系统图片选择器；
Windows：PowerShell 对话框；Linux：zenity；macOS：osascript）。

几处细节都是「不这么写就会出错」的：

- **按魔数判断格式，不看扩展名**：把 logo.jpg 改名成 logo.png 是常事，按扩展名判断就会
  对着 JPEG 字节调 PNG 解码器，结果是「导入成功但显示不出来」；
- **按内容哈希命名**（FNV-1a，不引 crypto 依赖）：同一张图重复导入不会攒出一堆副本，
  主题文件里引用的名字也稳定；
- **只接受纯文件名**：主题文件是用户可编辑的，`file:../../etc/passwd` 这类必须挡住；
- **渲染失败一律回退内置图标**：图被删了、文件坏了，界面都不会跟着坏。

Web 版不支持导入图片（浏览器里没有可写的应用目录），页面上直接说明并引导用内置图标库。

**⑥ 26 条高频文案可覆写**

页签名、设置分类名与说明、几个入口标题。**按钮动词与错误提示刻意不开放** ——
它们是用户的操作依据，被改成不认识的词会让应用变得不可操作。这也是「白名单」而不是
「全量覆写 1662 条」的根本原因。留空即恢复默认。

**⑦ 导入与导出**

JSON 文本，可导出整包（我的全部主题）或单个主题，也能从剪贴板导入。导入时：
白名单外的项**跳过并计数**（导入完成会如实显示「跳过 N 项」）；`schema` 比当前高直接拒绝
并提示升级应用；文件里的 `builtin` 标记一律清除 —— 否则一份文件就能造出「不可删除」的主题。
整包**不含内置预设**：预设每台设备本来就有，导出去再导回来只会让对方平白多出 6 个重复项。

**⑧ 主题并入备份（第 7 个分组）**

「备份与恢复」新增「主题」分组，可单独勾选。注意**不含导入的图标图片文件本身**：
那是二进制，塞进 JSON 会把备份从几十 KB 撑到几 MB，而 base64 也没法人工编辑。
所以主题里的图片引用在**换机恢复后**会回退成内置图标 —— 界面不会坏，只是图标变默认。

**⑨ 顺带修掉一个真实缺陷：TNC / 音频 / PKWDWPL 配置此前不在备份里**

为了让「主题」这项不重蹈覆辙，我把 `tool/check_backup_keys.py` 补强成了三个方向：
精确键、**常量键**、**动态前缀**。补强后它立刻报出 5 个键从未进过备份：

```
tncConfigJson / tncDeviceJson / audioConfigJson / pkwdwplConfigJson / pkwdwplDeviceJson
```

也就是说，v1.6.123 的备份**静默丢了整套链路配置**（蓝牙 TNC、声卡 TNC、Kenwood 航点），
用户换机后得重新配设备。已一并归入「设置配置」分组。

补强过程中还改掉两个检查器自身的毛病，都值得记下来：

- **常量要按文件作用域解析**：`static const _kConfig` 在 tnc.dart / audio.dart / pkwdwpl.dart
  里各有一份、值却不同；用一张全局表会让其中两个的键被算成第三个的值，
  于是真问题被报成「别的键缺失」，白跑一趟。
- **参数要用配对括号 + 顶层逗号切**，不能 `\(([^)]*)\)`：后者遇到 `jsonEncode(x, y)`
  会在第一个 `)` 截断，把普通字面量误判成动态前缀 → 一屏假失败。
  假失败比真失败更坏：修它的人通常会把规则放宽或删掉说明。

三个方向都单独验证过**会报红**（临时塞未归组键 / 拿掉常量键 / 拿掉前缀声明），
基线通过，并已接入 CI 的 Analyze 作业。

**⑩ 新增依赖 `flutter_svg ^2.3.0`**

只为 SVG 图标（纯 Dart、无平台通道，只多 3 个传递依赖）。若不需要 SVG 可以去掉：
调用点集中在 `lib/theme_icon_io.dart` 一处。

`test/theme_test.dart` 另钉 33 条：配色解析与互逆、白名单越界、空文字视为删覆写、
圆角夹取、图标引用形状（含路径穿越）、schema 拒绝、builtin 不可伪造、整包/单主题两种形态、
主题读写往返、偏好损坏时退回默认、图标名不认识时回退、id 撞车不遮蔽、
以及「白名单里每个文案键在 Tx 里都有分支」（漏了不会报错，只会把 `radioCat` 这种内部键名显示出来）。

---

**Feature**: themes — recolour the UI, swap icons and rewrite common labels, with the whole
thing exported as shareable, hand-editable JSON.

**Entry point**: Settings → "Theme".

**① Six built-in presets, plus your own themes**

Default / Ocean / Forest / Midnight / Sunset / High contrast. Presets **cannot be edited
directly** — you copy one into your themes first. Otherwise a user who tweaks a preset and
wants the original back has to guess their way through "reset". Any theme can be exported on
its own to share.

**② Twelve colour tokens, and only the ones you changed are stored**

Primary, card surface, page background, secondary background, primary/secondary/muted text,
divider, success/warning/danger/info.

A theme is an *overlay*, not a full snapshot: the built-in defaults can keep evolving on
upgrade while users pin only what they actually want. It also keeps the exported JSON short
and hand-editable.

The old single-hex "theme colour" is **kept as-is**: it is still used whenever the active theme
does not override the primary colour, so existing users see no change after upgrading — an
intentional compatibility guarantee. Conversely, when the theme does pin the primary colour,
the Display page now says where to change it instead of leaving users clicking a swatch that
does nothing.

Colours deliberately do **not** support alpha: over a background, semi-transparent colours make
contrast vary per theme and there is no reliable line between "looks fine" and "unreadable".
We also do not expose `white` by name (it is actually dark grey in dark mode) — use "card surface".

**③ Card corner radius**

One slider, with its scope stated honestly: **cards and inputs only**. Small radii (2–10px on
badges and chips) are part of the shape language; scaling them all would turn dots into diamonds.

**④ Thirteen icon slots + 481 built-in icons**

The five bottom tabs and eight settings entries, searchable in the icon library. Rows are
labelled with the text they serve ("Map", "Radio settings"), so you never have to know slot names.

The library is a **generated const table** (`tool/gen_theme_icons.py`): Flutter's icon
tree-shaking only understands literals, so a runtime-constructed `IconData` either fails to
compile or drags the whole MaterialIcons font (~1.6 MB) into the bundle. Scope = the 465 glyphs
already used somewhere in lib/ (zero marginal cost) plus a hand-picked selection.

**⑤ Import your own images as icons**

PNG / JPG / WebP / GIF / BMP / SVG, up to 2 MB each (Android: system image picker; Windows:
PowerShell dialog; Linux: zenity; macOS: osascript).

The details are all "got this wrong and it breaks in a way you cannot see":

- **Format is detected from magic bytes, not the extension**: renaming logo.jpg to logo.png is
  routine, and trusting the extension means decoding JPEG bytes with the PNG decoder — which
  presents as "import succeeded but nothing shows";
- **Files are named by content hash** (FNV-1a, no crypto dependency), so re-importing the same
  image leaves no duplicates and references stay stable;
- **Only bare filenames are accepted** — the theme file is user-editable, so `file:../../etc/passwd`
  must be rejected;
- **Any render failure falls back to the built-in icon**, so a deleted or corrupt file cannot
  break the UI.

Importing images is not available on the web (browsers have no writable app directory); the page
says so and points at the built-in library.

**⑥ Twenty-six common labels can be overridden**

Tab names, settings category names and descriptions, and a few entry titles. **Button verbs and
error messages are deliberately excluded** — they are what users act on, and replacing them with
unrecognisable words makes the app unusable. This is the real reason for a whitelist rather than
"override all 1662 strings". Clearing a field restores the default.

**⑦ Import and export**

JSON text: export the whole bundle or a single theme, or import from the clipboard. On import,
entries outside the whitelist are **skipped and counted** (reported honestly as "skipped N entries"),
a higher `schema` is rejected with an "update the app" message, and any `builtin` flag in the file
is stripped — otherwise a file could forge an undeletable theme. The bundle **excludes built-in
presets**: every install already has them, so round-tripping them would just add six duplicates.

**⑧ Themes joined the backup (7th group)**

"Backup & restore" gained a "Theme" group you can select independently. Note it **does not include
the imported image files themselves**: they are binary, and embedding them would inflate a
few-dozen-KB backup to several MB while base64 stays uneditable by hand. So after restoring on
another device, image references fall back to built-in icons — the UI is fine, the icons are
simply default.

**⑨ While at it: a real defect fixed — TNC / audio / PKWDWPL settings were never backed up**

So that "Theme" would not repeat that mistake, I extended `tool/check_backup_keys.py` to three
directions: exact keys, **constant keys**, and **dynamic prefixes**. It immediately reported five
keys that had never been in any backup group:

```
tncConfigJson / tncDeviceJson / audioConfigJson / pkwdwplConfigJson / pkwdwplDeviceJson
```

In other words, v1.6.123's backup **silently lost the entire link configuration** (Bluetooth TNC,
sound-card TNC, Kenwood waypoint), forcing users to re-configure devices after switching devices.
They are now part of the "Settings" group.

Two flaws in the checker itself were fixed along the way, and both are worth recording:

- **Constants must be resolved per file**: `static const _kConfig` exists in tnc.dart, audio.dart
  and pkwdwpl.dart with *different* values. A single global table attributes two of them to the
  third, so the real finding gets reported as "some other key is missing" — a wasted trip.
- **Arguments must be split with matched brackets and top-level commas**, not `\(([^)]*)\)`:
  the latter truncates at the first `)` in `jsonEncode(x, y)`, misclassifying ordinary literals as
  dynamic prefixes → a screenful of false failures. False failures are worse than real ones,
  because whoever fixes them usually loosens or deletes the rule.

All three directions were individually verified to **actually go red** (temporary ungrouped key /
removing a constant key / removing a prefix declaration), the baseline is green, and it runs in the
CI Analyze job.

**⑩ New dependency: `flutter_svg ^2.3.0`**

Only for SVG icons (pure Dart, no platform channels, three transitive dependencies). If SVG is not
wanted it can be dropped: the call site is a single place in `lib/theme_icon_io.dart`.

`test/theme_test.dart` adds 33 more regressions: colour parsing and round-trips, whitelist escapes,
empty text meaning "delete the override", radius clamping, icon-reference shape (including path
traversal), schema rejection, unforgeable `builtin`, both bundle and single-theme shapes, theme
read/write round-trips, falling back to default on corrupt preferences, unknown icon names falling
back, id collisions not shadowing, and "every whitelisted label key has a branch in `Tx`"
(missing one throws nothing — it just prints an internal name like `radioCat` on screen).

## [1.6.123] - 2026-09-18

### 💾 备份与恢复：把设置与数据导出成一个 JSON，换机/重装后导回来

**入口**：设置页 → 「备份与恢复」（与「导出 ADIF」并列）。

**① 分 6 组导出，导入时按组覆盖**

| 分组 | 内容 |
|---|---|
| 设置配置 | 电台身份、信标（含智能信标档位）、主题/语言/缩放、地图、筛选、数据来源、服务器、ADIF 选项、位置 |
| 台站与联系人 | 收藏、手动添加的联系人、备注 |
| 消息记录 | 单聊消息 + 两套已读位置 |
| 群聊 | 群组、成员状态 |
| 翻译设置 | 翻译接口、密钥、每会话语言偏好 |
| 成就与荣誉 | 解锁记录、计数、默认展示徽章 |

导出默认全选（备份的常见诉求是「整份搬走」）；导入时只列出备份里**真实存在**的组，
并默认勾选。选中哪几组，就只覆盖哪几组 —— 不想动消息的人不必动消息。

**② 值带类型标签：`{"s":…}` / `{"b":…}` / `{"i":…}` / `{"d":…}` / `{"l":[…]}`**

JSON 分不清 `int 1` 与 `double 1.0`，而 SharedPreferences 的 `getDouble`
读到 int 值会直接抛类型错误。所以导出时不写裸值，而是带上类型标签；
导入按标签调用对应的 setter。这样即使文件被手工编辑过（例如把 `0.0` 写成 `0`），
最坏也只是这一项被跳过，而不会把应用写坏。测试里专门钉了一条
「`0.0` 不会退化成 int」。

**③ 只回写白名单里的键**

备份文件是用户可见、可编辑、也可能来自别人分享的文本。如果无脑回写
「文件里出现的任意键」，一份伪造的 JSON 就能改写应用里**任何**偏好
（包括未来新增的内部状态键）。所以：

- 键必须落在该分组的白名单内，白名单外的键**跳过并计数**（导入完成后如实显示「跳过 N 项」）；
- 不认识的整组忽略 —— 更新版本导出的备份，在旧版本上不会整份崩掉；
- `schema` 比当前高则直接**拒绝**并提示先升级应用，而不是猜着解析。

**④ 导出前强制落盘（修掉一个静默丢数据的坑）**

`persist()` / `_saveMessages()` 原本是「调用即返回」的顺手保存。
用户「刚加完收藏就点导出」时，写入还排在队列里，导出的会是旧快照 ——
备份功能里这种静默缺失最致命：用户以为备份里有，直到恢复那天才发现没有。
现在新增 `persistNow()` / `flushForBackup()`，导出前逐项 await；
且它与顺手保存**共用同一份键列表**（`_writePrefs`），两处不会漂移。

**⑤ 导入后即时生效，并如实提示重启**

写回偏好后会清空并重载消息/群聊/台站（这些都是「追加」语义的读取函数，
不清空会产生重复数据）。但成就、翻译、服务器连接是在各自单例里只加载一次的，
所以完成后会明确提示「重启后完全生效」，并给一个「退出应用」按钮 ——
不假装一切已经生效。

**⑥ 平台支持**

| 平台 | 选文件 | 保存位置 |
|---|---|---|
| Android | 系统文件选择器（`ACTION_GET_CONTENT`，临时读权限） | 下载目录（MediaStore，免存储权限） |
| Windows | PowerShell + WinForms 打开文件对话框（`-Sta`，UTF-8 输出） | 文档目录 |
| Linux | zenity | 文档目录 |
| macOS | osascript | 文档目录 |
| Web | —（改用剪贴板） | 复制到剪贴板 |

读文件有 32MB 上限（分块读取，超限即拒），避免误选一个大文件把内存吃爆。

**⑦ 页面上的安全提示**

备份里含呼号、服务器口令、翻译 API 密钥 —— 页面上直接写明，不藏着。

**⑧ 新增静态检查并接入 CI：`tool/check_backup_keys.py`**

「新增偏好时忘了把它归入备份分组」不会让编译失败、不会让测试失败，
只会在用户换机那天少一项设置。所以加了一条**双向**静态检查：

- lib/ 里所有 `getX('key')`/`setX('key')` 的键都必须被某个分组覆盖；
- 白名单里的键必须在 lib/ 里仍然有人读写（防止删代码后留下死项）。

检查器自己验证过会报红（临时塞一个 `brandNewFlag` → `MISSING brandNewFlag`）；
解析白名单时用**配对括号**而不是 `\(([^)]*)\)`，避免嵌套括号截断造成假失败。
这条检查已加进 CI 的 Analyze 作业。

`test/backup_test.dart` 另钉了 15 条回归：类型标签往返、白名单越界、
未知分组、schema 拒绝、分组覆盖不碰未选组、导出→导入→再导出一致。

---

**Feature**: back up settings and data to a single JSON file, and restore it — for
switching devices or reinstalling.

**Entry point**: Settings → "Backup & restore" (next to "Export ADIF").

**① Six groups, imported group by group**

| Group | Contents |
|---|---|
| Settings | Station identity, beacon (incl. smart-beacon tiers), theme/locale/scale, map, filters, data sources, server, ADIF options, location |
| Stations & contacts | Favourites, manual contacts, notes |
| Messages | Direct messages + both read-position maps |
| Group chats | Groups and member state |
| Translation | Providers, API keys, per-conversation language prefs |
| Achievements & honours | Unlocks, counters, default badge |

Export selects everything by default (the common case is "move it all"); import lists
only the groups that are **actually present** in the file, pre-selected. Only the
selected groups are overwritten — nobody has to touch their messages to move their
settings.

**② Typed values: `{"s":…}` / `{"b":…}` / `{"i":…}` / `{"d":…}` / `{"l":[…]}`**

JSON cannot tell `int 1` from `double 1.0`, and SharedPreferences'
`getDouble` throws if the stored value is an int. So values are written with a type
tag and applied through the matching setter. If the file is hand-edited (say `0.0`
becomes `0`), the worst case is one skipped entry instead of a broken preference —
there is a dedicated test asserting `0.0` never degrades to an int.

**③ Only whitelisted keys are written back**

The backup is user-visible, editable text that may come from someone else. Blindly
writing back "whatever keys appear in the file" would let a forged JSON change
*any* preference, including internal keys added later. Therefore: keys must be in
that group's whitelist (anything else is skipped **and counted**, and the result
dialog reports "skipped N entries"); unknown groups are ignored (a backup from a
newer version does not break an older app); and a higher `schema` is **rejected** with
an "update the app first" message instead of being guessed at.

**④ Force-flush before export (fixes a silent data-loss trap)**

`persist()` and the `_save…()` helpers were fire-and-forget. If you added a
favourite and immediately hit export, the write could still be queued and the export
would capture the *old* snapshot — the worst kind of bug in a backup feature, since
you only find out on restore day. There are now `persistNow()` / `flushForBackup()`
which are awaited before export, sharing the very same key list (`_writePrefs`) with
the ordinary save path so the two cannot drift apart.

**⑤ Import takes effect immediately, and honestly says a restart is needed**

After writing preferences, messages/chats/stations are cleared and reloaded (those
loaders *append*, so not clearing them would duplicate data). Achievements,
translation and the server connection are loaded once by their own singletons, so
the dialog states plainly that a restart is required for everything to take effect —
and offers a "Quit app" button rather than pretending otherwise.

**⑥ Platforms**

| Platform | Picking a file | Saving |
|---|---|---|
| Android | system file picker (`ACTION_GET_CONTENT`, temporary read grant) | Downloads (MediaStore, no storage permission) |
| Windows | PowerShell + WinForms open dialog (`-Sta`, UTF-8 output) | Documents |
| Linux | zenity | Documents |
| macOS | osascript | Documents |
| Web | — (clipboard instead) | copy to clipboard |

Reading is capped at 32 MB (chunked, rejected above the cap) so a mis-picked huge
file cannot exhaust memory.

**⑦ Security note in the UI**

The file contains your callsign, server passcode and translation API keys; the page
says so instead of hiding it.

**⑧ New static check wired into CI: `tool/check_backup_keys.py`**

"Forgetting to put a new preference into a backup group" fails no build and no test;
it just loses a setting on restore day. So there is now a **two-way** check: every
`getX('key')`/`setX('key')` in lib/ must be covered by a group, and every whitelisted
key must still be read/written somewhere in lib/ (catching leftovers after a
deletion). The checker was verified to actually go red (temporary `brandNewFlag` →
`MISSING brandNewFlag`), and it parses the whitelist with **matched parentheses**
rather than `\(([^)]*)\)` so nested parentheses cannot truncate it into false
failures. It now runs in the CI Analyze job. `test/backup_test.dart` adds 15 more
regressions: type-tag round-trips, whitelist escapes, unknown groups, schema
rejection, group-scoped overwrite, and export→import→export consistency.

## [1.6.122] - 2026-09-17

### 🔤 短波条件「关闭」改「未开通」——它被误读成关闭按钮

**现象**：短波组件上有一颗看起来像「关闭」按钮的圆角块。

**原因**：那不是按钮，是 **「Band Closed」（波段未开通）这个条件标记**。
它是圆角色块（形状与按钮一样），而中文文案恰好是**「关闭」**——
「关闭」在中文里正是关闭弹窗的那个动词，于是它被读成了一颗关闭按钮。
（核实过：组件与面板都没有任何关闭控件，也没有 `Icons.close`。）

**修法**：按「该词在本语言里会不会被读成 UI 动作」逐个判断，而不是笼统全改：

| 语言 | 原 | 现 | 理由 |
|---|---|---|---|
| zh | 关闭 | **未开通** | 「关闭」就是关闭弹窗的动词 |
| zh_TW | 關閉 | **未開通** | 同上 |
| ja | クローズ | **伝搬なし** | カタカナ借词在 UI 里同样是「关闭」 |
| id | Tutup | **Tertutup** | `Tutup` 是祈使式（= 关闭按钮）；`Tertutup` 是状态形容词 |
| es | Cerrada | 保留 | 已是与 banda 性数一致的分词形容词（祈使式才是 `Cerrar`） |
| en | Closed | 保留 | 源数据 N0NBH 自己的分类就叫 *Band Closed*，是该领域惯用语 |

新词都表示**状态**（「无传播」），形状仍像按钮也不会被读成动作。

**同时修掉预览工具的一个保真度缺陷**：组件 chip 的**颜色**由质量 key 决定、
**文字**由本地化函数决定，而预览一直拿英文 key 当文字显示 ——
也就是说预览展示的是**英文界面**（Poor / Good / Fair / Band Closed）。
这不但不准，还导致一个更隐蔽的问题：**我此前是按英文长度做版式判断的**，
而中文 chip 文案短得多。现在预览区分这两件事，并补上中文文案映射。

`Band Closed` 在 46dp chip 里本来就会溢出（约 54dp）——中文改短后（未开通 ≈ 26dp）
反而更宽松。另加两条护栏测试：

- **质量文案必须放得进 46dp chip**（不靠省略号；截断成「未开…」等于没给信息）；
- **「Band Closed」的文案不得是该语言的 UI 关闭动词**（防它再被改回来）。

---

**Symptom**: the HF widget showed a rounded block that reads as a "Close" button.

**Cause**: it is not a button — it is the **"Band Closed" condition marker**. It is a
rounded colour block (the same shape as a button), and the Chinese label happened to be
**「关闭」**, which is exactly the verb used for "close" in dialogs, so it read as a close
button. (Verified: neither the widget nor the panel contains any close control, and there is
no `Icons.close` anywhere.)

**Fix**: decided per language by asking whether the word is read as a *UI action* in that
language, rather than changing all of them wholesale. Chinese/Traditional Chinese/Japanese/Indonesian
were changed (「关闭」→「未开通」, 「關閉」→「未開通」, クローズ→伝搬なし, Tutup→Tertutup — `Tutup`
is the imperative form used on close buttons, while `Tertutup` is a state adjective). Spanish
(`Cerrada`) and English (`Closed`) were **kept**: the Spanish word is already a participle
agreeing with *banda* (the imperative is `Cerrar`), and *Band Closed* is the source feed's
own category name, i.e. established terminology. The new words all denote a **state**
("no propagation"), so the button-like shape no longer invites a click.

**Also fixed a fidelity defect in the preview tool**: a chip's **colour** comes from the
quality key while its **text** comes from the localisation function, but the preview had been
drawing the English key as the label — meaning it was showing an **English interface**
(Poor / Good / Fair / Band Closed). Besides being inaccurate, this hid a subtler problem:
**earlier layout judgements had been made against English string lengths**, whereas the
Chinese labels are much shorter. The preview now separates the two and carries the Chinese
mapping.

`Band Closed` overflowed the 46dp chip anyway (about 54dp); the shorter Chinese label
(未开通 ≈ 26dp) fits comfortably. Two guards added: **quality labels must fit a 46dp chip**
without ellipsis (a truncated 「未开…」 conveys nothing), and **the "Band Closed" label must not
be the UI close verb in any language**, so it cannot be reverted to 「关闭」 by accident.


## [1.6.121] - 2026-09-17

### 📡 6m 波段预测 · 组件暗黑模式 · 系统状态组件

**① 6m（50MHz）波段预测**

6m 的传播机理与 HF 波段**完全不同**，所以没有沿用「日间/夜间」那套模型，而是按三条独立通路判断后再合成：

| 通路 | 成因 | 判据 |
|---|---|---|
| **Es**（偶发 E 层） | 夏季常见，单跳可跨 1000–2000km，是 6m 的主要开通方式 | 源数据按区域给（含 6m/4m 专门项） |
| **极光** | 地磁活跃时高纬出现，CW/SSB 有特征啸声 | Kp ≥ 4 且源数据报开通 |
| **F2** | 需 MUF ≥ 50MHz，太阳活动高年偶发 | `muf` 字段 ≥ 50 |

合成取三条中**最好**的一档而不是平均：三条是并列通路，任一开通就值得上机；
取平均会把「开了」抹平成「关着」。同理，Es 取各区域里最好的一档而不是平均 ——
Es 是局地现象，全球平均会把开通信号抹掉。

数据来源 hamqsl.com 的 `calculatedvhfconditions`。落点两处：
App 内的短波区块（独立成一段，不并进「日间/夜间」表 —— 硬并会让
「6m 日间 Poor」这种组合读起来像同一机理），以及短波组件。

`muf` 字段源数据常为 `NoRpt`，此时 F2 按「不成立」处理而不是猜 ——
猜错会让用户白等一晚。

**② 全部组件支持暗黑模式**

组件由系统进程渲染，读不到应用主题，所以深浅两套色必须走资源目录：

- 新增 `values/widget_colors.xml` 与 `values-night/widget_colors.xml`，
  前景色（主文字 / 次要文字 / 分隔线 / 表面 / 条件色）全部改为 `@color/aw_*`；
- 系统处于深色模式时自动取 `values-night/` 的值，无需任何运行时代码。

夜间不是把浅色简单反相，而是**重新取值**：

| token | 浅色 | 夜间 |
|---|---|---|
| 表面 `aw_surface` | `#FFFFFF` | `#1E2530` |
| 主文字 `aw_ink` | `#253044` | `#E6EAF2` |
| 条件色 good/fair/poor | `#16A34A` / `#D97706` / `#E11D48` | `#68C389` / `#E6A75D` / `#EC6C88` |

条件色在夜间要**提亮**（往白方向约 35%）—— 深底上原色对比不足。
天气组件的背景渐变另有 `drawable-night/` 的深色版本；其上的半透明白分隔线
（白 10%）在深浅两种底色上都成立，不需切换。

**③ 新增系统状态组件（4×2）**

回答台站运行的三个问题，按这个优先级排布：

```
 ⚙ 系统状态                                [logo] APRSlocus
 BG7LZQ-7 · 已定位 · OL62XC
 ──────────────────────────────────────────────────────
 ● APRS-IS 已连接        ● TNC      未启用
 ● 音频    连接中        ● PKWDWPL  未启用
 ──────────────────────────────────────────────────────
 收 1 284   发 37              信标 45s   台站 213
```

| 问题 | 由什么回答 |
|---|---|
| 还在收吗 | 链路区的状态点 + 「收 N」 |
| 我的位置有没有上报 | 身份行的定位状态 + 「信标 45s」 |
| 为什么地图没台站 | 「台站 213」 |

**链路是三态而非两态**：`未启用`（用户没开这条，不用管）/ `已连接` / `已启用未连上`
（开了、连不上，要去查）。混成一个「未连接」会让人对着根本没启用的链路白折腾。
三态三色，且**顺序固定**（APRS-IS / TNC / 音频 / PKWDWPL），不按状态排序 ——
位置固定才能一眼扫到要看的那条。

信标倒计时直接取状态层已本地化的 `nextBeaconIn`，不在组件侧再判一次
「已关闭/未连接/等待定位/即将」—— 那套分支判断属于状态层，两处各判一次必然漂移。

固定 4×2：内容分「身份 / 四条链路 / 计数」三段，压到 2×2 会把链路区挤掉，
而那正是本组件的主要价值。

**④ 组件快照的推送策略：重要变化立即、计数节流**

`AppState` 每个报文都会通知，而系统状态里有「收 N / 发 N」这种必然跟着变的计数。
照直推每秒要过十几次 MethodChannel。所以分两路：

- **重要字段**（链路状态 / 定位 / 网格 / 信标 / 台站数）变化 → 立即推；
- **只有计数变化** → 最多每 20 秒推一次。

判据是「距上次推送的时间」而不是定时器 —— 定时器不受 dispose 管辖，
会在 widget 测试里留下 pending timer 并造成假失败（此前踩过）。

**⑤ 新增工具**

- `tool/add_sys_widget_l10n.py`：为系统状态组件补 6 语言 l10n 键（9 个）。
  手改 6×9=54 处漏一处就是「某语言下组件显示空字符串」，而组件不报错，只能机械操作。
- 预览工具补**明暗两套取色**与**系统状态组件**，并修正：白底组件的底色此前硬写
  白色，导致 `--dark` 对它们完全无效、看不到夜间效果。

---

**① 6m (50 MHz) band prediction.** 6m propagation does not follow the HF day/night model at
all, so it is judged as three independent paths and then combined: **Es** (sporadic-E — the
main way 6m opens, single hop covering 1000–2000 km, reported per region including dedicated
6m/4m entries), **aurora** (appears at high latitudes when the field is active, with the
characteristic raspy CW/SSB sound; requires Kp ≥ 4 *and* the source reporting it open), and
**F2** (needs MUF ≥ 50 MHz, occasional in high solar years, from the `muf` field).

The combination takes the **best** of the three rather than an average: the three are parallel
paths and any one opening justifies getting on the air, while averaging would flatten "open"
into "closed". For the same reason Es takes the best region rather than an average — Es is a
local phenomenon and a global mean erases the opening. Source: hamqsl.com's
`calculatedvhfconditions`. It appears in two places: the in-app HF section (as its own block,
*not* merged into the day/night table, since merging would produce combinations like "6m daytime
Poor" that read as the same mechanism) and the HF widget. The `muf` field is often `NoRpt`, in
which case F2 is treated as *not* satisfied rather than guessed — a wrong guess means waiting up
all night for nothing.

**② Dark mode for every widget.** Widgets are rendered by the system process and cannot read the
app theme, so the two palettes must live in resource directories: `values/widget_colors.xml` and
`values-night/widget_colors.xml`, with all foreground colours (primary text, secondary text,
hairline, surface, condition colours) now referencing `@color/aw_*`. Android picks the night
values automatically with no runtime code. Night is not an inversion but a re-derived palette —
the condition colours are *lightened* (about 35% toward white) because the base colours lack
contrast on a dark surface. The weather widget's gradient backgrounds have their own
`drawable-night/` variants; the translucent white hairlines on top of them (white at 10%) work on
both palettes and need no switching.

**③ A new system-status widget (4×2)**, answering three questions in priority order: *is it still
receiving* (link status dots plus an Rx counter), *has my position been reported* (fix state plus
the beacon countdown), and *why is the map empty* (station count). **Links have three states, not
two** — `off`, `connected`, and `enabled but not connected` — because "you never turned this on"
and "it is on but will not connect" call for completely different actions; collapsing them into
one "not connected" sends people debugging a link they never enabled. The three states get three
colours, and the order is fixed (APRS-IS / TNC / audio / PKWDWPL) rather than sorted by state, so
a glance always finds the link you care about. The beacon countdown reuses the state layer's
already-localised `nextBeaconIn` instead of re-deciding "disabled / not connected / waiting for
fix / due now" on the widget side, since two copies of that branching will drift. Fixed at 4×2:
the content is identity / four links / counters, and squeezing to 2×2 drops the link block, which
is the widget's main value.

**④ Snapshot push policy: important changes immediately, counters throttled.** `AppState`
notifies on every packet, and the system widget shows Rx/Tx counters that necessarily change with
it — pushing straight through would cross the MethodChannel dozens of times a second for numbers
nobody reads that closely. So changes to important fields (link state, fix, grid, beacon, station
count) push immediately, while counter-only changes push at most every 20 seconds. The criterion
is elapsed time rather than a timer, because a timer outside `dispose`'s control leaves pending
timers in widget tests and produces false failures — a trap hit earlier in this work.

**⑤ New tooling.** `tool/add_sys_widget_l10n.py` adds the widget's nine strings across six
languages (hand-editing 6×9 = 54 places, where one miss means a blank string in one language and
the widget never reports an error). The preview tool gained light/dark palettes and the system
widget, and a bug was fixed: the white-background widgets had their surface hard-coded to white,
so `--dark` had no effect on them and their night appearance was invisible in previews.


## [1.6.120] - 2026-09-17

### 🎨 短波组件：条件标记改为 tonal chip（淡底 + 条件色字）

波段条件的呈现从**实心饱和色块**改为 **tonal chip**（条件色 11% 淡底 + 条件色文字）。
理由：条件只是「四档之一」这一个信息，实心色块的颜色用量远大于其承载的信息量，
八个并列时观感接近警示色堆叠；淡底 + 彩字把颜色用量降到约 1/10，同时保留
v1.6.119 建立的对齐关系（chip 固定宽度、两列各在一条竖线上、列头与 chip 列同一 x）。

同时调整：

- **汇总指数去色**：SFI / Kp / A 一律墨色。此前 Kp / A 按阈值着色，与下方表格
  争夺注意力，颜色出现在两处反而失去重点；现在颜色只用于表达波段条件。
- **重建字号层级**：标题 13sp/w800 › 指数值 11sp/w600 › 波段名 10sp/w600 ›
  条件 9sp/w700 › 列头 8sp/w600（带字距）。此前只有四级字号（12/11/9.5/8.5sp），
  层级不明显。

新增 `aw_chipsoft_{good,fair,poor,closed}.xml` 四张淡底 drawable；文字色由
`setTextColor` 设为条件基本色，与 `lib/hf.dart` 的 `hfQualityColor` 共用同一组色值。

> 实现注意：chip 是 `TextView`，**不能**用 `setColorFilter` 染色 —— 该方法只存在于
> `ImageView`（v1.6.114 的故障即由此而来）。底走 `setBackgroundResource`，字走
> `setTextColor`。

预览工具补充**字距**支持：PIL 无 `letterSpacing` 参数，改为逐字绘制并额外推进。
面板与组件均以「小字号 + 字距」弱化次级文字，预览若不模拟会失真。

---

**Condition markers changed from solid saturated blocks to tonal chips** (an 11% condition-colour
fill with condition-coloured text). A band condition is a single piece of information ("one of four
levels"), so a solid block used far more colour than that information warrants, and eight of them in a
column read as stacked alert colours. A pale fill with coloured text cuts colour usage to roughly a
tenth while preserving the alignment established in v1.6.119 (fixed chip width, each column on its own
vertical line, column headers sharing an x with the chip columns).

Also changed: the summary indices (SFI / Kp / A) are now ink-coloured rather than threshold-tinted —
previously Kp/A competed with the table below, so colour appeared in two places and therefore carried
no emphasis; colour now means band conditions and nothing else. And the type scale was rebuilt:
13sp/w800 title › 11sp/w600 index values › 10sp/w600 band names › 9sp/w700 conditions › 8sp/w600
letter-spaced column headers (previously only four steps, 12/11/9.5/8.5sp, so the hierarchy was flat).

Four new pale-fill drawables (`aw_chipsoft_{good,fair,poor,closed}.xml`); the text colour is applied via
`setTextColor` using the same base palette as `lib/hf.dart`'s `hfQualityColor`.

> Implementation note: a chip is a `TextView`, so `setColorFilter` cannot be used to tint it — that method
> exists only on `ImageView`, which is what caused the v1.6.114 failure. Background goes through
> `setBackgroundResource`, text through `setTextColor`.

The preview tool now supports letter spacing (PIL has no `letterSpacing`, so it draws character by
character and advances the extra amount); both the panel and the widget de-emphasise secondary text with
"small type + letter spacing", which a preview would otherwise misrepresent.

## [1.6.119] - 2026-09-17

### 🎨 短波组件重排版；消息页移除瀑布流；清理高德地图文案

**短波组件**：条件标记改为实心彩色 chip（固定宽度 44dp、圆角 4dp、白字加粗），
并修正上一版的四处排版问题：

| 问题 | 处理 |
|---|---|
| 「日 ｜ 夜」图例位于汇总行右端，与下方两列不对齐 | 改为独立列头，与 chip 列同一 x |
| 夜间列右对齐、日间列左对齐，两列参差 | 两列统一左对齐 |
| 条件圆点的 x 随文字宽度浮动 | chip 固定宽度，所有 chip 落在两条竖线上 |
| 波段名与条件之间空白过大 | 波段名列宽收到 52dp |

新增 `aw_chip_{good,fair,poor,closed}.xml` 四张实心 drawable。

**消息页**：移除瀑布流模式，只保留会话模式。删除 `_feedPane`、`_feedBubble`、模式切换器、
`_feedMode` 状态与其持久化、`_scrollFeed`（约 240 行）。切换器随功能一并移除，不留单边开关。
「消息气泡必须渲染译文块」的源码级断言保留（改为断言唯一的 `_bubble`），
它拦截的是「翻译成功但界面不显示」这类静默故障。

**地图文案**：清理 6 种语言共 7 个键中的第三方地图品牌描述 ——
功能列表标题改为「在线地图」、「高德火星」改为 `GCJ-02`、图源说明不再点名、
引导页文案改为「在线地图瓦片」、导航失败提示改为「未安装地图应用」（该提示与具体地图应用无关）、
地图分组标题改为「国内地图」。**保留**地图选项自身的名称与关于页的开源致谢
（该项目实际使用该瓦片服务）；代码中 `MapType.group == '高德'` 是分组数据实参而非文案，
界面显示走 `domesticMaps`，改动会导致分组失效。

---

**HF widget**: condition markers became solid colour chips (fixed 44dp width, 4dp radius, bold white
text), fixing four layout problems from the previous revision — the "day | night" legend sat at the right
end of the summary row and did not line up with the two columns below (now a proper column header sharing
an x with the chip columns); the night column was right-aligned while the day column was left-aligned (both
now left-aligned); the condition dots' x position drifted with text width (chips are fixed-width, so every
chip lands on one of two vertical lines); and the gap between band name and conditions was excessive (band
column narrowed to 52dp). Four solid drawables were added (`aw_chip_{good,fair,poor,closed}.xml`).

**Messages page**: the feed mode was removed, leaving conversation mode only. `_feedPane`, `_feedBubble`,
the mode toggle, the `_feedMode` state and its persistence, and `_scrollFeed` were deleted (about 240
lines); the toggle went with the feature rather than remaining as a one-sided switch. The source-level
assertion that "the message bubble must render the translation block" was kept (now asserting the single
`_bubble`), because it guards a silent failure mode — translation succeeding while nothing appears.

**Map copy**: third-party map branding was removed from 7 keys across 6 languages — the feature-list
headline is now "Online map", "高德火星" became `GCJ-02`, the map-source note no longer names a provider,
the onboarding line says "online map tiles", the navigation failure toast says "no map app is installed"
(that message was never specific to any provider), and the map group heading became "国内地图". The map
picker's own option names and the About page's open-source acknowledgements were **kept** (the project
does use that tile service); the internal `MapType.group == '高德'` value is a grouping argument rather
than copy — the UI displays `domesticMaps` for it — and changing it would break the grouping.

## [1.6.118] - 2026-09-17

### 📦 v1.6.114–118 合并发布；短波组件改白底；撤掉面板星空层

本版发布的 tag 覆盖 v1.6.114 至 v1.6.118 的全部改动（v1.6.113 是上一个发布 tag，
中间各版仅经 CI 验证、未单独打 tag）。

**短波组件改为白底**：与天气组件（彩色渐变）形成明确区分，同时白底配深色文字的可读性
优于彩色小字压深色底。相应调整：

- 新增 `aw_bg_white.xml`；分隔线改用 `C.border`（`#E5E9F0`），不再用白色低透明度
  （后者只适用于彩色渐变底）；空状态文字改墨色（白字在白底上不可见）。
- **色值改为基准色**：条件色原为「级别色提亮 35%」，那是为压在彩色渐变上做的补偿；
  白底上提亮色过淡，改用与面板浅色 UI 一致的基准色。
- 汇总行改为单行「小标签 + 大数字」（SFI/Kp/A 由 10sp 提到 15sp 加粗）；
  不设独立表头，「日 ｜ 夜」图例并入汇总行右端（130dp 可用高度下，
  独立表头会使内容超出 17.2dp）。

**撤掉面板的星空与大气层**：删除 `_StarLayer`、`_StarPainter`、`_atmosphere`
及其在面板背景 Stack 中的两层，预览工具中对应的示意图一并删除。

---

**This tag ships everything from v1.6.114 through v1.6.118** (v1.6.113 was the previous released tag;
the intervening versions were CI-verified only).

**The HF widget now uses a white background**, which distinguishes it clearly from the weather widget's
coloured gradient, and dark text on white is more legible than small coloured text on a dark ground.
Supporting changes: a new `aw_bg_white.xml`; hairlines switched to `C.border` (`#E5E9F0`) instead of
low-alpha white (which only works on the gradient); and the empty-state text became ink (white would be
invisible on white). **Colour values switched to the base palette** — condition colours had been
"base colour lightened 35%", a compensation for sitting on the coloured gradient, and that lightened
version is too pale on white, so the widget now uses the same base colours as the panel's light UI. The
summary became a single row of small labels with large numbers (SFI/Kp/A from 10sp to 15sp bold), and the
separate header row was dropped with the "day | night" legend folded into that row, because at 130dp of
usable height a separate header overflowed by 17.2dp.

**The panel's star field and atmosphere layer were removed**, along with the corresponding mockup in the
preview tool.

## [1.6.117] - 2026-09-17

### 📻 短波与电离层传播：面板区块、独立组件；修正天气组件在真机上的溢出

**新增短波/电离层传播数据**（`lib/hf.dart`）：数据源为 hamqsl.com 的 `solarxml.php`
（N0NBH 维护，业余无线电界通用的 HF 传播数据源），30 分钟缓存。解析字段：SFI、A 指数、
K 指数、X 射线通量、太阳黑子数、太阳风速、地磁状态、噪声底噪、MUF，以及
`calculatedconditions` 中的四个波段对（80m/40m、30m/20m、17m/15m、12m/10m）各自的
日间与夜间条件。注意该接口需使用 HTTPS（HTTP 会 301 重定向）。

**面板新增传播区块**：太阳与地磁指数（两列 label/value 布局），以及逐波段的
日间/夜间条件表（每格圆点 + 条件文字，按 Good/Fair/Poor/Closed 分色）。
无数据时整块不渲染。

**无线电建议纳入传播状态**：新增 `allHamTips` = 天气类建议 + 传播类建议，
**按级别归并**而非首尾相接 —— 后者会把传播类的「通联机会」插到天气类的
「操作提示」之前，破坏既定的「安全警示优先」排序。传播类建议覆盖地磁暴（K≥5）、
地磁活跃（K≥4）、SFI 偏低/偏高、底噪偏高、单波段条件好/差。

**新增短波传播桌面组件**（4×2，固定尺寸）：固定尺寸的原因是内容为「波段 × 昼夜」
二维表，无法像列表那样降级显示 —— 缩到 2×2 只剩波段名而无条件值。

**修正天气组件在真机上的溢出**。根因是预览工具的两处系统性低估：

1. 文本高度按「墨迹高度」估算，而 `TextView` 的行盒高度取决于字体
   `ascent + descent`（Noto Sans SC 为 1.45em，中文墨迹仅约 1.0em，
   `includeFontPadding="false"` 不改变行盒），每行低估约 4dp。
2. 未计算**圆角净空** —— 20dp 圆角下距底边 10dp 内的左右两侧已被裁掉，
   而判据此前只比较内容高度与卡片高度。

两处均已修正，并据此重排主档：顶栏合并为一行、指标由 4 格 2 行改为 3 格 1 行、
建议改为「级别与正文同行」（正文使用完整短句，缩短的是措辞而非截断句子）。

---

**New HF/ionospheric propagation data** (`lib/hf.dart`) sourced from hamqsl.com's `solarxml.php`
(maintained by N0NBH, the standard HF propagation feed in amateur radio), cached for 30 minutes. It parses
SFI, A/K indices, X-ray flux, sunspot number, solar wind speed, geomagnetic state, noise floor, MUF, and
the day/night condition for each of the four band pairs in `calculatedconditions` (80m/40m, 30m/20m,
17m/15m, 12m/10m). The endpoint requires HTTPS (HTTP returns a 301).

**New propagation section in the panel**: solar and geomagnetic indices in the existing two-column
label/value layout, plus a per-band day/night condition table (a dot and a condition label per cell,
coloured by Good/Fair/Poor/Closed). The whole block is omitted when there is no data.

**Radio advice now accounts for propagation**: `allHamTips` merges weather advice with propagation advice
**grouped by severity** rather than concatenated, because concatenating would place propagation "openings"
above weather "operating tips" and break the established "safety first" ordering. Propagation advice covers
geomagnetic storms (K≥5), active field (K≥4), low and high SFI, high noise, and per-band good/poor
conditions.

**New HF propagation home-screen widget** (4×2, fixed size). The size is fixed because the content is a
two-dimensional band-by-day/night table, which cannot degrade like a list — at 2×2 only band names would
remain, without any condition values.

**Fixed a real-device overflow in the weather widget.** The root cause was two systematic under-estimates
in the preview tool: text height was estimated from ink extent, whereas a `TextView`'s line box follows the
font's `ascent + descent` (1.45em for Noto Sans SC, against roughly 1.0em of Chinese ink, and
`includeFontPadding="false"` does not change the line box), under-counting about 4dp per line; and
**corner clearance was not accounted for** — with a 20dp radius the left and right edges within 10dp of the
bottom are already clipped, while the check compared content height against card height only. Both were
corrected and the main tier re-laid out accordingly: the header collapsed to one row, metrics went from four
cells in two rows to three cells in one row, and tips place the severity label and body on one line (with
bodies drawn from complete short clauses, shortening the wording rather than truncating the sentence).

## [1.6.116] - 2026-09-17

### 🎨 小组件改用真实图标与图形 logo；新增设计预览工具

**图标改为预烘焙的位图**：组件进程不具备应用内的 Material 图标字体，RemoteViews 也不支持字体图标与
矢量图。此前因此退化为使用 emoji，而 emoji 与面板的图标语言不一致。现于构建期用
`tool/gen_app_widget_icons.py` 将 Flutter 自带的 `MaterialIcons-Regular.otf` 渲染为 PNG
（13dp / 26dp 两档，共 39 个），组件图标因此与面板 `Icons.*` 为同一套字形。
「图标名 → 资源」映射表由同一脚本生成（`WidgetIcons.kt`），Dart 侧只传名称。

**logo 改为圆形**：源图取自 `mipmap-xxxhdpi/ic_launcher.png`。该图标的圆角外部并非全透明，
而是 alpha≈166 的半透明黑，直接缩放会在彩色渐变上形成暗边；且源图仅 192px，裁圆后边缘呈阶梯状。
现按其**实测几何与颜色**重绘（4× 超采样）：底色 `#031F55`→`#011840`、中心圆 `#595959` 半径 18/96、
两道灰环半径 29/96 与 44.5/96、外环 `#A8C2F2` 半径 59/96、左右白点半径 54/96。

**新增设计预览工具** `tool/preview_app_widget.py`：使用真实素材（同一批 PNG 图标、同一组渐变色值、
同一套字号）渲染全部档位，并将「内容是否放得下」作为**硬性失败**（退出码 1）。
该工具在编码前即发现 7 处排版问题（顶栏溢出、观测时刻与指标重叠、内容超出卡片高度等）。

**其它**：两个组件 Provider 各自的 `JSONObject.read` 扩展合并为 `WidgetJson.kt`。

---

**Icons are now pre-baked bitmaps**: the widget process has no access to the app's Material icon font, and
RemoteViews supports neither font icons nor vector drawables — which is why earlier revisions fell back to
emoji, whose visual language does not match the panel. `tool/gen_app_widget_icons.py` now renders Flutter's
bundled `MaterialIcons-Regular.otf` to PNGs at build time (13dp and 26dp, 39 icons), so widget icons and the
panel's `Icons.*` share the same glyphs. The name-to-resource map is emitted by the same script
(`WidgetIcons.kt`), and Dart sends names only.

**The logo is now circular.** The source (`mipmap-xxxhdpi/ic_launcher.png`) is not fully transparent outside
its rounded corners — those pixels are semi-transparent black at alpha≈166 — so scaling it down produces a
dark halo on the coloured gradient; and at 192px, cropping to a circle leaves a stair-stepped edge. It is now
redrawn from measured geometry and colours (4× supersampled): `#031F55`→`#011840` background, a `#595959`
centre circle at radius 18/96, two grey rings at 29/96 and 44.5/96, a `#A8C2F2` outer ring at 59/96, and white
dots at radius 54/96.

**New design preview tool** (`tool/preview_app_widget.py`) renders every tier from real assets (the same PNG
icons, the same gradient values, the same type scale) and treats "content does not fit" as a **hard failure**
(exit code 1). It surfaced seven layout problems before any code was written.

**Also**: the two providers' separate `JSONObject.read` extensions were merged into `WidgetJson.kt`.

## [1.6.115] - 2026-09-17

### 🔴 修复「小组件加载失败」：一个方法名用在了不支持该方法的控件上

**故障现象**：桌面组件显示启动器的「加载失败」占位，四档布局全部失效。

**根因**：条件圆点使用 `TextView` 实现，而代码对其调用
`setInt(viewId, "setColorFilter", color)`。该方法**仅存在于 `ImageView`**
（`android.view.View` 与 `android.widget.TextView` 均无此方法），因此运行时抛出
`NoSuchMethodException`，`RemoteViews.apply()` 随之抛出 `ActionException`，
启动器渲染失败占位。

需要强调的是：**RemoteViews 的失败是整块的**，并非「该处样式不生效」——
单个无效调用即导致整个组件不可用。这也是 v1.6.114 之前的版本能够正常显示的原因：
那些版本未使用 `setColorFilter`。

**修复**：改用**更换 drawable** 表达级别色 —— 新增
`aw_dot_{danger,warn,good,tip}.xml` 四张记色圆点，运行时以
`setInt(dot, "setBackgroundResource", …)` 切换。这是 RemoteViews 中唯一可靠的换色手段，
与危险级提示行更换红底同属一种做法。级别名无法识别时回退到中性圆点，
而不是传入 0（传 0 会清除背景，圆点消失）。

圆点颜色为级别原色向白色提亮 35%，与级别文字同值；提亮算法由 `Color.lerp` 改为
**整数分量运算**，以消除浮点表示在边界值上的 1 单位偏差，使 Dart 与 Python 两侧结果
可精确断言。

**同时补强静态检查**：`tool/check_android_res_ids.py` 增加**按目标控件类型**校验
`setInt` 字符串方法名的规则（方法名 → 定义该方法的类：`setTextColor`→`TextView`、
`setColorFilter`→`ImageView`、`setBackgroundResource`→`View`）。
此前该检查只有一份手写的**方法名白名单**，而 `setColorFilter` 恰在其中 ——
名字级别的白名单无法表达「该方法在该控件类型上是否存在」，因而未能拦住此故障。
新规则已用 v1.6.114 的代码验证会报错（3 个调用点、共 15 条）。

**另修**：`compactRows` 外层缺少 `level` 字段，导致 Kotlin 取到空串、小尺寸档的级别颜色
静默丢失；生成脚本 `dot()` 将颜色写死为 `#FFFFFF`，使 `aw_dot_danger.xml` 的注释与实际
渲染颜色不一致（已加自检：注释中声明的颜色必须出现在产物中）。

---

**Symptom**: the home-screen widget showed the launcher's failure placeholder and all four tiers were dead.

**Root cause**: the condition dot was a `TextView`, and the code called
`setInt(viewId, "setColorFilter", color)` on it. That method exists **only on `ImageView`** (neither
`android.view.View` nor `android.widget.TextView` has it), so it threw `NoSuchMethodException`,
`RemoteViews.apply()` threw `ActionException`, and the launcher rendered its failure placeholder.

It is worth stressing that **a RemoteViews failure is all-or-nothing** — not "that bit of styling is lost".
A single invalid call makes the entire widget unusable, which is also why the revisions before v1.6.114
displayed correctly: they never called `setColorFilter`.

**Fix**: severity colour is now expressed by **swapping drawables** — four tinted dots
(`aw_dot_{danger,warn,good,tip}.xml`) selected at runtime with
`setInt(dot, "setBackgroundResource", …)`. In RemoteViews this is the only reliable way to change colour, and
it is the same technique already used to give the danger row a red background. An unrecognised severity falls
back to the neutral dot rather than passing 0 (which clears the background and makes the dot vanish).

The dot colours are the severity colours lightened 35% toward white, matching the severity labels; the
lightening was also changed from `Color.lerp` to **integer component arithmetic** to remove a one-unit
floating-point discrepancy at boundary values, making the Dart and Python results exactly assertable.

**Static checks were strengthened**: `tool/check_android_res_ids.py` now validates `setInt` string method
names **by target view type** (method → defining class: `setTextColor`→`TextView`,
`setColorFilter`→`ImageView`, `setBackgroundResource`→`View`). The previous check used a hand-written
**method-name whitelist**, which happened to include `setColorFilter` — a name-level whitelist cannot express
"does this method exist on this view type", so it could not have caught this failure. The new rule was verified
against the v1.6.114 code, where it reports all 15 violations across three call sites.

**Also fixed**: `compactRows` omitted the outer `level` field, so Kotlin read an empty string and the small
tiers silently lost their severity colours; and the generator's `dot()` hard-coded `#FFFFFF`, leaving
`aw_dot_danger.xml`'s comment disagreeing with the colour it actually rendered (a self-check now ensures the
colour named in a comment appears in the output).

## [1.6.114] - 2026-09-17

### 📱 新增 Android 桌面小组件：天气 + 业余无线电提示（4 档自适应）

主屏组件，显示当前天气与**此刻需要注意的无线电操作事项**，按主屏可用空间自动切换四档布局：

| 档位 | 格子 | 内容 |
|---|---|---|
| 主档 | 3~4×2 | 天气主区（图标、温度、天气现象、今日高低温）+ 指标格 + 通栏建议 |
| 竖长档 | 2×4 | 温度 + 指标 + 堆叠式建议（最接近应用内面板的排布） |
| 紧凑档 | 2×2 | 温度 + 天气现象 + 单条最要紧的建议 |
| 单行档 | 3~4×1 | 一行显示温度、天气现象与一条建议 |

**架构：数据单向推送，组件不自行请求天气。** 和风天气密钥在构建期通过
`--dart-define=QWEATHER_KEY` 注入 Dart 侧，原生侧无法获取 —— 为一个组件在 Kotlin 中
再保存一份密钥会引入额外的泄漏面，且两份密钥不同步时会出现「应用有天气、组件没有」。
更关键的是判定规则：火腿建议的整套逻辑（雷电、大风、低温、高湿、沙尘、大气波导、
灰线）、空气质量分级、逐日预报解析均实现在 `lib/weather.dart`，
在 Kotlin 中重写必然与面板产生分歧，且两处分别看都成立，属难以排查的一类缺陷。
因此由 Flutter 侧（`lib/app_widget.dart`）组装一份**已计算、已本地化**的快照 JSON
推送给原生，原生仅负责渲染。

**字号与颜色层级对齐应用内面板**：提示行的级别色、分隔线透明度、文字弱化方式均取自
面板既有数值。小尺寸档放不下一整句建议，因此 Dart 侧将建议切为逐级变短的若干版本，
由原生按可用宽度选取 —— 切分规则涉及全角冒号与句末标点，属本地化范畴。

---

A home-screen widget showing current weather plus **what needs attention right now**, switching
automatically between four layouts based on available space: a 3–4×2 main tier (weather hero, metric cells,
full-width tips), a 2×4 tall tier (stacked tips, closest to the in-app panel), a 2×2 compact tier, and a
3–4×1 single-row tier.

**Architecture: one-way data push; the widget never fetches weather itself.** The QWeather key is injected
into Dart at build time via `--dart-define=QWEATHER_KEY` and is not available to native code — keeping a second
copy in Kotlin for the widget would add a leak surface, and drift between the two copies would produce
"app has weather, widget does not". More importantly, every rule lives in `lib/weather.dart` (the ham-advice
logic for storms, gales, cold, humidity, dust, ducting and gray-line; AQI grading; daily forecast parsing),
and reimplementing it in Kotlin would inevitably diverge from the panel — with each side looking correct on
its own, which makes such defects hard to diagnose. Flutter therefore composes an **already computed and
already localised** snapshot JSON and pushes it to the native side, which only renders it.

**Type and colour hierarchy follows the in-app panel** (severity colours, hairline opacity, and text
de-emphasis all reuse the panel's existing values). Because the smaller tiers cannot fit a full sentence, Dart
pre-slices each tip into progressively shorter variants and the native side selects by available width — the
splitting rules involve full-width colons and sentence punctuation, which is a localisation concern.

## [1.6.113] - 2026-09-15

### ⚡ 修一个会「越用越卡」的累积性缺陷：APRS-IS 被反复重建 + socket 泄漏
### Fixed an accumulating defect that made the app get slower the longer it ran

**结论：有，而且是可以累积到很严重的卡顿。已经修掉。**

**机制**（三处凑在一起才发作）：

`lib/net/aprs_io.dart` 的 `connect()` 里：

```dart
final sock = await Socket.connect(...);
_sock = sock;             // ← 旧 _sock 引用被覆盖，从未 destroy()
_sub = sock.listen(...);  // ← 旧 _sub 被覆盖，从未 cancel()
```

而 `_connect()` 会**无条件**调用 `_connectAprsIs()`，后者**没有「已连接」检查**。
于是：

1. 只要有一条**已启用但连不上**的链路（未绑定设备、设备没开机、被设备冲突拦下…），
   重连定时器就会一直按 8→16→32→60 秒重试；
2. 每次重试都走一遍 `_connect()` → `_connectAprsIs()` → **新建一个 TCP 连接**，
   旧 socket 失去引用变成**孤儿**，但**它仍在继续把数据喂给解析管线**；
3. 于是同一条报文被重复处理 N 次，而 **N 随时间增长** —— 跑十分钟就有十几个
   孤儿连接。表现就是**越用越卡**（而且连接数不会自己降下来）。

**触发条件很常见**：数据来源是多选的，用户勾了 TNC 但还没绑设备（或设备没开），
就已经满足条件了。

**修复（四道）**

1. **`AprsIo.connect()` 先静默收掉旧连接再建新的** —— 从源头杜绝孤儿 socket。
   刻意用「静默」（不触发 `onDisconnected`），否则会误报一次断开、再排一次重连。
2. **`_connectAprsIs()` 增加「已经连着就别重建」守卫** —— 重连 tick 不该拆掉
   一条好好的 TCP 连接（那还会重发过滤器与身份帧）。
3. **`_connect()` 只连「当前没连着」的链路** —— 要重试的只是那条掉线的链路。
4. **新增 `_permanentlyDown()`**：把「重试也没用」的链路（未绑定设备 / 平台不支持 /
   被设备冲突拦下）算作「不必再重试」，让重连定时器不再空转。**「没权限」不算** ——
   用户授权后就能连上。

**诚实说明两点**

- 这三处缺陷**在 v1.6.107 就已存在**（我用 `git show v1.6.107:` 核对过 `_sock = sock`
  与 `_connectAprsIs` 的原文），**不是新引入的**；
- 但**我上一版（1.6.112）的修改把暴露面放宽了** —— 修好「断开后永不重连」之后，
  重连不再被任何条件跳过，于是走到这个泄漏路径的机会比以前多。这一版把它堵上了。

**还有一处我在修的过程中自己踩到的坑**（记录在此以免日后重犯）：我先给 `_connect()`
的三条链路都加了 `&& !_permanentlyDown(...)`，结果**一条已有测试立刻失败** ——
`_connectPkwdwpl()` 里那段「记录 `device-in-use` 错误」的代码**再也到不了**，
用户点连接会完全没有反馈。已改成：`_permanentlyDown` **只用于决定要不要再排重连**，
不用来决定要不要尝试连接（它的代价只是几个提前 return，不会空转）。

新增 1 项源码级护栏（`test/tnc_reconnect_guard_test.dart` → 3 项）：断言
`connect()` 必须先收旧连接再赋值、`_connectAprsIs` 必须有「已连着」守卫、
`_connect()` 必须用「未连上」条件包住每条链路、以及 `_allExpectedLinksUp` 必须
把永久失败的链路算作「不用再试」。

---

**Yes — there was, and it could accumulate into serious lag. Fixed.**

`AprsIo.connect()` overwrites `_sock` and `_sub` without releasing the previous values, and
`_connect()`/`_connectAprsIs()` had no "already connected" check. So any enabled link that
stays down (no device bound, radio off, blocked by a device conflict…) made the retry timer
fire every 8→16→32→60 seconds, and **each tick rebuilt the APRS-IS connection**: a new socket
was created while the old one became an orphan that *still fed the parser*. Every packet was
then processed N times, with N growing over time — the app got slower the longer it ran, and
nothing brought the connection count back down.

Four fixes: silently tear down the previous connection before reconnecting (at the source);
skip rebuilding APRS-IS when it is already up; only connect links that are actually down; and
treat "retrying cannot help" links (no device bound / unsupported / device conflict) as
nothing-left-to-do so the retry timer stops spinning. "No permission" is deliberately *not*
treated that way, since the user can fix it.

Two honest notes: these defects are **pre-existing** (verified against v1.6.107, not
introduced now) — but my previous release **widened the exposure** by making reconnection
never skippable, so this release closes the path it opened.

I also hit a real interaction while fixing it and documented it: adding `_permanentlyDown` to
the link-skip condition made an existing test fail, because `_connectPkwdwpl()`'s code that
records the `device-in-use` error became unreachable — leaving the user with no feedback.
`_permanentlyDown` now only decides whether to *schedule another retry*.

---

## [1.6.112] - 2026-09-15

### 🚨 找到「TNC 能发不能收」的真正原因（与 PKWDWPL 无关）
### The actual cause of "TNC transmits but receives nothing" (nothing to do with PKWDWPL)

**先纠正我上一版的判断。** 我把「能发不能收」归因为「TNC 与 PKWDWPL 绑定了同一台
设备、接收字节流被瓜分」。但用户提供的现象推翻了它：**在从未绑定过 PKWDWPL 设备
的情况下，TNC 同样收不到**。那个冲突是真实存在的缺陷（已修），但它**不是**这个
问题的原因。

我用 `git diff v1.6.107 HEAD` 逐文件核对，确认 `lib/tnc.dart`、`lib/kiss.dart`
**一行未改**，`state.dart` 的接收路径（`onLine` / `_wireTnc` / `_onAprsLine`）
也**完全没动** —— 所以问题不在协议层，而在**接收线程死亡之后**的处理。真正的
原因有两处，两者叠加正好构成「能发不能收」：

**① 原生侧：reader 线程死了，socket 引用却没清（`TncManager.kt`）**

reader 线程在只读循环里发现链路断了之后，会推进代次、清空写队列、广播 `closed`
—— 但**没有把 `socket` 置空**。而 `send()` 的校验是：

```kotlin
if (gen <= 0 || socket?.isConnected != true) throw IllegalStateException("链路未连接")
```

`socket` 还在、`isConnected` 还是 true → **校验通过，字节成功入队**。可是写线程
已经在同一时刻因代次不匹配退出了，**队列再也不会有人消费**。

表现就是：每次发射界面都显示成功，实际**一个字节都没出去**；而接收线程早已死掉。
两端都没有任何报错可查。

**② Dart 侧：断开后永不重连（`state.dart` 的 `_wireTnc`）**

```dart
if (!usingTnc && !multiSource) return;   // ← 本意只是「非发射来源断了不必改横幅」
...
if (!_userDisconnected && tnc.config.autoReconnect) _scheduleReconnect();  // 永远到不了
```

这句 `return` 把后面的 `_scheduleReconnect()` 一起跳过了。而**默认配置正好命中
这个条件**（只启用 APRS-IS，`dataSource = aprsis`）—— 于是 TNC 链路一旦断开就
**静默地永不重连**：不写日志（因为日志也在 return 之后）、不改连接状态、不重连。

**为什么这个 bug 这么难查**：症状是「发送正常、接收没了」，且没有任何提示；
排查时最容易怀疑电台、线缆、TNC 参数，而真正的原因是**两个静默失败叠在一起**
（发送假成功 + 重连被跳过）。

**修复**

- reader 线程死亡时**清掉 `socket` / `reader` / `writer` 引用** —— 之后 `send()`
  会如实抛「链路未连接」，而不是假装成功（CAS 成功即证明仍是当前代次，不会误伤
  新建链路）。
- `startReader` / `startWriter` 拿不到输入/输出流时改为 `teardown()`，而不是只广播
  `closed`（否则同样会留下「能发不能收」的假象）。
- `connect()` 里改为**只有链路真的活着才广播 `connected`** —— 否则会显示「已连接」
  而链路是废的。
- `onClosed` 里把「要不要改横幅」与「要不要重连」彻底分开：重连不再被任何条件
  挡住；非发射来源断开时也留一条日志（这是唯一能回溯的证据）。

**回归护栏**：新增 `test/tnc_reconnect_guard_test.dart`，断言 `_wireTnc` 的
`onClosed` 里不得在安排重连之前 `return`（只看代码行、排除注释 —— 注释里会引用
旧写法做说明），以及退出/销毁时必须释放三条射频链路。

---

**First, a correction.** I attributed "transmits but receives nothing" to TNC and PKWDWPL
being bound to the same device. The user's report disproved it: TNC fails to receive **even
when a PKWDWPL device was never bound**. That conflict was a real defect (and is fixed), but
it was not the cause of this.

`git diff v1.6.107 HEAD` confirms `lib/tnc.dart` and `lib/kiss.dart` are **unchanged**, and
the receive path in `state.dart` (`onLine` / `_wireTnc` / `_onAprsLine`) was never touched —
so the fault lies *after* the receive thread dies. Two bugs combine to produce the symptom:

**Android side:** when the reader thread exits after a read error, it advances the generation
and broadcasts `closed` but **leaves `socket` non-null**. `send()` validates
`socket?.isConnected != true`, which still passes — so bytes are enqueued successfully into a
queue whose writer thread has just exited. Every transmit reports success; not a single byte
leaves the device. Nothing errors anywhere.

**Dart side:** `onClosed` contained `if (!usingTnc && !multiSource) return;` — intended only to
skip a banner update for a non-transmit source, but the `return` also skipped
`_scheduleReconnect()`. The default configuration matches that condition exactly, so the TNC
link, once dropped, **silently never reconnects** — no log line (it sits after the return), no
status change, no retry.

The fixes clear the socket references when the reader dies (so `send()` honestly reports
"not connected"), tear down properly when streams cannot be obtained, only broadcast
`connected` when the link is genuinely alive, and separate "should the banner change" from
"should we reconnect" so reconnection can never be skipped — while still logging a dropped
non-transmit link, since that log is the only trace available afterwards.

---

## [1.6.111] - 2026-09-15

### 🔍 全面复查设备机制：又找到 4 个「界面与事实不符」的问题
### Full audit of the device layer: four more cases where the UI contradicted reality

上一版修了「两条链路绑同一台设备」后我做了彻底复查，又发现四处
**同一类根因**的问题 —— 症状都是「界面说的和实际情况不一样」：

**① 设备页手动连接会绕过 AppState，连上却不被记账**

两个设备页都是**直接**调链路对象的 `connect()`（不走 AppState 的自动连接路径），
于是：

- 手动连上后 `_linkUp` 表没更新，而 `connected` 是从它推导的
  （任何 `_setLinkUp` 都会重算）→ 界面**又变回「未连接」**；
- 我上一版加的**设备冲突守卫对设备页完全无效** —— 它只挂在那条不经过设备页的
  路径上。

现在设备页的连接/断开统一回落到 AppState：`guardDeviceConnect()`（连之前问）
+ `adoptDeviceLink()`（连之后记账并启用来源）。TNC 与 PKWDWPL 走同一条路。

**② 横幅会说「未连接 APRS-IS 服务器」，而用户刚连上了别的链路**

横幅原先只能表达「发射来源通不通」。设备页刚连上 TNC、而发射仍走未连接的
APRS-IS 时，界面硬说「未连接」—— 与事实相反。现在有链路在收时显示
「**XX 已连接 · 仅接收（当前发射来源未连接）**」。

**③ 冲突会导致无限重连**

重连判据是「所有已启用的链路都 up」，而被冲突拦下的 PKWDWPL 永远不可能 up
→ 定时器 8→16→32→60 秒无休止重试。现在这类链路被判定为「不可能连上」而跳过
（`blockedByConflict`），两个判断点收口到同一个 `_allExpectedLinksUp`，
避免只改一处又漏。

**④ 退出应用时射频链路没被释放**

`shutdownForExit()` 与 `dispose()` 原先只断 APRS-IS。蓝牙 socket / 串口句柄
不释放会占住电台，**下次打开应用可能连不上**。现在 TNC / 音频 / PKWDWPL
一并断开。

**另外：权限 requestCode 冲突（隔离漏洞）**

`MainActivity` 把 `onRequestPermissionsResult` 转发给**两个** TncManager，
而两边靠 requestCode 认领回调 —— 原先**共用同一个值**，于是在 A 链路请求权限
会把 B 链路尚未完成的请求一并 resolve（用不属于它的结果）。现在两个实例
各有自己的 code（`0x7A31` / `0x7A32`）。

这是我上一版说「参数化通道名就能安全复用」时漏掉的**隐式共享状态**。
隔离真正干净的只有三步：**通道名、socket、requestCode** —— 缺一不可。

**顺带清掉一处死代码**：`syncPkwdwplLink()` 被 `adoptDeviceLink()` 取代后
没有调用者，删掉而不是留着（留着的死代码会让下一个人以为设备页还在用它）。

新增 4 项回归测试（pkwdwpl_test 38 → 41）。

---

**After fixing the shared-device problem, I audited the whole device layer and found four
more issues with one shared root cause: the UI disagreeing with reality.**

Both device pages call the link object's `connect()` **directly**, bypassing AppState's own
connect path. As a result the `_linkUp` ledger was never updated (so `connected` — which is
derived from it — flipped back to false, showing "not connected" again), and the device
conflict guard added in the previous release **did not apply to the device pages at all**,
since it only lived on the path they don't use. Device-page connects now route back through
AppState via `guardDeviceConnect()` and `adoptDeviceLink()`.

The connection banner could only express "is the transmit source up", so connecting a TNC
while APRS-IS remained the transmit source produced "not connected to APRS-IS" — the
opposite of the truth. It now says "**X connected · receive-only (the transmit source is
offline)**" whenever a link is receiving.

A conflict also caused an infinite reconnect loop: the criterion was "every enabled link is
up", and the blocked PKWDWPL could never come up, so the backoff timer retried forever. Such
links are now recognised as un-connectable and skipped, with both decision points funnelled
through one `_allExpectedLinksUp` so a future edit cannot miss one.

Finally, exiting the app only disconnected APRS-IS, leaving Bluetooth sockets and serial
handles open — which holds the radio and can make the *next* launch fail to connect. TNC,
audio and PKWDWPL are now released too.

**Isolation hole:** `MainActivity` forwards `onRequestPermissionsResult` to *both* TncManager
instances, and they claimed their callbacks by request code — which was **shared**. A
permission request from one link would resolve the other's pending request with results that
were not its own. Each instance now has its own code. This is precisely the kind of **implicit
shared state** I missed when claiming that parameterising the channel name made reuse safe:
isolation actually requires the channel name, the socket **and** the request code.

---

## [1.6.110] - 2026-09-15

### 🚨 修复：TNC 与 PKWDWPL 绑定同一台设备，会把接收数据「瓜分」——表现为 TNC 能发不能收
### Fix: TNC and PKWDWPL bound to the same device split the received data — TNC transmits but receives nothing

**这是我上一版（1.6.108）引入的问题，责任在我。**

1.6.108 新增 PKWDWPL 时，我特意给两条链路做了**独立通道**，理由是「共用一个 socket
会互相拆连接」。这个判断本身没错，但**我漏掉了另一半**：既然两条链路能各自独立地
连，它们就能各自连到**同一台设备**上 —— 而这时：

| 连接方式 | 会发生什么 |
| --- | --- |
| 串口（Windows / Linux） | 两个句柄都能打开（共享模式），读到的字节**各拿一部分** |
| 蓝牙 SPP（Android） | 第二条 RFCOMM 连接**顶掉**第一条 |

两者的症状完全一样：**发送正常，接收没了**（或收得残缺）。而且因为发送走得通，
从界面上根本看不出原因 —— 只会看到「台站不上图了」。你自己去查的话，最容易怀疑的
是电台、线缆、TNC 参数，恰恰不会想到是另一条链路在抢字节。

**新增三道防护：**

1. **设备列表里禁止重复绑定**：TNC 与 PKWDWPL 的设备页会把「已被另一条链路占用」
   的设备标灰并写明原因，点不动。
2. **连接时的守卫**（防止旧配置绕过上一条）：
   - **TNC 优先** —— 两条链路指向同一台设备时，TNC 连接会先把 PKWDWPL 断开让出
     设备（TNC 是发射链路，不能让它失效），并写进日志说明原因；
   - PKWDWPL 连接时遇到冲突则**拒绝连接**，错误码 `device-in-use`。
3. **两处设备页顶部显示红色冲突警告**，把「能发不能收」的成因直接写在界面上。

**如果你已经踩到了**（1.6.108 / 1.6.109 上 TNC 收不到报文）：升级到本版即可；急于恢复
也可以先取消勾选「数据来源 → PKWDWPL」，或在设备页解绑 PKWDWPL 的设备。

新增 3 项回归测试：冲突识别、非冲突不误报、冲突时 PKWDWPL 必须被拦在「发起连接之前」
（断言错误码是 `device-in-use` 而不是底层的连接失败，否则说明守卫没生效）。

---

**This was introduced by my own change in 1.6.108, and it is on me.**

When PKWDWPL was added, I deliberately gave the two links **separate platform channels**,
reasoning that sharing one socket would make them tear down each other's connection. That
reasoning was right, but **I missed the other half**: if the links connect independently,
they can also independently connect to the *same device* — and then:

| Connection | What happens |
| --- | --- |
| Serial (Windows / Linux) | Both handles open (shared mode) and the incoming bytes are **split between them** |
| Bluetooth SPP (Android) | The second RFCOMM connection **displaces** the first |

Both produce the same symptom: **transmit works, receive is gone** (or only partial). And
because transmitting still works, nothing in the UI points at the cause — you just see
stations stop appearing. When investigating, the obvious suspects are the radio, the cable
and the TNC parameters, not another link quietly taking the bytes.

**Three layers of protection were added:** the device list now refuses to bind a device that
another link already holds (greyed out, with the reason stated); a connection-time guard
backs that up (TNC takes priority and disconnects PKWDWPL first, while a conflicting PKWDWPL
connection is refused with `device-in-use`); and both device pages show a red conflict warning
at the top, so the cause is written on the screen rather than left to guesswork.

---

## [1.6.109] - 2026-09-15

### 🔘 主页按钮加大 + 允许「只收不发」的纯接收配置 / Bigger home buttons + receive-only setups allowed

**1. 主页「手动上报」按钮加大**

这是主页最高频的动作，原来只有 34px 高、11 号字，在手机上偏小。

- 高度 **34 → 44**（44 是 Material 的最小可点区域，手指不容易点偏）
- 字号 **11 → 13**、图标 15 → 18、字重加粗
- 「连接」按钮同步调整 —— 两个按钮并排，一大一小会显得很怪
- 加回归测试 `test/home_buttons_layout_test.dart`：在 320dp 窄屏下断言**不溢出**
  且高度 ≥ 44，并锁住 13 号字（改小会让测试失败，避免被无意改回去）

**2. 可以只留 PKWDWPL 一条来源了（纯接收）**

上一个版本（1.6.108）把「只剩只读来源」当成配置错误**挡掉了** —— 理由是怕
信标/消息/网关空转而界面看不出来。**这个判断是错的，本次放开**：拿电台当
纯接收机用（挂机收台站、记台账）完全合理，那时应用依然完整可用（地图、
台账、距离方位都在），只是不发射。

放开后必须处理一个真问题：`connected` 的真实含义一直是「**发射链路**可用」
（全应用的 `if (connected)` 守卫都只服务于发射：信标、消息、ack、保活），
所以只读模式下它必须是 `false` —— 否则会直接引发误发射。但界面又不能因此
显示「未连接」（报文其实一直在收）。因此新增两个明确的 getter 把这个区别
写进类型里：

| getter | 含义 | 只读模式下的值 |
| --- | --- | --- |
| `connected` / `txSourceUp` | 发射链路可用（能不能发） | **false** |
| `rxActive` | 任一已启用链路在收（有没有在工作） | **true** |
| `readOnlyMode` | 没有任何可发射的已启用来源 | **true** |

界面据此显示「**只读接收中 · 本机不会发射任何报文**」+ 已收航点数，而不是
「未连接」；「手动上报」按钮**置灰**并把文案改成「只收不发」（不隐藏：位置
突然少一个按钮会让人找不到，置灰+说明反而直接回答了「为什么发不出去」）；
系统通知栏同样显示「只读接收」而不是「未连接」。

顺带修掉一个多来源下的计数漏报：通知栏原来用 if/else 二选一显示链路计数，
同时开 APRS-IS 与 PKWDWPL 时会漏掉一条，现在改为分别追加。

新增 5 项测试，其中「只读模式下依然拒绝发射」与「`connected=false` 但
`rxActive=true`」两条是这次改动最要紧的护栏。

The manual-beacon button is the most used action on the home page, yet it was only
34px tall with an 11px label. It is now 44px tall (Material's minimum touch
target) with a 13px bold label, and the adjacent connect button matches so the
pair stays visually even. A layout regression test asserts no overflow on a 320dp
screen and locks the 13px size.

**Receive-only setups are now allowed.** The previous release treated "only a
read-only source remains" as a misconfiguration and blocked it. That was wrong
and has been reverted: using a radio purely as a receiver (logging stations
without ever transmitting) is entirely reasonable, and the app stays fully
functional for it. The subtlety is that `connected` has always meant "the
*transmit* link is up" — every `if (connected)` guard serves transmitting only —
so under a receive-only config it must stay `false`, or the app would try to
transmit. The UI therefore distinguishes the two states through `txSourceUp`,
`rxActive` and `readOnlyMode`, showing "receive-only · this device transmits
nothing" plus the waypoint count instead of "disconnected", greying out the
beacon button with a matching label, and passing the same wording to the system
notification. A multi-source counting bug in the notification (an if/else that
dropped one link's stats) was fixed in passing.

---

## [1.6.108] - 2026-09-15

### 🔗 新增「PKWDWPL」数据来源（Kenwood 航点语句，只收不发）/ New data source: PKWDWPL (Kenwood waypoints, receive-only)

数据来源从 3 条变 4 条：**APRS-IS / TNC / 音频 / PKWDWPL**。前三条都要求
报文是 APRS（KISS 帧里的 AX.25），而 Kenwood 电台还能把**收到的台站**从
PC / GPS 端口以 NMEA 明文吐出来（`$PKWDWPL,...`，共 14 个字段）。这类输出
以前在本应用里完全没有入口 —— 现在把它接成一条独立链路，台站直接上图。

**刻意做成「只读」**（这是与其余三条最大的区别，代码里有两道防线）：

- Kenwood 的航点语句是**电台单向输出**的，链路上没有任何可发的报文，
  因此 `dataSource`（发射来源）永远不会是 `pkwdwpl`；界面上也不给它发射圆点，
  即使旧配置里把它存成了发射来源，加载时也会回落到 APRS-IS。
- 它单独开一条**独立通道**（蓝牙 SPP / 串口，与 TNC 各连各的设备），
  两条链路可以同时开着互不干扰 —— 共用通道会互相拆掉对方的连接
  （原生 `TncManager` 只维护一个 socket，所以那是必然的）。
- 最后一条来源不允许取消勾选，且**不能只剩只读来源**：否则信标 / 消息 / 网关
  全部成了空转，而界面上看不出异常（想单用它记台账请用同作者的 PKWDWPL Lite）。

**解析**（`lib/pkwdwpl.dart`，纯 Dart）：

- NMEA XOR 校验和（用 NMEA 0183 权威示例 `$GPGGA` 交叉验证算法本身）。
- 度分 → 十进制：`3954.98` = 39°54.98′ = **39.9163°**；分值 ≥ 60 判为语句损坏。
- 字段数有 **10 / 11 / 12** 三种（第 8 / 9 / 11 字段常为空），所以按固定下标硬取
  是错的 —— 那会把字段少的**整条丢掉**，而里面就有校验和正确的正常语句。
  改为左锚定 + 正则定位日期 + 右锚定呼号/图标。
- 呼号格式校验（补 XOR 查不出字符换位：`BI4PGN1-1` 与 `BI4PGN-11` 校验和相同）。
- 默认**不丢**校验不符的句子（只标注 + 记日志），可在设备页打开严格模式。
  本地线缆上的不符多半是固件格式与手册有出入，整条丢弃会让界面「什么都不显示」，
  反而更难排查。

**分帧**（蓝牙回调不按行对齐）：一条语句可能被切成两三块、一次回调也可能挤进好几条。
写测试时抓到一个真 bug：超长垃圾行溢出缓冲后，只清缓冲**不够** ——
那条行的剩余字节会继续累积，于是下一条正常语句被拼上垃圾尾巴
（收到 `A$PKWDWPL,X`，校验和必然不符，而线路其实是好的）。现在溢出后进入
「重新同步」状态，丢掉字节直到看见 `$`（NMEA 语句只可能以 `$` 开头）。

新增 31 项测试（`test/pkwdwpl_test.dart`），期望值取自 BI7NOR 采集的**真实语句**。

The data sources went from three to four: **APRS-IS / TNC / audio / PKWDWPL**. The
first three all carry APRS inside AX.25 frames, while Kenwood radios can also
print the stations they hear as plain NMEA on the PC/GPS port
(`$PKWDWPL,...`, 14 fields) — output this app previously had no way to read.

It is deliberately **receive-only**, enforced in two places: the radio only ever
writes those sentences, so `dataSource` is never `pkwdwpl` (the UI shows no
transmit dot, and an old config storing it as the transmit source falls back to
APRS-IS on load). It gets its **own platform channel** so TNC and PKWDWPL can both
stay connected to different radios — sharing one channel would make them tear down
each other's socket. The last enabled source can never be a receive-only one.

Parsing lives in `lib/pkwdwpl.dart`: NMEA XOR checksum (cross-checked against the
authoritative `$GPGGA` example), degrees-and-minutes conversion
(`3954.98` → **39.9163°**, minutes ≥ 60 treated as corrupt), tolerance for the
10/11/12-field variants that real captures show (hard-coded indices would drop
whole valid sentences), callsign format validation (XOR cannot catch character
transpositions), and a configurable strict mode. The line splitter — which the
test suite caught a real bug in — now resynchronises on `$` after an oversized
garbage run instead of gluing its tail onto the next valid sentence.

---

## [1.6.107] - 2026-09-15

### 🌐 新增网关（iGate）+ 数据来源改为**多选** / New: gateway (iGate) + multi-select data sources

**数据来源可以同时开几条了。** 这是一个刻意的语义分工，写在代码注释里以免日后
被改坏：

- `enabledSources` = **同时连接哪几条链路**（多选）。几条链路一起收报文，
  收到的都进同一条解析管线。
- `dataSource` = **发射走哪一条**（仍然单选）。所有与发射有关的判断
  （txPath / 67 字符限长 / 群聊禁用 / 射频信标 / 保活帧）都还用它，
  因此这部分逻辑在多选改造中一行未改。
- 为什么发射不能也多选：同一个呼号从两条链路发出去会造成重复报文
  （射频上还白占一次时隙），ack 也会回两次。
- 界面上每条来源是一行复选框 + **实时连通状态点**，右侧圆点指定「发射来源」。
  最后一条来源不允许取消勾选（全关掉应用就什么都不收，而界面不会有任何提示）。
- 单选的旧配置会自动迁移（把旧值当成唯一启用项），升级后不会「什么都没启用」。

**网关**（把射频收到的报文送上 APRS-IS，需要同时启用 APRS-IS 与一个射频来源）：

- **RF→IS**：自动加上 `qAr`（单向）/ `qAR`（双向）与你的呼号标识来路，
  去掉中继上的 `*`（那是本机听到的本地观察，不属于报文本身）。
- **防环**（这一段最容易出错、也最致命）：含 `TCPIP*`/`TCPXX*` 的报文说明
  它本来就来自互联网；含 **q 构造**的说明已被别的网关注入过 —— 两种都绝不
  再送回 IS，否则同一条报文会在互联网上无限增殖。
- **去重**：同一帧会经不同中继路径多次到达，30 秒窗口内只注入一次，
  否则 IS 上会出现多条一模一样的报文（看起来像网关在刷屏）。
- **IS→RF**（可选，默认关，**会真实发射**）：只转「发给最近在射频上听到过的
  台站」的点对点消息；位置/天气这类广播不转（转了只会占满信道，这也是多数
  网关被投诉的原因）。用到射频时按配置剥掉所有互联网专有路径项再接上本机中继。
- 网关逻辑全部是**纯函数**（`lib/igate.dart`），26 项测试覆盖环路防护、
  q 构造、去重窗口、「听到过」列表过期等。写测试时当场抓出两个真 bug：
  ① 只丢 q 构造本身、**漏掉了它后面的网关呼号**（会被当成中继留在报文里，
  凭空多出一个不存在的 digipeater）；② `A>:x` 这种没有目的呼号的畸形报文
  会被放行灌进 IS。

The data sources are now **multi-select**. `enabledSources` decides which links are
connected at once (all their packets feed one pipeline); `dataSource` still decides
which one **transmits**, so every transmit-related rule (txPath, the 67-character
limit, group chat, RF beacon, keepalive) was left untouched. Transmit cannot be
multi-select because sending one callsign over two links duplicates packets (and
wastes an RF slot). The gateway relays RF→IS with proper `qAr`/`qAR` tagging,
**loop protection** (packets carrying `TCPIP*`/`TCPXX*` or a q-construct are never
sent back to IS), 30-second de-duplication of the same frame arriving via different
digipeaters, and optional IS→RF message gating limited to stations recently heard
on RF. All of it lives in pure functions with 26 tests — which immediately caught
two real bugs: the gateway callsign following a q-construct was being kept as a
digipeater, and malformed packets with no destination were passed through.

### 🧹 设备页再收拾：默认一屏只看三件事 / Device page tidied further

上一版拆成三页后，概览页仍然平铺了 6 张卡片，其中「自检结果」与「日志」又高又
不常看，把最常看的「通不通」顶到了需要滚动的位置。现在：

- **默认可见**：① 数据来源（多选 + 发射来源）② 网关 ③ 每条链路的状态行
  ④ 两个子页入口
- **折叠**：链路自检、链路日志（点标题展开）
- 链路状态卡里每条来源一行（名称 · 发射标记 · 地址/设备 · 收帧数），
  多选时不会混淆是哪条在收
- 日志按来源**分段显示**（APRS-IS / TNC / 音频各一段并各自可复制），
  多选时混在一起会把「收不到」的排查彻底变成猜谜

After splitting into three pages, the overview still stacked six cards, and the
tall-but-rarely-needed self-test and log pushed “is my link up?” below the fold.
Now only the data source, gateway, per-link status and the two entries are visible
by default; self-test and logs are collapsible folds. Link status has one row per
enabled source, and logs are grouped per source (each copyable) so a multi-source
setup stays debuggable.


## [1.6.106] - 2026-09-14

### 🔴 真正修好「蓝牙 TNC 只能接收、不能发射」（Android）/ The actual fix for “Bluetooth TNC receives but will not transmit” (Android)

上一版（1.6.105）我只做了兼容性对齐和几个新能力，**没有修好这个问题** —— 因为
真正的根因在 Dart → 原生的**字节数组类型**上，而且它把错误吞得一点痕迹都没有。

**根因**：发送路径是 `Dart → MethodChannel → Kotlin → BluetoothSocket`。
Flutter 的 `StandardMessageCodec` 对字节数组有**两条不同的编码分支**：

| Dart 侧类型 | 编码标记 | Kotlin 侧拿到的 |
|---|---|---|
| `Uint8List` | `_valueUint8List` | **`byte[]`** ✅ |
| `List<int>` | `_valueList` | `ArrayList` ❌ |

我们的 `Kiss.escape()/dataFrame()/paramFrame()/commandFrame()` 全部返回
`List<int>`（`final out = <int>[]`），于是 Kotlin 侧
`call.argument<ByteArray>("data")` 拿到 **null** → 抛 `NO_DATA`。而
`invokeMethod` 的失败是**异步**抛出的，被包在同步 `try/catch (_) {}` 里 ——
**完全静默**。所以表现就是：收得到（接收方向我们写了
`raw is Uint8List` / `raw is List` 双容错）、发不出去、而且毫无提示。
桌面串口走 `dart:io` 的 `writeFrom(List<int>)`，不做类型转换，所以只有
Android 蓝牙中招 —— 这也是它一直没被发现的原因。APRSdroid 是 Kotlin 直接
持有 `OutputStream`，**根本没有跨语言编解码这一层**，不可能踩这个坑。

**修法（用类型钉死，不靠「记得转换」）**：
- `Kiss` 四个组帧函数改为返回 `Uint8List`；初始化串的字节同样处理；
- `TncTransport.send` 签名改为 `Uint8List` —— 以后任何地方再传 `List<int>`
  会**编译失败**；
- 发送失败不再吞掉：原生失败经 `onTxFailed` 上报，写入链路日志
  （设备页可见），Kotlin 侧的错误信息也带上「期望 ByteArray，实际收到 X」；
- **修正上一版「发射自检」的误报**：它此前直接看 `txFrames++`（发送后
  无条件自增），字节全丢了也报「已写入」。现在改为等链路层回话
  （`Future` + 400ms），有错就如实报失败。

**回归测试**（`test/tnc_send_type_test.dart`、`test/tnc_tx_selftest_test.dart`）：
用**真实的 `StandardMessageCodec`** 复现两条编码分支的差异，并断言
`Kiss.*` 的返回类型必须是 `Uint8List`；另一个用假传输层断言「字节没出去时
自检必须报失败」。这样这条坑再被踩到会立刻测试失败。

Last release only added compatibility tweaks and new capabilities — it did
**not** fix this, because the real cause is the *byte-array type* crossing
Dart → platform, and it swallowed every error silently. `StandardMessageCodec`
encodes `Uint8List` as `byte[]` but `List<int>` as `ArrayList`; our KISS
builders returned `List<int>`, so Kotlin's `call.argument<ByteArray>("data")`
got `null` → `NO_DATA` — and since `invokeMethod` fails **asynchronously**,
the synchronous `try/catch (_) {}` hid it completely. Hence: receives fine
(the receive path tolerates both types), transmits nothing, no error shown.
Desktop serial uses `writeFrom(List<int>)` with no such conversion, which is
why only Bluetooth was affected. APRSdroid holds the `OutputStream` directly in
Kotlin and has no cross-language codec layer at all. The fix pins the type at
compile time (`Kiss` returns `Uint8List`, `send(Uint8List)`), surfaces write
failures through `onTxFailed` into the link log, and corrects the previous
release's TX self-test, which had been reporting “written” even when every byte
was dropped.


## [1.6.105] - 2026-09-14

### 🎛 设备设置页重构：一个「什么都有」的页面 → 按问题分层的三页 / Device settings refactor: one catch-all page → three pages organised by the question you are asking

原来一页里堆了：数据来源、TNC 绑定、9 项 KISS 参数、射频行为、链路自检、
音频入口、链路日志 —— 最常做的事（看当前链路通不通）要划过一屏参数才能看到，
调参时又要来回滚。现在按「使用者的问题」拆开：

- **设备（概览）**：数据来源 + 当前链路只读摘要 + 链路自检 + 按来源自动切换的日志
- **TNC 设备与参数**：绑定/扫描/连接/重启、初始化串、KISS 参数、发射自检、射频行为
- **音频**：声卡链路的参数与 WAV 文件模式
- 连接页与设置首页的入口不变（`DeviceSettingsPage` 仍指向概览页），因此用户
  习惯的路径没有被改动；变的只是「进去以后不再迷路」。
- 顺带修掉：概览页此前**只显示 TNC 日志**，音频模式下看不到任何链路日志。

The old page mixed the data source, TNC binding, nine KISS parameters, RF
behaviour, self-test, the audio entry and the link log, so the most common task
— “is my link up?” — required scrolling past a screenful of parameters. It is
now split by the question you are asking: **Devices (overview)**, **TNC device &
parameters** and **Audio**, with the log following the active source (previously
the audio link had no visible log at all).

### 💬 群聊重构：协议层收口成一个状态机 / Group chat refactor: the protocol now goes through a single parser

群聊是 APRS 之上的自订协议（群呼号广播 + 发往群主的私信命令）。原实现把协议
判定散在四个函数里，各自 `startsWith` + **按固定长度 `substring`** 取值。这类
写法会实实在在产生 bug，本次修掉的四处：

- **同一语义两处判断**：群内 `【JOIN】` 与私信 `JOIN_CONFIRM` 是同一件事，却写在
  两个分支里 —— 只补一处就漏另一处。现在统一由 `GroupProto.parse` 解析一次，
  按 `GroupKind` 分派。
- **建群后群主自己不在群成员里**：`createGroup` 把**所有人（含群主）**都置为
  `pending`，而收件人只取 `joined` —— 于是群主自己都收不到群消息。现在群主立即
  `joined`。
- **点了「同意加入」却没进群**：`sendJoinConfirm`/`sendLeave` 只发包、不更新本地
  状态，成员表里自己一直停在 `pending`。现在本地状态与发包同时更新。
- **重复送达导致重复提示**：同一帧可能经多路径送达（同时连 APRS-IS 与射频、或经
  iGate 回环），同一次「确认加入」会反复插系统消息、反复弹通知；而邀请每次收到
  都弹一次确认框。现在协议消息 2 分钟内去重，邀请只对首次弹窗，成员状态不变时
  不再重复提示。
- 另外：群名/群呼号在源头校验（空、含冒号/换行、超长会破坏 APRS 报文结构或让
  AX.25 地址被截断）；建群后会明确回执邀请发给了几人。
- 新增 `lib/group_chat.dart`（纯协议，12 项回归测试），并把上面每个 bug 都钉住。

The group chat is a custom protocol on top of APRS messages. Its parsing was
spread across four functions using `startsWith` and **fixed-length `substring`**
slicing, which produced four real bugs — all fixed and covered by tests: the same
semantic was parsed in two places (`【JOIN】` vs `JOIN_CONFIRM`); `createGroup`
marked **everyone including the owner** as `pending` while recipients only
include `joined`, so the owner missed their own group's messages;
`sendJoinConfirm`/`sendLeave` sent the packet but never updated local state, so
“I accepted but I am not in the group”; and duplicate delivery (multi-path or
iGate loop-back) re-inserted system messages and re-opened the invite dialog.
Protocol messages are now de-duplicated for two minutes, invites only prompt on
first receipt, and group names/callsigns are validated at the source.

### 📡 蓝牙 TNC「能收不能发」：逐字节比对参考实现 + 补齐 APRSdroid 的能力 / Bluetooth TNC “receives but will not transmit”: byte-level comparison and the missing APRSdroid capability

拿 APRSdroid 与 direwolf 的源码逐项核对后，**先排除**了几处常见嫌疑：KISS 帧
格式、写后 `flush`、以及「KISS 载荷是否含 FCS」（`kiss.c` 明确写“not including
the FCS”，我们本来就不含，空中 HDLC 才加）。随后做了三件有实际意义的事：

- **地址 C 位对齐参考实现**：direwolf 组帧时目的地址 SSID 字节为
  `0x80|0x60 = 0xE0`（C 位 = 1），源地址为 `0x60`（C 位 = 0）；我们此前对所有
  地址都写 `0x60`。现已按角色区分。**说明**：direwolf 自己的注释也说「APRS 里
  四种组合都有人用、大家都忽略它」，所以这是兼容性对齐，不敢保证就是根因。
- **新增「TNC 初始化串」**（等价 APRSdroid 的 `kiss.init`，支持多行 + 行间延时）
  —— 这是我们此前**完全没有**的能力，也是「能收不能发」最值得先试的一招：
  不少蓝牙/串口 TNC 模块上电停在命令模式，要先收到 `KISS ON`/`RESTART` 才会
  进入 KISS 转发。
- **KISS 参数改为默认不下发**：APRSdroid 默认一个参数帧都不发，而我们连上就强推
  TxDelay/P/SlotTime/TxTail/FullDuplex —— 推错值会让 TNC 在共享信道上一直退避
  而不发射。现在默认不推（可在设备页显式打开），需要时仍可手动下发一次。
- **新增「发射自检」**：向 TNC 写一帧状态包（不含坐标，不会挪动 aprs.fi 上的
  位置），把「没连上 / 帧超限 / 格式错 / 写失败 / 写成功但电台不发射」区分开，
  并直接给出下一步（试初始化串、查 TxDelay）。

Byte-level comparison against APRSdroid and direwolf ruled out the usual
suspects first (KISS framing, `flush` after write, and whether the KISS payload
carries the FCS — `kiss.c` says “not including the FCS”, which is what we do).
Three substantive changes followed: the destination address C bit now matches the
reference (`0xE0` for destination, `0x60` for source — though direwolf's own
comment notes APRS ignores it, so this is compatibility, not a proven root
cause); a **TNC init string** (the `kiss.init` equivalent we were missing) is now
supported with per-line delays; KISS parameters are **no longer pushed by
default** (pushing wrong TxDelay/Persistence can make a TNC back off forever);
and a **TX self-test** now separates “not connected / frame too long / bad format
/ write failed / written but not transmitted”.

### ⏱ 修复「倒计时结束没有发射」（音频 / TNC）/ Fixed: the countdown finished but nothing was transmitted (audio / TNC)

射频来源的自动发射被 `canAutoBeacon` 门控在「射频信标」开关之后（默认关），
但倒计时 UI 只判断 `beaconEnabled/connected/myHasFix` —— 于是**倒计时一路走到 0
却什么也不发射，界面也从不说原因**。现在把「是否会发射」收敛成一个条件
`rfBeaconEnabled`，倒计时与自动发射共用它：不会发射时显示「射频信标未开启」
并在设置页给出「一键开启」（仍保持显式授权，不会偷偷开始发射）。四个界面
（设置页/地图胶囊/沉浸页/首页）全部一致。附 4 项回归测试。

Automatic transmission on an RF source is gated behind the “RF beacon” switch
(off by default), but the countdown only looked at `beaconEnabled/connected/
myHasFix` — so it ran to zero and nothing happened, with no explanation. Whether
we will transmit is now a single condition (`rfBeaconEnabled`) shared by the
countdown and the transmitter: when it cannot transmit, the UI says “RF beacon is
off” and offers a one-tap enable (still an explicit user action). All four
surfaces (settings, map chip, immersive page, home) agree.

### 🔤 APRS-IS 聊天文本过长提示 / Long-message warnings for APRS-IS chat

射频侧一直有 67 字符上限提示，APRS-IS 侧**完全没有**长度预检 —— 长文本看起来
发出去了，对方却解析不出来（或服务器整包丢弃）。现在把「太长」按后果分成两种：

- **超 67 字符（规范上限）**：多数客户端仍能读，属于「可能解析不出来」→ 发送前
  弹窗确认，而不是硬拦；
- **整包超 512 字节（APRS-IS 单行上限）**：服务器可能整包丢弃、连报头都送不到
  → 直接拦下并说明还差多少字节。
- 输入框旁新增实时计数器（字符 / 整包字节），打字过程中就能看到自己在逼近哪条线；
- 校验用的是**实际发出的正文**（译发时是译文），避免「拿原文校验放过超长译文」。
- 新增 `lib/msg_limit.dart`（7 项回归测试）。

The RF side had a 67-character limit; APRS-IS had **no** length check at all, so
long text appeared to send but could not be parsed (or was dropped by the
server). Oversize is now split by consequence: over the 67-character spec limit
warns and asks for confirmation; a packet over the 512-byte APRS-IS line limit is
blocked outright with the exact number of bytes to trim. A live counter next to
the input shows characters and packet bytes while typing, and validation uses the
text that will actually be sent (the translation, when translating).


## [1.6.104] - 2026-09-14

### 📻 新增数据来源「音频（声卡 TNC）」：用麦克风/扬声器收发 AFSK 1200 / New data source: Audio (soundcard TNC) — AFSK 1200 over mic/speaker

数据来源从两个变成三个：APRS-IS（互联网）、TNC（KISS over 蓝牙/串口）、
**音频（AFSK 1200 / Bell 202）**。音频链路与 TNC 一样是「经电台上空」的射频
来源，因此共用同一套约束：目的呼号 `APALOC`（不加 `TCPIP*`）、单条消息 67 字符
上限、禁用群聊广播、自动周期发射需显式打开「射频信标」（默认关），并且
**发射前先听信道（CSMA）**，不与其它台站抢时隙。

- **协议层是纯 Dart 的**（`lib/afsk.dart`）：Bell 202 调制（1200/2200Hz、
  相位连续）、NRZI、HDLC 位填充、CRC-16/X.25（FCS）、一比特窗复数相关解调 +
  数字锁相（DPLL）。收发数据都走**与另两个来源完全相同的解析管线**，
  所以台站上图、消息收发、过滤、成就不会出现「音频模式下不工作」的分叉。
- **音频 I/O 零新增依赖**：Android 用原生 `AudioRecord`/`AudioTrack`
  （优先 UNPROCESSED 音源绕开 AGC/降噪）；Windows 用 `dart:ffi` 直调系统
  自带的 winmm（`waveIn`/`waveOut`）；Linux/macOS 暂无实时后端，改用 WAV 文件模式。
- **WAV 文件模式**：导入一段录音离线解码（现场没接上音频线也能事后分析），
  或把报文导出成 WAV 再由外部设备播放发射。Android 导出到「下载/APRSlocusAudio」。
- **半双工**：发射期间不喂解调器（否则会把自己的报文当外来报文收一遍，
  还会打乱 DPLL 锁定），丢弃的字节数在音频页可见。
- **Android 后台采集**：前台服务按需声明 `microphone` 类型（Android 14+ 必须，
  否则切后台就被系统掐断麦克风），并新增 `RECORD_AUDIO` 等权限。
- i18n：新增 100+ 键 × 6 种语言（简体/繁体/英/日/印尼/西）。

The data source list grows from two to three: APRS-IS, TNC (KISS over
Bluetooth/serial) and **Audio (AFSK 1200 / Bell 202)**. Audio is an on-air
source like TNC, so it shares the same rules: `APALOC` destination (no
`TCPIP*`), the 67-character message limit, no group broadcast, automatic
beaconing behind an explicit “RF beacon” switch (off by default) and
**listen-before-transmit (CSMA)** so it never grabs a slot from another station.

- The protocol layer is **pure Dart** (`lib/afsk.dart`): Bell 202 modulation
  (1200/2200 Hz, phase-continuous), NRZI, HDLC bit stuffing, CRC-16/X.25 and a
  one-bit-window complex-correlation demodulator with a digital PLL. Decoded
  packets enter **exactly the same pipeline** as the other two sources, so
  stations, messages, filters and achievements cannot silently break in audio mode.
- **No new dependencies for audio I/O**: Android uses native `AudioRecord` /
  `AudioTrack` (UNPROCESSED source first, to bypass AGC/noise suppression);
  Windows calls the built-in winmm (`waveIn`/`waveOut`) through `dart:ffi`.
  Linux/macOS fall back to the WAV file mode.
- **WAV file mode**: decode a recording offline, or export a packet as audio to
  be played by an external device. On Android it lands in Downloads/APRSlocusAudio.
- **Half duplex**: the demodulator is fed nothing while transmitting, otherwise
  the app would receive its own packet and disturb the PLL lock.
- **Android background capture**: the foreground service declares the
  `microphone` type on demand (required from Android 14), plus `RECORD_AUDIO`.

### 🔍 新增「链路自检」：TNC 与音频都能一键分层排查 / New “Link self-test” for both TNC and audio

射频链路出问题时，用户看到的只有「连不上 / 收不到」，原因却横跨协议、平台、
权限、设备、接线好几层。自检把每一层变成一条**可独立判断**的结论：

- **协议回路**（不需要接电台）：KISS 转义 + AX.25 编解码 + FCS 校验；
  音频侧还会真的做一次「调制 → 解调」端到端比对。
- **平台与权限**：后端是否可用（winmm / native）、录音权限是否已授予。
- **实时收发**：采集是否真的有 PCM 数据上来；扬声器能否播出测试音（1200Hz，
  **不发射报文**）；WAV 写入→读出→解调回路。
- **测试发射**：发一条**状态**报文（`>` 开头，不含坐标）—— 不会把台站在
  aprs.fi 上挪到某个坐标，但足以在对方/网关的原始报文里确认链路真的通了。
  这是真实发射，界面上有醒目提示。

When an RF link fails, all the user sees is “cannot connect / nothing
received”, while the cause may sit in the protocol, the platform, permissions,
the device or the wiring. The self-test turns each layer into an independently
judgeable result: protocol loops that run **without a radio** (KISS escaping,
AX.25 framing, FCS, and a real modulate→demodulate round trip for audio),
platform/permission probes, a live capture probe, a speaker test tone
(1200 Hz, **no packet transmitted**) and a WAV write→read→decode loop. The
“test transmit” action sends a **status** packet (no coordinates), so it proves
the link without moving your station on aprs.fi.

### ✅ 交叉验证：用一份独立实现校验调制解调 / Cross-verified against an independent implementation

「自己编、自己解」最容易把同一个理解错误两头都掩盖掉，所以另写了一份独立的
Python 参考实现（`tool/afsk_reference.py`，暴力时钟搜索 + FCS 裁决）互相校验，
并把它生成的录音（含噪声、直流偏置、+25Hz 频偏、静音）固化为回归测试
（`test/reference/afsk1200_reference.wav`）。**这套校验当场抓出一个真 bug**：
NRZI 变号被写在了逐采样循环里（应为每比特一次），等效于在 0 比特期间发出
近奈奎斯特的噪声 —— 两边都解不出任何帧。修正后双向校验通过。

A pure-Dart modem is easy to “self-verify” wrongly, so a completely separate
Python reference implementation (`tool/afsk_reference.py`) cross-checks both
directions, and its generated recording (with noise, DC offset, +25 Hz offset
and silence) is committed as a regression fixture. **It caught a real bug
immediately**: the NRZI toggle was applied per sample instead of per bit, which
emits near-Nyquist noise during 0 bits and made the signal undecodable.


## [1.6.103] - 2026-09-13

### 🔴 修复：消息小红点有时候不会消除 / Fixed: the unread badge sometimes would not clear

这是一组相互关联的缺陷，根因是**未读数靠手动 `++` 维护**，
与「已读时间点」是两套状态，必然脱节。已改为**派生值**（单一真源）。

- **读完群聊不消**：`markGroupRead` 只写已读时间点、**漏了重算未读**
- **群消息根本不加角标**：收消息时是 `if (!isGroupMsg) unreadMessages++` ——
  于是群消息要等别的操作触发重算才**突然冒出**，而读了又消不掉
- **正看着的会话来消息**：私聊只在**点开时**标一次已读（群聊是每次重建都标），
  所以开着会话时收到的消息会一直计为未读，必须退出再进
- **大小写**：APRS 呼号大小写不敏感，但已读键与统计键来源不一致，
  会出现「已读写在 A 键、统计时看 B 键」—— 永不消除
- 现在的行为（每一条都有回归测试，且验证过「测试能真的抓出对应 bug」）：
  - 未读数**统一由一次重算得出**，收消息/标已读/切会话都会重算
  - **正在看的会话不计未读**；离开后重新计入
  - 呼号统一归一化比对；已读之后到达的消息仍计未读，旧消息不再一直红着
- This is a cluster of related defects with one root cause: the unread count was kept
  by hand (`unreadMessages++`) alongside a separate “last read” timestamp, so the two
  drifted apart. It is now a **derived value** with a single source of truth: reading a
  group never recalculated the badge; incoming group messages never incremented it (so
  the badge appeared late and then would not clear); a private chat was only marked read
  **once on open** (groups were marked on every rebuild), so messages arriving while you
  were looking at the chat stayed unread until you left and re-entered; and callsigns were
  compared case-sensitively even though APRS callsigns are case-insensitive, so the read
  mark could be written under one key and looked up under another. Now one recalculation
  produces the count, the **currently open conversation is excluded**, and callsigns are
  normalised. Every rule has a regression test, and each test was verified to actually
  fail when the corresponding bug is reintroduced.

## [1.6.102] - 2026-09-13

### 🐛 群聊翻译不可用（与「数字被误判」同根） / Group chat translation was broken — same root cause as numbers being misjudged

- **现象**：群里翻译任何消息都失败，最后提示「所有免密钥接口都不可用」
- **根因**：中文界面下目标语言就是中文，而群聊消息本来就是中文 →
  接口返回的内容与原文相同 → 而上一版把「译文＝原文」**当成失败并自动跳到
  下一个接口** → 三个候选都「失败」→ 报错。**数字、呼号、坐标同理**。
- **修法**：
  - 「译文与原文相同」**不再算失败、不再跳接口**，只作为一个标记
  - 界面不再把原文再抄一遍，而是如实说明：
    「译文与原文相同 · 可能无需翻译，或该接口未能翻译」
- **不在群聊里加「发送前翻译」**：群里多位成员、对方语言不唯一，强做会发错（仍然只有私聊有该开关）
- Symptom: translating any message in a group chat failed with “all keyless endpoints
  failed”. Root cause: with a Chinese UI the target language is Chinese and the group
  messages are already Chinese, so the provider echoed the source — and the previous build
  **treated “translation == original” as a failure and jumped to the next provider**, so all
  three candidates “failed”. **Numbers, callsigns and coordinates hit the same path.**
  Fixed as it should have been: an echoed result is **no longer a failure and no longer
  switches providers**; it becomes a flag, and the UI says so honestly (“Translation is
  identical to the original · may need no translation, or the provider failed to
  translate”) instead of repeating the original text. “Translate before sending” stays
  **off for group chats** (several members, no single other language).

### 🔢 无需翻译的内容不再请求接口 / No pointless requests for content that needs no translation

- 新增**预检**：纯数字 / 坐标 / 标点符号 / emoji / 纯呼号（如 `BG7LZQ-9`）
  **直接使用原文，连请求都不发** —— 省额度，也不再拿到无意义的 echo
- 自动翻译在预检阶段就跳过这类消息
- 你主动长按点「翻译」时，若内容无需翻译，会明确提示
  「该内容无需翻译（数字 / 符号 / 呼号）」，而不是没反应
- Adds a **pre-check**: pure numbers, coordinates, punctuation, emoji and bare callsigns
  (`BG7LZQ-9`) **use the original text without any request at all**, saving quota and
  avoiding meaningless echoes. Auto-translate skips such messages at the pre-check, and if
  you explicitly long-press → translate on them, the app says “Nothing to translate here
  (numbers / symbols / callsigns)” instead of silently doing nothing.

### 🔧 顺带修正 / Also fixed

- 翻译**我发出的**内容时会把源语言（我的语言）明确传给接口，
  使 MyMemory 这类「要求指定源语言」的接口也能用上
- 提示文案不再断言「原文已是目标语言」——同样相同的结果也可能是接口没翻，
  现在的措辞两种可能都包含
- When translating **your own** content the source language (yours) is now passed
  explicitly, so providers that require it (MyMemory) become usable; and the hint no
  longer asserts “already in the target language”, since an identical result may equally
  mean the provider did not translate.

## [1.6.101] - 2026-09-13

> 📌 本版专注把**翻译真正做得可用**：免密钥接口从 1 个变成一整套候选链，
> 并堵住「接口返回原文却被当成翻译成功」这个会让人误以为功能坏掉的漏洞。
>
> This release focuses on making translation **actually work**: a single keyless
> endpoint becomes a whole candidate chain, and an endpoint echoing the source text back
> is no longer accepted as a successful translation.

### 🔍 实测结论：没有单一可靠的免密钥接口 / Measured reality: no single keyless endpoint is reliable

本版首先是把各接口**实测**了一遍（结论已写进代码注释）：

- **Google 公开端点**：质量好，但会被限流（实测 429 / 拦截页）
- **MyMemory**：官方免密钥，但本质是**翻译记忆库** —— 实测 `en→ja` 返回
  `hello-world`、`en→ko` 返回 `Hello World`，即**原文照抄**
- **LibreTranslate 公共实例**：已要求 API Key，且语言列表里**没有中文**
- **Lingva 公共实例**：三个全 403/500，已停服
- **百度**：可达、语种码正确，标准版即支持印尼语（`id`）

因此本版不再找「更可靠的免费接口」（不存在），而是靠工程手段提高可靠性。

- This version starts by **measuring** each endpoint (findings are recorded in code
  comments): Google's public endpoint is rate-limited (observed 429), MyMemory is a
  **translation memory** that echoes the source back (`en→ja` → `hello-world`), public
  LibreTranslate instances now demand an API key and often lack Chinese, and the Lingva
  instances are all dead (403/500). Baidu is reachable with correct language codes and
  supports Indonesian (`id`) even on the standard tier. So instead of hunting for a
  “more reliable free endpoint” (there isn't one), reliability is engineered in.

### 🔀 接口从 4 个增到 7 个，默认改为「自动」 / 7 providers now, with Automatic as the default

- 可选：**自动**（默认）/ Google 公开端点 / MyMemory /
  **LibreTranslate（可自建）** / Google Cloud / 百度 / 自定义
- **「自动」按 Google 公开 → MyMemory → LibreTranslate 依次尝试**，
  取第一个真正翻译成功的结果 —— 这是可靠性的主要来源
- **LibreTranslate 支持自建**（填实例地址 + 可选密钥），并会读 `/languages`
  **探测该实例的真实语种范围**，避免发出注定 400 的请求
- 每个接口在设置里都标出**已知限制**（如「Google 公开端点可能被限流」、
  「MyMemory 无匹配语料时返回原文」）—— 不写清楚的话，用户只会以为应用坏了
- 自动模式下显示**本次实际使用的接口**

- Choices are now: **Automatic** (default), Google's public endpoint, MyMemory,
  **LibreTranslate (self-hostable)**, Google Cloud, Baidu and Custom. **Automatic tries
  Google-public → MyMemory → LibreTranslate** and keeps the first real translation, which
  is where the reliability comes from. LibreTranslate can be **self-hosted** (instance URL
  plus optional key) and its `/languages` endpoint is queried to **detect the instance's
  actual language coverage**, avoiding requests bound to fail with 400. Every provider
  shows its **known limits** in settings (e.g. “Google's public endpoint may be
  rate-limited”, “MyMemory echoes the source when it has no match”) — without that, users
  just assume the app is broken. In Automatic mode the provider that was **actually used**
  is shown.

### ✅ 译文有效性校验：裆住「返回原文」的假成功 / Rejecting the “echoed source” fake success

- 完全相同的输出（忽略大小写/标点/空白）**判为未翻译**
- 目标是非拉丁文字（中/日/韩/泰/阿/俄）却只回 ASCII 字母 → **判为未翻译**
- **指定单一接口时同样校验**：否则用户看到「翻译＝原文」还以为成功了
- 判定失败时**自动尝试下一个接口**，而不是把假结果展示出去
- 已用真实 MyMemory 响应验证：`hello-world` 被正确识破
- To make this concrete: identical output (ignoring case, punctuation and whitespace) is
  **treated as untranslated**; a non-Latin target (Chinese/Japanese/Korean/Thai/Arabic/
  Russian) that comes back as pure ASCII letters is **treated as untranslated**; and the
  same validation applies **even when a single provider is selected**, otherwise
  “translation == original” would look like success. On rejection the next candidate is
  tried instead of showing a fake result. Verified against a live MyMemory response.

### 🌐 语言名称国际化与语言码正确性 / Localized language names and correct language codes

- 语言名现在**跟随界面语言**：中文界面显示「日语」，英文界面显示 “Japanese”
  （15 种语言 × 6 个界面语言）—— 之前永远显示各语言的自称
- **阿拉伯语等 RTL 名称单独包 Directionality**：不处理的话标点在混排时会跳到错误一侧
- 语言码**按接口分别映射**（`zh-TW` 在百度是 `cht`、Google 是 `zh-TW`、
  LibreTranslate 是 `zt`、MyMemory 是 `zh-TW`），并用单测锁住三点：
  同一接口内**无冲突**（否则反向解析歧义）、**简繁必须区分**、形状合 BCP-47
- **百度错误码 → 人话**（58001 语种不支持、54001 签名错误、54003 频率限制、
  54004 余额不足等）—— 原来只招数字码，用户无从下手
- **语种不支持 → 可行动提示**：百度 58001 / Google 400 Invalid Value /
  LibreTranslate 不支持语种统一归类，提示「可改用自动或其它接口」，
  而不是用一条 400 把问题搪塞过去
- Language names now **follow the UI language** (a Chinese UI shows 「日语」, an English
  UI shows “Japanese”; 15 languages × 6 UI languages) instead of always showing
  endonyms, and **RTL names such as Arabic are wrapped in a Directionality** so punctuation
  does not jump sides when mixed. Language codes are **mapped per provider** (`zh-TW` is
  `cht` on Baidu, `zh-TW` on Google, `zt` on LibreTranslate), pinned by tests for no
  collisions within a provider, Simplified/Traditional being distinct, and BCP-47 shape.
  **Baidu error codes are translated into plain language** (58001 unsupported direction,
  54001 bad signature, 54003 rate limit, 54004 no balance) because raw numbers give users
  nothing to act on, and **an unsupported language becomes an actionable hint** (“try
  Automatic or another provider”) rather than a bare 400.

## [1.6.100] - 2026-09-13

> 📌 本版包含：蓝牙 TNC 数据来源（含完整 KISS 控制）、聊天翻译（**默认免密钥免费接口**）、
> 发送前把输入译成对方语言、双向翻译与对照显示、聊天日期分界线，
> 以及「中文外泄」与「译文不显示」两个修复。
>
> This release covers the Bluetooth TNC data source (with full KISS control), chat
> translation (**free keyless endpoint by default**), translating your own input into the
> other party's language before sending, two-way translation with contrast display, chat
> date dividers, and two fixes: leaked Chinese text and translations not showing up.

### 📻 新增数据来源：蓝牙 TNC（含完整 KISS 控制） / New data source: Bluetooth TNC with full KISS control

- 此前只能从 **APRS-IS（互联网）** 收发报文。现在「连接」页与「设备」页都能在
  **APRS-IS / TNC** 之间切换数据来源，TNC 模式下报文直接经蓝牙 TNC 与电台收发
- **设备绑定**：Android 走原生经典蓝牙 SPP（RFCOMM）——列出已配对设备、绑定、连接、
  解除绑定、重启链路；Windows / Linux / macOS 走串口 TNC（COM 口 / `/dev/ttyUSB*`）。
  绑定结果会记住，下次启动直接带出
- **完整 KISS 控制**：TXDELAY、TXTAIL、PERSISTENCE、SLOTTIME、FULLDUPLEX、
  信道（KISS 端口）、SETHARDWARE 厂商命令、帧长上限、射频中继路径、
  RETURN 回到命令模式、重启链路；单位换算（ms ↔ 10ms）在数据层完成，界面上直接写 ms
- **安全开关**：射频发射需持照操作，所以 **TNC 模式下默认不会自动发射位置信标**，
  必须在设备页手动打开「允许射频信标」；自动回复 ACK 也可关闭
- **射频适配**（不是把 APRS-IS 的写法换个通道）：
  - 不再发送 `>APRSlocus CONNECT` 保活帧（射频上播客户端版本号毫无意义、只占信道）
  - 不再带 `TCPIP*` 路径（那是 IP 网关的路径项，射频中继不识别）
  - 位置/消息报头改用 `APALOC,<中继路径>`，中继路径可配置
- **消息限制**：射频信道是共享资源，TNC 模式下——
  - 单条消息限 **67 字符**（APRS101），输入提示与说明条会直接写明，超长在源头拦下
  - **群聊广播不可用**（一次邀请就占大量时隙，且群呼号在射频上收不到回应），
    入口保留但会解释原因
- **协议实现全部在 Dart 侧**（`lib/kiss.dart`）：KISS 转义/组帧、AX.25 UI 帧编解码。
  原生层只搬字节 —— 协议只有一份实现、可单元测试，将来加串口或 KISS-over-TCP
  无需重写，也无需为了协议改动而发版
- **单元测试**：新增 `test/kiss_test.dart`（30 例）—— 转义边界、半帧/跨块拼接、
  地址字段位移与 SSID、UI 帧字节序、中继过滤、中文 UTF-8 往返、单位换算

- Until now packets could only flow over **APRS-IS**. Both the Connection and Device
  pages can now switch the data source between **APRS-IS and TNC**, where packets go
  straight through a Bluetooth TNC to your radio. Android uses native classic Bluetooth
  SPP (RFCOMM) — list paired devices, bind, connect, unbind, restart the link — while
  Windows / Linux / macOS use a serial TNC (COM port / `/dev/ttyUSB*`). The bound device
  is remembered across launches. **Full KISS control** covers TXDELAY, TXTAIL,
  PERSISTENCE, SLOTTIME, FULLDUPLEX, channel (KISS port), vendor SETHARDWARE command,
  frame-size limit, RF digipeater path, RETURN-to-command-mode and link restart; unit
  conversion (ms ↔ 10 ms) happens in the data layer, so the UI speaks milliseconds.
  Because transmitting requires a licence, **RF beaconing is off by default in TNC mode**
  and must be enabled on the Device page; auto-ACK can likewise be turned off. The radio
  path is genuinely adapted rather than re-routed: no `>APRSlocus CONNECT` keep-alive
  frames (a client version string on air is pure channel occupancy), no `TCPIP*` path
  entry (that is an IP-gateway token digipeaters ignore), and headers become
  `APALOC,<digi path>` with a configurable path. Messaging is limited accordingly —
  **67 characters** per message (APRS101), shown up front and enforced at the source,
  and **group broadcasts are unavailable** (one invite burns a lot of slots and group
  callsigns get no answers on air); the entry point stays visible and explains why.
  The whole protocol lives on the Dart side (`lib/kiss.dart`) — KISS framing/escaping
  and AX.25 UI encoding — while the native layer only moves bytes, so there is one
  implementation, it is unit-tested, and future serial or KISS-over-TCP transports need
  no protocol rewrite or release. Adds `test/kiss_test.dart` (30 cases) covering escape
  boundaries, split/partial frames, address shifting and SSID, UI byte order, digipeater
  filtering, UTF-8 round-trips for Chinese text and unit conversion.
---

---

### 🌐 修掉 TNC 功能里的中文外泄 / Fixed Chinese leaking through in the TNC features

- 根因：`connInfo` 以前存的是**中文字符串**，界面侧靠
  `localizedConnectionInfo()` 把中文当哨兵再映射回 l10n —— TNC 新增的一批
  状态串没登记进那张映射表，于是**所有语言下都漏出中文**
- 现改为**结构化连接状态**（`ConnPhase` + `ConnStatus`），文案在状态层按当前
  语言直接生成，不再有任何哨兵映射；与先前 `beaconPhase` 的做法一致
- 同时把 TNC 的**机器错误码**（`open-write-failed` 等）换成可读文案，
  而不是把内部串抛给用户（例如 Windows COM 口被占用会明确提示）
- 新增 14 个连接状态/错误文案键 × 6 语言

- Root cause: `connInfo` used to hold a **Chinese string**, and the UI mapped it
  back to l10n with `localizedConnectionInfo()` using Chinese text as a sentinel. The
  batch of TNC status strings was never registered in that table, so **Chinese showed
  up in every language**. It is now a **structured connection state** (`ConnPhase` +
  `ConnStatus`) that renders in the current language directly, with no sentinel mapping
  left — matching the existing `beaconPhase` approach. TNC **machine error codes**
  (`open-write-failed`, …) are also turned into readable text instead of being thrown
  at the user raw (e.g. an occupied Windows COM port now says so). Adds 14 connection
  status/error keys × 6 languages.

---

### 🔤 聊天翻译 / Chat translation

- **长按任意消息** → 弹出操作面板：翻译 / 显示原文 / 复制原文 / 复制译文
  （原来是长按直接复制，没有翻译入口）
- **会话右上角新增翻译入口**（带已翻译条数角标）：面板内选该会话的
  **目标语言**、开关**自动翻译**、一键清除本会话译文；也能直接跳到翻译设置
- **设置页新增「翻译设置」**，支持三家接口：
  - **Google** Cloud Translation v2（API Key）
  - **百度**翻译开放平台（App ID + 密钥，`sign = MD5(appid+q+salt+key)`）
  - **自定义**接口：URL / GET 或 POST / 请求头 JSON / 请求体模板
    （`{text}` `{from}` `{to}` 占位符）/ 结果字段路径（如
    `data.translations.0.translatedText`）
- 页面内提供**测试翻译**按钮：三家接口都要用户自己申请凭据，配完立刻能验证
- 细节考虑：
  - 译文**不落盘**（翻译是查看时的加工，不是消息本身），但结果缓存落盘 ——
    同一句话不会重复计费
  - 语言码**按接口分别映射**（Google 用 `zh-CN`、百度用 `cht`/`jp`），
    避免把接口方言散落到 UI
  - 自动翻译只翻**对方发来的**消息，且**按会话**独立开关
  - 翻译会把文本发往第三方，设置页有隐私提示
- 仓库无 `crypto` 依赖，`MD5` 为自研实现，已用 **RFC 1321 标准向量**与
  11 组独立生成的跨块边界向量锁住（`test/translate_test.dart`，14 例全过）

- **Long-press any message** to get an action sheet: translate / show original /
  copy original / copy translation (previously long-press just copied). A **new
  translate entry sits in the conversation header** with a badge showing how many
  messages are translated; its sheet sets the conversation's **target language**,
  toggles **auto-translate**, clears this conversation's translations and links to the
  settings. **Settings gains a “Translation settings” page** covering three providers:
  **Google** Cloud Translation v2 (API key), **Baidu** Translate (App ID + secret,
  `sign = MD5(appid+q+salt+key)`) and a **custom** endpoint (URL, GET/POST, JSON
  headers, body template with `{text}`/`{from}`/`{to}`, and a result path such as
  `data.translations.0.translatedText`). A **test translation** button is included
  because all three providers need credentials the user must obtain themselves.
  Translations are deliberately **not persisted** (translating is a view-time
  operation, not part of the message) while the result cache is, so the same sentence
  is never billed twice; language codes are **mapped per provider** (Google `zh-CN` vs
  Baidu `cht`/`jp`) instead of leaking provider dialects into the UI; auto-translate only
  handles **received** messages and is toggled **per conversation**; and the settings
  page warns that text is sent to a third party. With no `crypto` dependency in the
  repo, MD5 is implemented here and pinned by the **RFC 1321 vectors** plus 11
  independently generated block-boundary vectors in `test/translate_test.dart`
  (14 cases, all passing).

> 📌 该条目位于 `tnc` 分支，**尚未发版**。发版时请把标题改为版本号并与主分支合并。
>
> This entry lives on the `tnc` branch and is **not released yet**. Rename it to a version
> number and merge into `main` when you ship it.

---

### ⚡ 翻译默认走免费接口（无需任何密钥）/ Translation works out of the box on a free endpoint

- 新增 **免费接口** 并设为**默认**：使用 Google 翻译网页端同款公开端点，**不需要
  API Key**，装好即可翻译 —— 不必先去申请 Google / 百度的凭据
- 该端点支持自动识别源语言，**识别结果同样用于学习「对方的语言」**
- 长文本会被拆成多段返回，已按段**全部拼接**（只取第一段会得到半截译文，已用单测锁住）
- 免费端点可能被限流、被墙或随时变动，因此：失败时**自动回退** MyMemory
  （同样免密钥，但它要求明确源语言，故仅在源语言已知时使用），
  仍失败则给出「可改用 Google / 百度 / 自定义」的明确提示，而不是静默输出空译文
- 需要更高配额或稳定性时，仍可在设置里换成自带密钥的 Google / 百度，或自定义接口

- A **free endpoint** was added and made the **default**: it uses the same public endpoint
  as Google's web translator, so **no API key is required** and translation works right
  after install — you no longer have to apply for Google/Baidu credentials first. It
  supports auto-detection, and the detection result is used to learn “their language”
  too. Long text comes back split into segments and is now **fully joined** (taking only
  the first segment yields a truncated translation — pinned by a unit test). Because free
  endpoints can be rate-limited, blocked or changed at any time, a failure **falls back to
  MyMemory** (also keyless, but it requires an explicit source language, so it is only
  used when the source is known) and otherwise tells you to switch to Google/Baidu/custom
  rather than silently returning an empty translation. If you need more quota or
  stability, you can still switch to Google/Baidu with your own key or a custom endpoint.

### ✉️ 发送前翻译：把自己的输入译成对方的语言再发出 / Translate your own input before sending

- 输入栏新增**译发按钮**：把当前输入译成**对方的语言**，并显示**发送前预览**
  （「将发送：…」+ 译成什么语言），确认后再按发送
- 会话翻译设置里可开**「发送前翻译成对方的语言」**（默认关）：开启后直接按发送
  会先翻译再发出 —— **默认关闭是有意的**，因为它改变了真正发到空中的内容
- 发送会**如实记录实际发出的译文**（`AprsMsg.sentAs`），气泡里以「已按对方语言发出：…」
  标出。与「对照翻译」不同：那是查看时的加工（可重复、可换语言），
  这是**已经发生的事实**，所以独立保存、不随目标语言变化而消失
- 两处防误发：
  - **改字即让旧译文失效** —— 否则会出现「改了内容却发出去旧译文」，射频上不可撤销
  - **译文超长不发送**：射频 67 字符上限按**译文**判定（原文 60 字符通过、
    译文 80 字符被对端丢弃是最典型的静默失败）；译完即提示，不让用户白打一遍字
- 翻译失败时**不发原文**：否则会把对方看不懂的内容发出去
- 仅私聊提供该开关：群聊有多个成员，对方的语言不唯一

- The input bar gains a **translate button** that renders your text in **their language**
  with a **pre-send preview** (“Will send: …” plus the target language) for confirmation
  before you tap send. A **“translate into their language before sending”** switch (off by
  default) lives in the conversation's translation settings; it is **off on purpose**
  because it changes what actually goes on air. The text that was really transmitted is
  recorded verbatim (`AprsMsg.sentAs`) and shown in the bubble as “Sent in their language:
  …”. Unlike the contrast translation — a view-time operation you can redo or re-target —
  this is **a fact that already happened**, so it is stored separately and never disappears
  when the target language changes. Two safeguards against sending the wrong thing:
  **editing the text invalidates the old translation** (otherwise you would change your
  text and transmit the previous translation, which is irreversible on air), and **an
  over-long translation is not sent** — the radio's 67-character limit is checked against
  the **translation** (a 60-character original passing while an 80-character translation
  gets dropped is the classic silent failure), reported right after translating. If
  translation fails, the original is **not** sent, so the other side never receives text
  they cannot read. The switch is offered for one-to-one chats only, since a group has
  several members with no single “their language”.

### 🔄 翻译改为双向：可翻成「对方的语言」 / Two-way translation: translate into the other party's language

- 会话翻译设置从单一「目标语言」改为**两个方向**：
  - **我的语言** —— 对方发来的消息翻成它（读别人的话）
  - **对方的语言** —— 我发出的消息翻成它（预览「对方会读到什么」）
- **对方的语言会自动学出来**，不用用户手填：接口在 `from=auto` 时都会回传识别结果
  （Google 的 `detectedSourceLanguage`、百度的 `from`），翻译过对方几条消息后
  自动回填并落盘；也仍可手动指定
- 长按面板会标明方向（「对方发来」/「我发出」）与目标语言；
  对方语言未知时，对自己发的消息会明确提示而不是硬翻（翻了往往是同一种语言）

- The conversation translate sheet now has **two directions** instead of one target
  language: **My language** (messages from the other side are translated into it) and
  **Their language** (your own messages are translated into it — a preview of what they
  will read). **Their language is learned automatically**: every provider returns the
  detection result when `from=auto` (Google's `detectedSourceLanguage`, Baidu's `from`),
  so after a few incoming messages it is filled in and persisted; manual override still
  works. The long-press sheet shows the direction (“received”/“sent”) and the target
  language, and when their language is still unknown your outgoing messages say so
  instead of being translated blindly (which usually means translating into the same
  language).

---

### 📖 对照翻译 / Side-by-side contrast display

- 译文不再只是替换原文，而是**与原文同屏对照**：气泡里原文在下、分隔线以上标注
  「译给我看 / 对方将读到 + 语言名」、下方是译文
- 会话设置里可关掉「对照显示」，改为只显示译文（原文仍可长按查看）
- 分隔线上的语言标签让「这段是译文、且翻成了什么语言」一眼可辨

- Translations are no longer a replacement but shown **alongside the original**: the
  bubble keeps the original text, a divider labels the direction and language name
  (“for me” / “what they read”, plus the language), and the translation follows below.
  Contrast display can be turned off per conversation to show only the translation
  (long-press still reveals the original). The language tag on the divider makes it
  obvious that the lower block is a translation and into which language.

---

### 📅 聊天日期分界线 / Date dividers in conversations

- 会话、群聊与消息瀑布流的前面均按天插入**日期分界线**：今天 / 昨天 /
  「2026年9月11日 周五」（各语言各自的日期与星期格式）
- 分组按**视觉顺序**而非数组下标判断：「该天最早一条」的上方才是日期真正变换处；
  按下标递增比较会把分界线插错位置。此逻辑已用 12 例单测锁住
  （含跳月、跳年、闰日号相同等边界）

- One-to-one chats, group chats and the message feed now insert a **date divider** per
  day: Today / Yesterday / “2026-09-11 Fri”, formatted per language. Grouping is decided
  by **visual order**, not array index — the divider belongs above the earliest message
  of each day, and comparing indices in order would place it wrongly. The logic is
  pinned by 12 unit tests covering month/year rollovers and same-day-of-month cases.
---

---

### 🐛 修复：翻译成功后界面不显示 / Fixed: translation succeeded but nothing showed

- **根因**：只有**消息瀑布流**的气泡渲染了译文块，**会话/群聊气泡漏了** ——
  状态里确实拿到了译文（长按面板也会变成「重新翻译」），但气泡里永远不显示，
  看上去像「翻译功能没反应」
- 现两个气泡都渲染译文块；并加了一条**源码级防回归测试**
  （断言 `_bubble` 与 `_feedBubble` 都调用 `translationBlock`）——
  这类「编译通过、无异常、界面静默少一块」的漏接只能靠测试挡住。
  该测试已验证「删掉译文块时会精确失败」
- 另修两个会造成「看起来没翻译」的问题：
  - **默认「我的语言」现在跟随界面语言**（以前固定回落 zh，中文界面下把中文译成中文
    = 原文照抄，看起来像没翻译）
  - **接口未配置时给出可操作引导**：长按面板会显示提示，且「翻译」按钮直接变成
    「翻译设置」带你过去，而不是发一次注定失败的请求
- 新增 `test/chat_translate_ui_test.dart`（16 例）：译文块的对照/隐藏/翻译中/失败/无译文
  与方向标签、两个气泡的接续、会话键与消息指纹、双向目标语言解析

- **Root cause**: only the **message feed** bubble rendered the translation block; the
  **conversation/group bubble did not**. The state really held the translation (the
  long-press sheet even switched to “Translate again”), but nothing ever appeared in the
  bubble, making the feature look dead. Both bubbles now render it, and a
  **source-level regression test** asserts that `_bubble` and `_feedBubble` both call
  `translationBlock` — this class of “compiles, no exception, silently missing UI” can only
  be caught by a test. The test was verified to fail precisely when the block is removed.
  Also fixed two issues that made translation look broken: **“my language” now defaults to
  the UI language** (it used to fall back to zh, so a Chinese UI translated Chinese into
  Chinese — verbatim, looking like nothing happened), and **an unconfigured provider is
  now actionable**: the long-press sheet explains it and turns the translate action into
  “Translation settings”, instead of firing a request that is bound to fail. Adds
  `test/chat_translate_ui_test.dart` (16 cases) covering the contrast/hidden/pending/
  failed/absent states, the direction tag, both bubbles, conversation keys and message
  fingerprints, and two-way target resolution.
---

## [1.6.98] - 2026-09-13

### 🏅 授予 BA7KSM「开发人员」/ BA7KSM granted the Developer badge
- `members.json` v45：BA7KSM 以**开发人员**（`developer`）身份加入 `developers` 名单，
  官网会员卡 / 荣誉墙推送后即可见（**无需发版**）
- App 侧同步登记**离线兜底**（`_seedDefaults`），断网时徽章同样显示 ——
  否则未拉到 `members.json` 前该徽章会被整条跳过
- 关于页「代码贡献」新增 **翻译 · BA7KSM** 一行；同时补齐官网三语贡献者块与
  README 三语致谢名单
- 新增 1 个文案键 × 6 语言（`codeContributionTranslation`）

- `members.json` v45: BA7KSM joins the `developers` list with the **Developer** badge
  (`developer`); the website member card and honor wall pick it up right after the push
  (**no release needed**). The app also registers an **offline fallback** so the badge shows
  without network — otherwise the whole badge is skipped until `members.json` arrives. The
  About page's “Code contributions” card gains a **Translation · BA7KSM** row, and the
  website contributor blocks plus the three README thanks-lists are updated. Adds 1 message
  key × 6 languages (`codeContributionTranslation`).

## [1.6.97] - 2026-09-13

> 📌 本版**包含 v1.6.96 的全部改动**（该版本未单独发版），以下一并列出。
>
> This release also **includes everything from v1.6.96**, which was never published on its own.

### 🏅 荣誉墙：显示每枚徽章的「获得条件」 / Honor wall: how to earn each badge
- 荣誉墙的每一枚徽章新增一行 **「获得条件」**（**未点亮的也显示**）——
  此前只显示诗意描述，想知道「怎么拿到」只能去官网
- 条件来自 `members.json` 的 `honors[].criteria`，与官网 `badge.html` **同一数据源**，
  所以官网改了条件、App 下次启动即同步（**无需发版**）
- 回退链与徽章名 / 描述一致：**该语言 → 英文 → 中文基准**；
  **三者都没有时整行隐藏**（不留空白行）
- **离线可用**：8 枚徽章的三语条件已内置为兜底，与官网口径一致
- 已点亮徽章同样显示（与官网一致，便于回顾自己的来路）
- 新增 1 个文案键 × 6 语言（zh / zh-TW / en / ja / id / es）

- Every badge on the honor wall now shows a **“How to earn”** line — **including locked
  badges**, which previously showed only a poetic description and left you to visit the
  website to find out how to get one. Criteria come from `honors[].criteria` in
  `members.json`, the **same source as the website's `badge.html`**, so edits there reach the
  app on next launch **without a release**. The fallback chain matches the badge
  name/description (**this language → English → Chinese baseline**), and the whole line is
  hidden when none is available rather than leaving a blank row. The eight badges' criteria
  ship as an offline fallback, and unlocked badges show them too.

### 📡 台站面板：新增「APRS.tv」查看 / Station panel: APRS.tv lookup
- 快捷操作区新增 **APRS.tv** 按钮，点击**弹出底部面板**选择入口：
  - **详情页** → `aprs.tv/info/<呼号>`
  - **在地图上查看** → `aprs.tv/?call=<呼号>`
- 两个入口不是同一件事（一个是台站资料页、一个是地图定位），所以**不直接跳转**，
  先让用户选；面板每行还显示实际链接（去掉 `https://` 前缀），便于核对
- 呼号用**完整呼号（含 SSID）**，与 aprs.fi 查询一致 —— APRS 服务靠 SSID 区分同一
  操作员的多个设备（如 `BG7ABC-9` 车载台 / `BG7ABC-7` 手持）
- 新增 3 个文案键 × 6 语言（zh / zh-TW / en / ja / id / es）

- The quick-actions row now has an **APRS.tv** button that opens a **bottom sheet** with two
  entry points: **Station page** (`aprs.tv/info/<call>`) and **View on map**
  (`aprs.tv/?call=<call>`). They are not the same destination, so the app asks rather than
  guessing; each row also shows the actual URL (with the `https://` prefix stripped) for
  verification. The **full callsign including SSID** is used, matching the aprs.fi lookup —
  APRS services rely on the SSID to tell an operator's devices apart
  (e.g. `BG7ABC-9` mobile vs `BG7ABC-7` handheld).

## [1.6.95] - 2026-09-13

### 🌏 首次启动向导：不再默认勾选「中国」 / Setup wizard: no longer pre-selects China
- **接收范围**改为**默认不勾选任何国家/地区**。不勾选 = **不做限制、接收全部台站**
  —— 原先默认 `['CN']` 会让**海外用户开箱只见中国台站**，得自己找到设置去改
- 向导里的**说明文案**相应改写，明确「勾选要接收的国家/地区；不勾选则接收全部台站」

- The **receive range** now starts with **no country/region selected**. Nothing selected means
  **no restriction — all stations are received**. The previous default `['CN']` meant
  **users outside China saw only Chinese stations** out of the box. The wizard's explanatory
  text was rewritten accordingly.

### 🔀 「其他台站」开关前移到国家列表之前 / “Other stations” moved above the country list
- 该开关是「**是否也接收未勾选国家的台站**」的总开关，而国家列表有 **25 项** ——
  原位置在列表**底部**，要滑很久才看得到
- **向导与设置页两处**都把它移到了国家列表**上方**

- This switch controls whether stations from **unselected** countries are also received, yet it
  sat **below** a **25-item** country list. It now appears **above** the list, in **both** the
  setup wizard and Settings.

### 🗑️ 删除会话：同时移出会话列表 / Deleting a chat now also removes it from the list
- 修正「删除后行仍在列表里」：**收藏 / 手动联系人**即使一条消息都没有也会出现在会话列表里，
  只删消息它们会继续留着，看起来像没删掉
- 现在删除会话会**一并撤下这两个标记**（`_clearContactFlags`），行确实消失
  - 只清标记、**不删台站本身** —— 台站仍可能通过 APRS 报文收到；把它从台站列表抹掉是
    台站面板「删除台站」的事，两者语义不同
  - 同时推进 `stationsVersion`（会话列表缓存键的一部分），否则列表不会刷新
- **批量删除**同样处理；确认框文案也补充了「该会话将从列表中移除」

- Fixed rows lingering after deletion: **favourites / manual contacts** show up in the chat list
  even with zero messages, so deleting only the messages left them visible. Deleting a chat now
  **also clears those two flags**, so the row really disappears. Only the flags are cleared —
  **the station itself is kept** (it may still be heard over APRS; removing it from the station
  list is a separate action in the station panel). `stationsVersion` is bumped so the list
  actually refreshes. Batch delete behaves the same, and the confirmation text now says the chat
  will be removed from the list.

### 📤 ADIF 导出：完成后弹出选择提示 / ADIF export: action dialog on completion
- 导出成功后不再只弹一条 SnackBar，改为**选择对话框**：
  **复制路径** / **打开所在目录** / **完成**，并显示已保存的完整路径
- 「打开所在目录」**仅在 Windows 提供** —— 那里拿到的是真实文件路径，可用资源管理器定位；
  Android 存的是 MediaStore 相对路径（`Download/xxx.adi`），**不是可定位的真实路径**，
  显示该按钮会点了没反应

- A successful export now shows an **action dialog** (copy path / open containing folder / done)
  with the full saved path, instead of a transient SnackBar. **Open containing folder is
  Windows-only**: there we have a real path that Explorer can reveal, whereas Android stores a
  MediaStore relative path (`Download/xxx.adi`) where the button would do nothing.

## [1.6.94] - 2026-09-13

> 📌 本版**包含 v1.6.93 的全部改动**（该版本未单独发版），以下一并列出。
>
> This release also **includes everything from v1.6.93**, which was never published on its own.

### 🇪🇸 新增西班牙语 / Spanish
- 新增 **西班牙语（es）** 界面，**1187 个文案键全部翻译完成**（无回落英文的遗漏项）
- 设置页与首次启动向导（OOBE）的语言选项新增「**Español**」
- 4 个 ICU select 逐语言补齐：**APRS 符号名 62 例**、符号分类 7 例、
  **国家/地区 27 例**、星期 7 例
- 语言选项在**两处入口**都已加（设置页 + OOBE）

- Added a **Spanish (es)** interface with **all 1,187 message keys translated** (nothing left
  falling back to English). The language picker in Settings and in the first-run wizard now
  offers **Español**, and all four ICU selects were expanded per locale (62 APRS symbol names,
  7 symbol categories, 27 countries/regions, 7 weekdays).

### 🌐 荣誉墙 / 赞助墙：西班牙语回落英文 / Honors & sponsors fall back to English
荣誉、成就与赞助文案由 `members.json` / `sponsors.json` 下发，**只维护 zh / zh-TW / en 三套**，
所以西班牙语界面下这些内容会**显示英文**（而非中文）—— 与日语/印尼语的处理一致。

Honor, achievement and sponsor copy ships in **zh / zh-TW / en only**, so under Spanish those
sections display **English** rather than Chinese — the same behaviour as Japanese and Indonesian.

### 🔧 顺带修复：版本号不一致 / Fix: inconsistent version string
- 开发过程中曾出现 **`lib/state.dart` 的 `appVersion` 漏提交**，导致代码里是 `1.6.92`
  而 `pubspec.yaml` 已是 `1.6.93`（两处不一致；**未影响任何已发布版本**）。现已同步
- 影响面很小（`appVersion` 用于信标/识别时的版本上报），但属真实疏忽，已改正

- During development the **`appVersion` constant in `lib/state.dart` was left out of a commit**,
  so the code reported 1.6.92 while `pubspec.yaml` said 1.6.93 (**no released build was
  affected**). Now synchronised.

> ⚠️ **译文质量说明**：西语译文为**机器翻译质量的首版**，术语按统一口径处理
> （indicativo / baliza / cuadrícula / digipeater 等），但**我无法自评其地道程度**。
> 如发现不自然的表述，请告知具体键或句子，修正很快。
>
> **Translation quality**: this first Spanish pass is machine-translation quality with consistent
> terminology (indicativo, baliza, cuadrícula, digipeater…), but **I cannot judge how natural it
> sounds to a native speaker**. Report any awkward wording and it is quick to fix.

### 🏫 赞助页：合作院校改用全称 / Sponsor page: partner university full name
- 青岛科技大学业余无线电俱乐部（BA4JLD）的名称由「青科大学业余无线电爱好者俱乐部」
  更正为「**青岛科技大学业余无线电俱乐部**」
  - 「青科大学」实为**笔误**：同一条目的英文一直写作
    `Qingdao University of Science and Technology Amateur Radio Club`（官网缩写 QUST），
    中文却少了「岛」字
  - 官网页三处（简体 / 繁體 / English）+ App 数据源 + App 内置兜底，**共 5 处已统一**
  - 官网与 App 的排版都会**自动换行**（无 `nowrap`、无省略号截断），故按需求采用**全称**
    而不是简称
- 顺带统一「爱好者」的不一致：App/JSON 原写「业余无线电**爱好者**俱乐部」，但同一条目的
  英文写 `Amateur Radio Club`、官网两处也写「俱乐部」——现统一为「俱乐部」

- The partner club for BA4JLD was corrected to its **full name,
  青岛科技大学业余无线电俱乐部** (Qingdao University of Science and Technology Amateur
  Radio Club). The previous Chinese text was missing a character — the English in the very
  same entry always spelled the university out in full. All five places (three website pages,
  the app data source, and the app's built-in fallback) are now consistent. Both the website
  and the app wrap this text rather than truncating it, so the full name is used as requested.

### 🌐 修复赞助名单的多语言缺失（真 bug）/ Fixed missing translations in sponsors.json
- `sponsors.json` 原先每条**只有中文字段 `desc`**，而 App 在线加载成功后会**整体替换**
  内置兜底 → 于是**所有非中文语言都显示中文**；也就是说，之前「日语 / 印尼语赞助页
  改用英文」的修复**对在线数据实际并未生效**（只对离线兜底有效）
- 现为全部 **7 条**补齐 `descs` 与 `names`（均含 zh / zh-TW / en）
- 关键细节：`descs` **必须包含 `zh`**。App 的取值链是 `m[lang] ?? m['en'] ?? base`，
  若只给 `en` / `zh-TW`，则 `lang='zh'` 时会直接落到**英文**，反而把中文用户变成英文

- Every entry in `sponsors.json` previously carried **only a Chinese `desc`**. Because the
  app **replaces** its built-in fallback once the online list loads, every non-Chinese
  language showed Chinese — so the earlier "ja/id sponsors in English" fix was in fact
  **not in effect for the live data** (offline only). All **7 entries** now carry `descs` and
  `names` in zh / zh-TW / en. Note that `descs` **must include `zh`**: the lookup chain is
  `m[lang] ?? m['en'] ?? base`, so providing only `en`/`zh-TW` would send Chinese users to
  English instead.

> 官网与 `sponsors.json` **推送后约 1 分钟即生效**；App 的**内置兜底**需随本版本更新。
>
> The website and `sponsors.json` take effect about a minute after push; the app's **built-in
> fallback** ships with this release.

## [1.6.92] - 2026-09-13

### 📶 导出 ADIF：新增「频率（FREQ）」，可自定义 / ADIF export: custom FREQ
- 导出页新增 **频率（FREQ）** 输入框（单位 **MHz**），由你自己填写（各地 APRS 频率不同，App 无从得知）
- 提供**常用频率快选**：**144.640 / 144.800 / 144.390 / 145.825**（中国 / 欧洲 / 北美 / 国际空间站）
  —— 点一下填入，**仍可手改任意值**（只做快捷方式，不做固定下拉：写死列表一定会漏地区）
- **宽容规范化**：自动去首尾空白、去掉误粘的单位后缀 `MHz`、把欧式逗号小数自动改正
- **小数分隔符一律用 `.`**：ADIF 规定与操作系统语言环境无关；若原样写 `<FREQ:7>144,640`，
  欧/法语区的日志软件会解析错位
- **格式非法时禁用导出并就地提示**（如填了 `abc`），而不是静默丢掉你填的值
- **与 BAND 相互独立**，可同时写入（很多日志软件两者都要）；选项会被记住

- The export page now has a **Frequency (FREQ)** field in **MHz**, which you fill in yourself
  (APRS frequencies vary by region and the app cannot know yours).
- **Quick presets**: **144.640 / 144.800 / 144.390 / 145.825** (China / Europe / North America / ISS)
  — one tap to fill, and you can still type any value. Presets only, no fixed dropdown, because a
  hard-coded list will always miss some region.
- **Lenient normalisation**: trims whitespace, drops a pasted `MHz` suffix, and fixes
  comma decimals.
- **The decimal separator is always `.`**: ADIF is locale-independent; writing
  `<FREQ:7>144,640` would misparse in European/French logbooks.
- **Invalid input disables the export button with an inline hint** instead of silently dropping
  what you typed.
- **Independent of BAND** — both can be written at once, and your choices are remembered.

### 🧪 回归测试 / Regression tests
- `test/adif_test.dart` 扩到 **34 项**：新增 7 项 FREQ 用例，包括「**逗号必须被转成点**」
  （语言环境陷阱）与「**非法输入一律拒绝**」；仍在 UTC 与 Asia/Shanghai 两时区下各验一遍

- `test/adif_test.dart` grew to **34 tests**, adding 7 FREQ cases including
  "**commas must become dots**" (the locale trap) and "**invalid input is always rejected**";
  still verified under both UTC and Asia/Shanghai.

## [1.6.91] - 2026-09-12

### 📤 导出 ADIF：新增可选导出选项（修好导入被拒） / ADIF export: selectable options (fixes import rejection)
- **修好上一版导不进去的问题**：上一版只写 `CALL` / `QSO_DATE` / `TIME_ON`，**不写 `MODE`**；
  而 `MODE` 是多数日志软件的**必需**字段，QRZ Logbook 会因为「缺少 MODE」**拒收全部记录**
- 导出页新增**「导出选项」**，可自行选择：
  - **MODE**：`PKT`（数据包，**默认**，QRZ 推荐）/ `FM`（语音）/ `DATA`（数据）/ 不写
  - **附加 SUBMODE=APRS**：开关，默认开（未选 MODE 时自动置灰 —— ADIF 规定 SUBMODE 不能脱离 MODE）
  - **BAND**：不写（默认）/ 2m / 70cm / 1.25m / 23cm / 6m
  - **只写基础呼号（去掉 -SSID）**：默认关；开启后 `BG7PGW-2` → `BG7PGW`
    （部分日志软件的呼号校验只认基础呼号）
- 选项会被**记住**，下次进入仍是上次的选择
- 新增**预览**：直接显示即将写出的那条记录，可先核对再导出
- 字段长度仍按 **UTF-8 字节数**、时间仍写 **UTC**（未变）

- **Fixed the previous version being un-importable**: it wrote only `CALL` / `QSO_DATE` /
  `TIME_ON` and **omitted `MODE`** — but `MODE` is **required** by most logbooks, so QRZ
  Logbook rejected every record with “missing MODE”.
- The export page now has **Export options**:
  - **MODE**: `PKT` (packet, **default**, recommended for QRZ) / `FM` / `DATA` / omit
  - **Add SUBMODE=APRS**: default on (greyed out when no MODE is chosen, since ADIF forbids
    SUBMODE without MODE)
  - **BAND**: omit (default) / 2m / 70cm / 1.25m / 23cm / 6m
  - **Base callsign only (drop -SSID)**: default off; when on, `BG7PGW-2` → `BG7PGW`
- Your choices are **remembered** for next time, and a **preview** shows the exact record
  that will be written.

### 🔧 顺带修复：导出文件名被追加 `.txt` / Fix: exported filename gained a `.txt` suffix
- Android 导出到「下载」时，部分系统会按 MIME 类型给文件名**追加 `.txt`**，
  使 `APRSlocus_….adi` 变成 `APRSlocus_….adi.txt`；现在写入后核对实际文件名并改回

- On Android, some systems **appended `.txt`** to the exported file (because of its
  `text/plain` MIME type), turning `APRSlocus_….adi` into `APRSlocus_….adi.txt`. The actual
  display name is now read back and corrected.

### 🧪 回归测试 / Regression tests
- `test/adif_test.dart` 扩到 **27 项**：新增 MODE/SUBMODE/BAND/去SSID 的用例，
  其中两条专门钉住「**默认必写 MODE**」与「**SUBMODE 不得脱离 MODE**」，
  另有一条断言**预览与实际写出内容同源**（预览若另走一套拼接就会骗人）

- `test/adif_test.dart` grew to **27 tests**, adding MODE / SUBMODE / BAND / SSID cases —
  including “**MODE is written by default**”, “**SUBMODE never appears without MODE**”, and
  an assertion that the **preview and the real output share one code path**.

## [1.6.90] - 2026-09-12

### 📤 新增「导出 ADIF」（设置页 → 在「关于」上方） / ADIF export (Settings → above About)
- 设置页新增 **「导出 ADIF」** 入口，位于 **「关于」上方**
- 进入后可**勾选会话**（群聊 + 单聊），支持**全选 / 取消全选**，点「导出」生成 `.adi` 文件
- 每条记录只写 **呼号 + 时间**（CALL / QSO_DATE / TIME_ON），**不写模式与频段** ——
  APRS 的频段 App 无从得知，写入错误信息比留空更麻烦；导入后自行补即可
- 时间取该会话**首条消息**时刻，且按 ADIF 规范写作 **UTC**
- 只列出**有消息的会话**：ADIF 每条记录都要求通联时间，从未通联过的收藏联系人拿不到时间，
  列出来只会导出一条时间错误的日志，所以直接不列
- 兼容 ADIF 3.x（`<名称:长度>值`，长度为 **UTF-8 字节数**），可直接导入 Log4OM、N3FJP 等日志软件

- **Settings → Export ADIF**, placed **above About**. Tick conversations (group + 1:1), use
  **select all / deselect all**, then export a `.adi` file. Each record contains **only the
  callsign and time** (CALL / QSO_DATE / TIME_ON) — **no mode or band**, because the band is
  not knowable from APRS and wrong data is worse than none. The time is the conversation's
  **first message**, written in **UTC** per the ADIF spec. Only conversations **with
  messages** are listed, since ADIF requires a contact time. Compliant with ADIF 3.x
  (`<NAME:len>value`, len = **UTF-8 byte count**) and importable into Log4OM, N3FJP, etc.

### 💾 文件保存位置 / Where the file is saved
- **Android**：「下载」目录。Android 10 及以上走 MediaStore，**无需任何存储权限**；
  Android 9 及以下写入应用外部目录（同样免权限，且该系统版本下可被文件管理器直接看到）
- **Windows / 桌面**：写入「文档」目录
- 保存后在页内显示完整路径，并提供「**复制路径**」

- **Android**: the **Downloads** folder. On Android 10+ this uses MediaStore and needs
  **no storage permission at all**; on Android 9 and below it writes to the app's external
  folder (also permission-free, and browsable by file managers on those versions).
- **Windows / desktop**: the **Documents** folder. The full path is shown afterwards,
  with a **Copy path** button.

### 🧪 回归测试 / Regression tests
- 新增 `test/adif_test.dart`（14 项）：钉住 ADIF 最易错且**不会报错、只会静默解析错乱**的两点 ——
  **字段长度是 UTF-8 字节数（非字符数）**、**日期时间必须是 UTC**；并在 UTC 与
  非 UTC 时区下各跑一遍验证

- Added `test/adif_test.dart` (14 tests) pinning ADIF's two silent-failure traps:
  **field lengths are UTF-8 byte counts (not character counts)** and **timestamps must be
  UTC**; verified under both UTC and a non-UTC timezone.

## [1.6.89] - 2026-09-12

### 💬 会话管理：对齐与布局修正 / Chat management: alignment & layout fixes
- **修正「管理」按钮错位（垂直）**：计数徽章与「管理」按钮此前用了**不同的内边距**（3 / 4），
  两个高度不同的胶囊并排 → 文字基线不齐。现统一为**固定高度 26 + 垂直居中**，
  并统一圆角，「管理」/「完成」与计数徽章严格对齐
- **修正「管理」按钮偏移（水平）**：标题此前用 `Flexible` 且其后跟 `Spacer`，两者 flex
  都是 1 → 各分走一半空白；而 `Flexible` 用不完的那份会被留到最右侧，导致尾部的
  计数/管理按钮**离右边缘有 37.5px 空隙**（中文短标题「会话」实测；英文标题够长
  会占满份额，碰巧掩盖了这个 bug）。现改用 `Expanded` 吃掉全部剩余宽度，
  按钮**严格贴右**（实测空隙 0）；并新增布局回归测试钉住该不变量
- **修正切换管理时的列表跳动**：管理模式标题原为 16px、普通模式为 20px，
  两种模式行高不同 → 切换时下方列表上下跳。现统一标题字号
- **重做管理工具栏**：管理模式**整行切换**为「已选 N 项 + 全选 + 删除 + 完成」，
  不再与标题挤在同一行；按钮改为等高图标按钮，窄屏（横屏列表栏仅 280 宽）也不挤
- **新增左滑删除**：会话列表项**左滑即出现删除**，与「管理」多选互补——
  既能快速单删，也能批量删（管理模式下自动禁用左滑，避免勾选时误删）
- 选中标记统一为红色，与选中行的红底/红边构成同一个「待删除」信号

- **Fixed the misaligned Manage button (vertical)**: the count badge and the Manage button
  used **different vertical padding** (3 vs 4), so two unequal-height pills sat side by
  side with mismatched baselines. Both are now a **fixed height of 26, vertically
  centred**, with matching corner radii — the badge, Manage and Done line up exactly.
- **Fixed the offset Manage button (horizontal)**: the title used `Flexible` followed by a
  `Spacer`, both with flex 1, so they split the free space in half — and the title’s unused
  share was left at the far right, pushing the count/Manage buttons **37.5px away from the
  right edge** (measured with the short Chinese title 「会话」; the longer English title only
  hid the bug by filling its share). The title is now an `Expanded` that consumes all
  remaining width, so the buttons sit **flush right** (measured gap 0), with a layout
  regression test pinning the invariant.
- **Fixed the list jumping when entering manage mode**: the manage title was 16px while the
  normal title was 20px, so the header changed height and the list below shifted. Both
  modes now use the same title size.
- **Rebuilt the manage toolbar**: manage mode swaps the **whole row** for
  “N selected + select all + delete + done” instead of cramming controls beside the title;
  controls are equal-height icon buttons that fit even at 280px wide.
- **Added swipe-to-delete**: swiping a conversation left reveals **Delete**, complementing
  multi-select — quick single deletes and batch deletes both work. Swipe is disabled in
  manage mode so ticking rows can’t be deleted by accident.
- Selection ticks are now red, matching the red row tint for one consistent
  “to be deleted” signal.

## [1.6.88] - 2026-09-12

### 📡 台站面板：新增台站操作菜单（收藏 / 复制呼号 / 删除台站） / Station panel: actions menu
- 台站详情面板右上角新增**可见的「⋮」菜单**，不再把操作藏在手势里
- **收藏 / 取消收藏**：一键标记常看的台站
- **复制呼号**：复制到剪贴板，方便粘贴到日志或消息
- **删除台站**：二次确认后从台站列表移除；若再次收到其报文会重新出现
  （若该台站是收藏 / 手动联系人，删除会一并移除）

- The station detail sheet now has a **visible “⋮” menu** instead of hiding actions
  behind gestures: **favourite / unfavourite**, **copy callsign**, and **delete station**
  (with a confirmation). A deleted station reappears if its packets are heard again;
  deleting also removes it from favourites / manual contacts.

### 💬 会话管理：不再只有长按删除 / Conversation management: no more long-press-only delete
- 会话列表右上角新增**可见的「管理」按钮**（此前只能长按删除，界面没有任何提示，很难发现）
- 进入管理后可**多选**会话：点按选中 / 取消，并支持**全选 / 取消全选**
- 工具栏显示**已选数量**与**删除**按钮，可一次删除多个会话（带二次确认）
- **长按**会话现在 = 进入管理并选中该项（保留快捷操作，但不再直接删除，避免误触）
- 单聊删除全部消息；群聊只清消息、**保留群组本身**
- 已读时间点一并清理；若正停留在被删除的会话上会自动退回会话列表

- The conversation list header now has a **visible Manage button** (previously deletion
  was long-press-only with no affordance at all). Manage mode supports **multi-select**,
  **select all / deselect all**, and a toolbar showing the **selected count** plus a
  **delete** action with confirmation. **Long-press** now enters manage mode and selects
  that row — still quick, but no longer a destructive surprise. 1:1 chats delete all
  messages; groups clear messages but **keep the group itself**.

### 🌐 新增 14 条界面文案（中 / 繁 / 英 / 日 / 印尼） / 14 new UI strings (zh / zh-TW / en / ja / id)
- 覆盖「管理、全选 / 取消全选、已选数量、删除确认、台站操作、复制呼号、删除台站」等
- 新文案已补齐全部 5 种语言，与既有键集保持一致（每语 1160 键）

- Covers manage / select-all / selected-count / delete confirmation / station actions /
  copy callsign / delete station. All five locales are complete and consistent
  (1160 keys each).

## [1.6.87] - 2026-09-12

### 🗑️ 消息会话列表：新增删除聊天 / Delete a chat from the conversation list
- **长按**会话列表项即可删除该会话的聊天记录
- **单聊**：删除与该呼号的全部消息，会话从列表消失（收藏 / 手动联系人仍保留）
- **群聊**：只清空该群的消息，**群组本身保留**（解散群组仍在群详情里，是更重的操作，不混在此处）
- 若当前正停留在被删除的会话上，自动退回会话列表（否则会停在一个已不存在的会话里，
  头部还挂着已删除的呼号）

- **Long-press** a conversation to delete its chat history.
- **1:1 chats**: every message with that callsign is removed and the row disappears
  (favourites / manual contacts stay listed).
- **Group chats**: only the messages are cleared — the **group itself is kept**
  (dissolving a group still lives in group details and is a heavier action).
- If you were viewing the deleted conversation, you are returned to the list.

### 🌐 荣誉墙 / 赞助墙：日语、印尼语改用英文 / Honors & sponsors use English for ja/id
- 荣誉、成就、赞助墙的文案由 `members.json` / `sponsors.json` 下发，目前只维护
  **zh / zh-TW / en 三套**；此前日语、印尼语界面会**回落成中文**
- 现改为**统一回落英文**（`honorLangOf` 只认 en），并给 `Honor` / `Achievement` /
  赞助条目加上「该语言 → **英文** → 中文基准」的逐级回落
- 内置的赞助兜底名单补齐 zh-TW / en 文案（并支持 sponsors.json 下发多语言字段）

- Honor, achievement and sponsor copy ships in **zh / zh-TW / en** only; Japanese and
  Indonesian used to **fall back to Chinese**. They now fall back to **English**
  instead, via a per-language → English → Chinese chain in `Honor` / `Achievement` /
  sponsor entries. The built-in sponsor fallback list gained zh-TW / en copy and can
  now take multilingual fields from `sponsors.json`.

### 🏅 荣誉授予 / Honors granted
- **BI4BNF** 授予「早期成员」（`members.json` v43）
- **BH6RIZ** 追加「开山」（`primary` 取「开山」，与最初三位创始人一致）
- 两者均为纯数据改动，App 与官网**运行时拉取，即时生效，无需发版**

- **BI4BNF** granted *Early member*; **BH6RIZ** additionally granted *Founding pioneer*
  (`members.json` v43). Pure data changes — fetched at runtime, effective immediately.

## [1.6.86] - 2026-09-12

> 自 v1.6.82 起的改动合并为此版发布（v1.6.82~v1.6.85 未单独发版）。
> Changes since v1.6.82 are all released together in this version
> (v1.6.82~v1.6.85 were not released on their own).

### 🌐 新增日语与印尼语（译文已全部完成）

新增 **日本語** 与 **Bahasa Indonesia** 两种界面语言，共 1143 个文案键。

**译文已 1143 / 1143 条全部完成**（日、印尼各一套）。
配套的语言选项、解析链路、生成类、校验全部就绪。

改动内容：

- 新增 `app_ja.arb` / `app_id.arb`（键集与 zh/en/zh_TW 完全一致）
- 新增 `app_localizations_ja.dart` / `app_localizations_id.dart`
  （**由 `flutter gen-l10n` 生成**，非手写——我用它重新生成现有三种语言，
  产物与仓库里手工维护的文件**键集完全一致零差异**，确认工具可靠）
- `supportedLocales` / `isSupported` / `lookupAppLocalizations` 接入 ja、id
- 语言选项：**设置页 + OOBE 两处**都加上（原先只有 中/繁/英）
- `AppState.l10n`（无 BuildContext 场合）加 ja/id 分支
- `terms_page`：非中文语言的协议正文回落到**英文**（原先会回落中文；
  目前只有中英两套协议正文，日语/印尼语协议待补）

流程保障（避免再让 CI 挂）：译文逐条做 **JSON 转义往返校验**，
并断言**占位符集合与中文原文完全一致**（`{name}` 少一个就会输出错乱）。

- Added **Japanese** and **Indonesian** UI locales (1143 keys each).
- **This commit lands the plumbing**: both locales are selectable, resolve
  correctly and verified end-to-end. **Translation is complete: 1143 / 1143 keys**
  for both Japanese and Indonesian, along with the language pickers, resolution
  chain and generated classes.
- New ARBs + generated Dart classes (`flutter gen-l10n` — verified by regenerating
  the three existing locales and diffing: identical key sets, zero drift).
- Wired into `supportedLocales` / `isSupported` / `lookupAppLocalizations`, both
  language pickers (settings + OOBE) and `AppState.l10n`.
- `terms_page` now falls back to the **English** terms text for non-Chinese locales
  (ja/id terms documents are still to be written).


### 🐛 修复「APRSlocus 同款软件」识别失效（v1.6.80 引入的回归）

你反馈「分类标签好像不起效了」——查证属实，而且**根因是我自己在 v1.6.80 造成的**。

当时的判定是「备注或呼号含 `APRSlocus`」，但同一个版本里我又把**版本号从位置包
备注移到了状态包**、且**备注默认留空** ——于是 APRSlocus 台站的备注里再也不可能出现
「APRSlocus」→ 判定全部落空。

受害面比筛选更大（同一个判定被复制成两处）：

| 使用处 | 症状 |
|---|---|
| 台站筛选「APRSlocus」chip | 命中 **0** |
| 统计面板的 APRSlocus 计数 | 恒为 **0** |
| `stationAllowedFor`（开启「接收其他台站」时） | APRSlocus 台站被**误过滤掉** |
| 台站详情「APRSlocus 信息」区块 | 不显示 |

数据本身没丢（入库时的判定认 `APALOC`，一直是对的），只是**没人去用它**。

**修法**：改成多信号判定并按可靠性排序，同时把两份重复逻辑**收敛为一处**（这是它
会漂移的根因）：

1. `toCall == APALOC/APRSLOCUS/APOLOCUS` —— 报文路径首段的官方标识，最可靠，已持久化
2. `aprslocus` 字段存在 —— 解析出的专属信息兜底（已持久化）
3. 备注/呼号关键字 —— 兼容旧版本报文

另外：因为 `toCall` 与 `aprslocus` **都已持久化**，这个修复对**已缓存的历史台站同样生效**，
不需要等重新收包。

新增 5 项回归测试（含「筛选判定须与 Station 判定一致」，专门防止两套逻辑再漂移）。

- Fixed the broken "APRSlocus same software" detection — a regression I introduced in
  v1.6.80. The check looked for `APRSlocus` in the comment/callsign, but that same
  release moved the version tag from the position-packet comment into the status
  packet and made the comment empty by default — so the text could never match again.
  It affected the station filter (0 hits), the stats counter (always 0),
  `stationAllowedFor` (APRSlocus stations wrongly filtered out when "receive other
  stations" is on) and the station-detail info block.
- The detection now uses several signals in order of reliability (`toCall`, the parsed
  `aprslocus` field, then comment/callsign for legacy packets) and the duplicated logic
  has been collapsed into a single place — that duplication is why it drifted.
- Because `toCall` and `aprslocus` are both persisted, the fix also applies to already
  cached stations without waiting for new packets. 5 regression tests added.


### 🌐 中文硬编码清理 · 第五批：补上一批我漏掉的 

审计时发现一个**验证方式的缺陷**：我用「字面量是否等于某个 ARB 值」判断是否已本地化，
但有些键的值**恰好等于字面量本身**（如 `moreSymbols` 的值就是 `更多符号`），
于是这些「本就该替换却没替换」的位置被当成「已有本地化」跳过了。本批把这 11 处补齐：

| 位置 | 情况 |
|---|---|
| `early_member.dart` 徒章墙 / 成就墙 | 这两处**连键都没有**（新增 `badgeWall` / `achievementWall`），且原本是 `const Text` → 去 `const` 才能用 l10n |
| `terms_page.dart` 刷新 / 在浏览器打开 / 重试 | 自写 `_en ? 'Refresh' : '刷新'` **二元式**，**繁體用户只能看到简体** → 改走 l10n（新增 `openInBrowser`） |
| `settings_pages.dart` 更多符号 / 请输入有效经纬度 | 键（`moreSymbols` / `invalidLatLng`）早已存在，只是没用 |
| `settings_page.dart` 取消 / 退出 | 同上（`cancel` / `logout`） |
| `vector_map.dart` 加载失败 / 加载中 | 同上（`vectorMapLoadFailed` / `loadingVectorMap`） |

提交前自检**当场拓到一个真实错误**：我凭印象写的 `openInBrowser` 键名**并不存在**
（这正是那次“一次就过”的反例，也是自检价值的体现）。

- **Fifth batch**: my audit had a flaw — it treated a literal as "already localized"
  whenever its text equalled some ARB value, but for keys like `moreSymbols` the
  *value is the literal itself*, so genuinely-untranslated sites were skipped.
  This batch fixes those 11 sites (incl. `terms_page`'s hand-rolled
  `_en ? 'Refresh' : '刷新'` binary that left Traditional-Chinese users with
  Simplified text) and adds the missing `badgeWall` / `achievementWall` /
  `openInBrowser` keys. Two sites were `const Text` and needed the `const` removed.


### 🌐 中文硬编码清理 · 第四批：修好「有本地化包但没用上」的地方

查证后发现，剩余中文里有很大一部分**并非缺翻译，而是 UI 没用现成的本地化包** ——
`widgets.dart` 早就提供了 `localizedLocationStatus` / `localizedConnectionInfo` /
`localizedAprsSymbolName` / `localizedMapTypeLabel`，但多处界面直接渲染了原始中文：

- **定位状态**（2 处）：地图「我的位置」面板、沉浸地图四角信息 —— 原先只在地图首页
  经过了本地化，其余位置直接输出 `未定位` / `已定位` 等中文
- **连接状态**（3 处）：连接页信息行、连接横幅、开发者页状态 —— 已从 1 处扩到全部
  4 处（均走 `localizedConnectionInfo`）
- **符号/设备名**（4 处）：消息页台站行（3）与台站详情副标题（1）原先用
  `s.typeName`（直接输出中文符号名）
- **地图类型标签**（9 处）：`localizedMapTypeLabel` 里 `Carto 浅色` / `OSM 标准` /
  `Esri 影像` 等 9 个名称是硬编码中文 → 新增 9 个 l10n 键
- **地图分组标题**（2 处）：设置页地图选择器的「国内地图 / 国际地图」走 l10n
  > 注：分组判别符 `'高德' / '其他'` **保留不动** —— 它是 `MapType.group` 的
  > 数据实参，直接换成 l10n 文案会让分组失效（这是项目里「中文字符串当键」
  > 的典型坑），已加注释说明。

### 🐛 顺带补一个我自己上一版留下的漏

v1.6.80 新增的定位状态串 `模拟位置 · 后台保活` **不在映射表里** → 会直接把中文
漏到界面（选择「模拟位置」后地图状态就显示中文）。已补 l10n 键 + 映射。

### 📝 说明

本批所在文件里其余中文属于**有意保留**：
- `state.dart` 的国家/地区表与 `_log()` 日志（帮助，非必须）
- `mock_data.dart` 演示数据、`tile_map.dart` 城市标签（北京城区/海淀…）
- `aprs_device.dart` 的设备类别名已走 `deviceClassLabel(context)`
- 台站列表/地图的**搜索匹配**仍用中文名（因为它是被搜索的**数据**本身）

- **Fourth batch**: a large part of the remaining Chinese wasn't missing
  translation at all — the UI simply wasn't using the localization helpers that
  already existed (`localizedLocationStatus` / `localizedConnectionInfo` /
  `localizedAprsSymbolName` / `localizedMapTypeLabel`).
- **Location status** (2), **connection status** (3, now all 4 call sites),
  **symbol/device names** (4), **map type labels** (9, nine new keys) and the
  **map group headings** (2) now all go through l10n.
- The group discriminator `'高德' / '其他'` is deliberately left alone: it is the
  *data* value of `MapType.group`, so translating it would break the grouping
  (a textbook case of this project's "Chinese string used as a key" pitfall).
- **Also fixed a leak I introduced in v1.6.80**: the new location-status string
  `模拟位置 · 后台保活` had no mapping, so it showed Chinese in the UI.
- Chinese that remains in these files is intentional: the country table and
  `_log()` messages in `state.dart`, demo data in `mock_data.dart`, city labels
  in `tile_map.dart`, and the station-search **matching data** itself.

## [1.6.81] - 2026-09-12

### 🌐 设置页中文硬编码清完（第三批，收尾）/ Settings page fully localized (batch 3)
- 设置页剩余中文全部改走 l10n，共 **142 处**（新增 121 个文案键，三语齐全）
- **符号名表**是本次的大头（共 162 行、57 个符号）：原先是**顶层 `const` 表**，
  顶层没有 `context`，所以把表改成接收 `S` 的函数（`_symCategories(s)` /
  `_smartQuickSymbols(s)`），名称统一由新增的顶层 `symName(s, code)` 解析；
  符号码—图标数据不变，只是不再内嵌中文
- 其余覆盖：主页徽章选择、速度分档规则编辑器（13 处）、天气模拟 11 项、
  数据清理条目、重新运行向导、WebSocket 提示、退出应用弹窗等
- 顺带清掉一处重复文案：本次新增的 `radiusSaveHint` 与项目**已有的**
  `radiusTip` 含义完全相同，已改用既有键（避免两套同义文案）
- 结果：`settings_pages.dart` + `settings_page.dart` 的可本地化中文字面量 **归零**

- Every remaining hardcoded Chinese string in the settings pages now goes through
  l10n: **142 sites**, 121 new keys (all three languages).
- The bulk was the **APRS symbol table** (162 rows / 57 symbols). It was a
  top-level `const` list, and a top-level constant has no `context`, so the tables
  became functions taking `S` (`_symCategories(s)` / `_smartQuickSymbols(s)`) with
  names resolved by a new top-level `symName(s, code)`. The symbol-code/icon data
  is unchanged — it simply no longer embeds Chinese text.
- Also covered: home badge picker, the speed-tier editor (13 sites), the 11 weather
  simulation entries, data-cleanup rows, the wizard-restart dialog, the WebSocket
  hint and the quit dialog.
- Removed one duplicate: the newly added `radiusSaveHint` said exactly the same
  thing as the pre-existing `radiusTip`, so the existing key is used instead.
- Net result: **zero** localizable Chinese literals left in `settings_pages.dart`
  and `settings_page.dart`.

## [1.6.80] - 2026-09-12

### 🌐 中文硬编码清理 · 第二批 / Hardcoded-Chinese cleanup, batch 2
- 补齐 v1.6.79 遗漏的三处：设置页符号表中 `const` 上下文内的字面量已还原
  （顶层 `const` 符号表里根本没有 `context` 可用，需先做结构性改造）
- **Fixed the three spots v1.6.79 missed**: literals inside the top-level `const`
  symbol tables were restored — those tables have no `context` in scope at all, so
  they need a structural change before they can be localized.

### 💬 聊天输入栏：元素分隔 / Chat composer spacing
- 输入栏原先内边距 12、输入框与发送键间距仅 8，且底部没有安全区，
  在手势导航机型上与系统导航条贴死
- 现在：包一层 `SafeArea`、内边距 14/10、间距 10、输入框加描边、
  发送键 42→44 —— 输入框与发送键成为两个可分辨的独立控件
- **Composer spacing**: wrapped in a `SafeArea`, larger padding (14/10), a 10 px
  gap, an outline on the field, and a 42→44 px send button so the field and the
  button read as two distinct controls.

### 🔔 模拟位置模式的后台保活 / Keep-alive in simulated-location mode
- 原先选「模拟位置」会 `loc.stop()` 停掉 **前台服务**，切到后台后进程被冻结：
  APRS-IS 连接断开、信标定时器停摆、通知也没有了
- 新增 Android 前台服务 `keepalive` 模式：**不需要定位权限**、不注册任何
  provider 监听（不额外耗电），仅保留前台服务 + WakeLock，让连接与定时器存活
- **Simulated location used to kill the foreground service**, so the process got
  frozen in the background: the APRS-IS link dropped, beacon timers stopped and
  the notification disappeared. A new `keepalive` foreground-service mode needs
  **no location permission** and registers no provider listeners (no extra drain)
  while keeping the service and wake-lock alive.

### 📝 站台备注默认清空 / Empty default station comment
- 默认备注由 `'APRSlocus 移动台'` 改为**空**；老用户若从未改过该值，
  升级后自动视为空（其余自定义备注不受影响）
- **The default comment is now empty** (was `'APRSlocus 移动台'`). Existing users
  who never changed it are migrated to empty; custom comments are untouched.

### 🏷️ 版本号改由状态数据包上报 / Version tag moved to the status packet
- 版本号/平台原先追加在**位置数据包**的备注末尾，会污染第三方地图上的备注显示
- 现改由**状态数据包**上报：`>APRSlocus CONNECT vX.Y.Z 平台`
- 解析端同时容忍新旧两种格式（可选 `CONNECT`），所以台站详情里的
  「版本 / 平台」照旧显示；旧版客户端报的台站也不会读不到
- **The version/platform tag used to be appended to the position packet comment**,
  which polluted the comment shown on third-party maps. It is now reported in the
  **status packet** (`>APRSlocus CONNECT vX.Y.Z platform`). The parser accepts both
  new and old forms (optional `CONNECT`), so station-detail version/platform still
  shows, including for stations running older builds.

### ⏱️ 在线判定时长可自定义 / Configurable online window
- 原先写死「5 分钟内上报为在线」。现新增设置项「在线判定时长（分钟）」，
  范围 1–240，默认仍为 5
- 实现上由 `Station.effectiveStatus` 读取统一的静态窗口，因此台站列表、
  地图圆点、统计面板口径完全一致（不会出现「列表离线、地图在线」）
- **Configurable online window**: previously hard-coded at 5 minutes; there is now
  an "Online window (minutes)" setting (1–240, default 5). A single shared window
  feeds `Station.effectiveStatus`, so the station list, map dots and stats panel
  agree — no more "offline in the list, online on the map".

## [1.6.79] - 2026-09-12

### 🌐 中文硬编码清理 · 第一批：设置页 / Hardcoded-Chinese cleanup, batch 1: settings

- 设置页 **70 处**界面文案改为走 l10n，覆盖「电台身份 / 显示信息 / 定位来源 /
  信标上报 / 数据维护 / 高级设置」等区块的标题、按钮、提示与开关说明
- 这批**只替换「ARB 里已存在同名键」的字面量**，因此**零新增翻译**、无回归风险
- 该文件仍有 **93 处**待处理：符号名表（约 150 项，位于顶层 `const` 表中，
  需先改结构才能取到 `context`）、带插值的模板文案、无现成键的文案，
  以及 3 处 `const` 上下文，将在后续版本分批处理
- 做法：逐行定点替换 + 自动校验（比较语境检测 / 键存在性 / 括号配平 /
  残留检测），避免误改「中文串当键/当状态」的写法

- **70** hardcoded UI strings in the settings pages now go through l10n
  (section titles, buttons, hints and switch captions in the station, display,
  beacon, data-maintenance and advanced pages).
- Only literals whose text already had a matching ARB key were swapped, so this
  batch adds **zero new translations** and carries no regression risk.
- **93** sites in this file remain: the symbol-name tables (which live in
  top-level `const` lists and therefore have no `context` in scope, so they need a
  structural change first), interpolated strings, and 3 literals inside `const`
  contexts; they will ship in follow-up releases.
- Done with per-line targeted replacement plus automated checks
  (comparison-context detection, key existence, bracket balance, leftover
  detection) so that "Chinese string used as a key/state" patterns are never
  touched by accident.

## [1.6.78] - 2026-09-12

> 说明：自本版起更新日志采用**中英双语**。
> Note: from this release onward the changelog is bilingual (Chinese + English).

### 🚚 台站详情：发送消息入口提前 / Move the message box to the top
- 「发送消息」原先沉在页面**最底部**（数据包列表之后），几乎找不到；
  现移到**头部之后**（呼号/状态下方），进入详情即可直接发消息
- The "send message" input used to sit at the very **bottom** of the station
  detail panel (below the packet list) and was hard to find. It now sits
  directly **under the header**, so it is visible as soon as the panel opens.

### 📐 消息页：英文标签溢出修复 / Fix overflowing English labels
- **标题行**：`Messages` 与 `Feed/Chats` 切换器同处一行，英文下挤爆窄屏
  → 标题改为 `Expanded` + ellipsis，剩余宽度让给切换器
- **快捷操作按钮**：`New conversation` / `Broadcast` / `New group` 明显长于中文，
  按钮内 `Text` 无省略 → 加 `Flexible` + `maxLines:1` + ellipsis；切换器内边距收紧
- **Title row**: `Messages` plus the `Feed`/`Chats` toggle overflowed narrow
  screens in English → title is now `Expanded` + ellipsis.
- **Quick-action buttons**: the English labels are much longer; their `Text`
  had no ellipsis → wrapped in `Flexible` with `maxLines: 1` + ellipsis.

### 🏗️ 信标倒计时：状态结构化（i18n 架构修复）
### / Beacon countdown: structured state (i18n refactor)
- `AppState.nextBeaconIn` 原先**返回中文字符串**（`'已关闭'`/`'未连接'`/
  `'等待定位'`/`'45s'`/`'即将'`），UI 还得用 `== '即将'` 去比较 —— 既无法
  本地化、又极易出错
- 新增结构化的 `BeaconPhase`（off / disconnected / waitingFix / counting /
  imminent）与 `beaconSecondsLeft`；UI 改为按 phase 判断 + l10n 渲染
- `nextBeaconIn` 保留但改为按 `AppState.locale` 自行本地化；
  通知栏文案（已连接/连接中/在线/收包/信标）一并本地化
- 移除 `widgets.dart` 里按中文串映射的旧助手 `localizedNextBeaconValue()`
- 修正繁體中文（`zh_TW`）取本地化实例的判断：本应用语言码用**下划线**
  （`zh_TW`），此前误写成 `zh-TW`，会让繁體用户回落成简体文案
- `AppState.nextBeaconIn` used to **return Chinese strings** and the UI even
  compared with `== '即将'` — unlocalizable and error-prone. Added a structured
  `BeaconPhase` enum + `beaconSecondsLeft`; the UI now switches on the phase and
  renders via l10n. Notification-bar texts are localized too, and the legacy
  Chinese-string-mapping helper was removed.
- Fixed the `zh_TW` locale lookup: the app stores language codes with an
  underscore (`zh_TW`, not `zh-TW`), so Traditional Chinese no longer fell back
  to Simplified.

## [1.6.77] - 2026-09-11

### 🌐 荣誉墙多语言（此前只有中文）
两处成因，都已修：
- **页面文案硬编码**：`honor_wall_page.dart` 原本 **0 处** `S.of(context)`，
  标题/分区/统计全写死中文；`early_member.dart` 的徽章面板同样如此
  → 新增 7 个 l10n 键（荣誉墙 / 账号荣誉 / 成就 / 未点亮 / 徽章 +
  「已点亮 n/m 徽章」「n/m 成就」带参），三语齐全
- **徽章与成就文案只有中文**：`Honor` 与 `Achievement` 原本只存单个
  中文串；`members.json` 解析时也**只取 `zh`**（丢掉了 zh-TW/en）
  → 两个模型都新增可选的三语 `labels`/`descs`（**向后兼容**：未提供时
  回落中文，旧调用与旧缓存不受影响），并提供 `labelOf/descOf`、
  `titleOf/descOf`
  → 解析、持久化（`_serializeDefs` 与反序列化）、离线兜底定义
    （8 个徽章，文案取自 members.json）全部带三语
  → 新增 `honorLangOf(context)` 判定 zh / zh-TW / en（按 languageCode +
    countryCode/scriptCode）
- 台站详情、设置页里的徽章名也改为语言感知

### 🔧 修正上一版引入的编译错误（CI 报错）
- `HonorWallPage` 与 `_HonorWallSheet` 都是 **StatelessWidget**，自身**没有**
  `context` getter；顶层函数 `_badgeTile` 同样无 context。
  上一版在这些位置直接写了 `honorLangOf(context)` / `S.of(context)`，
  导致 analyze 报 6 处 `undefined_identifier`
- 已把 `context` 改为**显式参数**传入（`_honorTile` / `_achTile` /
  `_badgeTile`），调用处同步传参

### 🐛 沉浸地图：右侧按钮与速度卡重叠（结构性修复）
- **根因**：右侧按钮列（贴顶）与速度卡（贴底）各自 `Positioned`，
  按钮 6 个共约 280px ⇒ 矮屏（尤其横屏 360~450）必然重叠
- **改为合成同一个 `Column`**（按钮在上、速度卡在下），
  外面再包 `FittedBox(scaleDown)` 兜底：总高超出时整体等比缩小，
  **既不重叠也不溢出**（仅在极矮屏生效）
- 左侧「附近台站」面板在 `height < 380` 时自动隐藏，避免与左侧上下
  两组 HUD 争位置

## [1.6.76] - 2026-09-11

### 🗺️ 沉浸地图：其它台站仍看不到（放宽视野 + 提高可见性）
实测定位到根因，**之前两轮修的方向对但力度不够**：
- **可见范围远比预期紧**：该页画布取屏幕对角线（旋转不露白），
  但**可见屏窗口只占对角画布的约 45%**，实际可见跨度
  ≈ `屏幕px / 256 · 360° / 2^zoom`。实测（400×800 屏）：
  **zoom 15 ≈ ±1km、12 ≈ ±6km、10 ≈ ±47km、9 ≈ ±90km**
  —— 之前取 12 仍太紧，现改为 **10**（覆盖典型 APRS 覆盖范围）
- **圆点太不显眼**：此前 `C.slate @0.55`、半径 3.2，在花哨底图上几乎看不见。
  现改为**深色描边 + 亮青实心**（在线）/ 偏灰（离线），半径 4.0/3.0，
  浅街道图与深卫星图上都醒目

### 🐛 地图页右侧按钮重叠（结构性修复）
- **根因**：右侧原本是 **4 个各自 `Positioned` 的硬编码 `top`**
  （14 / 58 / 102 / 146），而 `_zoomCtrl()` **实际含 6 个按钮**
  （放大/缩小/轨迹/聚合/热力图/定位，一直排到 404）——
  硬编码坐标一旦与实际高度不符，矮屏上必然重叠
- 改为**合并为单个 `Column` 顺序排布**：结构上不可能再相互重叠
- 抽出 `_toolBtn()` 统一 38×38 按钮样式，消除三处重复的 Container 样板

### ✅ 新增回归测试
- `test/immersive_geo_test.dart`（4 项）：
  以二分法求各 zoom 的**可见跨度**并断言单调递减、zoom 10 ≥ ±22km、
  zoom 15 < ±6km；并固定「我自己落在画布正中心」、
  「接收范围为空不过滤台站」、「(0,0) 空岛必须排除」
  —— 避免后续再调缩放时把台站挤出视野

## [1.6.75] - 2026-09-11

### 🗺️ 沉浸地图：左侧「附近台站」面板
- 左侧中部新增**附近台站**窄面板（按距离升序，呼号 + 距离 + 在线/离线色点），
  作为地理参照
- **刻意不干扰主体**：整块包 `IgnorePointer`（**不拦截任何地图手势**）、
  宽仅 116px、半透明黑 46%，并随可用高度**自适应行数**
  （≥700px 显示 7 行 / ≥520px 5 行 / 矮横屏 3 行），不会与四角 HUD 打架
- 右上操作列新增开关（列表图标），可一键隐藏

### 🐛 地图页：沉浸地图入口按钮遮挡其它按钮
- **根因**：入口原本放在 `right:14, top:236`，但右侧 `_zoomCtrl()` **实际含 6 个按钮**
  （放大/缩小/轨迹/聚合/热力图/定位），占用 `146 → 404` —— 入口被**完全压在中间**
- 改为 `left:14, top:58`：左上只有 `_infoChip`（占 14~50），其下直到屏幕底部通栏
  之间均为空白，**任何朝向下都不会碰撞**

### 🏷️ APRSlocus 不再归为「手机 App」（多平台）
- 此前内置映射把 `APALOC` 归入 `app` 类别 → 界面显示「手机 App」，
  但 APRSlocus 同时跑 Android / iOS / Windows / macOS，归类不准确
- 新增设备类别 **`multiplatform`（多平台软件 / Multi-platform）**，
  并把 `APALOC` / `APRSLOCUS` / `APOLOCUS` 三条内置映射改到该类
- （未复用 `software`，因其标签是「桌面软件」，对 Android/iOS 同样不准确）

### 🔖 APRSlocus 软件信息新增「平台」识别
- 信标备注末尾由 `APRSlocus v1.6.75` 改为 **`APRSlocus v1.6.75 Win`**
  （平台短名：Win / Mac / iOS / Android / Linux / Web）
- 台站详情的「APRSlocus 信息」新增**平台**字段，可区分端侧
- 解析在 `state.dart`（实时入库）与 `station_detail.dart`（备注兜底）两处同步实现，
  且大小写归一（`win` → `Win`、`ios` → `iOS`）
- l10n 三语新增 2 键（平台、附近台站）

## [1.6.74] - 2026-09-11

### 🏅 BD1FEH 上「赞助墙」（此前遗漏）
- **根因**：`sponsors.json`（赞助名单）与 `members.json`（称号/成员）是**两套独立数据**。
  之前只把 BD1FEH 加进 `members.json` 授予「赠我以琼琚」称号，
  **从未加进赞助名单**，所以赞助墙上看不到 —— 两者不是一回事
- 已补 **5 处**（赞助墙在官网是写死在 HTML 里的，不在 JSON 中）：
  `docs/sponsors.json`（v2）/ `docs/index.html` / `docs/en/index.html` /
  `docs/zh-TW/index.html` / `lib/sponsor_page.dart`（App 离线兜底名单）
- 顺带把这条写进 `HONORS.md`：新增「③ 上赞助墙」章节，
  明确「**授予 jadeGift 称号 ≠ 上赞助墙**」并列出 5 处同步点、
  `kind` 图标映射、官网 contributor 块模板、avatar 字母惯例

### 🛰️ CONNECT 在线帧带上运行平台
- `>APRSLocus CONNECT` 后追加平台字段，便于在 APRS-IS 上区分端侧：
  `>APRSLocus CONNECT Win` / `iOS` / `Mac` / `Android` / `Linux` / `Web`
- 新增 `AppState.platformTag`（`kIsWeb` 优先，其余按 `defaultTargetPlatform` 映射；
  Windows 简写 `Win`、macOS 简写 `Mac`）

### 🗺️ 沉浸地图：修「其它台站一个都不显示」
- **根因**：`_otherStations()` 里我多加了 `effectiveStatus != St.offline` 过滤，
  而**主地图并不过滤离线台站**（只灰显）。台站数据较旧时全部处于离线，
  结果地图上一个点都不画
- 现在与主地图口径一致：**只按接收范围过滤**（`stationAllowedFor`），
  离线台站由绘制层用**更暗更小**的点表示（保留层级，但不会整片消失）
- 上限 300 → 400
- **初始缩放 15（街道级）→ 12（区域级）**：本页以我为中心，用 15 时
  只有 ~1km 内的台站会进画面，而「其它台站」正是这里的背景参照；
  取 12 可看到数十公里的台站分布（典型 APRS 覆盖范围），需要街道级细节自行放大


## [1.6.73] - 2026-09-11

### 🧭 新增「沉浸地图」页（导航风格）
入口：地图页右侧按钮列（罗盘图标），或从地图直接进入。

**与追踪页的区别：不做左侧大面板**，全部信息压缩到**四角 HUD**，把地图还给用户。

| 角落 | 内容 |
|---|---|
| 左上 | 返回按钮 + 定位状态（来源 / 网格） |
| 右上 | 竖向操作列：航向朝上开关、跟随我、图源切换、放大、缩小 |
| 左下 | **信标发送倒计时**（大字）+ 连接状态 + 累计发送次数 |
| 右下 | **速度大字**（km/h）+ 航向箭头/角度 + 海拔 + 坐标 |

- **只以自己为中心**：地图始终跟随我的位置；其它台站仅作淡色小点参照（不可交互），
  避免干扰导航视线。拖动地图会自动脱离跟随，点「跟随我」回到中心
- **地图跟随航行方向（Heading-Up）**：地图层整体旋转 `-航向`，
  使前进方向恒朝屏幕上方；**停止移动（速度 <0.5）或关闭开关时平滑回到正北朝上**
- 竖屏 / 横屏均支持：四角定位 + 安全区内边距，横屏只是视野更宽
  （进入时临时解锁横屏，退出恢复）

### 🔧 实现要点（避免常见坑）
- **旋转不露白边**：地图层包在 `OverflowBox` 里按**屏幕对角线**尺寸布局，
  再整体旋转 —— 任意角度下其内接矩形仍覆盖全屏，无需放大导致缩放失真
- **旋转不抖动**：GPS 每秒一帧，直接套用航向会跳变；用常驻 `Ticker`
  把展示角度以 16% 系数平滑逼近目标角，并做**跨 0°/360° 就近取角**
  （否则 359°→1° 会反向绕一整圈）
- **HUD 不随地图旋转**：四角信息固定在屏幕坐标系，任何角度都保持水平可读
- **深色半透明 HUD**：底色 `black 52%` + 白色文字，浅色/深色底图上都可读
- 首帧尺寸为 0 时跳过地图层，避免把 0 尺寸传给地图与投影

### 🔧 其他
- l10n 三语新增 8 键（沉浸地图、航向朝上、正北朝上、跟随我、发送倒计时等）

## [1.6.72] - 2026-09-10

### 🗂️ 设置页整理

**① 删除「聊天」设置页，内容并入「数据」页**
- 原「聊天」页实际只剩两件事：清空聊天记录、管理联系人；前者与「数据」页职责重叠
- **清空聊天记录 → 并入「数据维护」页**：新增独立卡片（显示当前条数 +
  清空按钮 + 二次确认弹窗）
- **原「聊天」入口替换为「设备」**：新增 `DeviceSettingsPage`，点开显示
  「前方施工，尚未开放」占位（图标 + 提示文案），为后续电台设备接入预留
- **「管理联系人」一并移除**（消息页仍可添加/收藏联系人，但不再有删除入口）

**② 整理「连接」设置页**（原先 4 张卡片职责混乱）
- **「服务器（连接状态）」+「服务器配置」→ 合并为「APRS-IS 连接」**
  —— 原先两张卡标题都指向服务器、语义重复；现为一张：
  连接横幅 → 连接信息 → 服务器/端口/Passcode/WebSocket → 配置变更提示与重连
- **「存储上限」从「过滤」卡片中拆出**，独立为「数据上限」卡片
  —— 最大台站数 / 数据包条数 / 轨迹点数三项与「取哪些台站」无关，
  而是「本地保留多少数据」，混在过滤卡里语义错位
- 过滤卡片副标题同步修正：`接收范围与台站上限` → `过滤中心与接收半径`
- 整理后顺序：**APRS-IS 连接 → 过滤中心 → 数据上限 → 接收筛选**

### 🔧 其他
- l10n 三语新增 11 键（设备设置、前方施工、数据上限、APRS-IS 连接、聊天记录等）

## [1.6.71] - 2026-09-10

### 📈 轨迹与数据包上限改为可配置（原先硬编码，明显偏小）
排查发现「轨迹显示不全」不是单一原因，而是 **4 处独立上限/条件**叠加，
且数据包另有 1 处硬编码：

| 项 | 原值 | 现值 |
|---|---|---|
| 数据包保留条数 | 硬编码 **200** | **2000**（可配置，下限 100） |
| 台站轨迹点数 | 硬编码 **60** | **300**（可配置，下限 20） |
| 演示模式加点上限 | 硬编码 60 | 同上 |
| 我的轨迹点数 | 硬编码 200 | 同上 |

- 抽出 `AppState.maxPackets` / `maxTrackPts` 两个字段并**持久化**
  （原先散落 4 处魔法数字：`state.dart` 的 2324 / 2208 / 2916 / 1452 行）
- 新增 setter：`setMaxPackets()` / `setMaxTrackPts()`
  —— 改小会**立即裁剪**已超量数据，不会等下次才生效
- 设置页「接收范围」区新增两个输入项（复用既有 `SettingsInput` 模式，
  与 `maxStations` 一致）：**数据包保留条数**、**轨迹点数上限**
- l10n 三语新增 4 键

### ⚠️ 仍存在、需你决定的一项：轨迹不持久化
- `_saveStations()` 的 JSON 里**没有 `track` 字段**，所以**重启 App 后所有轨迹清零**
- 未擅自修改的原因：轨迹一旦落盘，体积会随「台站数 × 轨迹点数」增长
  （如 500 台站 × 300 点约数 MB），而 `SharedPreferences` 是全量 XML 加载，
  可能拖慢启动。需先确定策略（只持久化收藏/跟踪台站？限制总点数？）
- 另：记录条件为**位移超过 20m 才记点**，因此**慢速移动或原地微动时点会稀疏**，
  这是刻意避免静止堆积重复点，但也会让轨迹显得不连续

## [1.6.70] - 2026-09-10

### 🐛 天气面板：点击面板外的空白处无法关闭
- 根因在 `DraggableScrollableSheet` 的 `expand` 参数。Flutter 源码里：
  `widget.expand ? SizedBox.expand(child: sheet) : sheet` ——
  我此前设了 `expand: true`（也是默认值），sheet 被 `SizedBox.expand`
  **撑满整个屏幕**，面板的渲染树因此盖住全屏；点击「面板外」的空白处
  落到的是面板自己的树，**永远到不了下层遮罩**，所以点空白退不出去
- 改为 `expand: false`：sheet 只占 58%，上方空白归还给遮罩，点击即关闭。
  `snap` 吸附不受影响（吸附位置按 `constraints.biggest.height` 计算）
- 另显式声明 `isDismissible: true` / `enableDrag: true`，并给出可见遮罩
  （黑色 28%），让「点外部可关闭」这件事可被感知

### 🐛 台站列表不显示自己台站的设备信息
- 本机信标的 `path` 首段是 `APALOC`（本应用专用标识），而**官方 tocalls
  设备库里没有该条目** → `toCall` 查不到设备 → `deviceName` 为 null
  → 台站列表里自己（以及其他 APRSlocus 用户）**不渲染设备标签**
- 在设备库里内置一份补充映射（`APALOC` / `APRSLOCUS` / `APOLOCUS`
  → APRSlocus，类别 `app`），每次解析库后追加，
  **远端刷新（会整体覆盖 `_devices`）不会把它冲掉**
- 效果：自己的台站在列表/详情里显示「APRSlocus」设备标签，
  并出现在「设备类别」筛选中（手机 App）

## [1.6.69] - 2026-09-10

### 📍 修复 iOS / macOS 无法定位（两个平台各自不同的根因）

**macOS：缺少沙箱出网权限，整个网络是死的**
- `DebugProfile.entitlements` 与 `Release.entitlements` 均开启了
  `com.apple.security.app-sandbox`，但**都没有 `com.apple.security.network.client`**。
  沙箱下缺少该键会阻断**一切对外连接** —— 所以不只是定位：
  APRS-IS 连不上服务器、天气、检查更新全部失败
- 已补 `com.apple.security.network.client`（两个 entitlements）
- 另补 `com.apple.security.personal-information.location` + `NSLocationUsageDescription`

**iOS：定位通道从未实现**
- `ios/Runner/` 里**没有 `com.aprslocus/location` 通道的任何实现**，
  `Info.plist` 也**没有 `NSLocationWhenInUseUsageDescription`**
- 而 Dart 端 iOS 走原生分支 → `checkPermissions` 抛 `MissingPluginException`
  被 catch 当作「未授权」→ 永远停在「请授予定位权限…」，实际永远不可能授权
- 已补：`NSLocationWhenInUseUsageDescription` / `NSLocationAlwaysAndWhenInUseUsageDescription`
  / `UIBackgroundModes: [location]`

### ✨ macOS 改为原生系统定位（原先只有城市级 IP 定位）
- 原先 macOS 被归入「桌面 → IP 网络定位」，误差常在数百公里，对 APRS 上报无意义
- 新增 `macos/Runner/LocationPlugin.swift`（CLLocationManager，含 Wi-Fi 定位），
  由 `MainFlutterWindow.awakeFromNib` 用引擎 messenger 注册
- 现在 macOS 与 iOS 共用同一套通道契约与单位（alt 米 / speed 米每秒 / bearing 度、无效 -1）

### ✨ iOS 新增原生定位实现
- 新增 `ios/Runner/LocationPlugin.swift`：
  `isAvailable` / `checkPermissions` / `requestPermissions` / `startService` /
  `stopService` / `setLocationMode` + 事件通道上报定位
- 由 `AppDelegate.didInitializeImplicitFlutterEngine` 通过
  `engineBridge.applicationRegistrar.messenger()` 注册（引擎头文件中该属性即
  面向「应用级方法通道」的入口），不改动会被重新生成的 `GeneratedPluginRegistrant`
- 丢弃系统首次回调的过期缓存定位（>15s），避免定位瞬间跳到很久以前的位置

### 🛟 兜底：原生通道缺席时自动回退 IP 定位
- `LocService.start()` 在 iOS / macOS 先探测通道是否存在
  （仅这两端探测：Android 的 `checkPermissions` 返回真实权限状态且不抛异常）
- 通道缺席时回退 IP 网络定位并提示「系统定位不可用，改用网络定位…」，
  不再出现「永远等待授权」的死状态
- 两个 Swift 文件已加入各自 Xcode 工程的 Sources 编译阶段

## [1.6.68] - 2026-09-10

### 📊 统计面板：「最近上报」「最远距离」不够精准
- **最近上报**（两个原因）
  1. 台站页**没有秒级 tick**（注释里写的「页内秒级 tick」实际已不存在），
     `_ago()` 只在台站版本变化时才重算 → 「5 秒前」会一直停在「5 秒前」。
     现已为统计面板内置 **1 秒 tick**（仅面板挂载时计时，开销可忽略）
  2. 只给一个无法核对的时间。现同时**显示该台站呼号**
- **最远台站**（三个原因）
  1. **不过滤无效坐标**：`(0,0)` 空岛或解码异常的离谱坐标会直接变成「20000 km」。
     现排除越界与空岛坐标
  2. **不过滤过期/离线台站**：磁盘恢复的历史台站、早已离线的台站也会被计入。
     现**只统计当前仍在线的台站**（5 分钟内上报，与列表口径一致）
  3. **`farCall` 算了却从不显示**：只给「1200 km」没法核对。
     现**显示最远台站呼号**
- 顺带修掉一处自造重复：「最近上报」原先在总览区与「其他指标」卡各出现一次，
  后者改为「大网格数」

### 🐛 接收侧：CsT 匹配收紧为「锚定备注开头」
- 上一版为兼容带前导空格的报文，把 `ddd/sss`（CsT）放宽成**任意位置**匹配，
  反而引入误判。真实语料（1088 条位置包）实测：
  - `'APRS iGate 438.650/144.640MHz'` → 把 `650/144` 当成 **144 节 = 266 km/h**，
    并从备注里删掉原文
  - DF 报告的 `'/031/000'` → 误判为方位角 31
  - FMO 证书 base64 里偶然的 `'298/436'` → 误判
- 现改为锚定 `^\s*(\d{3})/(\d{2,3})(?![0-9])`：既符合 APRS101（CsT 位于备注最前），
  又容忍 1 个前导空格（兼容本应用 v1.6.68 以前及同类缺陷固件发出的报文）
- 复核结果：**消除 3 处误判、0 处真实数据丢失**（命中 261 vs 旧 264，差的正是 3 条假阳性）
- 回归测试补 4 个真实报文用例（iGate 频率 / DF 报告 / 规范格式 / 旧版缺陷格式）

### 🎨 雨丝观感：由「粗而杂乱」改为轻薄雨幕
参数实测收敛（雨、雪、雾、雷闪共用同一套粒子框架）：

| 参数 | 之前 | 现在 |
|---|---|---|
| 近景雨丝数量 | 30–48 | **20–34** |
| 远景雨幕数量 | 24–38 | **14–26** |
| 近景线宽 | 1.0–2.8 px | **0.75–1.5 px** |
| 近景透明度 | 0.20–0.68 | **0.05–0.30** |
| 雨丝长度 | 14–42 px | **9–17 px**（×强度系数 0.35） |
| 远景线宽 | 0.7 px | **0.5 px** |
| 远景透明度 | 0.04–0.26 | **0.03–0.14** |

- **线宽**几乎砍半（上限 2.8 → 1.5；手机 DPR 3 下原先约 8 物理像素，确实过粗）
- **透明度**整体压低，且近景拆成「实 / 虚」两档（虚档为实档的 45% 透明度），
  用**纵深**代替单纯堆叠，观感更有层次而不显乱
- **长度收敛**：原先 14–42px 随机跳变是「杂乱」的主因，现收敛到 9–17px
- 横向摆幅与倾角一并收敛（4→3、2.0+2.0i→1.2+1.1i），减少左右飘忽感

### 🎨 组件的透明度
- 新增**背景纱层**：给动态背景统一叠一层极淡的黑色渐变
  （浅色 5%→9% / 深色 10%→16%，仅一次 fill，开销可忽略），
  让云雨稳定处于「背景」地位、不抢主体文字，同时柔化云团边缘
- **卡片底色略提高**（浅色 0.15→0.19 / 深色 0.10→0.14，
  建议卡 0.07→0.10），保证雨丝飘过时文字依然压得住

## [1.6.67] - 2026-09-10

### ✨ 天气面板
- **可向上滑动展开**：改为 `DraggableScrollableSheet` —— 仍以**半屏（58%）**弹出，
  向上拖动可展开到 94% 覆盖更多内容，向下拖动收起；吸附档位「半屏 / 近满屏」。
  整页内容绑定 sheet 的 scrollController，因此**在任意位置**都能拖动展开
- **业余无线电建议移到三天预报之前**：建议是「要不要架台/怎么通联」的即时决策依据，
  比三天预报更该先看到；顺序调整为 建议 → 三天预报 → 近 15 日 → 详细数据
- 顶部暗角渐变改为随内容滚动（底部淡出到全透明），配合展开后不再出现
  「滚动时固定黑块压住卡片」的观感

### 📊 统计面板
- **移除「平均速度」**：该指标把不同时段、不同运动状态（含静止/离线）的台站速度
  混在一起求平均，数值无法解释、也不可行动，属无意义聚合。已删除
- 补上两个可解释的指标：总览区第三项改为**移动台站数**，
  「其他指标」改为 **在线率**（在线 / 接收范围内台站总数）

### 🏅 荣誉墙
- 授予 **BG7ODE「早期成员」** 荣誉（`docs/members.json` v38）
- 说明：App 与官网均为**运行时拉取** members.json，故该名单更新**无需发版**即时生效

## [1.6.66] - 2026-09-10

### 🎨 统计面板 UI 优化（建立视觉层级）
- **系统总览改为「大数字」层级**：总接收数 / 台站总数以 26px 特粗字呈现，
  次要与第三层指标（总发送 / 接收速率 / 连接状态 / 容量 / APRSlocus 用户 /
  最远台站 / 我的大网格 / 最近上报 / 平均速度）分两行小号列出，
  一眼能看出主次；不再是一排 6 个等重小方框
- **去掉内层「描边小方框」**：原先 6–9 个带底色圆角小格子（仪表盘感）改为
  「值在上、标签在下」的无框排布，靠间距与字号分层，更透气
- **分布列表减列**：原来一行挤 5 列（排名 / 名称 / 条形 / 数量 / 百分比），
  现去掉冗余的百分比列（**条形本身已表达占比**），改为
  「色点或排名 + 名称 + 条形 + 数量」，数字并加千分位
- **大网格前三名高亮**：排名徽章加淡蓝底与蓝色序号，第 4 名起条形降透明度，
  排名感更强
- **卡片统一**：圆角 14、去掉描边（靠底色分层）、内边距收紧；区块标题与
  天气面板同一套字号
- **清掉硬编码深色值**：原先写死 `0xFF1B2230` / `0xFF222A39`，改为使用
  主题 token（`C.white` / `C.greyBg` / `C.border`，本身已随深浅色切换），
  深色/自定义主题下不会再出现色偏

## [1.6.65] - 2026-09-10

### 🐛 修复：使用台站筛选时列表只剩一句「未找到台站」
- 现象：应用台站筛选（或在有搜索词 / 接收范围）后，若没有台站符合条件，
  列表区只显示「未找到台站」，**看不出是被什么条件挡掉的，也无法一键清除**
- 说明：筛选逻辑本身是正确的。典型触发场景是——**App 刚启动时从磁盘恢复的
  台站 `lastHeard` 都是旧的，有效状态即为离线**，此时点「在线」筛选自然一个
  都不剩（这是正确结果，不是筛选算错），但界面缺上下文
- 现在改为**筛选感知的空状态**：
  - 无任何条件时：仍显示「未找到台站」
  - 有筛选/搜索/接收范围时：改显示「当前筛选条件下没有台站」+ 原因说明
  - 列出**全部生效条件**（状态 / 类型 / 同款软件 / 设备类别 / 设备型号 /
    搜索词 / 接收范围×N），一眼看清是什么把台站挡掉了
  - 提供一键**「清除筛选」**（清空台站筛选）与**「清除搜索」**
  - 空状态区域可滚动，窄屏/横屏不会被挤掉
- 新增回归测试：过期台站的有效状态为离线 → 「在线」筛选应得空结果、
  清空筛选后恢复全部、`isEmpty` 判定正确（固定住空状态切换所依赖的契约）

## [1.6.64] - 2026-09-10

### 🎨 天气面板：默认半屏 + 上半部分信息加密
- **弹出高度改为「优先半屏」**：由 88% 屏幕高降到 **58%**，不再一上来就占满屏幕；
  底部卡片区域可滚动，**顶部温度与关键指标固定可见**
- **上半部分信息密度提升**：新增一行「今日 18° ~ 26° · 体感 25° · 观测 14:30」，
  并把原先沉在底部的**关键指标上移到顶部**（湿度 / 风向风力 / 气压 / 能见度 /
  露点 / 云量，两列紧凑清单）
- **消除重复**：指标总表统一由 `_metricPairs()` 提供，前 6 项在顶部、
  其余（风速 / 降水 / PM2.5 / PM10 / 首要污染物 / 日出 / 日落 / 紫外线）
  留在底部卡片，两处**互不重复**
- 中部留白由 84px 收窄到 34px（顶部已承载信息，留白改为纯粹的背景展示区）

## [1.6.63] - 2026-09-10

### 🐛 修复：雨丝/雨幕「消失」（v1.6.57 起存在）
- 根因：v1.6.56 做性能优化时把雨丝由逐滴 `canvas.drawLine()` 改为批量
  `canvas.drawPath()`，但**漏了 `..style = PaintingStyle.stroke`**。
  `drawLine` 不受 `Paint.style` 影响，而 `drawPath` 默认是
  `PaintingStyle.fill` —— 只有两个点的开放路径按填充处理时面积为 0，
  **完全不渲染**。因此自 v1.6.57 起雨丝（近景）与雨幕（远景）其实一直画不出来，
  v1.6.57「雨丝密度提升」也因此看不出效果
- 已为近景雨丝、远景雨幕显式加上 `PaintingStyle.stroke`；
  并复查全部 `drawPath` 调用点（雨丝/雨幕/闪电均已 stroke，
  雪/太阳/雾为 `drawCircle`·`drawRect` 填充，无需改动）

### ⚡ 性能：动态背景不再「卡」、不再像纯 CPU 画界面
经实测量化（400×680 画布，软件光栅化基准）：

| 方案 | 每帧耗时 |
|---|---|
| 原实现：每帧 12 次 `MaskFilter.blur` 云团 | 2.61 ms |
| 仅雨丝（不含云） | 0.39 ms |
| **新实现：云朵烘焙成图片后 blit** | **1.08 ms（2.4×）** |

- 卡顿根因：`MaskFilter.blur` 会强制**离屏渲染 + 多次采样**，而原实现每帧
  对 4 朵云做了 12 次模糊，占特效层约 **84%** 开销；Windows 桌面还会因此
  退化到 CPU 光栅化（观感即「纯 CPU 计算界面」）
- 现在把云朵**离线烘焙成一张 `ui.Image`**（模糊只做一次），
  每帧仅 `drawImageRect` 贴图 + `ColorFilter` 调色
- 特效层抽出 `_FxLayer` 并在内部包 `RepaintBoundary`
  （`isComplex` + `willChange`）：**每帧只重绘背景这一层**，
  不再连带面板上的全部文字与卡片一起重光栅化
- 画笔/着色器按需缓存（含云朵贴图着色），不再每帧重建 `Paint` 与 `Gradient`

### 🎨 特效观感重做
- **云**：由「单个椭圆 + 两个圆鼓包 + 一个点」改为 1 个偏平底盘 + 5 个大小不一的
  团块叠成，轮廓更蓬松自然；强度仍驱动数量(2–4)/明暗/漂移速度
- **雨**：明显加长（14–28px）、下落加快（约 0.7–1.1s 穿屏，原先太慢像在飘雪）、
  倾角更大、近景远景分层对比更强
- **雷雨**：整屏瞬闪改为双频叠加（3Hz+7Hz）形成不规则节奏，另加闪电支干
- **晴**：新增柔和日晕（径向渐变）+ 极缓慢细卷云，不再只是几个亮点
- **雾**：改为几条横向雾带（线性渐变）缓慢漂移，替代原先的实心椭圆
- **雪**：下落速度调慢（约 5–9s 落到底），不再像雨

### 🎨 面板 UI 重做（统一设计规范）
- **顶部暗角**：从「一块黑色圆角方块」改为**全幅渐变**（black .36 → .10 → 0，
  280px 高、无圆角无边界），不再像一块污渍
- **去掉逐字阴影**：原先城市名/温度/状况/分组标题/建议正文全部套 `_kTextShadow`，
  文字发糊；现改为由顶部渐变 + 卡片半透明底承担可读性，字形干净
- **温度排版**：由「52px 里塞一个同样巨大的 °」改为**大数字 58 + 小度数 22 且抬高**，
  字距收紧（-2），并让天气图标与状况文字并入同一基线组
- **统一圆角/层次**：面板 28 → 卡片 24 → 内层 16/14/12，替代原先 20/16/11/10
  的随意取值；**去掉卡片黑色投影**（叠在彩色渐变上会发灰变脏），
  仅靠白色半透明面 + 1px 描边分层
- **空气质量胶囊**：由高饱和实色块＋投影，改为**深色半透明底 + 等级色圆点 + 文字**，
  在任意背景上都耐看且不抢主体
- **三天预报行**：列宽对齐、字号统一，行间用**细分隔线**替代 9px 空隙；
  日期列改为「今天 / M·d」两行，最低温降为 70% 白、最高温加重，层级更清楚
- **详细数据**：把原先 **12 个描边小方格**（3 列 × 4 行，低对比度、仪表盘感）
  换成**两列「标签 —— 数值」+ 细分隔线**的清单式排布，可读性显著提升
- **建议条目**：去掉「3px 竖条 + 描边级别胶囊 + 图标」三重装饰，
  改为**色点 + 小号彩色级别文字 + 正文**；危险项仅用淡色底，
  不再堆边框
- **「查看近 15 日天气」**：由 `OutlinedButton` 改为自定义按钮
  （固定 44 高、可内容居中、字重可控、右侧 chevron），与卡片风格统一
- 15 日弹层同步采用同一套排版（细分隔线、列宽与字号统一）
- 修复：`Divider` 在 `CrossAxisAlignment.start` 的 Column 中会**塌成 0 宽而不可见**，
  改用显式 `width: double.infinity` 的细分隔线

## [1.6.62] - 2026-09-10

### 🐛 修复
- **未选择国家/地区时台站全部不可见**（存量逻辑不一致）：
  上报入口一直按「未选择国家时不限制」接收并入库，但 `stationAllowedFor()`
  在未选国家时对**所有**台站返回 false，导致台站虽已收到却在
  **台站列表 / 地图 / 统计面板 / 跟踪成员** 上全部不可见（表现为「什么都没有」）。
  现统一为 **未选择 = 不做限制（接收全部台站）**，与「接收其他台站」及上报入口语义一致；
  设置页提示同步改为「未选择国家/地区 · 不做限制（接收全部台站）」
- 新增回归测试 `test/station_filter_test.dart`：覆盖「未选国家=不限制」、
  「已选国家按前缀过滤 + 收藏始终可见」、以及 `StationFilter` 各维度命中判定


## [1.6.61] - 2026-09-10

### 📊 新增统计面板（台站面板内切换）
- 台站面板新增「台站列表 / 统计面板」切换，样式与消息页的「瀑布流 / 会话」一致；
  **刻意不做持久化**，每次进入都默认回到台站列表，不记忆上次选择
- 统计面板内容（全方位了解 APRS 接收概况）：
  - **系统总览**：总接收数 / 总发送数 / 接收速率（包/分）、台站总数与容量上限、
    连接状态、我的大网格、APRSlocus 用户数、最远台站距离
  - **台站状态分布**：在线 / 移动 / 静止 / 离线（含占比条）
  - **APRS 类型分布**：移动 / 固定 / 基础设施 / 气象 / FMO / 其他
  - **大网格台站分布**：按 Maidenhead 大网格（4 位 Field+Square）统计数量并
    降序排序，带排名、占比；另附网格总数
  - **设备类别分布**（按识别出的 tocalls 类别）
  - **其他指标**：平均速度、最近上报时间、近期数据包数
- 统计结果按「台站版本 + 收包数」缓存，避免每秒 tick 重建时对数百台站反复全量扫描

### 🔗 台站筛选可应用到地图
- 台站面板的筛选（状态 / 类型 / 同款软件 / 设备类别 / 具体型号）抽成共享的
  `StationFilter`，台站列表与地图**共用同一套判定**（`StationFilter.matches`），
  避免两处筛选行为不一致
- 地图「图层筛选」弹层新增开关「台站筛选应用到地图」（默认关闭，避免误隐藏台站）；
  开启后地图仅显示符合台站面板筛选条件的台站，并提示已生效


## [1.6.60] - 2026-09-10

### 🗺️ 台站筛选与国内图源
- **新增腾讯地图 / 腾讯卫星图层**（归入「国内地图」分组，与高德并列）：
  - 腾讯瓦片为 GCJ-02 且 **y 轴为 TMS**（与 XYZ 相反），已做 2^z-1-y 翻转
  - 引入统一的 `isGcjMapType()` 判断，地图页与跟踪页的坐标纠偏同步生效
    （此前仅高德参与 GCJ-02 纠偏，新增图源会自动对齐）
- **新增 ISS 空间站筛选**：一键筛出国际空间站台站（RS0ISS / NA1SS / OR4ISS，
  含 ARISS 相关对象台），位于台站面板筛选行

### ⚠️ 说明
- **百度地图未加入**：其公开瓦片接口（maponline*.bdimg.com）现返回空白占位图
  （需申请 AK 密钥+签名）且需 BD-09 与其自有缩放体系，待确认密钥方案后再接入


## [1.6.59] - 2026-09-10

### 🛰️ APRS 位置解析修正（对齐 APRS101 / aprslib 参考实现，实测 1172 条真实报文）
- **压缩格式（LoRa APRS 等第三方设备）解析全面修正**——此前速度/方位角无法正确解析、
  且相关字符会残留在备注里：
  - Base91 解码改为 `ASCII − 33`（此前误用自定义字符表，导致经纬度整体偏移）
  - 修正字段偏移：符号表 `c[0]`、纬度 `c[1:5]`、经度 `c[5:9]`、符号 `c[9]`、航向/速度 `c[10:13]`
  - **航向改为 4° 步进**（`c1×4`，此前直接取原始值导致方位角偏小 4 倍）
  - **速度改为指数公式** `(1.08^s1 − 1)×1.852`（此前误用线性换算）
  - 支持 csT 中的海拔字段；备注从固定段之后 13 字符起算（此前早 2 字符，
    导致航向/速度/类型字节**泄漏进备注**）
- **新增 Mic-E 解码**（第三方移动台最常用格式，此前完全无法解析）：
  纬度数字与南北、东西由目的呼号编码，经度与航向/速度在信息字段中
- **新增 `/` 前缀（带时间戳、无消息能力）位置包**，此前仅支持 `@`
- **航向/速度 ddd/sss 兼容任意位置**：部分第三方固件把 `/A=` 放在前面，
  此类报文此前会把 `255/003` 留在备注里；现在统一剥离（`000/000` 亦剥离）
- 高度 `/A=` 改为固定 5-6 位数字匹配，不再贪婪吞掉后续数字（如 `70cm`）
- 位置模糊（空格位）按模糊格中心取值；非法/越界坐标直接拒绝，不再乱解析

### 🔧 其他
- **本应用信标备注顺序修正**：把 `ddd/sss`（航向/速度）移到备注最前（APRS101 规定），
  否则 aprs.fi 等第三方地图不会解析，会把速度/方位角当普通备注文字显示
- **台站详情面板在线标签修正**：改用 `effectiveStatus`（超过 5 分钟未上报即显示离线），
  此前一直显示「在线」
- 新增解析回归测试 `test/aprs_parse_test.dart`（11 条真实报文，期望值取自 aprslib）


## [1.6.58] - 2026-09-10

### ✨ 天气组件重构
- **面板 UI 按新设计重排**：顶部为城市名 + 大号当前温度 + 天气状况 + 空气质量胶囊；中部留白作为动态背景展示区；底部改为半透明圆角卡片（不使用 BackdropFilter，避免每帧模糊开销）
- **三天预报列表**：日期（今天/明天/后天/星期）、天气图标、最低温、温度进度条（CustomPainter 绘制，颜色随温度由冷蓝到暖红）、最高温
- **新增「查看近 15 日天气」按钮**：底部弹层展示 15 日趋势（懒加载 `/v7/weather/15d`，同样含温度进度条与降水量）
- **新增空气质量**：`/v7/air/now` 取 AQI，顶部胶囊按国标等级配色（优→严重污染），详细数据区补充 PM2.5 / PM10 / 首要污染物
- **详细数据补全**：湿度/露点/云量、风向/风力/风速、气压/能见度/降水、日出/日落/紫外线
- **文字统一纯白 + 投影**：背景渐变整体加深，保证明亮背景下依然清晰

### 🎨 动态背景按强度驱动
- 新增 `weatherIntensity`（0.0–1.0）：小雨/中雨/大雨/暴雨按现象代码递增并用降水量微调，雪/雾/阴/多云为较小值
- **云层**：强度越高 → 数量越多（2–4 朵）、颜色越暗（向深灰蓝插值）、漂移越快（循环无缝缓动）
- **雨滴**：强度越高 → 下落越快、雨线越密（近景 34–56 / 远景 30–48）、透明度与长度增加、倾角变大
- 雪/雾同样随强度调整密度与速度；天气或强度切换时背景渐变以 `AnimatedContainer` 平滑过渡
- 画家改为 `CustomPainter(repaint: animation)`，粒子参数缓存跨帧复用，重绘不再重建粒子数组

### 📡 业余无线电建议大幅扩充
- 建议分级：**安全警示 / 注意 / 通联机会 / 操作提示**，按级别配色并排序展示，超过 4 条可展开
- 新增规则：雷击浪涌防护（拔馈线/断电）、雷暴前后 QRN、暴雨极端降水撤离、6 级大风禁止上塔、天线结冰驻波与冰载、0℃ 以下低温电池与冻伤、高温功放降额、沙尘与霾污染防护、露点结露、紫外线、低气压预警、高气压大气波导、日出日落灰线 DX、夜间低波段


## [1.6.57] - 2026-09-09

### ✨ 调整
- **雨丝更密集**：近景雨丝 44~52（雷雨 52 / 普通雨 44，原 26~30）、远景雨幕 42~34，保持批量 Path 绘制不增卡顿
- **成员荣誉**：荣誉墙 imThree 改为呼号 BG4LZY（members.json v33 + 官网/App 同步）


## [1.6.56] - 2026-09-09


### ⚡ 性能优化
- **天气动画大幅优化，修复雨/雷雨场景卡顿**：
  - 雨丝改为批量 `Path` 一次绘制（原先每滴逐条 drawLine + 逐条改 paint/掩膜，现近/远景各 1 次 drawPath）
  - 云朵由每朵 6-7 个模糊圆改为 1 模糊椭圆 + 2 顶部圆（mask 绘制次数降约 75%）
  - 粒子参数（位置/相位/速度/外形）首帧缓存复用，不再每帧重建随机数组
  - 削减雨/雪粒子总数上限、去掉雪粒子逐点模糊、雾纹去掉重型 blur
- 视觉基本不变，显著降低 GPU 开销，中低端机下雨也流畅


## [1.6.55] - 2026-09-09


### 🔧 调整
- **天气自动刷新改为 15 分钟**：缓存有效期由 30 分钟缩短为 15 分钟；刷新仅在 App 前台（天气组件渲染/可见时）自然触发，后台不轮询
- **移除天气面板手动「刷新」按钮**：不再需要手动更新，数据按 15 分钟自动保持新鲜


## [1.6.54] - 2026-09-09


### 🎨 优化
- **天气动画柔和化**：雨/雪粒子改为「生命周期 + 正弦淡入淡出」无缝循环（粒子在屏幕边缘渐进显现/消失，不再整屏跳变）；云与雾改为正弦往复游走（无取模 wrap）；雨丝增加轻模糊柔边、角度微抖动，近远两层次更通透
- **API Key 环境化**：和风天气 Key 不再硬编码源码，改为构建时注入（GitHub Actions Secrets: `QWEATHER_KEY` / `QWEATHER_HOST`），工作流已接 `--dart-define`


## [1.6.53] - 2026-09-09


### 🎨 优化
- **天气特效柔和化**：云改为模糊圆蓬松云团（不再是硬边椭圆），缓慢横漂有远近层次；雨丝分远近两层（远细淡/近粗亮）+ 斜向摆动 + 朦胧雨幕；雷雨云低沉并偶尔闪电动画；雪粒子近大远小、雾团柔化缓慢漂移


## [1.6.52] - 2026-09-09


### ✨ 新增 / 优化
- **天气面板多语言**：面板全部文案接入 l10n（简中/繁中/英文随 App 语言切换），包括火腿建议、天气详情项、错误提示等
- **雨量/强度影响视觉**：按降雨量级与强度动态调整背景色深浅与雨丝粒子密度/粗细/长度（小雨→阵雨→中雨→大雨→暴雨逐级增强）
- **开发者选项·天气模拟**：高级设置→开发者选项新增「天气模拟」，可一键切换 晴/多云/阴/小雨/中雨/大雨/暴雨/雷阵雨/雪/雾/跟随实时，用于预览不同天气的渐变背景、粒子特效与火腿建议
- 火腿建议/天气错误等文案本地化重构（错误改用 errorCode 便于翻译）


## [1.6.51] - 2026-09-09


### ✨ 新增 / 优化
- **天气面板增强**：新增「业余无线电建议」卡片（根据天气/风力/温湿度/能见度自动给出架台/通联/防雷/出行建议，雷雨置顶红色警示）
- **天气面板视觉升级**：按天气类型显示渐变背景（晴/阴/雨/雪/雷/雾各配色）+ 对应物理粒子特效（飘雨、落雪、雾气、晴空光点循环动画，明暗主题自适应）
- **天气更多信息**：新增 云量、露点，连同 湿度/风向/风力/风速/气压/能见度/降水/体感 三行小格展示；面板高度自适应可滚动


## [1.6.50] - 2026-09-09


### 🐛 修复
- **顶栏布局**：标题改为占满剩余空间（Expanded），修复天气/在线统计组悬在中间、右侧留白问题——天气胶囊与在线标签现在恒定贴右缘


## [1.6.49] - 2026-09-09

### ✨ 新增
- **顶栏天气组件**：在「在线」统计左侧显示当前位置天气与温度（和风天气 QWeather，图标随天气变化），点击弹出浮动面板查看体感/湿度/风向/风力/风速/气压/能见度/降水与城市名，可手动刷新
- **设置-显示 →「天气组件」开关**：可关闭顶栏天气（默认开，持久化）

### 🔧 说明
- 天气数据由和风天气 API 提供（独立开发版 Host；城市定位路径 /geo/v2/city/lookup），随我的位置自动查询并缓存（30 分钟/3km TTL）


## [1.6.48] - 2026-09-09

### ✨ 新增
- **新荣誉「播种」**：在旷野埋下种子，等待遍地开花（sower 徽章：图标/文案/配色随 members.json 在线下发）
- **荣誉墙在线化**：徽章展示顺序与图标由官网 members.json 驱动（本地兜底），此后新增徽章仅需更新官网 JSON，无需发版即可在 App 荣誉墙上呈现


## [1.6.47] - 2026-09-09

### 🚀 性能
- **地图多台站卡顿优化**：台站聚合由 O(n²)（逐对投影+线性查重）重构为 **O(n) 网格哈希**（一次性投影→radius 网格→3×3 邻域合并→桶收集）；屏幕外台站预过滤不再创建 widget；移动台站过多时自动停用脉冲动画，多台站场景显著降低 CPU/重绘压力


## [1.6.46] - 2026-09-09

### ✨ 新增 / 优化
- **台站详情显示荣誉徽章**：命中荣誉墙名单的呼号，详情面板展示其徽章并点击进入荣誉墙
- **赞助页在线更新**：sponsors.json 名单拉取（离线内置兜底）
- **地图性能优化**：脉冲圈隔离重绘 + 台站更快聚合
- **荣誉墙改名 + 按徽章分类展示**（官网）
- **首页贡献者新增赞助组**（三语）
- **官网首页新增荣誉墙入口**

## [1.6.45] - 2026-09-08

### ⚡ 调整
- **成就难度上调**：坐标 500 次、收/发短信各 50 条、数据包 5 万、台站 1500、群组 5、接收范围 5000km
- **官网页面改名「荣誉墙」主题**：成员荣誉墙 · 勋章与成就（标题/描述/hero）
- **会员卡渲染 FIRST FIX**：拉取 firstfix.json 授勋名单命中即显示；荣誉改在姓名下方胶囊

## [1.6.44] - 2026-09-08

### ✨ 新增
- **新荣誉「赠我以琼琚」**：承君厚赠，藏之于心；唯有砥砺，以报清音（授予 BG7ORC / BA3MDC）
- **大量新成员授予**：23 位早期成员批量（BA4JLD/BA4RAB/BA8AFU/…/BG7ORC 等）；BG7ORC 追加 开山/琼琚；BG9KAG 早期成员；BA3MDC 琼琚+早期成员
- **赞助与鸣谢页新增 BG7ORC**

## [1.6.43] - 2026-09-08

### ✨ 新增 / 优化
- **设置首页新增「荣誉墙」入口**（所有用户可进）：我的徽章与成就 / 成就墙 / FIRST FIX；移除电台身份卡片内占位
- **FIRST FIX 徽章**：并入账号荣誉区；文案改为「APRSlocus 1.7.0 开放」；在线授勋 firstfix.json（BG7LZQ 已授）

## [1.6.42] - 2026-09-08

### 🐛 修复
- **修复编译错误（v1.6.41 构建失败）**：荣誉墙头像 errorBuilder 返回 null 非法 → 改为占位图标；FIRST FIX 徽章定义并入 members.json 在线更新

## [1.6.41] - 2026-09-08

### ✨ 新增
- **FIRST FIX 升级为账号荣誉徽章**：并入徽章墙「账号荣誉」区（第 5 枚金色至高荣誉），在线授勋点亮；可选为「主页展示徽章」显示在呼号旁；荣誉墙与入口实时刷新
- **荣誉墙头像显示用户当前 APRS 符号**；**FIRST FIX 在线授勋**（官网 firstfix.json）

## [1.6.40] - 2026-09-08

### ✨ 新增
- **荣誉墙头像显示用户当前 APRS 符号**（设置所选符号 PNG）
- **FIRST FIX · 至高荣誉在线授勋**：官网 firstfix.json 维护授予名单，App 联网拉取命中即点亮；未授勋但全成就=可申请态

## [1.6.39] - 2026-09-08

### ✨ 新增 / 调整
- **成就难度调整**：坐标发送·请求打击 150 次、听没听到/我发出去了吗 各 20 条、Big? Big! 3000km、世界聆听者 3 万数据包、花花世界 800 台站、紧急集合 2 群组；改为累计计数解锁（支持进度）
- **FIRST FIX · 至高荣誉**：荣誉墙新增金色条目——完成 APRSlocus 1.0 全部成就后可向开发团队申请

## [1.6.38] - 2026-09-08

### ✨ 新增
- **荣誉墙专属页（App）**：呼号旁徽章入口点击进入 App 内「荣誉墙」页面（呼号卡 + 账号荣誉徽章 + 成就墙）；点任意已点亮徽章 → 浏览器打开官网徽章专属页 badge.html?honor=xxx（大图/诗意描述/持有者名单）
- **成就墙（本地解锁）**：荣誉墙在「账号荣誉」下方新增成就区，共 7 项成就随使用自动解锁并本地保存（SharedPreferences）：
  - 坐标发送·请求打击（发送一次坐标）、听没听到（收到一次 APRS 短信）、我发出去了吗？（发送一次 APRS 短信）、Big? Big!（接收范围 ≥2000km）、世界聆听者（接收超 10000 数据包）、花花世界（接收超 500 台站）、紧急集合！（组建一个群组）
  - 未解锁成就灰显锁定，解锁后点亮显示图标/名称/说明
- **优先徽章文字化**：主页/设置呼号旁优先徽章显示为「图标 + 徽章名」，多枚附 +N

## [1.6.37] - 2026-09-08

### 🐛 修复
- **「主页展示徽章」选择改为 Dialog**：设置 → 电台身份 → 主页展示徽章行点击后弹居中选择框（更稳定），已获徽章列表当前项高亮，选中即设为主页常驻徽章

## [1.6.36] - 2026-09-08

### ✨ 新增
- **设置页可自选「主页展示徽章」**：电台身份卡片新增「主页展示徽章」行（仅获得徽章者可见），点击可从已获徽章中选择常驻展示的那一枚，本地保存并优先于服务器默认；选择器列出全部已获徽章，当前项带 ✓
- **徽章专属页**：官网新增 badge.html（?honor= 展示徽章大图/诗意描述/持有者名单），会员卡资料区徽章可点直达

## [1.6.35] - 2026-09-08

### ✨ 新增 / 优化
- **徽章墙系统优化**：呼号入口显示「优先徽章」（可配置 primary，多枚才带 ×N）；徽章墙面板头部靠左大呼号、徽章行统一尺寸、已点亮徽章可点击打开官网专属卡
- **最强大脑改授 BA3RZL**：描述改为隐藏成就（为项目提供超 50% 算力支持）；移除「AI 算力支持」徽章，徽章全集收敛为 开山 / 开发人员 / 早期成员 / 最强大脑
- **徽章描述诗意化**：四枚徽章三语文案焕新（电波情怀）
- 官网会员卡资料区版式优化（大头像 + 称号色点徽章行）

## [1.6.34] - 2026-09-08

### ✨ 新增 / 优化
- **徽章墙系统**：呼号旁以「奖牌入口 🏅×N」替代拥挤的多徽章；点击弹出徽章墙面板（右上大呼号 + 逐行展示全部徽章 + 未点亮灰显锁），全集徽章：开山 / 开发人员 / 早期成员 / AI 算力支持 / 最强大脑（BG7LZQ），每枚带三语说明
- **仅 1 枚徽章时不显示数量**：奖牌入口更简洁
- 徽章定义/授予由官网 members.json 统一维护，改动即时生效无需发版

## [1.6.33] - 2026-09-08

### ✨ 新增
- **徽章墙系统**：呼号旁以「奖牌入口 🏅×N」替代拥挤的多徽章；点击弹出底部徽章墙面板（右上角大呼号 + 逐行展示全部徽章 + 未点亮灰显锁）。全集徽章：开山（极早期内测）/ 开发人员（代码·翻译·PR）/ 早期成员（早期公测）/ AI 算力支持 / 最强大脑；每枚带三语说明，点亮状态一目了然
- **BG7LZQ 授予「最强大脑」**：member.json 徽章定义与授予均从官网拉取，改动即时生效无需发版

## [1.6.32] - 2026-09-08

### ✨ 新增
- **荣誉称号体系升级**：一个呼号可拥有多个称号（如 开山 / 开发人员 / 早期成员 / AI 算力支持），App 设置页徽标与官网会员页均支持多徽章展示；名单/称号由官网 members.json 统一维护，改动即时生效无需发版
  - 开发者（BG7LZQ/BG2HCB/BA4UAX/BD3QID）：开山 + 开发人员 + 早期成员
  - BG7PGW / BG7OSL / BG7LMW：开山 + 早期成员
  - BA3RZL：早期成员 + AI 算力支持；imThree：早期成员

## [1.6.31] - 2026-09-08

### ✨ 新增
- **荣誉徽章分「开发人员」/「早期成员」两类**：设置页按呼号命中类型显示蓝色「开发人员」或金色「早期成员」徽章（翻译并入开发人员），点击打开该呼号专属 FIRST MEMBER 会员卡网页
- **名单放官网 members.json 实时更新**：徽章名单 / 会员卡页均改为从官网 members.json 拉取（含 姓名/角色/贡献/寄语/分组），改动后无需发版即可生效；内置名单仅作离线兜底
- **官网会员页翻译并入开发组**：页面收敛为 核心·开发（代码+翻译）/ 测试·反馈 / 支持与赞助 三组

## [1.6.30] - 2026-09-08

### ✨ 新增
- **设置页显示「早期成员」徽标**：当我的呼号命中 APRSlocus 早期成员名单时，设置页问候语与电台设置 SSID 行会显示金色徽标；点击在浏览器打开该呼号的专属 FIRST MEMBER 会员卡网页（官网 member-card.html）
- **地图台站标记改为真实 APRS 官方符号图标**：瓦片 / 矢量地图台站标记不再套“状态色圆点 + Material 图标”，直接显示官方 APRS 符号 PNG（按符号表+符号码匹配、更大更清晰、离线置灰），保留移动/选中脉冲圈与呼号标签
- **瓦片地图台站常驻显示呼号标签**：瓦片底图（高德等）台站图标下方常驻白底圆角呼号小标签，与矢量地图一致；选中时自动切换为详情信息条避免重叠
- **小屏设备横屏显示优化**：大屏手机横屏改用窄侧栏（阈值 920→1024pt）、顶栏/横幅更紧凑；矮横屏自动隐藏右上图例，让地图铺开更全
- **官网新增纪念页与会员卡页**：「电波无限 · 感谢同行」早期成员纪念页（memorial.html）+ FIRST MEMBER 会员卡页（member-card.html，可导出高清 PNG），三语（简/繁/EN）、`?call=` 深链直达成员

## [1.6.29] - 2026-09-08

### ✨ 新增
- **地图台站标记改为真实 APRS 官方符号图标**：主地图（瓦片/自绘）与矢量地图上的台站标记，由“状态色圆点 + Material 图标”改为“白底圆 + 状态色描边 + 官方 APRS 符号表 PNG”（3571 个符号全量支持，按 符号表+符号码 自动匹配，透明底彩色、离线自动置灰弱化），车辆 / 摩托 / 飞机 / 气象站等一眼可辨；资源缺失自动回退原 Material 图标

## [1.6.28] - 2026-09-08

### ✨ 新增
- **地图新增「Carto Positron（浅色矢量）」底图**：设置 → 显示 → 地图类型新增 CARTO Positron 观感的矢量底图（WGS-84），与现有矢量地图（OpenFreeMap Liberty）并存可随时切换；矢量底图 style 按图源分别缓存，切换风格时热重载、不重复下载

## [1.6.27] - 2026-09-07

### 🐛 修复
- **手动指定“我的位置”时接收范围过滤中心未跟随（#8）**：此前 GPS 定位会同步过滤中心，但手动输入坐标（模拟位置）路径漏同步，且会停掉 GPS，导致过滤中心永远停留在旧位置、服务器仍按旧中心推送（“附近暂无电台”）；现在手动设坐标 / 切到模拟位置时会同步过滤中心并在已连接时自动重连应用新范围

### ✨ 新增
- **设置页新增「退出应用」按钮（#9）**：Android / 桌面（Windows / Linux / macOS）在设置页底部可手动退出——确认后先保存设置、停止定位与后台服务、断开 APRS-IS，再按平台结束进程（Android 结束前台服务并移除任务、桌面直接退出），避免强杀进程导致设置未保存

### 📝 文档
- FMO 台站描述去掉“（机动消防）”括号说明（README / 官网）；
- 致谢/贡献者名单新增 **imThree**（Bug 提交与反馈）：README、官网贡献者网页（中/英/繁）、App 关于页同步更新

## [1.6.26] - 2026-09-07

### ✨ 新增
- **智能信标按速度分档**：开启后不再使用固定上报间隔，而是按当前速度自动匹配档位——每档可自定义「触发速度、上报间隔、信标图标」（图标留空则沿用“我的符号”，静止与不同速度段可显示不同图标），支持添加/删除速度档与一键恢复默认；速度越快上报越频繁，适合驾车 / 骑行 / 步行混合使用（设置 → 定位上报 → 智能信标）

## [1.6.25] - 2026-09-06

### ⚡ 性能优化
- **地图页仅在激活 Tab 时构建**：首页底部导航中，地图在后台（其它页面）时不再随数据通知反复重建全部台站标记。台站数量上千时，显著降低其它页面操作 / 切换 Tab 的卡顿与 CPU 占用

### 🐛 修复
- **修复快速创建跟踪组无法创建**：重构新建跟踪组弹层路由时序（不再用已失效的 context 操作导航栈）

## [1.6.24] - 2026-09-06

### ✨ 新增
- **群组跟踪支持快速创建**：跟踪面板新增「新建跟踪组」，从已接收台站勾选成员 + 手输呼号（逗号分隔）即可直接开始整屏跟踪，无需先建聊天群；临时跟踪组不发邀请、不入聊天列表、用完即走

### 🙏 致谢
- 关于页 / README 新增 BA4UAX（繁体中文翻译）

## [1.6.23] - 2026-09-06

### ✨ 新增 / 优化
- **竖屏地图上报状态改为底部通栏横杠**：连接后在地图底部（比例尺上方）显示一条细横条：左侧自动上报状态/倒计时，右侧「立即上报」；不再用悬浮胶囊
- **官网自动显示最新版本号**：官网首页下载按钮与 Hero 徽章通过 GitHub API 拉取最新 Release 版本动态显示，失败自动回退静态版本（免手动更新）
- **文案统一**：简体“群聊”全部归一为“群组”，繁体归一为“群組”（群聊邀请/消息/退出等 17 处），保留“群/群主/群名/群呼号”等合理短称

### 🐛 修复
- **未连接服务器不再自动定时上报位置**：此前只要开启信标+有定位，到间隔就会“模拟上报”（未连接也倒计时）；现自动定时上报仅在已连接 APRS-IS 时进行，未连接时倒计时显示「未连接」

## [1.6.22] - 2026-09-06

### ✨ 新增
- **竖屏地图左下角新增信标/上报状态胶囊**：首页地图竖屏时常驻显示「距下次上报 Xs」倒计时（绿色）或「自动上报已关闭」（灰色），胶囊内含「手动上报」按钮（无定位时变「获取定位」）；点胶囊主体打开我的位置面板（横屏/桌面由侧边栏承担，不重复）

### 🐛 修复
- **连接后“是否自动上报位置”询问在部分手机上不弹出**：原实现连接成功即标记已询问再去弹窗，若主界面尚未就绪会漏弹且永久不再询问；现改为用户做出选择后才记录，并双保险触发（连接成功延时 + 主界面首帧补查），覆盖从设置页等其它入口连接成功的场景

## [1.6.21] - 2026-09-06

### ✨ 新增
- **连接后可选自动上报位置**：连接成功后首次会弹一次「自动上报位置？」选择（自动上报 / 仅接收，记住选择不再重复打扰）；首页连接卡片新增状态条显示 自动上报中/位置未上报，未上报时可一键开启，随时可手动「立即上报」一次
- **连接/保活帧规范为 tocall=APALOC**（正申请 aprs.org 官方登记）：连接成功即发 `>APALOC:>APRSlocus CONNECT` 身份帧，15s 保活帧同步改为标准状态帧，替代原 tocall=APRS + 中文“保持连接”的非标包

### ⚙️ 优化
- **信标间隔不再逐字符弹窗**：改为失焦 / 回车时才校验提示（<60s 的强提示），同值不会重复弹
- **连接后不再自动广播位置信标**：把发射主动权交给用户（自动开关 / 手动按钮）

### 🐛 修复
- **OOBE 权限体验**：启动不再立即弹系统权限框（此前向导未完成就请求定位/通知权限）；改为 OOBE 完成后由应用引导请求并启动定位

## [1.6.20] - 2026-09-05

### 🐛 修复
- **修复定位漂移**：Android 定位服务此前 GPS 与网络（基站/Wi-Fi）定位点无差别直接上报，粗点/缓存位置会频繁覆盖准点导致标记漂移跳动。现在改为 GPS 优先、网络仅在 GPS 停更超 20 秒才兜底；精度超 150m 的粗点一律丢弃（网络兜底点限 80m）；「最后已知位置」兜底同样过滤，不再把旧缓存劣化到当前位置

## [1.6.19] - 2026-09-05

### ✨ 新增
- **繁體中文（zh_TW）界面**：设置页 / OOBE 语言新增「繁體中文」，全量界面文案转繁体（基于官方简繁转换工具，台湾习惯用词），可随时与简体中文 / English / 跟随系统切换
- **README 三语化**：仓库 README 提供 简体中文 / English / 繁體中文 三份（顶部可切换）
- **官网新增繁體中文站**：aprslocus.theez.top/zh-TW/ 上线，导航语言切换升级为 简中 / 繁中 / EN 三入口；更新日志补录至 v1.6.18

## [1.6.18] - 2026-09-05

### ✨ 新增
- **台站详情页「在线查看」**：快捷操作新增「QRZ 呼号」「aprs.fi 位置」两个按钮，一键用系统浏览器查看该台站信息
  - **QRZ 呼号**：QRZ.com 业余电台呼号数据库（QRZ 只收录无 SSID 的基础呼号，如 BG7LZQ-9 → 查 BG7LZQ）
  - **aprs.fi 位置**：aprs.fi 实时台站位置/轨迹页（使用含 SSID 完整呼号）
  - 打开失败会 Toast 提示

## [1.6.17] - 2026-09-05

### ✨ 优化
- **台站页筛选改为单行常驻 chips，即点即筛**：状态(全部/在线/移动/静止)、APRS 类型(车载/固定/中继/气象)、APRSlocus 同款、设备筛选 直接平铺为一行横向滚动 chips，点击即生效不再需要弹面板；点已选中 chip 或「全部」可取消
- **移除 FMO 筛选项**：APRS 类型中不再提供 FMO 分类筛选（FMO 台站仍正常显示）
- **设备筛选抽屉（类别⇄型号联动）**：点「设备筛选」chip 弹出底部面板，设备类别与具体设备型号两组联动——选了类别后型号列表自动收窄为该类别；已选设备时入口 chip 直接显示当前类别/型号并高亮

## [1.6.16] - 2026-09-05

### ✨ 优化
- **台站页分类筛选重做，不再平铺一排长 chip**：常驻行只保留 状态(全部/在线/移动/静止) + 一个「筛选」按钮；其余分类统一收进底部筛选面板
- **分类筛选弹层（分组选择）**：点「筛选」弹出底部面板，按  APRS 类型（车载/固定/中继/气象/FMO）／ 软件（APRSlocus）／ 设备类别 ／ 设备型号 分组；组内单选、跨组可叠加（如“在线 + 车载 + 车台 + Yaesu FTM-400D”）；有选中时面板按钮高亮，随时可“全部清除”
- **筛选结果 tag 行**：选中的类型/软件/设备类别/具体设备在筛选区下方以可单独删除的 tag 展示（点 × 即取消该维度），并提供“全部清除”
- **可精确到具体设备筛选**：设备型号分组列出当前接收范围内识别到的具体厂商+型号（如 Kenwood TH-D74、Yaesu FTM-400D、APRSdroid），出现台站多的排前，可单独或叠加筛选

## [1.6.15] - 2026-09-05

### ✨ 新增
- **台站设备识别（官方 APRS 设备仓库）**：接入 aprs.org 官方设备识别库 `aprsorg/aprs-deviceid` 的 tocalls 索引（维护者 OH7LZB/hessu，CC BY-SA 2.0），通过数据包目的呼号（to-call，如 APDR16）识别出每台 APRS 台站所用的 厂商 + 型号 + 设备类别（车载电台 / 手持电台 / 跟踪器 / 手机 App / 桌面软件 / iGate / 数字中继 / 气象站 / D-Star / 卫星台站等）
- **内置 + 联网自动更新设备库**：App 内置官方 tocalls 精简快照（389 条设备）保证离线可用；联网时后台自动拉取仓库最新 tocalls.yaml 并缓存本地，设备更新无需发版（失败静默回退内置）
- **台站列表新增「设备类别」筛选**：筛选区在原有状态 / 类型 / APRSlocus 同款之外，新增按设备类别过滤的 chips（仅出现过的类别动态显示，点按切换 / 再点取消）
- **台站行内设备标签与详情页设备卡片**：列表行识别到设备时显示「📟 厂商 型号」标签；详情页新增「设备识别」信息卡（目的呼号 / 设备型号 / 设备类别，双语）
- **搜索支持设备名**：台站列表与地图页搜索框可输入设备名 / 厂商型号快速定位（如输入 Kenwood、APRSdroid）

### 🔧 说明
- 识别范围：仅位置类数据包（`!`/`=`/`@` 起始）的目的呼号入库；通用目的呼号（APRS / TCPIP* / BEACON / MAIL）不参与识别；目的呼号随台站持久化，重启后仍可识别

## [1.6.14] - 2026-09-05

### ✨ 优化
- **设置页标题改为问候语**：顶部栏已显示「设置」标题，页内原重复的「设置」大标题改为按时段问候（早上好 / 中午好 / 下午好 / 晚上好 / 夜深了）+ 我的呼号，如「早上好，BG7LZQ」
- **用户协议页改为从官网在线加载并优化排版**：优先拉取官网最新协议全文（改协议无需发版、即时生效），失败/超时自动回退本地缓存并标注「离线缓存」；标题栏新增刷新与「在浏览器打开」；正文按 大标题 / 版本信息 / 章节标题 / 条款正文 / 分隔线 分层排版，行距更舒适；协议语言默认跟随 App 语言，仍可手动切换中英；网络与本地均失败时提供重试

## [1.6.13] - 2026-09-05

### ✨ 新增
- **OOBE 首次启动新增「用户协议」确认步骤**（语言选择之后）：需勾选「我已阅读并同意《用户协议》与 GPL-3.0 开源许可证」才能继续；提供《用户协议》（App 内全文）与 GPL-3.0 查看入口；不同意可退出向导

### 🔧 调整
- **默认信标间隔 30 秒 → 60 秒**：新用户默认按 APRS-IS 移动站建议值 60 秒，减少误用风险（已有用户保留原设置）

## [1.6.12] - 2026-09-05

### ✨ 新增
- **用户协议（使用条款与免责声明 V1.0，中英双语）**：关于页「许可证」区新增「用户协议」入口（点击进入 App 内双语协议页，可切换中文/English）；协议正文存放于 assets/terms_zh.txt 与 terms_en.txt
- **官网新增协议页**：`/terms.html`（中文）与 `/en/terms.html`（英文），首页页脚增加「用户协议」链接；正文与 App 共用同一份文本资产

### ⚠️ 安全提示
- **信标间隔低于 60 秒强提示**：在信标设置中将上报间隔设为 5~59 秒时会弹出强警告（APRS-IS 建议移动站信标不低于 60 秒，过快上报可能被视为滥用），需明确选择「仍然使用」或「改回 60 秒」后才生效

## [1.6.11] - 2026-09-04

### ✨ 优化
- **跟踪页「我」的信息精简**：不再显示自己的速度、相对时间与距离（对自己无意义），改为紧凑展示 航向°速度 · 海拔 · 网格；自己不再显示距离胶囊
- **跟踪页成员显示范围扩大**：横屏左成员栏加宽至 272、竖屏底部成员条加高至 116 且单卡加宽至 244；成员副标题最多显示 2 行，信息更完整不拥挤
- **横屏会话信息条放回地图底部**：聊天预览条从左侧栏移回地图区底部悬浮（完整样式），更符合看地图 + 消息的习惯

## [1.6.10] - 2026-09-04

### 🐛 修复
- **FMO 台站图标与其它 APRS 地图不一致**：收包识别 FMO 后不再强制改写符号为 /i，保留台站原始上报符号（如 /F、\F），图标与其它 APRS 地图一致；FMO 分类靠 fmo 结构化字段判定（无备注时补占位），不依赖图标
- **APRSlocus 台站混入 FMO 过滤**：typeGroup 移除 isAprrslocus→FMO 归并，FMO 过滤只含真 FMO；APRSlocus 走独立过滤
- **跟踪页成员行距离重复显示**：副标题移除距离拼接（仅保留行尾距离胶囊），并增强副标题信息（速度/航向/海拔/网格/相对时间）
- **编译错误**：`const SizedBox` 使用运行时变量导致三平台构建失败，去除 const

## [1.6.9] - 2026-09-04

### ✨ 新增
- **桌面（Windows / Linux / macOS）网络定位**：无系统 GPS 时改用 IP 网络定位（多服务自动切换），获取所在城市坐标作为“我的位置”，可直接上报信标 / 在跟踪组中定位；失败时提示在地图选点

### 🐛 修复 / 优化
- **聊天框回车后保持焦点**：消息页与跟踪页快捷聊天面板回车 / 发送后输入框保持焦点，可连续快速聊天
- **跟踪页底部会话条（横竖屏）**：实时显示最近收到的群/成员消息预览（带头像/未读数/角标），点击直接打开对应聊天回复，不遮挡地图
- **跟踪页体验优化**：
  - 进入跟踪页自动全览所有成员（首屏即见全部）
  - 直接点地图上的成员标记 = 跟随该成员（像素命中），空白处点击才取消跟随
  - 快捷聊天面板自动聚焦输入框

## [1.6.8] - 2026-09-03

### 🐛 修复
- **跟踪页跟随模式无限动画循环导致卡死**：build 中每次重建无条件重启动画导致死循环，改用防循环守护（动画中不重启、位置显著变化才启动）

### ✨ 新增
- **跟踪页「全览」自动保持**：点全览后成员跑出视野自动重新适配（带余量+防抖），始终全员可见；手动拖动/缩放/点成员自动退出
- **跟踪页模式徽章**：地图上显示当前状态（跟随 XX / 跟随我 / 全览保持中）
- **跟踪页成员行卡片化**：状态头像（移动导航图标/离线灰/等待沙漏）、移动中标签、距离胶囊、跟随指示、私聊快捷，视觉更接近导航风格
- **竖屏成员条改横向滑动**：一屏展示更多成员卡片
- **全览按钮状态化**：保持模式开启时高亮，再次点击退出保持

## [1.6.7] - 2026-09-03

### ✨ 新增
- **地图群组跟踪（直接引用聊天群）**：点地图页右上角👥按钮 → 选择已有聊天群，即把群成员放到整屏地图持续跟踪，支持横屏导航风格（左成员栏 + 大地图）
  - 消息页群聊会话顶部新增「群跟踪」入口，一键把当前群成员放到地图跟踪
  - 进入跟踪页临时解锁横屏，退出后恢复用户设置；横屏左成员栏 / 竖屏底部成员条
  - 跟踪列表 = 群成员 ∪ 我自己（高亮“我”）；无位置成员显示灰色“等待位置…”占位不消失
  - 成员状态（在线/移动/离线）、速度、航向、最后上报时间、距离一览
  - 点击成员平滑居中跟随其移动；一键全览；覆盖层自绘无第三方依赖

## [1.6.6] - 2026-09-02

### ✨ 新增
- **地图低缩放热力图**：缩小地图到一定级别（且台站较多）时，自动以热力图展示台站密度（蓝 → 青 → 黄 → 红色阶），替代密集标记 / 聚合球；地图控制栏新增🔥热力图开关

### 🐛 修复
- **Carto 底图水印**：Carto 浅色 / 深色 / 航行者 raster 底图 URL 增加 API key 参数，消除「API key required」水印

## [1.6.5] - 2026-09-02

### ✨ 新增
- **更新页「全部更新日志」**：更新页标题栏新增「全部更新日志」入口，底部面板按版本新→旧展示所有 Release 更新日志，当前版本带绿色「当前」标记
- **地图无台站时弹出帮助面板**：视野内无台站时底部提示点击改为弹出「地图帮助」面板，说明可能原因与基本操作（拖动/缩放、查看台站、图层、定位、搜索）并提供「连接 APRS-IS」快捷按钮；不再提供一键显示全部台站

### 🗑 移除
- **地图「覆盖全部台站」逻辑**：移除 `_fitAll` 自适应缩放（含 `_mercY`）及对应的「点击显示全部」提示

### 🐛 修复
- **国际图源（Carto / OSM / Esri / OpenTopo）地图偏移**：此前所有瓦片底图都按高德 GCJ-02 投影，国际图源为 WGS-84 底图，导致台站标记整体偏移数百米至数公里。现按底图坐标系区分：高德瓦片保留 WGS→GCJ 转换，国际图源直接使用 WGS-84 投影（含自绘兜底底图、坐标反解与悬停 datum 显示）

## [1.6.4] - 2026-09-02

### ✨ 新增
- **台站详情速度 / 高度变化图表**：每次收到位置包记录速度与高度遥测采样，详情页轨迹下方新增「速度 / 高度变化」自绘折线图（速度蓝色、高度紫色，含渐变填充与最新值强调点）
- **可自定义时间范围**：图表支持 10 分钟 / 30 分钟 / 1 小时 / 3 小时 / 全部 切换，点选即时重绘

## [1.6.3] - 2026-09-02

### ✨ 新增
- **关于页分享功能**：新增「分享 APRSlocus」入口，底部面板提供三种方式：分享到系统（Android 调系统分享面板，可分享到微信 / QQ / 短信等）、复制分享文案（含官网与下载链接）、打开下载页（GitHub Releases）

### 🎨 优化
- **模拟位置模式隐藏 GPS 相关设置**：定位来源选择「模拟位置」时，隐藏无意义的「定位模式」（纯 GPS / GPS+网络）卡片；信标上报卡片的「开启 GPS 定位」按钮改为「使用模拟位置，无需 GPS」提示
- **瓦片地图支持更小倍率缩小**：最小缩放级别由 8 级扩展至 3 级（全球概览），缩放按钮 / 双指缩合 / 滚轮 / 覆盖全部台站均生效
- **定位来源与手动定位联动**：选择「模拟位置」时，手动定位坐标设置前置显示并默认展开（便于设置模拟坐标）；选择「使用设备定位（GPS）」时，隐藏手动定位坐标设置（仅显示定位模式选择）

## [1.6.2] - 2026-09-02

### ✨ 新增
- **关于页增加官方网站入口**：用户反馈区块新增「官方网站」链接（aprslocus.theez.top），点击直接跳转

### 🐛 修复
- **v1.6.1 三平台编译失败**：定位模式设置卡片 `_locSourceCard` 的 `color` 参数把 `C.green`（static 变量，非 const）用作默认参数值，触发 `Constant evaluation error`，Windows / iOS / Android 均编译失败；改为可空参数 + 方法内回退

## [1.6.1] - 2026-09-02

### ✨ 新增
- **定位模式选择**：定位 / 信标设置新增「定位模式」选项，支持 **纯 GPS**（仅卫星定位，更省电）与 **GPS + 网络**（网络辅助定位，定位更快）两种模式，切换即时生效并自动持久化
- **原生定位按模式注册**：Android 纯 GPS 模式只监听 `GPS_PROVIDER`，GPS+网络模式额外监听 `NETWORK_PROVIDER`；最后已知位置兜底也按模式过滤，纯 GPS 不查网络位置

## [1.6.0] - 2026-09-02

### ✨ 新增
- **更多地图图层**：新增 Carto 深色 / Carto 航行者 / OSM 人道（自动子域名轮询）/ OpenTopo 地形 / Esri 街道 / Esri 影像，共 11 种底图（全部免 API Key），设置页与地图左上角菜单一键切换
- **矢量地图路径显示**：矢量图层新增「我的轨迹」（蓝色）与「选中台站轨迹」（台站颜色）折线显示，与自绘瓦片地图一致
- **矢量地图选中高亮**：选中台站 Marker 放大为实心圆 + 白色粗描边 + 阴影，选中变化即时刷新
- **地图类型菜单滚动**：图层较多时菜单自动限高可滚动，避免超出屏幕

### 🗑 移除
- **高德 JS 地图**：移除 WebView 承载的高德 JS API 2.0 实现（`amap_js_map.dart` + `amap_map.html`）及相关 `webview_flutter` / `webview_windows` 依赖，一并消除硬编码的明文高德 API Key 泄漏隐患
- **Windows 高德 JS 回退逻辑**：随高德 JS 移除，Windows 不再需要 WebView2 兼容回退与 `_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS` 编译宏

### 🎨 优化
- **瓦片降级链重构**：由高德 → Carto → OSM 三级硬编码改为通用候选列表（当前图源 → Carto 浅色 → OSM → 空白），任一图源失败自动逐级降级，矢量地图不再进入瓦片渲染
- **图源地址统一分发**：所有瓦片 URL 由 `_url(MapType)` 统一分发，新增图源只需在枚举与分发处各加一行

## [1.5.8] - 2026-08-30

### 🐛 修复
- **台站列表「在地图显示」按钮无反应**：按钮空 `onPressed` 抢占了点击手势导致 `focusOnMap` 不触发，现点击可直接跳转地图并定位该台站
- **Passcode 错误通知的「去设置」跳转无效**：原来只切到设置页首页，现直接打开「连接设置」页（passcode 输入所在位置）

### ✨ 新增
- **测试用 CI**：新增 `ci-test` 工作流（手动 / push / PR 触发），自动运行 `flutter analyze`（忽略已知误报）并构建 Windows / Android 产物，不发版、不推送任何远端

### 🎨 优化
- **设置页 UI 统一优化**：样式一致性、折叠分区收起后更紧凑、恢复开关的点击区域等（来自上游 PR）

## [1.5.6] - 2026-08-30

### 🐛 修复
- **长时间运行后 UI 卡顿（键盘输入/键盘动画明显掉帧）**：APRS 运行越久、台站越多越卡，且停止收包后卡顿仍然存在。根因是每秒 tick 对全局 AppState 全量 `_notify()`，导致 IndexedStack 内全部页面每秒重建并反复重算几百个台站数据，地图 Marker 每秒全量重建；收包越多、运行越久，GC 与主线程压力越大
- **更新页每次误弹「签名已更换 · 需卸载重装」提醒**：release 签名自 1.5.2 起已固定，旧提示残留未删干净，现彻底移除
- **OOBE 引导页切换偶发卡死**：快速连点「下一步/上一步」时 PageView 与步骤号失步；动画 Future 异常时状态卡死导致界面无响应。已改为以步骤号为唯一依据、动画带异常回退与兜底定时器，消除卡死

### 🎨 优化
- **渲染与数据隔离**：地图可见台站列表 / Marker 缓存按台站数据版本隔离——台站没变化时每秒 tick 不再重建任何 Marker；台站位置/状态/符号真正变化时仍即时刷新
- **秒级刷新解耦**：每秒 tick 改为独立通知器，只刷新信标倒计时、收包速率等秒级 UI，不再重建整个页面树
- **台站页流式加载**：台站列表改为只订阅台站数据流（`stationsStream`），连接/消息/GPS/设置等无关变化不再触发整页重建
- **页面子树记忆化**：主页重建不再连带重建全部 5 个页面，键盘动画期间不再每帧全量重建
- **台站统计缓存**：在线/移动/静止计数按台站版本惰性计算，避免每次重建全量扫描
- **台站列表 key 抖动修复**：移除每 5 秒整行重播入场动画的问题，「X秒前」改为独立秒级刷新
- **地图标记渲染**：矢量 / 高德 JS 地图按台站版本复用 Marker，不再每秒把全部台站 JSON 全量推给 JS
- **删除安装包支持多版本**：本地按版本会累积多个安装包，现支持删除前确认、列出全部本地安装包并一键「删除全部安装包」（显示数量与占用空间）

### 🛠 CI / 发布
- **移除 GitHub Actions 同步 GitCode**：发行版仅发布到 GitHub，不再自动同步 GitCode Release，也不再推送 tag 到 GitCode

## [1.5.5] - 2026-08-30

### ✨ 新增
- **界面缩放选项**：显示设置可调节界面文字缩放（85%~130%，滑块+预设快捷），实时预览
- **重新加载界面按钮**：缩放等显示调整后可一键重建整个应用，立即生效

### 🐛 修复
- **Windows 字体发虚**：改用系统字体（Segoe UI / 微软雅黑回退），替换未预装的 Roboto
- **重新加载不生效**：改为重建整个 MaterialApp（含导航栈），确保所有页面刷新

## [1.5.4] - 2026-08-30

### ✨ 新增
- **更完善的英文界面**：主页 / 消息 / 站台 / 数据包 / 地图 / 设置 / OOBE 等页面补齐英文翻译，英文环境下所有界面完整显示

### 🐛 修复
- **移除更新签名提示**：签名已固定，检查更新页不再提示"签名已更换 · 需卸载重装"
- **GitCode 附件上传优化**：每个文件独立获取上传地址，加长超时（APK 30 分钟）并自动重试，失败不阻塞构建
- **GitCode tag 同步**：tag 构建自动推送 tag 到 GitCode，Release 关联对应 tag
- **手动同步工作流**：新增 GitHub Actions 手动触发同步发行包到 GitCode

## [1.5.3] - 2026-08-29

### ✨ 新增
- **连接页重构**：连接状态并入服务器卡片，Passcode 未验证时醒目标记 + 提示
- **GitHub Actions 签名一致**：CI 使用正式 release keystore 签名，与本地一致，覆盖安装不再报签名冲突
- **GitCode Releases 同步**：GitHub Actions 构建的发行包自动推送 GitCode 发行版
- **iOS 构建支持**：CI 新增 iOS 编译 job（无签名验证编译）

### 🐛 修复
- **英文界面地图类型菜单选项消失**：分组过滤改用实际值，标题本地化
- **群聊被邀请显示 0 成员**：创建群时自动加入群主与自己
- **过滤范围保存体验**：输入/预设只改输入框，点"保存并应用"统一生效

### 🎨 优化
- **状态标签**：在线改为 5 分钟超时离线，去除"紧急"标签，保留移动/静止
- **APRSlocus 分类**：同款台站划入与 FMO 同等分类层
- **去掉屏蔽功能**：移除群成员屏蔽操作
- **键盘卡顿**：主页/站台列表搜索加防抖，台站多时不卡

## [1.5.2] - 2026-08-29

### ✨ 新增
- **地图台站聚合**：自绘地图与矢量地图均支持，台站较多时按网格聚合成聚合球（显示数量，点击放大展开），显著降低渲染卡顿
- **聚合开关按钮**：地图控制栏新增聚合开关，可随时开启或关闭台站聚合
- **自身轨迹显示**：地图显示我的位置移动轨迹（蓝色轨迹线，最多 200 点）
- **过滤半径快捷预设**：50/100/200/500/1000/2000 km 一键选择，取消最大值限制
- **Passcode 错误提示**：服务器返回 unverified 时，主页显示黄色警告横幅"Passcode 未验证 · 去设置"
- **服务器连接检测优化**：解析 `# logresp` 验证登录；渐进式重连（8→16→32→60s）
- **iOS 构建支持**：GitHub Actions 新增 iOS 编译 job（macos-latest，无签名验证编译）

### 🐛 修复
- **安装提示降级**：versionCode 改为基于版本号单调递增（1.5.2=10502），彻底解决覆盖安装报降级
- **群聊被邀请显示 0 成员**：创建群时未初始化成员，被邀请群成员列表为空；现自动加入群主与自己
- **更新提示两个 v**：tag 解析统一去掉前导 v，不再显示 vv1.4.9
- **取消呼号规范识别**：移除 WIDE/TCPIP 等呼号格式过滤，全部台站正常显示
- **测试成员补充**：关于页新增 BD3QID
- **聚合开关不生效**：自绘地图聚合未受开关控制，现已统一受 `_clusterEnabled` 控制

### 🎨 优化
- **过滤保存统一**：经纬度/半径输入与预设只改输入框，点"保存并应用"统一生效（解决上下矛盾）
- **OOBE 精简**：移除呼号页底部提示小字

## [1.4.9] - 2026-08-29

### ✨ 新增
- **GitHub Actions 自动发版**：打 tag 自动构建 Windows 安装包 + Android APK，并发布 GitHub Release（备注自动从 CHANGELOG 提取）
- **Android release 签名**：配置 keystore 正式签名，覆盖安装签名一致
- **本地一键打包**：`tool/build_all.ps1` 自动同步版本 + 构建 APK/安装包 + Inno Setup 打包
- **更新渠道切换**：检查更新页支持在 GitCode / GitHub 之间切换更新源
- **GitHub 更新支持**：从 GitHub Releases 拉取版本并下载安装包
- **GPL-3.0 开源协议**：添加 LICENSE、README 徽章、关于页许可证声明
- **多语言支持**：完整国际化框架（flutter_localizations），支持中文/English/跟随系统
- **语言选择器**：显示设置 → 通用新增语言切换；OOBE 向导首步可选语言
- **接收呼号筛选（按国家/地区）**：OOBE 新增筛选步骤（默认中国），设置页可多选国家批量接收台站
- **本地台站过滤**：不再依赖 APRS-IS 服务器 `b/` 过滤，全部本地按国家前缀过滤
- **「其他台站」开关**：接收中继/气象/FMO/APRSlocus 等特殊类型台站
- **呼号格式校验**：过滤 WIDE/TCPIP/T2 节点等非台站标识与不规范呼号
- **重新运行设置向导**：高级设置 → 开发者模式新增入口
- **转发路径可视化**：站台详情独立区块，箭头串联各跳段，中继台可点击跳转
- **关于页 Hero 封面**：logobg 背景圆角卡片 + 柔和遮罩 + 中央 Logo
- **赞助与鸣谢独立页面**：SoftCard 简洁风格 + 微信赞赏码集成

### 🐛 修复
- **CI 构建失败**：GitHub Actions 上阿里云 maven 镜像返回 502；改为 CI 自动使用官方仓库，本地继续用镜像加速
- **kotlin 版本对齐**：kotlin 插件版本对齐到 2.2.21，匹配 Flutter 工具链
- **OOBE 呼号输入无效**：增加语言步骤后 switch case 错位导致呼号未正确校验/保存，已对齐步骤编号并增加呼号格式校验
- **台站多时卡顿**：`stationAllowed` 线性查找 O(n²) → 改为传对象 + 匹配缓存 O(n)；tile 动画按稳定 key 只播一次；通知节流提升至 250ms
- **INSTALL_FAILED_UPDATE_INCOMPATIBLE**：配置正式 release 签名解决
- **重启后皮肤不生效**：`_loadPrefs` 完成后立即应用保存的主题（深色/自定义色）
- **深色模式路由过渡闪白**：MaterialApp 补全 canvasColor/surface，SplashPage 改固定深色背景
- **台站列表不按筛选过滤**：历史缓存台站仍显示，改为本地实时过滤
- **特殊台站被误杀/无法归类台站误显**：中继/气象/FMO 台站保留，普通外国台站隐藏
- **空国家列表误放行全部台站**：改为空列表时不匹配任何国家，严格按勾选显示
- **T2CS 等中继节点被当作台站**：T2 系列/IGate 确认符不再可点击
- **首页上报倒计时不更新**：每秒 tick 触发重建，下次上报秒级实时刷新
- **黑夜模式不生效**：C 颜色改为运行时可变，深浅色切换即时刷新
- **CI 构建失败**：`sync_version.py` 在 GitHub Actions 上 `android/local.properties` 不存在时报错，改为存在才更新

### 🎨 优化
- **转发路径展示**：独立区块 + 箭头串联，中继橙色 chip、协议标识灰色，视觉协调
- **连接设置重构**：拆分为接收范围过滤 + 接收呼号筛选两个独立卡片

## [1.4.2] - 2026-08-29

### ✨ 新增
- **接收呼号筛选（按国家/地区）**：OOBE 新增筛选步骤（默认中国），设置页可多选国家批量接收台站
- **本地台站过滤**：不再依赖 APRS-IS 服务器 `b/` 过滤，全部本地按国家前缀过滤，台站列表/地图实时生效
- **「其他台站」开关**：接收中继/气象/FMO/APRSlocus 等特殊类型台站（即使不匹配所选国家）
- **呼号格式校验**：过滤 WIDE/TCPIP/T2 节点等非台站标识与不规范呼号
- **重新运行设置向导**：高级设置 → 开发者模式新增入口
- **转发路径可视化**：站台详情独立区块，箭头串联各跳段，中继台可点击跳转
- **关于页 Hero 封面**：logobg 背景圆角卡片 + 柔和遮罩 + 中央 Logo
- **赞助与鸣谢独立页面**：SoftCard 简洁风格 + 微信赞赏码集成

### 🐛 修复
- **台站列表不按筛选过滤**：历史缓存台站仍显示，改为本地实时过滤（默认只显示中国 B 开头）
- **特殊台站被误杀/无法归类台站误显**：中继/气象/FMO 台站保留，普通外国台站隐藏
- **空国家列表误放行全部台站**：改为空列表时不匹配任何国家，严格按勾选显示
- **T2CS 等中继节点被当作台站**：T2 系列/IGate 确认符不再可点击
- **首页上报倒计时不更新**：每秒 tick 触发重建，下次上报秒级实时刷新
- **黑夜模式不生效**：C 颜色改为运行时可变，深浅色切换即时刷新

### 🎨 优化
- **转发路径展示**：独立区块 + 箭头串联，中继橙色 chip、协议标识灰色，视觉协调
- **连接设置重构**：拆分为接收范围过滤 + 接收呼号筛选两个独立卡片

## [1.4.0] - 2026-08-29

### ✨ 新增
- **赞助与鸣谢独立页面**：关于页留入口，新增 Hero 横幅、统计卡片、徽章标注与赞助方式卡片
- **关于页 Hero 封面**：logobg 背景横幅 + 半透明遮罩 + 中央 Logo，横屏自动铺满
- **接收地区呼号偏好**：连接设置可添加/删除指定呼号，加入过滤规则（~ 精确匹配），自动持久化
- **保存并应用过滤按钮**：一键保存当前经纬度/半径并重连生效，带绿色确认反馈
- **黑夜模式支持**：`C` 颜色改为运行时可变，深色模式 + 自定义主题色立即生效

### 🐛 修复
- **receivePrefs 未持久化**：添加/删除接收偏好后重启丢失，现已随 persist 保存
- **黑夜模式不生效**：硬编码 const 颜色改为动态读取，深浅色切换即时刷新
- **首页上报倒计时不更新**：`_onStateChanged` 仅在跳转/选点变化时刷新，改为每秒 tick 触发重建，下次上报秒级实时刷新
- **台站列表不按筛选过滤**：国家筛选仅服务器端生效，历史缓存台站仍显示；新增本地过滤，台站列表/地图实时按所选国家显示
- **特殊呼号台站被误杀**：中继/气象/FMO/APRSlocus 台站不匹配国家前缀时被过滤；新增「其他台站」开关放行特殊类型台站

### 🎨 优化
- **半径保存交互**：过滤卡片增加醒目的「保存并应用过滤」青色按钮
- **赞助界面重做**：改为与全局一致的 SoftCard 简洁风格，去除非协调的渐变 hero 与统计卡
- **微信赞赏码**：集成 WechatPay 赞赏码缩略图，点击弹出大图
- **关于页 hero**：改为带外边距的圆角卡片，柔和遮罩 + 阴影，视觉更协调

## [1.3.9] - 2026-08-28

### ✨ 新增
- **高德 JS 地图**：WebView 承载高德 JS API 2.0，客户端矢量渲染，Key 已内置
- **通知栏退出按钮**：前台服务通知新增「退出」按钮，一键退出应用
- **OSL 彩蛋图片**：关于页点击 BG7OSL 显示袋鼠彩蛋
- **接收范围无上限**：过滤半径不再限制最大值（仅保留 ≥10km 下限）

### 🐛 修复
- **过滤范围不可修改**：onChanged 每次触发 refreshAprsFilter 导致反复重连，输入被重置；改为仅在显式操作时重连
- **过滤器控制器不同步**：filterFollow 模式下经纬度/半径值外部变化后 UI 不更新；添加 build 时同步控制器
- **群聊 ACK 标识**：群聊消息不再显示发送确认图标（done/done_all）
- **高德 JS 滚轮缩放**：WebView2 给页面的鼠标坐标恒为 0 导致中心偏移；改用 Flutter Listener 从 Flutter 层捕获精确坐标
- **地图类型回退**：Windows 上高德 JS 回退为高德瓦片（避免 WebView2 兼容问题）

## [1.3.5] - 2026-08-28

### ✨ 新增
- **矢量地图（地图 2.0）**：flutter_map 客户端实时矢量渲染，数据量小、缩放清晰，无需 API key
- **地图类型选择**：设置 → 显示新增地图类型选择（高德矢量/高德卫星/矢量/Carto/OSM）
- **系统通知**：群聊邀请、成员加入/离开等群事件推送系统通知
- **通知栏连接按钮**：前台服务通知新增「连接/断开服务器」按钮，后台直接切换 APRS-IS 连接
- **台站标记呼号**：矢量地图每个台站显示呼号标签

### 🐛 修复
- **台站数据丢失**：收包台站列表满员时误删收藏/手动台站，改为优先保留；收包台站定期持久化，重启不再丢失
- **筛选规则不生效**：修改过滤半径/经纬度/跟随位置后未重连服务器，现已自动重连生效
- **两步向导"下一步"不亮**：群发/建群输入框缺少刷新触发，输入后按钮仍灰色
- **地图焦点不跳转**：矢量地图未接收焦点参数，从台站列表/详情跳转无法定位
- **群管理移除失效**：移除/屏蔽成员后未正确持久化与刷新
- **群消息 ack 噪声**：群聊广播改用 no-ack 格式，避免成员自动回 ack 刷屏
- **地图选点不返回**：设置中「在地图选点」先关闭子页面再进入选点模式
- **关于页精简**：移除技术信息区块

### 🎨 优化
- **会话列表统一**：群聊与单聊合并为一个列表，群聊带橙色群图标与「群」标签
- **群发/建群两步向导**：先选人→再填内容 / 先填名称→再选成员，带步骤指示条
- **设置页重构**：拆分为电台/定位/连接/显示/聊天/数据/高级多个子页面，卡片等高对齐
- **联系人管理重做**：搜索、筛选、在线状态、确认删除、手动添加
- **矢量地图轨迹渲染**：台站移动轨迹以彩色折线显示
- **矢量地图加载优化**：style 进程级缓存，切换页面不再重复下载

## [1.2.7] - 2026-08-27

### ✨ 新增
- **检查更新**：设置页新增入口，自动获取 GitCode 仓库最新版本
- **版本对比**：智能比较本地与仓库版本，支持 `1.2.5.b` 字母后缀
- **更新日志**：已是最新时展示最新版本发布说明
- **按平台下载**：Android 下载 APK、Windows 下载 EXE，自动分流；某版本无当前平台安装包时自动提示
- **历史版本**：折叠列表展示全部历史版本，支持任意版本下载
- **历史版本下载进度**：每个版本独立显示实时进度条 + 百分比 + 已下载大小
- **安装引导**：Android 自动引导开启「安装未知来源」权限
- **Windows 运行安装**：下载完成可直接运行 EXE 安装程序

### 🐛 修复
- 版本比较逻辑：`1.2.5` 不再被误判为比 `1.2.5.b` 新
- 版本号显示不统一：所有页面统一引用单一变量源
- 已下载卡片版本显示：改为显示实际下载的版本号，而非写死最新版本

### 🎨 优化
- 检查更新页全新 UI：渐变版本卡片、状态图标、更新内容面板
- 下载完成支持「立即安装」/「运行安装程序」/「打开所在目录」
- 支持「重新下载安装包」，本地文件按版本号区分不覆盖
- 历史版本中当前版本自动标记「当前」，无安装包版本显示「无安装包」
