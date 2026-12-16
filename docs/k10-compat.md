# APP × UV-K10 Pro 兼容性报告

依据：

- 固件分析仓库 [guanzi008/uv-k10pro-firmware](https://github.com/guanzi008/uv-k10pro-firmware)：`v7/board/aprs_*.c`、`cps_protocol.c`、`companion.c`、`docs/programming-protocol.md`、`docs/settings-map.md`；
- 原厂基线：中文 `8.01.49` 及以上（协议按 8.01.49 基线，8.02.16 同套能力开放）；更早的 `K10V7` 走「保存到电台」路径；
- 本文只写代码与资料能核对的部分；**没有实机空口验证**。

## 1. 能力矩阵

| 功能 | 状态 | 依据 / 说明 |
|---|---|---|
| BLE 扫描、绑定、连接、重连 | ✅ | 现有 K10Link；设备冲突守卫按蓝牙 ID |
| 固件版本识别 | ✅ | hello 回复 16 字节；8.01.49 及以上（如 8.01.49 / 8.02.16）与旧版 K10V7 |
| APRS 配置读取 | ✅ | `0x02C3` 读两个 128 B 块（0x1E000 / 0x1E080） |
| APRS 配置写入 + 读回校验 | ✅ | `0x02C5`；只写 APRS 两个块；ACK 不等于落盘，已逐块读回 |
| 手机 UTC 同步 | ✅ | hello 的 `+8` u32 写 RTC；`+0x0C` 为定位有效标志 |
| 手机定位喂电台 | ✅ | hello `+12..+27`：valid/N/S/E/W/lat/lon/alt；`position_source=2` 时电台用它发信标 |
| 重启电台 | ✅ 8.01.49 及以上 | `0x05DD`；K10V7 不提供 |
| 接收 APRS（台站/消息/网关） | ✅ | 电台收包后经 BLE 通知；APP 解析、上图、进消息页、可做 iGate |
| RF→APRS-IS 网关 | ✅ | 收到即走 `_gateRfToIs`，与 TNC/声卡同一套环路防护 |
| 射频中继 / ACK（实验） | ⚠️ 实验 | `0x02DD` 原始发射；帧尾必须带 FCS（见 §3） |
| APP 组帧发信标 / 短信 | ⚠️ 实验 | 同上；报头目由 APP 组，仍需电台配置正确 |
| 机身收件箱、发件箱、接收信标和报告 | ✅ 8.01.49 及以上只读 | BLE / USB CDC 使用 `0x02C3`，按机身记录时间补录到本机 |
| 原生自动回复 / 消息编号 / 回复文本 | ✅ 可配置 | 0x25 / 0x04 / 0xC8；实际收发仍由机身完成 |
| 读电台 GNSS 实时坐标 | ❌ | CPS 没有实时定位命令；只能等电台把位置发出来再收 |
| 信道 / 频率 / PTT / 亚音 | ❌ | 机身菜单配置；APP 只写 APRS 配置块 |
| BLE 音频 | ❌ | 该固件/硬件没有标准音频通道 |
| 备份包含电台 APRS 配置 | ❌ | 仅备份 APP 侧偏好；电台配置需单独导出/抄录 |

## 2. 配置字段对照（基址 0x1E000）

| offset | APP 字段 | 固件消费方 | 备注 |
| --- | --- | --- | --- |
| 0x03 | gap（最短信标间隔） | `aprs_schedule_reload` | 固件按秒解释，0–60；与官方 schema 的 2 B `transmit_interval` **重叠** |
| 0x04 | messageId | `aprs_load_config` | 固件只当 0/1；官方 schema 叫 `ack_id` 且与 0x03 重叠 |
| 0x05 | source | `position_source` | 0=GNSS，1=固定，2=手机（companion） |
| 0x06 | symbol | 读 NOR 图标表 `0xa4b00+24*index` | 索引 ≤ 147 |
| 0x07 | filter | `aprs_history_receive` | 1 字节 8 个 bit：position/mic_e/object/item/message/wx/nmea/status |
| 0x08 | sidetone | 固件重构里读作 `monitor` | **命名存疑**：官方 schema 写测试音；重放固件按 monitor 用 |
| 0x0C | preamble (2 B) | `delay_ms` | 固件夹到 30–1000；按 `delay_ms×1200/8000` 生成前导 flag |
| 0x0E/0x0F | 自身 / 目标 SSID | 地址字段 | 0–15 |
| 0x14/0x18/0x1C | 高度 / 纬度 / 经度 | 固定位置 | 度分编码 ×10000；0x20/0x21 为 N/S、E/W |
| 0x22 | interval (2 B) | `period_s` | 0–7200 秒；0 = 关闭定时信标 |
| 0x24 | format | `mice` | 0=普通，1=Mic-E |
| 0x25 | autoReply | 自动回复开关 | 需配合回复文本 |
| 0x28/0x30 | 本机 / TOCALL（6 B） | 地址 | 目标留 0xFF 时固件回落 `APQSK8` |
| 0x38/0x70 | path / comment（48 B） | 组帧 | 逗号分隔路径 |
| 0xA8–0xC4 | 8 个频率预设 | 电台侧 | APP 只写值，不负责切换当前信道 |
| 0xC8 | replyText（48 B） | 自动回复文本 | |

**结论**：APP 的 APRS 配置映射与固件重放实现一致；官方 schema 里 `0x03/0x04` 重叠与 `0x08` 命名分歧是**厂商 schema 本身的歧义**，不是 APP 读写错位。

## 3. 射频发射链路（实验）

固件 `v7/board/aprs_frame.c` 的 `finish()` 在帧尾追加 FCS：

```c
uint16_t crc = aprs_fcs(frame, size);
frame[size++] = (uint8_t)crc;
frame[size++] = (uint8_t)(crc >> 8);
```

而 APP 之前走 `0x02DD` 时只发裸 AX.25（无 FCS），对端 CRC 必失败 —— 这正是「能听到载波但解不出」的原因。现在 `K10AprsCps.transmit` 先 `Hdlc.appendFcs`，再检查长度 ≤128。

仍需注意：

- `0x02DD` 载荷格式没有公开文档；上一条只是从固件组帧路径反推，**空口是否完全一致仍需实测**；
- 前导取值来自电台配置；低于 100 ms APP 拒绝发射，建议 300 ms；
- 电台原生信标会带 `/A=` 高度、速度、航向；APP 组帧的信标只有位置 + 注释，两者内容不完全等价。

## 4. 消息能力边界

- 机身原生：短信编写、收件箱、发件箱、历史、自动 ACK/回复，均在电台 UI 完成；
- CPS/伴生协议：**没有**「APP 代发短信」「读收发件箱」命令；
- APP 侧：能收（电台收到的报文上传 BLE），不能替机身发原生短信；实验性 `0x02DD` 只应作为协议验证，不应作为日常消息链路。

## 5. 使用建议

1. 日常：电台设为「App 计时之外」的原生模式，APP 只做配置 + 手机定位同步 + 接收/网关；
2. 信标：优先让电台自己发（`position_source=2` 时用手机定位），避免 APP/电台双定时器；
3. 实验发射：前导 300 ms，先手动发一帧，用第二台电台/网关确认能解；确认后再考虑更大范围；
4. 消息：在机身编写/接收，APP 侧只负责展示收到的 APRS 消息；
5. 换固件/换版本：8.01.49 及以上按同一套能力开放；K10V7 无重启命令，界面按版本降级。

## 6. 已知未验证 / 风险

- 没有真机空口、半双工、天线与法规验证；
- BLE 通知里接收 APRS 的具体分帧格式由现有链路按实测兼容，未在固件仓库找到对应发送端实现；
- `0x08` 到底是测试音还是 monitor、`0x03/0x04` 的官方语义，两版 schema 重叠，暂按固件重放行为；
- `0x02DD` 的 ACK 只表示电台接受，不表示已调制/已发出；
- APP 不做信道切换、PTT、频率合法性检查，这些由机身负责。
