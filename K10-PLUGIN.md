# Android 上使用 K10 Pro 奥维插件

此分支基于 APRSLocus 2.2.59，使用 Android 的 BLE GATT 接收 K10 Pro 的数据。外接 GPS 和 KISS 共用电台上的一个插件，一次选择一种模式。切换前按 MENU 暂停，断开原连接，再按 1 切换。

| 需要的数据 | 电台设置 | APRSLocus 入口 |
| --- | --- | --- |
| 电台自身位置 | 打开机内 GPS，奥维选 GPS / NMEA | 外接 GPS |
| 收到的台站位置 | 信道开启 APRS 接收，奥维选 APRS / KISS | TNC，帧格式选 KISS |
| 原厂 APRS 报文 | 退出奥维插件 | UV-K10 Pro 专用入口 |

1. 关闭占用电台蓝牙的其他连接。保持电台蓝牙开启，在插件中先选好模式。
2. 在对应入口授权并扫描，选择电台的蓝牙设备并连接。广播名可能是 K10、K8 开头或自定义名称。蓝牙绑定保存的是扫描得到的设备地址和连接类型。
3. 电台显示 BLE OK 后按 MENU 启动转发。GPS 模式可查看接收字节、语句和定位次数。KISS 模式要等电台收到可解析的空中位置报文，本机发射不会自动回显。
4. 如果连接成功但没有数据，记录电台模式、BLE 状态、转发计数和手机接收字节数。若出现 read failed 且没有 BLE 标记，请检查是否仍在原版或选择了旧的 SPP 设备。

KISS 仅接收，禁止初始化串、KISS 参数和发射写入。扫描可根据 FF12 服务识别自定义名称，K8/K10 名称也可用于发现候选设备。连接时通过 FF12 下的实际特征确认，已保存的 BLE 插件绑定按设备地址重连。首次扫描时，若电台使用自定义名称且广播中省略了 FF12，可临时把广播名改成 K8 或 K10 开头再绑定。

## 构建和测试

```sh
flutter pub get
flutter test test/k10_plugin_test.dart test/nmea_gps_test.dart test/tnc_framing_test.dart
ORG_GRADLE_PROJECT_beta=true flutter build apk --release --target-platform android-arm64
```

Beta 包名为 `com.aprslocus.aprslocus.beta`，与正式版的数据独立。
