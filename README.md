<div align="center">

<img src="docs/assets/logo.png" alt="APRSlocus" width="200" height="200" style="border-radius:20px;"/>

# APRSlocus

**APRS 定位追踪与地图 · 本机 APRS 客户端（不预置服务器地址）**

专为业余无线电爱好者打造的轻量级 APRS 客户端 —— 实时定位、台站追踪、消息收发、地图显示，一站式掌握电波世界的一举一动。

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Windows%20%7C%20iOS%20%7C%20Linux%20%7C%20macOS%20%7C%20Web-lightgrey.svg)]()
[![Version](https://img.shields.io/badge/Version-2.3.11-green.svg)]()
[![Flutter](https://img.shields.io/badge/Flutter-3.x-blueviolet.svg)](https://flutter.dev)

作者：[BG7LZQ (Darion)](https://theez.top) · 官网：[aprslocus.theez.top](https://aprslocus.theez.top/) · 最新版发布：[GitHub Releases](https://github.com/dariondong/APRSLocus/releases)

**🌐 语言 / Language：** [简体中文](README.md) · [English](README.en.md) · [繁體中文](README.zh-TW.md)

</div>

---

## 📖 目录

- [✨ 核心特性](#-核心特性)
- [🖥️ 支持平台](#️-支持平台)
- [📥 下载安装](#-下载安装)
- [🚀 快速上手](#-快速上手)
- [📚 使用指南](#-使用指南)
- [📡 信标与符号](#-信标与符号)
- [⚙️ 技术栈](#️-技术栈)
- [🗂️ 项目结构](#️-项目结构)
- [📦 APRSlocusBOX 行协议](docs/box-protocol.md)
- [🔨 从源码构建](#-从源码构建)
- [❓ 常见问题](#-常见问题)
- [🙏 致谢与贡献](#-致谢与贡献)
- [💬 社区与反馈](#-社区与反馈)
- [📄 许可证](#-许可证)

---

## ✨ 核心特性

### 🗺️ 实时地图追踪
- **多地图类型**：国内地图（高德地图·高德卫星、腾讯地图·腾讯卫星、百度地图·百度卫星）/ 矢量地图（标准·Carto Positron）/ Carto（浅色·深色·航行者）/ OSM（标准·人道）/ 地形（OpenTopo、Esri 等高线·浮雕·山体阴影）/ 天地图（矢量·影像·地形）/ Esri（街道·影像），设置页一键切换
- **离线地图**：支持框选矩形区域下载离线瓦片包与存储管理，无网环境下正常浏览地图
- **矢量地图**：基于 `flutter_map` + `vector_map_tiles` 客户端实时渲染，数据量小、缩放清晰、**无需 API Key**，坐标为 WGS-84，支持显示我的轨迹与选中台站轨迹
- **国内坐标与投影对齐**：高德/腾讯（GCJ-02）与百度（BD-09）瓦片无缝对齐，内置 WGS-84 ↔ GCJ-02 ↔ BD-09 坐标转换与百度专用投影计算
- **实时台站显示**：所有台站位置一目了然，在线 / 移动 / 静止 / 离线状态以绿 / 蓝 / 黄 / 灰区分，活跃台站带脉冲动画
- **台站聚合（Clustering）**：台站较多时按网格聚合成聚合球（显示数量，点击放大展开），显著降低渲染卡顿，可随时开关
- **自身轨迹**：地图显示我的位置移动轨迹（蓝色轨迹线，最多 200 个点）
- **台站轨迹**：选中台站的历史移动轨迹以彩色折线绘制
- **呼号标签**：地图 Marker 直接显示台站呼号
- **聚焦定位**：从台站列表 / 详情一键跳转地图并居中定位该台站，支持平滑缩放动画与"覆盖全部台站"

### 📡 位置信标
- 一键上报位置，支持自定义信标备注内容
- 完整 APRS 1.0 标准格式，兼容主流 APRS 软件
- 自动附带高度、速度、航向、手机电量等信息（可配置）
- 可调上报间隔，首页实时显示下次上报倒计时与已发信标数
- 未定位时也可使用**演示模式**体验完整功能

### 💬 消息通信
- **单聊 + 群聊统一会话列表**，像聊天一样收发消息
- 完整消息确认（ACK）机制，支持自动应答与中文消息
- 群聊广播使用 no-ack 格式，避免成员自动 ack 刷屏
- 群聊完整生命周期：建群、邀请、确认加入、成员管理、离开
- 群聊邀请弹窗、成员加入 / 离开系统通知
- 新消息顶部气泡提示 + 未读角标
- 消息历史自动保存，重启不丢失
- 兼容中文 APRS 消息（UTF-8 / GBK 自动解码）

### 🚒 台站识别
- 自动识别 **FMO** 台站
- 同款 **APRSlocus** 台站自动标记（备注含 `APRSlocus`），显示版本 / 电量 / 高度等专属信息
- **官方 APRS 设备识别**：接入 aprs.org 官方设备库 `aprsorg/aprs-deviceid`（tocalls），通过数据包目的呼号识别台站所用 厂商 + 型号 + 设备类别（车台 / 手台 / 跟踪器 / App / 软件 / iGate / 中继 / 气象站…），内置设备库快照 + 联网自动更新
- 支持 **37 个官方符号表、3571 个标准图标**，官方 PNG 图标优先、Material 图标兜底

### 🛰️ 台站列表与详情
- **多维筛选**：状态（在线 / 移动 / 静止）、APRS 类型（车载 / 固定 / 中继 / 气象）、软件（APRSlocus）、设备类别与具体设备型号（官方 tocalls 识别）、国家 / 地区接收筛选、收藏；单行 chips 即点即筛
- **智能搜索**：按呼号 / 类型 / 备注 / 网格 / 设备名实时搜索（防抖，台站多也不卡）
- **多种排序**：呼号 / 最近听到 / 距离 / 状态
- **详情页**：经纬度、Maidenhead 网格、速度、高度、航向、与我距离与方位角、天气数据、移动轨迹、转发路径可视化（箭头串联各跳段，中继台可点击跳转）、最近原始数据包
- **快捷操作**：复制坐标 / 网格、在地图显示、导航到该台站、在奥维互动地图打开、在线查看（QRZ 呼号库 / aprs.fi 位置轨迹）

### 📦 数据包与日志
- **原始数据包查看**：等宽字体展示 + 时间戳，长按复制
- **解析列表模式**：位置 / 消息 / 气象 / 状态 / 物体分类展示，支持类型筛选与全文搜索
- **调试日志页**：分级日志（调试 / 信息 / 警告 / 错误），一键复制 / 清空，便于排查

### ⚡ 连接与后台
- **五种数据来源，可多选同时收**：
  - **APRS-IS** —— 互联网接入，公共服务器自动连接，后台保持在线
  - **TNC** —— 蓝牙 SPP / USB 串口 / 桌面串口，KISS 或 **AX.25 HDLC 原始帧**（自动识别位填充 / 已去填充），可作双向网关；报头 **ToCall 可配置**（默认 APALOC）
  - **音频** —— 声卡 AFSK 1200（Bell 202）软 TNC；Windows 优先 **WASAPI**（失败自动回退 winmm），支持设备格式自动转换与**系统播放回环**，不再需要虚拟声卡；ToCall 可配置
  - **PKWDWPL** —— 读 Kenwood 电台输出的 `$PKWDWPL` NMEA 航点语句，**只收不发**
  - **Icom WLAN** —— IC-705 / IC-9700 / IC-7610 / IC-905 走 Wi-Fi 或以太网直连电台：PTT 与频率走 CI-V、音频走网络，不占音频口

  多条链路可以一起收报文（都进同一条解析管线），**发射来源单独指定一条**
  （同一呼号从两条链路发出去会造成重复报文）。
- **泉盛 UV-K10 Pro（蓝牙）**：在 **设置 → 设备 → 泉盛 UV-K10 Pro** 连接，接收 APRS 并显示到地图。原厂中文 `8.01.49` 及以上可在「电台 APRS 设置 → 蓝牙 APRS 发射」手动发信标或短信，也能开启自动发射信标。开启前须授权射频发射，并把电台的定时信标周期设为 `0`、保存后按机身提示应用，避免重复发射。自动发射可选「跟随应用计时」（应用发自动信标时 K10 同步发 RF）或「独立计时」（K10 按自己的间隔发）；手机自动发射默认关闭，蓝牙断开后停止。它不作为通用 TNC 发射来源。
- **公共射频中继**：在 **设置 → 设备 → 射频中继与反馈** 选择 TNC、声卡/WLAN 或 K10。RF→RF 使用原始 AX.25 帧，默认只处理中继路径中的 `WIDE1-1`；网关下行复用原有双向 iGate 开关及当前链路最近听到的台站。断线或切换链路后须重新启用中继，K10 还须在设备页授权本次连接转发。反馈表示观察到远端回包，不等于保证送达。
- **K10 两端配置与坐标排查**：[电台、手机、位置来源、中继和网关完整步骤](docs/k10-setup.md)。固定信标配置不等于电台 GPS 实时位置。
- **电台控制（Hamlib / rigctld）**：可一键启动本机 rigctld，也可**复用已运行的 rigctld**；多个程序统一连 TCP 端口共享同一个 CAT 串口，避免 Windows 独占 COM 口被反复抢占。
- TCP 直连（桌面 / 移动）与 WebSocket（Web 平台）双实现
- 服务器地址与端口由你自己填写（留空 = 不连接任何服务器），解析 `# logresp` 验证登录，Passcode 未验证时主页黄色警告横幅
- **渐进式重连**（8 → 16 → 32 → 60 秒）
- **Android 前台定位服务**：GPS 持续上报 + 系统通知，通知栏可直接"连接 / 断开"服务器、一键"退出"应用
- 收到消息 / 群聊事件推送系统通知
- 按国家 / 地区接收台站筛选，按经纬度 + 半径过滤接收范围（50 / 100 / 200 / 500 / 1000 / 2000 km 快捷预设）

### 🎨 个性化与体验
- **多语言**：支持 6 种界面语言（简体中文 / 繁體中文 / English / 日本語 / Bahasa Indonesia / Español / 跟随系统），首次启动可选
- **深色模式** + 自定义主题色，即时生效
- **界面缩放**（85% ~ 130%，滑块 + 预设快捷），一键重新加载界面
- **六步引导向导（OOBE）**：语言 → 欢迎 → 呼号 / SSID → 符号 → 接收筛选 → 服务器连接，上手零门槛
- 详情页 / 设置页丰富的交互彩蛋

### 📱 桌面小组件（Android）
- **三款独立小组件**，适配不同使用场景：
  - **天气面板小组件**：可自由缩放（4×2 主面板 / 2×4 竖长 / 2×2 紧凑 / 4×1 单行通栏），业余无线电操作提示随天气动态切换，背景随天气与系统深色模式自适应渐变
  - **链路与系统状态小组件**：直观展示 APRS-IS / TNC / 音频 / PKWDWPL / Icom 直连状态与当前连接呼号
  - **短波传播小组件**：实时呈现地磁 K 指数、太阳通量（SFI）、太阳黑子数（SSN）与 HF 各波段传播预测建议

### 🚀 自动更新
- 应用内检查更新，支持 **GitHub / GitCode** 双渠道切换
- 智能版本比较，自动按平台分流（Android 下载 APK、Windows 下载 EXE）
- 独立下载进度、历史版本列表、一键安装 / 运行安装程序
- Android 自动引导开启"安装未知来源"权限

---

## 🖥️ 支持平台

| 平台 | 状态 | 说明 |
|------|------|------|
| **Android** | ✅ 完整支持 | 最低 Android 7.0 (API 24)，APK 直装 |
| **Windows** | ✅ 完整支持 | 绿色单文件 EXE + Inno Setup 安装包 |
| **iOS** | 🧪 可构建 | CI 已支持编译（无签名验证），需自行签名部署 |
| **Linux** | 📦 Deepin 25 | amd64 / arm64 原生构建的 DEB 安装包 |
| **macOS** | 🧪 可构建 | CI 已支持自动化构建与打包（.app / zip 无签名，自用/测试分发） |
| **Web** | 🔧 工程就绪 | WebSocket 连接 APRS-IS，自动定位暂未支持（可手动输入坐标） |

> 最新测试版安装包请在 [GitHub Releases](https://github.com/dariondong/APRSLocus/releases) 页面获取。

---

## 📥 下载安装

### Android
1. 下载 `APRSLocus_<版本号>.apk`
2. 允许"安装未知来源"后安装
3. 最低支持 Android 7.0 (API 24)

### Windows
1. 下载 `APRSlocus-<版本号>-setup.exe`（Inno Setup 安装包）或绿色单文件 EXE
2. 双击即用，无需额外依赖

### Linux（Deepin 25）
1. 运行 `dpkg --print-architecture`，下载对应的 `APRSLocus_<版本号>_deepin25_amd64.deb` 或 `APRSLocus_<版本号>_deepin25_arm64.deb`（Intel / AMD 64 位选 amd64，ARM 64 位选 arm64）。
2. 在下载目录运行 `sudo apt install ./APRSLocus_*_deepin25_$(dpkg --print-architecture).deb`，由 APT 自动安装运行依赖；目录中只保留要安装的一个版本。
3. 从应用菜单打开 APRSLocus，或在终端运行 `aprslocus`。升级也用同一条安装命令；卸载用 `sudo apt remove aprslocus`，不会主动删除用户配置。

串口使用前检查 `/dev/ttyUSB*` / `/dev/ttyACM*` 的所属组；通常用 `sudo usermod -aG dialout "$USER"` 后注销重登，不要以 root 运行应用或给所有人开放设备权限。需要本机 Hamlib 电台控制时另装 `sudo apt install libhamlib-utils`，也可连接已有的远程 rigctld。Linux 暂无原生实时声卡采集 / 播放后端，安装包不代表新增声卡软 TNC 支持；串口 / TCP KISS、APRS-IS 等仍走项目现有链路。Linux 暂用手动下载 DEB 升级，不能使用 Android / Windows 的应用内安装器。其他发行版未作兼容性承诺。

---

## 🚀 快速上手

首次启动会进入 **6 步引导向导**，全程可视化：

| 步骤 | 内容 |
|------|------|
| 1️⃣ | 选择界面语言（简体中文 / 繁體中文 / English / 日本語 / 印尼语 / 西班牙语 / 跟随系统） |
| 2️⃣ | 欢迎页：了解核心功能，建议先试用**演示模式** |
| 3️⃣ | 输入你的业余无线电**呼号**（如 `BG7LZQ-3`）并选择 **SSID 后缀**（移动端建议 `3`，手持台建议 `7`） |
| 4️⃣ | 选择代表台站类型的**符号**（汽车 / 房屋 / 人 / 卡车 / 自行车 / 房车 / 气象站 / 警局） |
| 5️⃣ | 按国家 / 地区选择**接收台站**（默认中国），可开启"其他台站"接收中继 / 气象 / FMO / APRSlocus |
| 6️⃣ | 配置服务器与 **Passcode**（**可以留空**：留空 = 不连接任何服务器）；填了就自动连接并开始上报位置 |

> **关于 Passcode**：密码填 `-1` 即可连接，但**未验证的 Passcode 无法正常收发消息**。建议到 [APRS Passcode 查询](https://aprs.cool/AprsPG) 生成你的专属 Passcode 并填入。

完成引导后，**如果你填了服务器**，应用会自动连接并开始上报位置、接收周边台站；**留空则不连接任何服务器**（也能用蓝牙 TNC / 声卡音频 / PKWDWPL / Icom 电台直连，随时可在设置里改）。

---

## 📚 使用指南

### 🗺️ 地图页
- 切换地图类型：设置 → 显示 → 地图类型（高德 / 腾讯 / 百度 / 矢量 / Carto 系列 / OSM 系列 / 地形系列 / 天地图系列 / Esri）
- 离线地图：设置 → 数据 → 离线地图（按矩形区域下载与离线浏览）
- 开启台站聚合：地图控制栏聚合开关
- 显示 / 隐藏自身轨迹与选中台站轨迹
- 顶部搜索框按呼号快速定位台站，点击台站 Marker 查看详情

### 🛰️ 台站页
- 顶部筛选芯片：全部 / 在线 / 移动 / 静止 / 离线、移动 / 固定 / 中继 / 气象 / FMO / APRSlocus
- 点击台站进入详情页，查看完整信息、轨迹与转发路径
- 收藏常用台站，快速访问

### 💬 消息页
- 会话列表：群聊（橙色群图标 +「群」标签）与单聊合并展示
- 单聊：直接输入发送，自动带消息确认
- 群聊：两步向导建群（先填名称 → 再选成员 / 先选人 → 再填内容）
- 收到群聊邀请时自动弹窗，可接受 / 拒绝

### 📦 数据包页
- 原始模式：查看完整 APRS 报文，长按复制
- 解析模式：按类型筛选 + 搜索，直观理解协议字段
- 数据包历史自动保存，支持分平台删除管理

### ⚙️ 设置页
| 分区 | 主要选项 |
|------|----------|
| **电台** | 呼号、SSID、符号、备注、显示信息、网格、当前位置 |
| **定位 / 信标** | GPS 来源、信标开关、智能信标（按转弯/距离）、上报间隔、上报内容（速度 / 航向 / 电量）、手动定位、地图选点 |
| **连接** | 服务器地址、端口、Passcode、WebSocket URL、接收范围过滤（经纬度 + 半径）、最大台站数 |
| **显示** | 深色模式、自定义主题色、界面材质（磨砂玻璃 / 云母）、语言切换、界面缩放、地图类型 |
| **设备** | 蓝牙 / 串口 TNC（KISS / AX.25 HDLC 原始帧）、声卡音频（WASAPI / winmm、系统回环）、PKWDWPL 航点、Icom 电台直连、Hamlib rigctld（可复用已有实例） |
| **数据** | 数据包 / 台站 / 消息历史管理、离线地图瓦片管理、ADIF 日志导出、备份与恢复 |
| **高级** | 开发者模式、重新运行设置向导、调试日志、佳明 LiveTrack 联动、蓝牙心率带、聊天翻译 |
| **更新** | 独立检查更新入口（支持 GitHub / GitCode 双渠道） |

---

## 📡 信标与符号

### 信标示例

APRSlocus 发送的位置信标遵循 APRS 1.0 标准：

```
BG7LZQ-3>APALOC,TCPIP*:!2148.90N/11049.14E/> /A=000328 090/050 Bat:70% APRSlocus v2.2.20
```

- 路径中的 `APALOC` 标识本台站使用 APRSlocus 软件
- 备注自动附带高度（`/A=000328`）、航向 / 速度（`090/050`）、电量（`Bat:70%`）

### 符号说明

| 符号 | 含义 | 符号 | 含义 |
|------|------|------|------|
| `>` | 汽车 | `-` | 房屋 |
| `[` | 人 | `k` | 卡车 |
| `b` | 自行车 | `R` | 房车 |
| `W` | 气象站 | `!` | 警局 |
| `i` | FMO 台站 | `'` | 小型飞机 |

完整支持 **37 个官方符号表、3571 个标准图标**，均以内置官方 PNG 展示。

---

## ⚙️ 技术栈

| 类别 | 技术 |
|------|------|
| **框架** | [Flutter](https://flutter.dev)（Dart 3.x） |
| **地图** | [高德地图](https://lbs.amap.com)（瓦片）、[天地图](https://www.tianditu.gov.cn)（瓦片）、[flutter_map](https://pub.dev/packages/flutter_map)、[vector_map_tiles](https://pub.dev/packages/vector_map_tiles)、Carto、OpenStreetMap、OpenTopoMap、Esri ArcGIS |
| **网络** | APRS-IS（TCP Socket / WebSocket） |
| **协议** | APRS 1.0（位置 / 消息 / 气象 / 状态 / 物体 / Mic-E 等） |
| **链路层** | KISS / AX.25 HDLC 原始帧（自动识别位填充 / 已去填充） |
| **音频** | Windows WASAPI（优先）+ winmm 回退；WAV 文件模式 |
| **电台控制** | Hamlib rigctld（TCP；支持复用已有实例） |
| **定位** | Android FusedLocationProvider + 前台服务 |
| **国际化** | flutter_localizations + ARB（简体中文 / 繁體中文 / English / 日本語 / 印尼语 / 西班牙语） |
| **CI / 发版** | GitHub Actions（Windows / Android / iOS / macOS / Deepin 25 双架构构建 + Release 自动发版） |

---

## 🗂️ 项目结构

```
APRSLocus/
├── lib/                      # Flutter 应用源码
│   ├── main.dart             # 入口
│   ├── app.dart              # 应用根组件（主题 / 语言 / 缩放）
│   ├── home_page.dart        # 主界面 1.0 外壳（5 Tab：地图 / 台站 / 消息 / 数据包 / 设置）
│   ├── shell2.dart           # 主界面 2.0 外壳（沉浸地图基底 + 胶囊导航）
│   ├── map_page.dart         # 地图页
│   ├── vector_map.dart       # 矢量地图（flutter_map）
│   ├── tile_map.dart         # 瓦片地图（高德 / 腾讯 / 百度 / Carto / OSM / 地形 / 天地图 / Esri）
│   ├── offline_map_page.dart # 离线地图管理页
│   ├── stations_page.dart    # 台站列表
│   ├── station_detail.dart   # 台站详情
│   ├── messages_page.dart    # 消息页（单聊 + 群聊）
│   ├── packets_page.dart     # 原始数据包页
│   ├── log_page.dart         # 调试日志页
│   ├── oobe_page.dart        # 首次启动引导向导
│   ├── settings_page.dart    # 设置首页（8 大分类入口）
│   ├── settings_pages.dart   # 各设置子页
│   ├── device_page.dart      # 外设与电台总览页
│   ├── ic705_device_page.dart# Icom 电台直连设置页
│   ├── tnc_device_page.dart  # 蓝牙 / 串口 TNC 设置页
│   ├── audio_page.dart       # 声卡音频 AFSK 设置页
│   ├── tnc_framing.dart      # KISS / AX.25 HDLC 原始帧解析与编码
│   ├── pkwdwpl_device_page.dart# Kenwood PKWDWPL 航点设置页
│   ├── export_adif_page.dart # ADIF 日志导出页
│   ├── garmin_page.dart      # 佳明 LiveTrack 联动
│   ├── track_history_page.dart# 历史轨迹回放页
│   ├── check_update_page.dart# 检查更新页
│   ├── about_page.dart       # 关于页
│   ├── sponsor_page.dart     # 赞助与鸣谢页
│   ├── state.dart            # 全局状态（连接 / 信标 / 消息 / 设置）
│   ├── models.dart           # 数据模型（台站 / 消息 / 群聊 / 符号）
│   ├── services.dart         # 定位服务 + APRS 包格式化
│   ├── aprs_parse.dart       # APRS 报文解析
│   ├── coord.dart            # WGS-84 / GCJ-02 / BD-09 坐标转换
│   ├── theme.dart            # 主题与样式
│   ├── l10n/                 # 国际化资源（中 / 繁 / 英 / 日 / 印尼 / 西班牙）
│   └── net/                  # 网络与通信层（APRS-IS / Icom LAN / WASAPI + winmm / TNC / rigctld）
├── android/                  # Android 工程
├── ios/                      # iOS 工程
├── linux/                    # Linux 工程
├── macos/                    # macOS 工程
├── windows/                  # Windows 工程（含 windows/audio WASAPI 原生 DLL）
├── web/                      # Web 工程
├── assets/                   # 资源（符号图标 / 地图页 / Logo 等）
├── APRSicon/                 # APRS 官方符号图标库（37 表 3571 图标）
├── tool/                     # 构建 / 版本同步脚本
├── .github/workflows/        # CI：构建发版 + 测试
├── installer.iss             # Inno Setup 安装脚本
├── pubspec.yaml              # 依赖与资源声明
└── CHANGELOG.md              # 更新日志
```

---

## 🔨 从源码构建

### 环境要求
- Flutter 3.x（stable 通道）
- Dart SDK ^3.13.1
- Android：JDK 17、Android SDK
- Windows：Visual Studio（C++ 桌面开发）、[Inno Setup](https://jrsoftware.org/isinfo.php)（打包安装程序）

### 通用步骤
```bash
git clone https://github.com/dariondong/APRSLocus.git
cd APRSLocus
flutter pub get
```

### 构建 Windows 安装包
```bash
flutter build windows --release
# 使用 Inno Setup 打包（版本号自动跟随 pubspec.yaml）
ISCC /DMyAppVersion=2.2.20 installer.iss
```

### 构建 Android APK
```bash
flutter build apk --release
# 产物：build/app/outputs/flutter-apk/app-release.apk
```

### 构建 Linux DEB（Deepin 25）
在对应架构的 Deepin 25 上原生构建，不要将 amd64 产物改名为 arm64：

```bash
sudo apt update
sudo apt install ca-certificates curl git unzip xz-utils clang cmake ninja-build pkg-config libgtk-3-dev libayatana-appindicator3-dev liblzma-dev libstdc++-12-dev python3 dpkg-dev binutils
bash tool/setup_linux_flutter.sh "$HOME/flutter-aprslocus"
export PATH="$HOME/flutter-aprslocus/bin:$PATH"
flutter pub get
arch=$(dpkg --print-architecture)
case "$arch" in amd64) target=x64 ;; arm64) target=arm64 ;; *) exit 1 ;; esac
flutter build linux --release --target-platform "linux-$target"
python3 tool/make_deb.py --arch "$arch"
# 产物：output/linux/*.deb 与 *.deb.sha256
```

版本来自 `pubspec.yaml`（包括构建号，预发布后缀转为 Debian 的 `~` 以保证升级顺序）。封包脚本校验所有 ELF 架构、保留完整 Flutter 资源 / 插件 / SQLite 库，并用 `dpkg-shlibdeps` 生成当前发行版的运行依赖。CI 在固定摘要的官方 Deepin 25 容器中分别用原生 amd64 / arm64 runner 编译、安装并进行非 root 桌面启动检查；ARM64 SDK 从固定的 Flutter 源码版本启动，不依赖仅有 x64 的 Linux SDK 压缩包。可单独手动运行 [Linux 构建工作流](.github/workflows/linux-build.yml)。

### 一键打包（Windows PowerShell）
```bash
# 自动同步版本 + 构建 APK / 安装包 + Inno Setup 打包
./tool/build_all.ps1
```

### iOS（无签名编译）
```bash
flutter build ios --release --no-codesign
```

### 版本号
- 应用版本统一维护于 `pubspec.yaml`（`version: 2.2.20+20220`）
- 打 `v*` tag 推送后，[GitHub Actions](.github/workflows/build-release.yml) 自动构建 Windows / Android / iOS / Deepin 25（amd64、arm64）并发布 Release，更新日志自动从 `CHANGELOG.md` 提取

---

## ❓ 常见问题

<details>
<summary><b>Q：为什么收不到消息 / 无法收发消息？</b></summary>

绝大多数情况是 **Passcode 未验证**。密码填 `-1` 只能连接，不能正常收发消息。请到 [APRS Passcode 查询](https://aprs.cool/AprsPG) 生成自己的 Passcode 并填入"连接设置"。登录后若服务器返回 `unverified`，主页顶部会出现黄色警告横幅，点击"去设置"即可直达修改。
</details>

<details>
<summary><b>Q：Passcode 该怎么设置？</b></summary>

在 OOBE 第 6 步或"设置 → 连接"中，用你的**完整呼号（含 SSID 后缀，如 BG7LZQ-3）**查询生成 Passcode 后填入即可。
</details>

<details>
<summary><b>Q：连接失败 / 频繁掉线？</b></summary>

应用内置渐进式重连（8 → 16 → 32 → 60 秒）。若持续失败，请检查网络、确认服务器地址（你填的那个）与端口是否被拦截，或在"连接设置"中更换服务器后点击"重新连接"。
</details>

<details>
<summary><b>Q：手机上收不到周边台站？</b></summary>

检查"接收筛选"是否勾选了目标国家 / 地区，并确认接收范围（经纬度 + 半径）覆盖你的位置。默认只接收中国（B 开头）台站。
</details>

<details>
<summary><b>Q：后台定位会一直耗电吗？</b></summary>

Android 端使用前台服务持续定位以保持 APRS 在线，可在"定位 / 信标"设置中调整上报间隔，或关闭信标上报、按需手动上报来降低耗电。通知栏可一键"退出"应用。
</details>

<details>
<summary><b>Q：点了「在奥维地图打开」没反应？</b></summary>

需要在本机奥维互动地图里开启 Web 第三方接口：**设置 → 高级 → Web 第三方接口**，默认端口 `57699`，并保持奥维运行。APRSLocus 会通过 `ws://127.0.0.1:57699` 注册，然后发送地图位置和临时标签。连接失败时会自动复制台站坐标，可直接粘贴到奥维搜索框；奥维的 Web 接口部分版本需要 VIP。
</details>

<details>
<summary><b>Q：Windows 上地图显示异常？</b></summary>

建议在"显示 → 地图类型"中切换为**矢量地图**（无需 API Key，兼容性最好）；或切换到 Carto / OSM / Esri 等国际图源。
</details>

<details>
<summary><b>Q：Windows 提示串口被占用 / 两个程序不能同时连电台？</b></summary>

Windows 的 COM 口是**独占设备**：一个程序打开后，另一个程序再打开同一个口一定失败。`com0com` 之类的虚拟串口对或端口镜像**不能让两个程序同时打开同一个物理串口**，只是多出两个虚拟端点。

正确做法是只让**一个**程序持有串口，其他程序通过 TCP 共享：

1. 只运行一份 rigctld，例如 PMR-171（CAT 兼容 FT-817）：
   ```bat
   rigctld -m 1020 -r COM4 -s 9600 -t 4532
   ```
2. APRSLocus 打开「由 APRSLocus 启动」+「复用已运行的 rigctld」；
3. WSJT-X / flrig / HRD 等不要再直接选 COM4，改为连接 `127.0.0.1:4532`。

如果串口被其他程序直接占着，APRSLocus 会明确提示「串口被占用」，而不是只报一个模糊的启动失败。
</details>

<details>
<summary><b>Q：声卡有声音，但解不出报文 / 电平表不刷新？</b></summary>

先在「设置 → 设备 → 音频（声卡）」里确认：

- Windows 优先使用 **WASAPI**（失败会自动回退 winmm）；WASAPI 会把 48kHz / 立体声 / 32bit float 自动转成 AFSK 需要的 22050Hz 单声道，虚拟声卡不再是必需。
- 「采集设备」要选电台/ USB 声卡的**输入**；插拔 USB 后重新点一次「采集设备」会重新扫描。
- PMR-171 等 SDR 电台要把 USB 声卡输出模式设为 **USB**，不要选 **SDR / IQ**，否则软件收到的是 IQ 数据，不是解调后的音频。
- 电平表已经改成实时订阅采集电平（约 15Hz），会跟随音频流跳动；如果一直是 0，检查 Windows 麦克风隐私权限和电台音量。
</details>

<details>
<summary><b>Q：覆盖安装提示签名冲突 / 版本降级？</b></summary>

自 1.5.2 起 Android 使用正式 release 签名，CI 与本地签名一致，直接覆盖安装即可。若从更老版本升级，请卸载后重装。
</details>

---

## 🙏 致谢与贡献

- [高德地图](https://lbs.amap.com) — 地图瓦片 / JS API 服务
- [天地图](https://www.tianditu.gov.cn) — 国家地理信息公共服务平台底图瓦片
- [APRS-IS](https://aprs-is.net) — 全球 APRS 数据网络
- [flutter_map](https://pub.dev/packages/flutter_map) / [vector_map_tiles](https://pub.dev/packages/vector_map_tiles) — 矢量地图渲染
- [OpenFreeMap](https://openfreemap.org) — 免费矢量瓦片底图
- **BD3QID (nimenhagg)** — 国际化（i18n）及 Icom 电台 Wi-Fi / 以太网直连（IC-705 / IC-9700 / IC-7610 / IC-905 LAN / CI-V）贡献
- **BA4UAX** — 繁体中文翻译
- **BA7KSM** — 翻译、底层代码优化（大幅提升性能）
- **imThree** — Bug 提交与反馈
- **清零（BG2HCB）** — 设置页代码优化
- **测试成员**：BG7PGW、BG7LMW、BG7OSL、BD3QID
- **AI 算力支持**：BA3RZL 养生
- 所有业余无线电爱好者的支持与反馈

如果你觉得本项目有帮助，欢迎 **Star** 支持；也欢迎通过 Issue / PR 参与贡献。赞助支持请见应用内"关于 → 赞助与鸣谢"（微信赞赏码）。

---

## 💬 社区与反馈

| 渠道 | 地址 |
|------|------|
| **GitHub 仓库** | https://github.com/dariondong/APRSLocus |
| **官网** | https://aprslocus.theez.top/ |
| **GitCode 仓库** | https://gitcode.com/DarionDong/APRSLocus |
| **作者网站** | https://theez.top |
| **QQ 交流群** | https://qm.qq.com/q/8pL6vc5YA0 |
| **Discord 社群** | https://discord.gg/CqUKYJUfU |

---

> **免责声明**：本软件仅供业余无线电爱好者学习交流使用，请遵守当地无线电管理法规，取得合法操作资格后使用。

---

## 📄 许可证

本项目采用 [GNU General Public License v3.0](LICENSE) 开源协议。

Copyright (C) BG7LZQ (Darion)

本程序为自由软件：你可以依据自由软件基金会发布的 GNU 通用公共许可证第 3 版或（依你的选择）任何更新版本重新分发和/或修改本程序。

本程序以希望其有用的方式分发，但不带任何保证；甚至没有隐含的适销性或特定用途适用性保证。详见 [GNU 通用公共许可证](LICENSE)。

### 第三方组件与许可

本项目的完整第三方许可清单由 Flutter 的 `LicenseRegistry` **自动汇总**：应用内 **设置 → 关于 → 开源许可** 可查看随包发布的全部第三方程序与 pub 依赖的许可原文。

| 组件 | 许可 / 说明 |
|---|---|
| Flutter / Dart SDK | BSD-3-Clause |
| Material Icons | Apache-2.0 |
| flutter_map、vector_map_tiles | 各自包内 LICENSE（BSD 系） |
| webview_flutter、url_launcher、shared_preferences、path_provider、sqflite、sqflite_common_ffi、sqlite3_flutter_libs、markdown、intl、flutter_svg、gbk_codec、ffi、web_socket_channel | 各自包内 LICENSE；完整列表见应用内「开源许可」 |
| 其他 pub 依赖 | 见 `pubspec.yaml`、各包 LICENSE 与应用内「开源许可」 |

> 各第三方组件仍归其作者所有；本项目仅按各自的许可使用，未改变其许可。

### 地图、数据与服务来源

- **地图瓦片**：© OpenStreetMap contributors（ODbL）、高德地图、CARTO、Esri、OpenTopoMap、OpenFreeMap 等；地图数据、样式与商标归各提供方，使用须遵守其署名与条款。
- **天气**：和风天气 QWeather（用户自行填写 API Host/Key，按 QWeather 条款使用）。
- **短波传播**：hamqsl.com / N0NBH solar 数据，仅作来源说明，不构成本项目对这些数据的授权。
- **APRS 网络**：APRS-IS、APRSNETCN、清铃等服务器及各自 iGate 运营方；报文由用户按自身配置发送，须遵守业余无线电法规与各网络使用条款。
- **外部查询**：QRZ、aprs.fi、APRS.tv、奥维地图等仅作为外链跳转，内容与条款归各自站点。

### 用户协议与隐私

- 用户协议（简体中文）：https://aprslocus.theez.top/terms.html
- 用户协议（繁體中文）：https://aprslocus.theez.top/zh-TW/terms.html
- Terms of Service (English)：https://aprslocus.theez.top/en/terms.html
- 定位、报文、日志与配置默认保存在本机；只有用户主动启用连接、云同步、网关、中继或智能体时，相关数据才会按所选链路发送到对应服务器或第三方服务。本项目不含广告或第三方分析 SDK。
- 具体的数据范围、用户责任与免责条款以上述用户协议为准。

### 商标与免责

- APRS 名称与相关标识的权利归其权利人所有；泉盛 / UV-K10 Pro、Icom、Kenwood、Yaesu 等产品名称与商标归各自厂商。本项目与上述厂商无隶属、赞助或背书关系。
- 本项目按 GPLv3 分发，发布产物（APK / IPA / EXE / deb）适用同一许可；第三方组件仍适用其各自许可。
- 本软件仅供业余无线电爱好者学习交流使用，请遵守当地无线电管理法规并取得合法操作资格；因使用本软件产生的射频发射、数据上传与法律责任由使用者自行承担。
