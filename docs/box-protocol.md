# APRSlocusBOX 串口 / 蓝牙行协议

> 本文是 **手机端 APRSlocus ↔ APRSlocusBOX（ESP32 小盒子）** 的线协议说明，
> 面向固件实现与联调。客户端实现见 [`box_link.dart`](../lib/data/devices/box_link.dart)、
> [`tnc_io.dart`](../lib/data/radio/tnc/tnc_io.dart) 与
> [`box_device_page.dart`](../lib/ui/scenes/devices/box_device_page.dart)。

## 1. 传输与物理层

| 项目 | 约定 |
|---|---|
| 物理通道 | 蓝牙 SPP（串口透传）、BLE NUS（Android，盒子固件 v1.2.0+）、USB CDC / USB-OTG 串口、桌面串口 |
| 串口参数 | `115200 8N1`，无流控（蓝牙 SPP 无波特率概念） |
| 编码 | UTF-8；解析失败的行按字节丢弃，不应崩溃 |
| 行结束 | 发送方以 `\n` 结束；接收方遇到 `\n` 或 `\r` 都断行 |
| 空行 | 忽略 |
| 单行长度 | 建议 ≤ 159 字节（固件缓冲上限）；客户端超长行按 512 字节保护 |
| 大小写 | 命令关键字与事件类型大写；呼号、备注保持原样 |

BLE NUS 服务：`6E400001-B5A3-F393-E0A9-E50E24DCCA9E`；写特征 `6E400002-…`，通知特征 `6E400003-…`；广播名含 `APRSlocusBOX`，MTU 185。

盒子与手机是**主从式**：手机发命令，盒子回配置行、`EVT` 事件与少量回执。
一条命令不保证有回执；需要结果时以配置回读或 `EVT` 为准。

## 2. 帧格式

没有帧头、长度、校验和；一行就是一条消息：

```text
<COMMAND> [args...]\n
```

`CFG`、`EVT` 是盒子主动输出的两类行；`OK`、`usage: …`、`unknown …`、
`[boot] …` 等原样透传，手机只记日志，不当作协议状态。

## 3. 手机 → 盒子：命令

### 3.1 配置

| 命令 | 说明 | 典型回执 |
|---|---|---|
| `CFG` | 回读**全部**配置；固件逐行输出 `CFG key=value` | 多行 `CFG …` |
| `CFG?` | 同上（新固件兼容写法；客户端实际发 `CFG`） | 多行 `CFG …` |
| `CFG <key>=<value>` | 改一项并保存到盒子 | `OK`，随后 `EVT CFG <key>` |

配置键名以固件为准，手机端**不翻译、不改写**，原样显示。已知示例：
`call`（呼号）、`ssid`、`bsec`（信标间隔秒，`0` = 手动）等；完整键表由
`CFG` 回读得到（约 23 项）。

**密码类值**：回读时用 `***` 掩码，不是真实值。手机端不得把 `***`
写回，否则会把密码改成三个星号。

### 3.2 动作

| 命令 | 说明 |
|---|---|
| `BEACON` | 立即发一帧信标 |
| `STATUS` | 发送状态报文 |
| `NET` | 重新连接 WiFi / APRS-IS |
| `CLEAR` | 清空盒子里的台站列表 |
| `TEST` | 自检 |
| `REBOOT` | 重启盒子 |
| `SAY <text>` | 在盒子屏幕上显示一行文字（`text` 为单行，不含换行） |

### 3.3 手机位置喂养

```text
POS <lat> <lon> [<alt_m> [<spd_mps> [<crs_deg>]]]
POS OFF
```

- `lat` / `lon`：WGS-84 十进制度，建议 5 位小数；
- `alt_m`：海拔，米；`spd_mps`：速度，米/秒；`crs_deg`：航向，度；
- 位置参数按顺序解析，**中间项不能跳过**：没有海拔就不发速度/航向，
  避免“缺高度”被当成 `alt=0`；
- `POS OFF` 让盒子回落到 GPS / 手动位置。

### 3.4 手机状态

```text
APP <spd_kmh> <crs_deg> <alt_m> <fix> <is_up> <unread>
```

- 单位：km/h、度、米；`fix` / `is_up` 为 `0/1`；`unread` 未读数；
- 未知值发 **`-1`**，不要省略字段（顺序解析，跳一个后面全错位）；
- 示例：`APP 0.0 0 -1 1 0 3`。

### 3.5 实时仪表盘

```text
TEL <key>=<value> [<key>=<value> ...]
```

| key | 单位 | 说明 |
|---|---|---|
| `hr` | bpm | 心率，`>0` 才发 |
| `bat` | % | 手机电量 |
| `trip` | km | 本次里程，1 位小数 |
| `odo` | km | 累计里程，1 位小数 |
| `next` | 秒 | 距下次自动上报；`-1` = 手动，盒子显示 `manual` |
| `ival` | 秒 | 当前上报间隔 |
| `step` | 步 | 今日步数 |
| `acc` | 米 | 定位精度 |
| `guard` | 0/1 | 生命守护/碰撞检测是否开启 |

- 未取到/为空的键**不发**，盒子写 `--`，不显示假的 0；
- 盒子必须忽略不认识的键（应用以后加字段不用改固件）；
- 示例：`TEL hr=72 bat=86 trip=1.2 odo=35.4 next=120 ival=300 step=3210 acc=8 guard=1`。

### 3.6 附近台站

```text
NEAR 0
NEAR <total> <idx> <call> <dist_m> <brg_deg> <age_s> [<comment>]
```

- 空列表发 `NEAR 0`，让盒子清空；
- `idx` 从 **1** 开始，`total` 是这一轮总条数；固件收到 `idx == total`
  才认为整轮完整；
- 单位：距离米、方位度、年龄秒；未知值用 `-1`；
- `comment` 为单行文本（换行必须替换成空格），最多 8 条由客户端控制；
- 示例：
  `NEAR 2 1 BG7LZQ-9 340 90 12 山下`
  `NEAR 2 2 BH7XXX 850 210 45`

## 4. 盒子 → 手机

### 4.1 配置行

```text
CFG <key>=<value>
```

一次 `CFG` 回读约输出 23 行；手机按 `key` 覆盖本地显示，不认识的键也保留。
`key` 或空行非法时忽略该行。

### 4.2 事件行

```text
EVT <KIND> [<text>]
```

| KIND | 含义 | 示例 |
|---|---|---|
| `TX` | 发了一帧射频 | `EVT TX APRSLocus` |
| `BEACON` | 发了一帧信标 | `EVT BEACON auto` |
| `RXMSG` | 收到一条消息 | `EVT RXMSG BG7ABC: hello` |
| `ACK` | 收到 ACK | `EVT ACK message-id` |
| `CFG` | 某项配置刚被改 | `EVT CFG bsec` |
| `ERR` | 动作失败 | `EVT ERR no-fix` |

`KIND` 大写；`text` 可为空。手机端按 `KIND` 计数并在日志中原样显示。

### 4.3 其它行

`OK`、`usage: …`、`unknown …`、`selftest OK`、`[boot] …` 等原样输出到
日志；`unknown` / `usage` 开头的行会被记成错误提示。固件可以自由增加这类
提示，只要不以 `CFG ` 或 `EVT ` 开头即可。

## 5. 时序与节流（客户端行为）

| 数据 | 发送条件 | 周期 |
|---|---|---|
| `APP` + `TEL` | “推送状态”开关开且已连接 | 5 秒 |
| `NEAR` | 同上；无定位时 `NEAR 0` | 15 秒 |
| `POS` | “喂位置”开关开、有可上报定位 | 15 秒（盒子 60 秒内算新鲜） |

配置回读在进入设备页、保存后回读；动作命令由用户点击触发。盒子不应假设
手机一定会定时发，断线期间自己继续工作。

手机端入口：设备页的「BOX 协议文档」卡片可直接打开本文。

## 6. 错误与边界

- 未连接时客户端不会发命令，也不排队；
- 行超长（> 512 B）客户端丢弃并计数，防止对端接错时无限增长；
- 固件解析用 `sscanf` 时必须按位置读满，缺字段用 `-1` 显式补齐；
- 任何命令都允许无回执；需要确认时发 `CFG` 回读；
- `REBOOT` 会断开链路，客户端按“自动重连”策略重连。

## 7. 最小会话示例

```text
手机 → CFG
盒子 → CFG call=BG7LZQ
盒子 → CFG ssid=9
盒子 → CFG bsec=300
盒子 → CFG pass=***
手机 → CFG bsec=600
盒子 → OK
盒子 → EVT CFG bsec
手机 → POS 22.54310 114.05790 12.0 0.00 0
手机 → APP 0.0 0 -1 1 0 2
手机 → TEL bat=86 next=120 ival=600
手机 → NEAR 1 1 BG7ABC 340 90 12 山下
手机 → BEACON
盒子 → EVT BEACON manual
手机 → POS OFF
```

## 8. 客户端实现索引

| 内容 | 位置 |
|---|---|
| 协议实现 / 命令方法 | `lib/data/devices/box_link.dart` → `BoxLink` |
| 行拆包 | `lib/data/devices/box_link.dart` → `BoxLineSplitter` |
| 传输选择 | `lib/data/radio/tnc/tnc_io.dart` → `createBoxTransport()` |
| Android 通道常量 | `android/.../TncManager.kt`：`com.aprslocus/box` / `com.aprslocus/box_events`；BLE NUS：`com.aprslocus/blebox`（`BleTncManager.boxOnly`） |
| 设备页 UI | `lib/ui/scenes/devices/box_device_page.dart` |
| 自动推送节流 | `lib/app/services/box_telemetry_coordinator.dart`（APP/TEL 5s、NEAR 15s、POS 15s） |

## 9. 固件实现检查清单

- [ ] 按 `\n` / `\r` 断行，忽略空行，单行 ≤159 字节；
- [ ] `CFG` 打印全部配置为 `CFG key=value`；`CFG key=value` 保存后回 `OK` + `EVT CFG key`；
- [ ] 密码类键回读只回 `***`，不回显真实值；
- [ ] `POS` / `APP` / `NEAR` 按位置解析，未知值用 `-1`，不省略中间字段；
- [ ] `TEL` 忽略未知 `k=v`，空值不显示为 0；
- [ ] `NEAR` 以 `idx==total` 判断整轮完整，收到 `NEAR 0` 清空；
- [ ] 事件统一 `EVT <KIND> [text]`，KIND 大写；
- [ ] `REBOOT` 后能重新接受连接。
