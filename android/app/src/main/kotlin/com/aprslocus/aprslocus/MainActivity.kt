package com.aprslocus.aprslocus

import android.Manifest
import android.content.ContentUris
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.content.pm.Signature
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.aprslocus/location"
    private val EVENT_CHANNEL = "com.aprslocus/location_events"
    private var permCompleter: MethodChannel.Result? = null

    /**
     * 计步（ACTIVITY_RECOGNITION）权限请求的回调（issue #22-2）。
     *
     * 与定位权限分开一个 requestCode：`onRequestPermissionsResult` 里按 code 分派，
     * 共用 code 会让两边同时命中、把对方尚未完成的 completer 误 resolve
     * （TNC/PKWDWPL 那里已经踩过一次，注释就在下面）。
     */
    private var motionPermCompleter: MethodChannel.Result? = null
    private val motionPermCode = 200

    // 备份导入的文件选择：系统文件选择器是异步的（先 startActivityForResult，
    // 结果在 onActivityResult 里回来），所以这里要暂存 Dart 侧的 Result，
    // 等选完再回。同一时刻只允许一个选择在飞（否则两个 Result 会互相踩）。
    private var pickCompleter: MethodChannel.Result? = null

    // 当前这次选择要的是文本还是二进制。放在字段上而不是靠 requestCode 区分：
    // 两者用的是同一个 startActivityForResult，结果回调里分不出来。
    private var pickBinary = false

    // 这次要读的字节上限。由 Dart 传进来：图标 2MB、背景图 8MB ——
    // 上限必须**在读之前**就知道，否则大文件照样会把内存吃爆。
    private var pickMaxBytes = MAX_ICON_BYTES

    /// 导出文件写「公共下载目录」的权限请求（Android 9 及以下）。
    ///
    /// 单独的 requestCode：`onRequestPermissionsResult` 按 code 分派，
    /// 与定位（100）/ 计步（200）/ 蓝牙（各自）混用会让两边同时命中、
    /// 把对方还没完成的 Result 误 resolve。
    private var pendingLegacyExport: PendingExport? = null

    /// 一次待落盘的导出（Android 9 及以下：拿到存储权限后再写）。
    ///
    /// [content] / [bytes] 二选一：文本导出（ADIF / GPX / 备份）给前者，二进制
    /// （WAV）给后者。两者「先要权限、拿到再写」的时机完全一样，所以共用这一条
    /// 暂存路径，别各写一套。
    private class PendingExport(
        val result: MethodChannel.Result,
        val filename: String,
        val mime: String,
        val content: String?,
        val bytes: ByteArray?,
        // 已经在磁盘上的文件（更新安装包）——直接流式复制进「下载」，
        // 不走 Base64：34 MB 的包编成字符串会白白多占一倍内存。
        val sourcePath: String? = null
    )

    private companion object {
        const val REQ_PICK_BACKUP = 4711
        const val EXPORT_PERM_CODE = 4712

        /// 安卓安装包的 MIME：写「下载」条目与交给安装器都要用它。
        const val APK_MIME = "application/vnd.android.package-archive"

        // 备份文本上限：读进来要整体转成 String 传给 Dart，
        // 不设上限的话一个误选的几个 G 的文件就能把应用 OOM 掉。
        // 32MB 对「设置+消息记录」来说已经极其宽松。
        const val MAX_BACKUP_BYTES = 32 * 1024 * 1024

        // 主题自定义图标的大小上限（与 Dart 侧 kIconMaxBytes 保持一致）
        const val MAX_ICON_BYTES = 2 * 1024 * 1024

        // 分享入口（佳明 LiveTrack）：与本应用**发起**分享的
        // "com.aprslocus/share" 是相反方向，故意不同名 —— 那个是把文本 SEND
        // 出去给别的 App，这个是从别的 App 把 SEND 进来的文本收下。
        const val SHARE_IN_CHANNEL = "com.aprslocus/share_in"
        const val SHARE_IN_EVENT_CHANNEL = "com.aprslocus/share_in_events"

    }

    // 蓝牙 TNC（经典蓝牙 SPP）：只搬字节，KISS/AX.25 在 Dart 侧
    private var tnc: TncManager? = null

    // PKWDWPL 链路（Kenwood `$PKWDWPL` 航点语句）：同样的字节搬运，
    // 但走**独立通道 + 独立 socket** —— 与 TNC 是并列的两条链路，
    // 可以同时开着（各连各的设备）。协议区别全在 Dart 侧
    // （lib/pkwdwpl.dart 按行解析 NMEA，而不是解 KISS 帧）。
    private var pkwdwpl: TncManager? = null

    // APRSlocusBOX（APRS 小盒子）：又说一遍 —— 独立通道 + 独立 socket，
    // 所以「用手机管盒子」不会打断正在收发的 TNC。线上是明文命令行
    // （`CFG k=v` / `POS …`），解析全在 Dart 侧（lib/box.dart）。
    private var box: TncManager? = null

    // 外接 GPS 模块（蓝牙 SPP）：字节搬运与前几条完全一样，线上是明文 NMEA
    // 0183（`$GPRMC` / `$GPGGA` …），解析在 Dart 侧（lib/nmea.dart）。
    // 独立通道 + 独立 socket：接 GPS 模块不能让电台那条链路断掉。
    private var gps: TncManager? = null

    // 声卡 TNC（AFSK 1200）：同样只搬 PCM 采样，调制解调在 Dart 侧
    private var audio: AudioManager? = null

    // USB 串口（USB-OTG）：Android 侧此前只有蓝牙 SPP，插 USB 转串口线
    // （CH340 / CP2102 / FTDI）或电台自带 USB 口时用不了。同样只搬字节，
    // KISS/AX.25 全在 Dart 侧 —— 与蓝牙侧同一套分层。
    private var usbSerial: UsbSerialManager? = null
    private var k10UsbSerial: UsbSerialManager? = null

    // 运动传感器（加速度计 + 指南针）：只服务「自己」的轨迹打点（低速航向
    // 补正 + 判断是否真的在动）。通道常挂，Dart 侧按需 start/stop/sample。
    private var motion: MotionManager? = null

    // BLE 心率带（标准心率服务 0x180D）：只把心率/电量搬出来，不做任何业务 ——
    // 与 TNC 同一套分层（协议与用法全在 Dart 侧）。
    private var bleHr: BleHrManager? = null

    // BLE TNC（低功耗蓝牙 KISS 串口，FFE0/FFE1）：给 RT-950 Pro 这类只提供
    // BLE 而不提供经典 SPP 的电台用。与 SPP TNC / 心率带各自独立 GATT/socket，
    // 事件协议与 TncManager 一致，Dart 侧当作第三条 TNC 通路接入。
    private var bleTnc: BleTncManager? = null
    private var gpsBle: BleTncManager? = null
    private var kissK10Ble: BleTncManager? = null
    private var k10Ble: BleTncManager? = null
    private var boxBle: BleTncManager? = null

    // 外部分享进来的文本（目前只认佳明 LiveTrack 链接）。
    // 为什么要存下来而不是直接发事件：分享**冷启动**也会发生（应用没在运行时
    // 从佳明 App 点分享），那一刻 Flutter 引擎还没起来、事件通道还没有监听者，
    // 直接 send 会丢。所以先存着，冷启动由 Dart 主动 takePendingSharedText 取走，
    // 热启动才走事件通道。
    private var pendingShared: String? = null

    // 分享入口的事件 sink（为 null 说明 Dart 侧还没在监听 —— 冷启动路径）
    private var shareInSink: EventChannel.EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // 卫星悬浮小窗：权限 / 实时读数 / 一键发信标都走这个通道。
        SatOverlayBridge.attach(this, flutterEngine.dartExecutor.binaryMessenger)

        // 桌面小组件桥：Dart 把算好的天气快照推过来，这里落盘并刷新组件
        WeatherWidgetBridge(this, flutterEngine.dartExecutor.binaryMessenger).attach()

        // 运动传感器桥：拉取式（Dart 每次定位回调 sample 一次），
        // 避免持续的事件流；没有传感器的设备 start() 返回 false。
        val motionManager = MotionManager(this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MotionManager.CHANNEL)
            .setMethodCallHandler { call, result ->
                // 计步权限必须由 Activity 发起（MotionManager 只有 Context），
                // 所以这一条在这里拦下来，其余照旧交给 manager。
                if (call.method == "requestActivityPermission") {
                    requestActivityPermission(result)
                } else {
                    motionManager.handle(call, result)
                }
            }
        motion = motionManager

        // 方法通道：控制定位服务 + 权限
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startService" -> {
                    val mode = call.argument<String>("mode") ?: "gps_network"
                    val intervalMs = (call.argument<Number>("intervalMs") ?: 0).toInt()
                    if (mode == LocationService.MODE_KEEPALIVE) {
                        // 模拟位置模式：不需要定位权限，但**仍需前台服务**，
                        // 否则应用一切到后台就会被冻结/回收：
                        // APRS-IS 连接断开、信标定时器停摆、地图不再刷新。
                        startLocationService(mode, intervalMs)
                        result.success(true)
                    } else if (!hasPermissions()) {
                        result.error("NO_PERMISSION", "缺少定位权限", null)
                    } else {
                        startLocationService(mode, intervalMs)
                        result.success(true)
                    }
                }
                "stopService" -> {
                    stopLocationService()
                    result.success(true)
                }
                "setLocationMode" -> {
                    val mode = call.argument<String>("mode") ?: "gps_network"
                    LocationService.setModeStatic(mode)
                    result.success(true)
                }
                // GPS 采样间隔（用户可调，见设置页的「GPS 采样间隔」）：
                // 服务在跑就立即重建 provider 监听，没在跑就只记下来。
                "setSampling" -> {
                    val ms = (call.argument<Number>("intervalMs") ?: 0).toInt()
                    LocationService.setSamplingStatic(ms)
                    result.success(true)
                }
                "notifDiag" -> {
                    val liveText = call.argument<String>("liveText") ?: ""
                    val dartRunning = call.argument<Boolean>("dartRunning") ?: false
                    val dartStatus = call.argument<String>("dartStatus") ?: ""
                    result.success(diag(this, liveText, dartRunning, dartStatus))
                }
                // 服务到底在不在：Dart 那边只知道「启动调用发出去了」，
                // 原生崩了/被系统挡下时它依然以为是跑着的。
                "serviceAlive" -> result.success(LocationService.isRunning())
                // 只改策略、不刷新文字：用户切了「实时更新」而服务没在跑，
                // 靠文字刷新顺带设标志是丢的（没有 instance 就只写内存，也看不出）。
                "setLiveUpdates" -> {
                    LocationService.setLiveUpdatesStatic(call.argument<Boolean>("on") ?: false)
                    result.success(true)
                }
                "updateNotification" -> {
                    val text = call.argument<String>("text") ?: "APRSlocus 运行中"
                    val short = call.argument<String>("short") ?: ""
                    val live = call.argument<Boolean>("live") ?: false
                    val countdown = (call.argument<Number>("countdown") ?: 0).toLong()
                    LocationService.setLiveUpdatesStatic(live)
                    updateServiceNotification(text, short, countdown)
                    result.success(true)
                }
                "showMessage" -> {
                    val from = call.argument<String>("from") ?: ""
                    val text = call.argument<String>("text") ?: ""
                    NotifHelper.showMessage(this, from, text)
                    result.success(true)
                }
                // 订阅命中（lib/state.dart 的 _noteSubscriptions）：一条订阅一个通知位。
                "showSubs" -> {
                    val title = call.argument<String>("title") ?: ""
                    val text = call.argument<String>("text") ?: ""
                    val id = call.argument<String>("id") ?: ""
                    NotifHelper.showSubs(this, title, text, id)
                    result.success(true)
                }
                // 生命守护强提醒（issue #32）：高优先级 + 震动 + 抬头横幅。
                "showAlarm" -> {
                    val title = call.argument<String>("title") ?: ""
                    val text = call.argument<String>("text") ?: ""
                    NotifHelper.showAlarm(this, title, text)
                    result.success(true)
                }
                "getBattery" -> {
                    val bm = getSystemService(BATTERY_SERVICE) as android.os.BatteryManager
                    val level = bm.getIntProperty(android.os.BatteryManager.BATTERY_PROPERTY_CAPACITY)
                    result.success(level)
                }
                // 电量 + 是否在充电（低电量提醒用）：`ACTION_BATTERY_CHANGED` 是
                // sticky 广播，`registerReceiver(null, filter)` 能当场拿到最近一次的状态，
                // 不必常驻一个 BroadcastReceiver。
                "getPower" -> {
                    val bm = getSystemService(BATTERY_SERVICE) as android.os.BatteryManager
                    val level = bm.getIntProperty(android.os.BatteryManager.BATTERY_PROPERTY_CAPACITY)
                    val sticky = registerReceiver(
                        null,
                        android.content.IntentFilter(Intent.ACTION_BATTERY_CHANGED)
                    )
                    val status = sticky?.getIntExtra(
                        android.os.BatteryManager.EXTRA_STATUS, -1
                    ) ?: -1
                    val charging = status == android.os.BatteryManager.BATTERY_STATUS_CHARGING ||
                        status == android.os.BatteryManager.BATTERY_STATUS_FULL
                    result.success(mapOf("level" to level, "charging" to charging))
                }
                "checkPermissions" -> result.success(hasPermissions())
                "requestPermissions" -> {
                    if (hasPermissions()) {
                        result.success(true)
                    } else {
                        permCompleter = result
                        requestPermissionsNow()
                    }
                }
                // 启动体检：只回答「现在哪些权限没在手上」，**不申请**。
                // 申请是各功能自己的事（连接蓝牙时、开录音时、首次定位时）——
                // 启动时再弹系统权限框，用户还没操作就先被拦一道。
                "permissionReport" -> result.success(permissionReport())
                // 体检提示里那个「去设置」：落到本应用的系统设置页，
                // 用户在那儿把被关掉的权限打开，回来即生效。
                "openAppSettings" -> {
                    openAppSettings()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        // 事件通道：接收位置更新（服务通过 LocationBus 单例直连）
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    LocationBus.sink = events
                }
                override fun onCancel(arguments: Any?) {
                    LocationBus.sink = null
                }
            }
        )

        // 蓝牙 SPP 链路通道。
        //
        // TNC 与 PKWDWPL 用的**是同一套字节搬运**（本管理类只搬字节，
        // KISS/AX.25 与 NMEA 解析全在 Dart 侧）；差别只有通道名与套接字，
        // 所以把「挂通道」抽成一个局部函数挂两次。
        //
        // 为什么必须两条独立通道：TncManager 内部只维护**一个** socket，
        // 共用通道会让两条链路互抢同一条连接（开了 TNC，PKWDWPL 就断）。
        // 各自独立之后可以同时运行，例如 TNC 接电台做 KISS 收发、
        // PKWDWPL 接另一台电台只读航点。
        fun wireSppLink(manager: TncManager, methodName: String, eventName: String) {
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, methodName)
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "isSupported" -> result.success(manager.isSupported())
                        "listBondedDevices" -> {
                            try {
                                result.success(manager.listBondedDevices())
                            } catch (e: Exception) {
                                result.error("BT_LIST_FAILED", e.message ?: "列出蓝牙设备失败", null)
                            }
                        }
                        "connect" -> {
                            val address = call.argument<String>("address")
                            if (address.isNullOrEmpty()) {
                                result.error("NO_ADDRESS", "缺少设备地址", null)
                            } else {
                                // connect 现在是**异步**的（RFCOMM 连接会阻塞十几秒，
                                // 放主线程就是 ANR/闪退）：结果由 TncManager 在工作线程
                                // 完成后回主线程 resolve —— 这里**不能**再 try/catch 同步包它，
                                // 也不能自己 result.success(true)。
                                manager.connect(address, result)
                                // 蓝牙已接入：重算「还有没有设备在用蓝牙」，让前台服务
                                // 声明 connectedDevice 类型（Android 14+ 不声明会在后台
                                // 被限制蓝牙访问）。连接是异步的，所以在结果回来之前
                                // 先按现状重算一次；真正连上后 emitState 还会再走一遍。
                                refreshBtActive()
                            }
                        }
                        "disconnect" -> {
                            try {
                                manager.disconnect()
                            } catch (_: Exception) {
                            }
                            // 断开后**重算**「还有设备在用蓝牙吗」，而不是自己传一个
                            // 布尔值。原来这里写的是「看另一个 manager 是否还连着」——
                            // 那种写法漏了 USB 与 BLE：先断开的那条链路会把仍在工作的
                            // 那条的 connectedDevice 声明撤掉，重新落回「后台被限制
                            // 蓝牙」的坑。判断统一收进 refreshBtActive。
                            refreshBtActive()
                            result.success(true)
                        }
                        "send" -> {
                            val data = call.argument<ByteArray>("data")
                            if (data == null) {
                                // 明确的诊断信息：Dart 侧若传 List<int>（而不是 Uint8List），
                                // StandardMessageCodec 会编成 ArrayList，这里必然取不到
                                // ByteArray —— 曾经因此「蓝牙能收不能发且毫无提示」。
                                val raw = call.argument<Any>("data")
                                result.error(
                                    "NO_DATA",
                                    "缺少数据：期望 ByteArray，实际收到 " +
                                        (raw?.javaClass?.name ?: "null") +
                                        "。Dart 侧必须传 Uint8List（见 Kiss.escape 注释）",
                                    null
                                )
                            } else {
                                try {
                                    manager.send(data)
                                    result.success(true)
                                } catch (e: Exception) {
                                    result.error("BT_SEND_FAILED", e.message ?: "发送失败", null)
                                }
                            }
                        }
                        "requestPermissions" -> manager.requestPermissions(result)
                        else -> result.notImplemented()
                    }
                }
            EventChannel(flutterEngine.dartExecutor.binaryMessenger, eventName)
                .setStreamHandler(
                    object : EventChannel.StreamHandler {
                        override fun onListen(arguments: Any?, things: EventChannel.EventSink?) {
                            manager.setEventSink(things)
                        }

                        override fun onCancel(arguments: Any?) {
                            manager.setEventSink(null)
                        }
                    }
                )
        }

        // ① TNC（KISS 收发）
        val tncManager = TncManager(this, onLinkChanged = { refreshBtActive() })
        tnc = tncManager
        wireSppLink(tncManager, TncManager.METHOD_CHANNEL, TncManager.EVENT_CHANNEL)

        // ② PKWDWPL（Kenwood 航点语句，只读）
        val pkwdwplManager = TncManager(
            this,
            TncManager.METHOD_CHANNEL_PKWDWPL,
            TncManager.EVENT_CHANNEL_PKWDWPL,
            // 注意：onLinkChanged 是**最后一个**具名参数，放在下面传入
            // 权限 requestCode 必须与 TNC 不同：下面 onRequestPermissionsResult
            // 会把结果转发给**两个**实例，共用同一个 code 会让两边同时命中，
            // 把对方尚未完成的 permResult 误 resolve。
            TncManager.PERM_REQUEST_PKWDWPL,
            onLinkChanged = { refreshBtActive() },
        )
        pkwdwpl = pkwdwplManager
        wireSppLink(
            pkwdwplManager,
            TncManager.METHOD_CHANNEL_PKWDWPL,
            TncManager.EVENT_CHANNEL_PKWDWPL,
        )

        // ③ APRSlocusBOX（APRS 小盒子：改配置 / 喂位置 / 催它发信标）
        val boxManager = TncManager(
            this,
            TncManager.METHOD_CHANNEL_BOX,
            TncManager.EVENT_CHANNEL_BOX,
            TncManager.PERM_REQUEST_BOX,
            onLinkChanged = { refreshBtActive() },
        )
        box = boxManager
        wireSppLink(boxManager, TncManager.METHOD_CHANNEL_BOX, TncManager.EVENT_CHANNEL_BOX)

        // ④ 外接 GPS 模块（NMEA 0183，位置来源）
        val gpsManager = TncManager(
            this,
            TncManager.METHOD_CHANNEL_GPS,
            TncManager.EVENT_CHANNEL_GPS,
            TncManager.PERM_REQUEST_GPS,
            onLinkChanged = { refreshBtActive() },
        )
        gps = gpsManager
        wireSppLink(gpsManager, TncManager.METHOD_CHANNEL_GPS, TncManager.EVENT_CHANNEL_GPS)

        // BLE 心率带通道：扫描 → 连接 → 订阅标准心率服务 0x180D 的通知。
        //
        // 与上面两条 SPP 链路**刻意隔离**（用户明确要求「不要跟 TNC 的蓝牙
        // 通道起冲突」）：
        //   * 全程只用 BluetoothLeScanner，**绝不调用 adapter.startDiscovery()**
        //     —— 经典蓝牙「发现设备」会打断正在工作的 SPP 连接（表现：TNC
        //     正在收报文时突然断流），BLE 扫描器走的不是那条路径；
        //   * 不调用 adapter.enable() / disable()（整机重启蓝牙，SPP 必断）；
        //   * connect 前先 stopScan()（扫描与连接争用同一个蓝牙控制器）；
        //   * 不读写 TncManager 的任何状态，只通过 busySppAddresses 回调问一句
        //     「这个地址现在被 SPP 占着吗」。
        val bleHrManager = BleHrManager(
            this,
            // 地址占用判定：TNC 与 PKWDWPL 各最多占一条 SPP 链路。
            // 传回调而不是把 TncManager 塞进去，是为了不让两个管理器互相引用 ——
            // 这里只需要「哪些地址现在被占着」这一个事实。
            busySppAddresses = {
                setOfNotNull(
                    tnc?.connectedAddress(),
                    pkwdwpl?.connectedAddress(),
                    box?.connectedAddress(),
                    bleTnc?.connectedAddress(),
                )
            },
            // 链路状态是异步变化的（GATT 回调），Dart 的方法调用点覆盖不到，
            // 所以由管理器主动通知这里重算前台服务类型。
            onLinkChanged = { refreshBtActive() },
        )
        bleHr = bleHrManager
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BleHrManager.METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isSupported" -> result.success(bleHrManager.isSupported())
                    "requestPermissions" -> bleHrManager.requestPermissions(result)
                    "startScan" -> result.success(bleHrManager.startScan())
                    "stopScan" -> {
                        bleHrManager.stopScan()
                        result.success(true)
                    }
                    "connect" -> {
                        val address = call.argument<String>("address")
                        if (address.isNullOrEmpty()) {
                            result.error("NO_ADDRESS", "缺少设备地址", null)
                        } else {
                            // 校验与「防跟 SPP 撞车」都在管理器里回 error，
                            // 这里不要再包一层 —— 会变成「先 success 再 error」
                            bleHrManager.connect(address, result)
                        }
                    }
                    "disconnect" -> {
                        bleHrManager.disconnect()
                        result.success(true)
                    }
                    "status" -> result.success(bleHrManager.status())
                    else -> result.notImplemented()
                }
            }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, BleHrManager.EVENT_CHANNEL)
            .setStreamHandler(
                object : EventChannel.StreamHandler {
                    override fun onListen(arguments: Any?, things: EventChannel.EventSink?) {
                        bleHrManager.setEventSink(things)
                    }

                    override fun onCancel(arguments: Any?) {
                        bleHrManager.setEventSink(null)
                    }
                }
            )

        // BLE TNC（KISS over BLE，RT-950 Pro 的 walkie-talkie）：扫描 → 连接
        // → 订阅 FFE1 通知收发 KISS 字节。与上面的 SPP TNC 是两条独立通路，
        // Dart 侧 TncAutoTransport 按绑定设备的 kind='ble' 选路。
        fun registerBleSerial(channel: String, bleTncManager: BleTncManager) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isSupported" -> result.success(bleTncManager.isSupported())
                    "requestPermissions" -> bleTncManager.requestPermissions(result)
                    "scanDevices" -> bleTncManager.scanDevices(result)
                    "connect" -> {
                        val address = call.argument<String>("address")
                        if (address.isNullOrEmpty()) {
                            result.error("NO_ADDRESS", "缺少设备地址", null)
                        } else {
                            bleTncManager.connect(address, result)
                        }
                    }
                    "disconnect" -> {
                        bleTncManager.disconnect()
                        result.success(true)
                    }
                    "status" -> result.success(
                        mapOf(
                            "connected" to bleTncManager.isConnected(),
                            "address" to bleTncManager.connectedAddress(),
                        )
                    )
                    // ⚠ 必须有：Dart 侧 TncNativeBle.send 调的就是这个方法。
                    // 贡献包最初漏了这一支，结果是 BLE「能收不能发」（send 全部落到
                    // notImplemented），界面只表现为报文发不出去。
                    "send" -> {
                        val data = call.argument<ByteArray>("data")
                        val expectedAddress = call.argument<String>("expectedAddress")
                        if (data == null) {
                            val raw = call.argument<Any>("data")
                            result.error(
                                "NO_DATA",
                                "缺少数据：期望 ByteArray，实际收到 " +
                                    (raw?.javaClass?.name ?: "null") +
                                    "。Dart 侧必须传 Uint8List",
                                null
                            )
                        } else if (expectedAddress != null &&
                            !expectedAddress.equals(bleTncManager.connectedAddress(), ignoreCase = true)
                        ) {
                            result.error("DEVICE_CHANGED", "BLE 连接的电台已切换", null)
                        } else {
                            try {
                                bleTncManager.send(data)
                                result.success(true)
                            } catch (e: Exception) {
                                result.error("BT_SEND_FAILED", e.message ?: "发送失败", null)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "${channel}_events")
            .setStreamHandler(
                object : EventChannel.StreamHandler {
                    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                        bleTncManager.setEventSink(events)
                    }

                    override fun onCancel(arguments: Any?) {
                        bleTncManager.setEventSink(null)
                    }
                }
            )
        }
        bleTnc = BleTncManager(this, onLinkChanged = ::refreshBtActive).also {
            registerBleSerial(BleTncManager.METHOD_CHANNEL, it)
        }
        gpsBle = BleTncManager(this, onLinkChanged = ::refreshBtActive, k10Only = true, pluginRequest = 4923).also {
            registerBleSerial("com.aprslocus/gpsble", it)
        }
        kissK10Ble = BleTncManager(this, onLinkChanged = ::refreshBtActive, k10Only = true, pluginRequest = 4924).also {
            registerBleSerial("com.aprslocus/kissk10ble", it)
        }
        k10Ble = BleTncManager(
            this, onLinkChanged = ::refreshBtActive, k10Only = true, scanAllBleDevices = true,
        ).also {
            registerBleSerial(BleTncManager.K10_CHANNEL, it)
        }
        // 盒子 BLE 串口（NUS）：与 SPP 盒子/其它 BLE 链路都是独立实例。
        boxBle = BleTncManager(this, onLinkChanged = ::refreshBtActive, boxOnly = true).also {
            registerBleSerial(BleTncManager.BOX_CHANNEL, it)
        }

        // 音频通道（声卡 TNC）：采集 PCM16 上传 / 接收 PCM16 播放
        val audioManager = AudioManager(this)
        audio = audioManager
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AudioManager.METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isSupported" -> result.success(audioManager.isSupported())
                    "requestPermissions" -> audioManager.requestPermissions(result)
                    "startCapture" -> {
                        val rate = call.argument<Int>("sampleRate") ?: 22050
                        result.success(audioManager.startCapture(rate))
                    }
                    "stopCapture" -> {
                        audioManager.stopCapture()
                        result.success(true)
                    }
                    "play" -> {
                        val data = call.argument<ByteArray>("data")
                        val rate = call.argument<Int>("sampleRate") ?: 22050
                        if (data == null) {
                            result.error("NO_DATA", "缺少音频数据", null)
                        } else {
                            result.success(audioManager.play(data, rate))
                        }
                    }
                    "stopPlayback" -> {
                        audioManager.stopPlayback()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, AudioManager.EVENT_CHANNEL)
            .setStreamHandler(
                object : EventChannel.StreamHandler {
                    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                        audioManager.setEventSink(events)
                        setAudioCaptureActive(true)
                    }

                    override fun onCancel(arguments: Any?) {
                        audioManager.setEventSink(null)
                        setAudioCaptureActive(false)
                    }
                }
            )

        // USB 串口通道：枚举 / 授权 / 打开 / 收发（只搬字节）
        fun registerUsbSerial(channel: String, usbManager: UsbSerialManager) {
        usbManager.attach()
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isSupported" -> result.success(usbManager.isSupported())
                    "listDevices" -> {
                        try {
                            result.success(usbManager.listDevices())
                        } catch (e: Exception) {
                            result.error("USB_LIST_FAILED", e.message ?: "列出 USB 设备失败", null)
                        }
                    }
                    "connect" -> {
                        val id = call.argument<String>("id")
                        val baud = call.argument<Int>("baudRate") ?: 9600
                        if (id.isNullOrEmpty()) {
                            result.error("NO_ID", "缺少设备标识", null)
                        } else {
                            usbManager.connect(id, baud, result)
                            // USB 已接入：重算「还有没有设备在用蓝牙」，让前台服务
                            // 声明 connectedDevice 类型。与蓝牙/音频同一个坑 ——
                            // Android 14+ 不声明就会在退到后台后限制 USB 访问
                            // （表现为「切后台收不到报文」）。
                            refreshBtActive()
                        }
                    }
                    "disconnect" -> {
                        try {
                            usbManager.disconnect()
                        } catch (_: Exception) {
                        }
                        // 同样交给 refreshBtActive：四条链路（TNC / PKWDWPL /
                        // USB / BLE）里还有活着的就保留 connectedDevice 声明
                        refreshBtActive()
                        result.success(true)
                    }
                    "send" -> {
                        val data = call.argument<ByteArray>("data")
                        if (data == null) {
                            // 与蓝牙侧同一条教训：List<int> 会编成 ArrayList，
                            // Kotlin 侧取 ByteArray 得 null（发送静默失败）
                            val raw = call.argument<Any>("data")
                            result.error(
                                "NO_DATA",
                                "缺少数据：期望 ByteArray，实际收到 " +
                                    (raw?.javaClass?.name ?: "null") +
                                    "。Dart 侧必须传 Uint8List（见 Kiss.escape 注释）",
                                null
                            )
                        } else {
                            try {
                                usbManager.send(data)
                                result.success(true)
                            } catch (e: Exception) {
                                result.error("USB_SEND_FAILED", e.message ?: "发送失败", null)
                            }
                        }
                    }
                    "requestPermissions" -> {
                        // USB 的授权是**按设备**、由系统弹窗完成的（见 connect），
                        // 没有可预先申请的运行时权限 —— 恒为 true，免得上层把
                        // 「还没插线」误判成「没有权限」。
                        result.success(true)
                    }
                    "info" -> result.success(usbManager.info())
                    else -> result.notImplemented()
                }
            }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "${channel}_events")
            .setStreamHandler(
                object : EventChannel.StreamHandler {
                    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                        usbManager.setEventSink(events)
                    }

                    override fun onCancel(arguments: Any?) {
                        usbManager.setEventSink(null)
                    }
                }
            )
        }
        usbSerial = UsbSerialManager(this, onLinkChanged = ::refreshBtActive).also {
            registerUsbSerial(UsbSerialManager.METHOD_CHANNEL, it)
        }
        k10UsbSerial = UsbSerialManager(this, k10Only = true, onLinkChanged = ::refreshBtActive).also {
            registerUsbSerial(UsbSerialManager.K10_CHANNEL, it)
        }

        // IC-705 Wi-Fi 局域网通道：Android 平台网络选择器（无外网 AP 路由与 IP 探测）
        val ic705Network = Ic705NetworkManager(applicationContext)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, Ic705NetworkManager.CHANNEL_NAME)
            .setMethodCallHandler(ic705Network)

        // 安装器通道：安装 APK 更新包
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.aprslocus/installer").setMethodCallHandler { call, result ->
            when (call.method) {
                "installApk" -> {
                    val path = call.argument<String>("path")
                    if (path == null) {
                        result.error("NO_PATH", "缺少安装包路径", null)
                    } else {
                        val ok = installApk(path)
                        result.success(ok)
                    }
                }
                // 安装包的身份：包名 / 版本号 / 签名摘要。不安装，只读。
                "apkInfo" -> {
                    val path = call.argument<String>("path")
                    if (path == null) {
                        result.error("NO_PATH", "缺少安装包路径", null)
                    } else {
                        Thread {
                            val info = apkInfoOf(path)
                            runOnUiThread { result.success(info) }
                        }.start()
                    }
                }
                // 本应用自己的身份（包名 / 版本号 / 签名摘要）：校验下载包时拿它比。
                "ownSignature" -> result.success(ownInfo())
                // 把下载好的包复制进系统「下载」目录（用户要求能自己找到）。
                "copyToDownloads" -> {
                    val path = call.argument<String>("path")
                    val filename = call.argument<String>("filename")
                    if (path == null || filename == null) {
                        result.error("NO_PATH", "缺少路径或文件名", null)
                    } else if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                        // 旧系统写公共目录要存储权限：走导出那条「先要权限再写」的路。
                        startExport(PendingExport(result, filename, APK_MIME, null, null, path))
                    } else {
                        Thread {
                            val r = copyFileToDownloads(filename, path, APK_MIME)
                            runOnUiThread { result.success(r) }
                        }.start()
                    }
                }
                // 列出「下载」里已经有的安装包（更新页的「已下载」靠它）。
                "listDownloads" -> {
                    val prefix = call.argument<String>("prefix") ?: ""
                    Thread {
                        val rows = listDownloads(prefix)
                        runOnUiThread { result.success(rows) }
                    }.start()
                }
                "deleteDownloads" -> {
                    val name = call.argument<String>("name")
                    if (name == null) {
                        result.error("NO_NAME", "缺少安装包名", null)
                    } else {
                        result.success(deleteDownload(name))
                    }
                }
                // 从「下载」里取包未安装：先校签名，再交给系统安装器。
                "installApkFromDownloads" -> {
                    val name = call.argument<String>("name")
                    if (name == null) {
                        result.error("NO_NAME", "缺少安装包名", null)
                    } else {
                        Thread {
                            val prep = prepareDownloadsApk(name)
                            runOnUiThread {
                                val f = prep.file
                                if (f == null) {
                                    result.success(prep.error ?: "failed")
                                } else {
                                    result.success(if (launchInstall(f)) "ok" else "failed")
                                }
                            }
                        }.start()
                    }
                }
                // 校一下「下载」里那个包的签名（不安装、不留副本）。
                "verifyDownloads" -> {
                    val name = call.argument<String>("name")
                    if (name == null) {
                        result.error("NO_NAME", "缺少安装包名", null)
                    } else {
                        Thread {
                            val prep = prepareDownloadsApk(name)
                            val f = prep.file
                            val status = if (f == null) {
                                prep.error ?: "failed"
                            } else {
                                // 只是看一眼：临时副本立刻删掉
                                if (!f.delete()) f.deleteOnExit()
                                "ok"
                            }
                            runOnUiThread { result.success(status) }
                        }.start()
                    }
                }
                // 安装完重启后清掉安装时的临时副本（cacheDir/update）。
                "cleanUpdateCache" -> {
                    try {
                        File(cacheDir, "update").listFiles()?.forEach { it.delete() }
                    } catch (_: Exception) {
                    }
                    result.success(true)
                }
                "canRequestInstall" -> result.success(canRequestPackageInstalls())
                "openInstallSettings" -> {
                    openInstallSettings()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        // 退出通道：设置页"退出应用"→ 结束前台服务 + 移除任务 + 结束进程
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.aprslocus/exit").setMethodCallHandler { call, result ->
            when (call.method) {
                "exitApp" -> {
                    try {
                        stopLocationService()
                    } catch (_: Exception) {
                        // 定位服务未启动等场景忽略
                    }
                    finishAndRemoveTask()
                    // 给 Dart 侧回执留时间后彻底结束进程（避免仅回桌面但进程残留）
                    android.os.Handler(mainLooper).postDelayed({
                        android.os.Process.killProcess(android.os.Process.myPid())
                    }, 200)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        // 分享通道：调用系统分享面板（微信 / QQ 等）
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.aprslocus/share").setMethodCallHandler { call, result ->
            when (call.method) {
                "shareText" -> {
                    val text = call.argument<String>("text") ?: ""
                    shareText(text)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        // 分享入口（佳明 LiveTrack）：与上面的分享通道方向相反。
        // 冷启动的文本走 takePendingSharedText（Flutter 还没起来时事件没人收），
        // 热启动的文本走事件通道（见 intakeShared）。
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SHARE_IN_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "takePendingSharedText" -> {
                        // 取走即清空：否则 Flutter 引擎重建 / 界面热重载时会
                        // 把同一次分享当成新的再处理一遍（用户会莫名多出一路追踪）
                        val text = pendingShared
                        pendingShared = null
                        result.success(text)
                    }
                    else -> result.notImplemented()
                }
            }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, SHARE_IN_EVENT_CHANNEL)
            .setStreamHandler(
                object : EventChannel.StreamHandler {
                    override fun onListen(arguments: Any?, things: EventChannel.EventSink?) {
                        shareInSink = things
                        // 这里**刻意不补发** pendingShared 里的旧文本：冷启动那条
                        // 路径由 Dart 主动 take 走，两边都发会让同一次分享被处理
                        // 两遍。Dart 侧只要「先 take、再监听」就不会漏。
                    }

                    override fun onCancel(arguments: Any?) {
                        shareInSink = null
                    }
                }
            )

        // 导出通道：把文本文件写入「下载」目录（供 ADIF 导出 / 备份导出使用）
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.aprslocus/export").setMethodCallHandler { call, result ->
            when (call.method) {
                "saveToDownloads" -> {
                    val filename = call.argument<String>("filename") ?: "export.adi"
                    val content = call.argument<String>("content") ?: ""
                    // 备份是 application/json，ADIF/GPX/音频保持 text/plain。
                    // 不能都写 text/plain：部分系统会据此给文件名追加 .txt。
                    val mime = call.argument<String>("mimeType") ?: "text/plain"
                    // Android 9 及以下：没有 MediaStore，写**公共**下载目录要
                    // WRITE_EXTERNAL_STORAGE。先要权限，拿到后再真正落盘 ——
                    // 不能「没权限就当失败」：那等于旧机器上导出功能直接不可用。
                    startExport(
                        PendingExport(result, filename, mime, content = content, bytes = null)
                    )
                }
                // 音频 WAV 导出：二进制不能走 saveToDownloads（那条按 UTF-8 写文本）
                "saveBytesToDownloads" -> {
                    val filename = call.argument<String>("filename") ?: "audio.wav"
                    val b64 = call.argument<String>("base64")
                    val mime = call.argument<String>("mimeType") ?: "audio/wav"
                    if (b64 == null) {
                        result.error("NO_DATA", "缺少文件内容", null)
                    } else {
                        val bytes = try {
                            android.util.Base64.decode(b64, android.util.Base64.DEFAULT)
                        } catch (_: Exception) {
                            null
                        }
                        if (bytes == null) {
                            result.error("BAD_DATA", "文件内容解码失败", null)
                        } else {
                            // 音频也走同一条「先要权限」的路：否则旧机器上会悄悄
                            // 落到应用私有目录，照着提示去找却找不到。
                            startExport(
                                PendingExport(
                                    result, filename, mime, content = null, bytes = bytes
                                )
                            )
                        }
                    }
                }
                // 导出后直接分享：同一份文本当文件交给系统分享面板
                "shareFile" -> {
                    val filename = call.argument<String>("filename") ?: "export.gpx"
                    val content = call.argument<String>("content") ?: ""
                    val mime = call.argument<String>("mimeType") ?: "text/plain"
                    result.success(shareFileTo(filename, content, mime))
                }
                // 分享**二进制**（轨迹叠层导出的 PNG）：同一个分享面板，内容走
                // base64 —— 图片按 UTF-8 写会被替换字符毁掉。
                "shareBytes" -> {
                    val filename = call.argument<String>("filename") ?: "image.png"
                    val b64 = call.argument<String>("base64")
                    val mime = call.argument<String>("mimeType") ?: "image/png"
                    val bytes = try {
                        if (b64 == null) null
                        else android.util.Base64.decode(b64, android.util.Base64.DEFAULT)
                    } catch (_: Exception) {
                        null
                    }
                    result.success(
                        if (bytes == null) false
                        else shareBytesTo(filename, bytes, mime)
                    )
                }
                // 备份导入：拉起系统文件选择器，返回 {name, content}
                // 用户取消返回 null；文件过大 / 读失败走 error
                "pickTextFile" -> pickTextFile(result)
                // 主题自定义图标：同一条选择器，但要把**二进制**读回来。
                // 不能复用 pickTextFile：图片按 UTF-8 解码会被替换字符破坏，
                // 得到的是一堆「看起来像文本」的垃圾。这里改成 base64。
                "pickBinaryFile" -> pickBinaryFile(
                    result,
                    call.argument<Int>("maxBytes") ?: MAX_ICON_BYTES
                )
                else -> result.notImplemented()
            }
        }
    }

    /// 拉起系统文件选择器（ACTION_GET_CONTENT），把选中的文本文件读回 Dart。
    ///
    /// 用 GET_CONTENT 而不是 OPEN_DOCUMENT：前者任何文件管理器都支持，
    /// 且拿到的是临时读权限，够读一次备份；不需要持久化权限。
    private fun pickTextFile(result: MethodChannel.Result) {
        if (pickCompleter != null) {
            result.error("BUSY", "已有文件选择在进行中", null)
            return
        }
        pickCompleter = result
        pickBinary = false
        try {
            val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
                type = "*/*"
                addCategory(Intent.CATEGORY_OPENABLE)
                // 有些文件管理器对 .json 的 MIME 识别成 octet-stream，
                // 所以 type 用 */* 兜底，只把 json/plain 作为优先提示。
                // APRSdroid 导出的 .aprs 也常被识别成 octet-stream，
                // 不列进来时部分文件管理器会把它藏起来。
                putExtra(
                    Intent.EXTRA_MIME_TYPES,
                    arrayOf(
                        "application/json",
                        "text/plain",
                        "application/octet-stream"
                    )
                )
            }
            startActivityForResult(
                Intent.createChooser(intent, "APRSlocus"),
                REQ_PICK_BACKUP
            )
        } catch (e: Exception) {
            pickCompleter = null
            result.error("NO_PICKER", e.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQ_PICK_BACKUP) return
        val completer = pickCompleter ?: return
        pickCompleter = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) {
            // 用户取消：不是错误，回 null（Dart 侧据此区分「取消」与「读失败」）
            completer.success(null)
            return
        }
        val binary = pickBinary
        pickBinary = false
        try {
            val name = displayNameOf(uri) ?: if (binary) "icon.png" else "backup.json"
            if (binary) {
                // 上限用 MAX_ICON_BYTES（2MB）：图标要塞进 22~40dp 的位置，
                // 2MB 已极宽松；不设限的话一张手机原图就能变成主题里的巨石。
                val bytes = readBytesCapped(uri, pickMaxBytes)
                if (bytes == null) {
                    completer.error("TOO_LARGE", "图片过大", null)
                    return
                }
                val b64 = android.util.Base64.encodeToString(
                    bytes, android.util.Base64.NO_WRAP
                )
                completer.success(mapOf("name" to name, "data" to b64))
            } else {
                val text = readTextCapped(uri, MAX_BACKUP_BYTES)
                if (text == null) {
                    completer.error("TOO_LARGE", "文件过大", null)
                    return
                }
                completer.success(mapOf("name" to name, "content" to text))
            }
        } catch (e: Exception) {
            completer.error("READ_FAILED", e.message, null)
        }
    }

    /// 读取二进制，超过 [max] 字节返回 null（与文本版同样的分块思路）
    private fun readBytesCapped(uri: Uri, max: Int): ByteArray? {
        val input = contentResolver.openInputStream(uri) ?: return null
        input.use { ins ->
            val buf = ByteArrayOutputStream()
            val chunk = ByteArray(64 * 1024)
            while (true) {
                val n = ins.read(chunk)
                if (n <= 0) break
                if (buf.size() + n > max) return null
                buf.write(chunk, 0, n)
            }
            return buf.toByteArray()
        }
    }

    /// 与 [pickTextFile] 同一条选择器，但以 base64 返回二进制（主题图标用）。
    private fun pickBinaryFile(result: MethodChannel.Result, maxBytes: Int) {
        if (pickCompleter != null) {
            result.error("BUSY", "已有文件选择在进行中", null)
            return
        }
        pickCompleter = result
        pickBinary = true
        pickMaxBytes = if (maxBytes > 0) maxBytes else MAX_ICON_BYTES
        try {
            val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
                type = "image/*"
                addCategory(Intent.CATEGORY_OPENABLE)
                // 部分机型把 svg/webp 识别成 octet-stream，所以只当提示用
                putExtra(
                    Intent.EXTRA_MIME_TYPES,
                    arrayOf("image/*", "application/octet-stream")
                )
            }
            startActivityForResult(
                Intent.createChooser(intent, "APRSlocus"),
                REQ_PICK_BACKUP
            )
        } catch (e: Exception) {
            pickCompleter = null
            result.error("NO_PICKER", e.message, null)
        }
    }

    /// 读取文本文件，超过 [max] 字节返回 null（继续读下去只会把内存吃爆）。
    /// 用分块读取而不是 readBytes()：后者会先按不限长度分配。
    private fun readTextCapped(uri: Uri, max: Int): String? {
        val input = contentResolver.openInputStream(uri) ?: return null
        input.use { ins ->
            val buf = ByteArrayOutputStream()
            val chunk = ByteArray(64 * 1024)
            while (true) {
                val n = ins.read(chunk)
                if (n <= 0) break
                if (buf.size() + n > max) return null
                buf.write(chunk, 0, n)
            }
            return buf.toString(Charsets.UTF_8.name())
        }
    }

    /// 把文本写入「下载」目录，返回用户可见的路径；失败返回 null。
    ///
    /// - Android 10（API 29）及以上：走 MediaStore，**无需任何存储权限**
    ///   （应用向 Downloads 集合插入自己的内容不需要 WRITE_EXTERNAL_STORAGE）。
    /// - Android 9 及以下：写入**公共**的「下载」目录（用户要求「放在文件
    ///   目录，可以公共读」）。这是唯一一处需要 WRITE_EXTERNAL_STORAGE 的
    ///   地方，且只在 24~28 上要（调用方已先要权限，见 `saveToDownloads`
    ///   那条通道的分派）。
    private fun saveToDownloads(
        filename: String,
        content: String,
        mime: String = "text/plain"
    ): String? = saveToDownloads(filename, mime) {
        it.write(content.toByteArray(Charsets.UTF_8))
    }

    /// 落盘一次导出：旧系统上先要存储权限（拿到后由 `onRequestPermissionsResult`
    /// 补做），其余情况直接写。
    private fun startExport(job: PendingExport) {
        if (needsLegacyStorage()) {
            pendingLegacyExport = job
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                EXPORT_PERM_CODE,
            )
        } else {
            finishExport(job)
        }
    }

    /// 把一次导出落盘并回给 Dart（权限到手 / 不需要权限时都走这里）。
    private fun finishExport(job: PendingExport) {
        val bin = job.bytes
        val src = job.sourcePath
        val path = when {
            src != null -> copyFileToDownloads(job.filename, src, job.mime)
            bin != null -> saveBytesToDownloads(job.filename, bin, job.mime)
            else -> saveToDownloads(job.filename, job.content ?: "", job.mime)
        }
        if (path == null) {
            job.result.error("SAVE_FAILED", "保存失败", null)
        } else {
            job.result.success(path)
        }
    }

    /// 是否需要先要 WRITE_EXTERNAL_STORAGE：只有 Android 9 及以下写公共目录才要。
    private fun needsLegacyStorage(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.Q &&
            checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) !=
            PackageManager.PERMISSION_GRANTED

    /// 二进制版本（音频 WAV 导出用）。
    ///
    /// 为什么必须单独一条：文本导出把内容按 UTF-8 写，WAV 是二进制 ——
    /// 用同一条通道会把文件写坏（而且「坏了但看着成功」最难查）。
    ///
    /// 路径与文本版**共用同一个 helper**：导出目的地只有一处定义，
    /// 免得出现「文本进 Downloads、音频进别处」这种不一致。
    private fun saveBytesToDownloads(
        filename: String,
        bytes: ByteArray,
        mime: String = "audio/wav"
    ): String? = saveToDownloads(filename, mime) { it.write(bytes) }

    /// 把一个已经落盘的文件（更新安装包）复制进「下载」目录。
    ///
    /// 为什么不读成 Base64 传给 `saveBytesToDownloads`：安装包三十多 MB，
    /// 编成字符串在 Dart 与 Kotlin 两头都要再占一份内存，低端机会直接被杀。
    /// 这里逐块拷（默认 8 KB 缓冲），内存占用与包大小无关。
    private fun copyFileToDownloads(
        filename: String,
        source: String,
        mime: String
    ): String? {
        val f = File(source)
        if (!f.exists()) return null
        return saveToDownloads(filename, mime) { out ->
            f.inputStream().use { input -> input.copyTo(out) }
        }
    }

    /// 写入「下载」目录的公共实现：插入 MediaStore 条目（或落到应用外部目录）
    /// → 交给 [write] 写内容 → 把文件名改成我们要求的那个。
    ///
    /// 返回**用户可见的路径**（File 管理器里看到的那种）。
    private fun saveToDownloads(
        filename: String,
        mime: String,
        write: (java.io.OutputStream) -> Unit
    ): String? {
        // 文件名来自 Dart，做一次净化，避免路径穿越
        val safe = filename.replace('/', '_').replace('\\', '_')
        // 音频 WAV 属于音乐/音频类型：放进 Downloads 的 Audio 子目录更整齐，
        // 也让系统文件管理器的分类视图能直接找到（导出后要能一眼找到，
        // 才能拿它去给 Direwolf / 电台解）。两个分支（MediaStore / 旧版公共
        // 目录）都要用，所以判断提到 if 外面，避免两处各写一遍走偏。
        val isAudio = safe.lowercase().endsWith(".wav")
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val values = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, safe)
                    put(MediaStore.MediaColumns.MIME_TYPE, mime)
                }
                val resolver = contentResolver
                values.put(
                    MediaStore.MediaColumns.RELATIVE_PATH,
                    if (isAudio) {
                        Environment.DIRECTORY_DOWNLOADS + "/APRSlocusAudio"
                    } else {
                        Environment.DIRECTORY_DOWNLOADS
                    }
                )
                val uri = resolver.insert(
                    MediaStore.Downloads.EXTERNAL_CONTENT_URI, values
                ) ?: return null
                resolver.openOutputStream(uri)?.use { out ->
                    write(out)
                    out.flush()
                } ?: return null
                // 部分实现会根据 MIME 给文件名**追加后缀**（text/plain → .txt、
                // 音频 → .wav/.mp3），使 APRSlocus_….adi 变成 APRSlocus_….adi.txt。
                // 这里读回实际名字，不一致就改回原名。
                val actual = displayNameOf(uri)
                if (actual != null && actual != safe) {
                    try {
                        resolver.update(
                            uri,
                            ContentValues().apply {
                                put(MediaStore.MediaColumns.DISPLAY_NAME, safe)
                            },
                            null,
                            null
                        )
                    } catch (_: Exception) {
                        // 改不回去也不影响导出成功（内容已写入）
                    }
                }
                // 报告**真实路径**：音频在 Download/APRSlocusAudio/ 下，
                // 之前一律回 "Download/$safe" 会让用户去错的目录里找。
                if (isAudio) {
                    "Download/APRSlocusAudio/$safe"
                } else {
                    "Download/$safe"
                }
            } else {
                // Android 9 及以下：没有 MediaStore，直接写**公共**下载目录。
                // 用户要求「放在文件目录，可以公共读」：私有目录（以前的写法）
                // 文件管理器里根本看不到，等于导出完找不到。写公共目录需要
                // WRITE_EXTERNAL_STORAGE，调用方已先要过权限（见导出通道那条分派）。
                val pub = Environment.getExternalStoragePublicDirectory(
                    Environment.DIRECTORY_DOWNLOADS
                )
                val dir = if (isAudio) File(pub, "APRSlocusAudio") else pub
                val wrote = if (dir.exists() || dir.mkdirs()) {
                    try {
                        File(dir, safe).outputStream().use { write(it) }
                        true
                    } catch (_: Exception) {
                        false
                    }
                } else {
                    false
                }
                if (wrote) {
                    if (isAudio) "Download/APRSlocusAudio/$safe" else "Download/$safe"
                } else {
                    // 拿不到权限 / 建不出目录时退回应用私有目录：
                    // 宁可用户要多找一步，也不要「导出直接失败」。
                    val priv = getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS) ?: filesDir
                    val f = File(priv, safe)
                    f.outputStream().use { write(it) }
                    f.absolutePath
                }
            }
        } catch (_: Exception) {
            null
        }
    }

    /// 查询 MediaStore 条目的实际显示名
    private fun displayNameOf(uri: Uri): String? = try {
        contentResolver.query(
            uri,
            arrayOf(MediaStore.MediaColumns.DISPLAY_NAME),
            null,
            null,
            null
        )?.use { c -> if (c.moveToFirst()) c.getString(0) else null }
    } catch (_: Exception) {
        null
    }

    /// 系统分享面板：分享文本到其他 App（微信 / QQ / 短信等）
    private fun shareText(text: String) {
        try {
            val send = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, text)
            }
            startActivity(Intent.createChooser(send, "分享 APRSlocus"))
        } catch (_: Exception) {
            // 无可用分享目标时静默失败
        }
    }

    /// 系统分享面板（文件版）：把导出内容写进 cacheDir/share/，以 FileProvider
    /// 的 content:// URI 交给其他 App（微信 / QQ / 邮件 / 网盘）。
    ///
    /// 为什么不能直接分享 file://：Android 7 起应用向外发 file:// 会抛
    /// FileUriExposedException，应用当场崩溃。必须走 FileProvider。
    /// 返回是否真的拉起了分享面板（没有可用目标时回 false，让 UI 如实提示）。
    private fun shareFileTo(filename: String, content: String, mime: String): Boolean =
        shareBytesTo(filename, content.toByteArray(Charsets.UTF_8), mime)

    /// 同一套分享逻辑的字节版（图片 / 音频这类二进制）。
    ///
    /// 写成一份而不是两份：FileProvider 授权、cacheDir/share 落点、无目标时回
    /// false 这几件事必须一致，复制一遍就等着哪天只修了其中一处。
    private fun shareBytesTo(filename: String, bytes: ByteArray, mime: String): Boolean = try {
        val safe = filename.replace('/', '_').replace('\\', '_')
        val dir = File(cacheDir, "share").apply { mkdirs() }
        val f = File(dir, safe)
        f.writeBytes(bytes)
        val uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", f)
        val send = Intent(Intent.ACTION_SEND).apply {
            type = mime
            putExtra(Intent.EXTRA_STREAM, uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        startActivity(Intent.createChooser(send, "分享 APRSlocus"))
        true
    } catch (_: Exception) {
        false
    }

    /// 冷启动的分享入口。
    ///
    /// Activity 是 singleTop：应用**没在**运行时点分享，系统会新建 Activity，
    /// 意图在 onCreate 的 intent 里；应用在后台时点分享，系统不新建 Activity，
    /// 只回调 onNewIntent（见下）。两条路都要接，缺一条就成了
    /// 「第一次分享能用，后面再分享毫无反应」。
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // 此刻 Flutter 引擎刚建、Dart 还来不及监听事件通道，所以这里几乎一定
        // 走「存起来」这条分支（见 intakeShared）。
        intakeShared(intent)
    }

    /// 热启动的分享入口。
    ///
    /// **必须重写**：singleTop 下第二次分享只走这里，不重写就会把分享悄悄
    /// 丢掉（表现：在佳明 App 里再点一次分享，切回 APRSlocus 什么也没发生）。
    /// setIntent 也要做：否则 getIntent() 一直是第一次那个，后续再读 intent
    /// 会拿到过期内容（比如用户又分享了一个不同的链接）。
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        // 到这里 Flutter 引擎通常已起来、Dart 也已在监听事件通道 —— 直接推事件；
        // 万一还没人监听，intakeShared 会退化成存起来等 Dart 来 take。
        intakeShared(intent)
    }

    /// 收下分享进来的 LiveTrack 链接：能直接推就推（热启动），
    /// 推不了就先存着（冷启动，Flutter 还没起来）。
    private fun intakeShared(intent: Intent?) {
        // 只处理「文本分享」；不是分享意图就安静返回（那是别的事）。
        if (intent == null || intent.action != Intent.ACTION_SEND) return
        val type = intent.type ?: ""
        if (!type.startsWith("text/")) return
        // ⚠ **读不到文本也要照推一次（空串）**：以前这里 `?: return` 直接静默返回 ——
        // 用户点了分享却什么都没发生，**既没有提示也没有日志**，只能来问「为什么没反应」。
        // 现在空串也送到 Dart，由那边如实提示「没有找到佳明链接」，失败可见、可诊断。
        val text = readSharedText(intent) ?: ""
        val sink = shareInSink
        if (sink != null) {
            sink.success(mapOf("type" to "shared", "text" to text))
        } else {
            pendingShared = text
        }
    }

    /// 从 ACTION_SEND 意图里取出分享文本；不是文本分享、或不是佳明 LiveTrack
    /// 的链接则返回 null（安静忽略）。
    ///
    /// 为什么要有域名闸门：声明了 ACTION_SEND 的
    /// intent-filter 之后，**任意 App 分享任意文本**时 APRSlocus 都会出现在
    /// 分享目标里（这是系统机制，没法按宿主 App 过滤）。不设闸门的话，用户在
    /// 微信里分享一句话也会看到 APRSlocus，点进来又什么都没发生 —— 一脸问号。
    /// 所以只在文本里确实出现佳明 LiveTrack 域名时才收下。
    ///
    /// 只做「识别 + 透传」：**不解析 URL 的 uuid/token、不发任何网络请求**
    /// （那涉及登录态与跨域，全部交给 Dart 侧）。
    /// 取分享文本：`EXTRA_TEXT` → `EXTRA_SUBJECT` → **`clipData`**。
    ///
    /// ── 为什么要 ClipData 这一路 ──
    /// 不少应用（部分佳明版本、浏览器、笔记类）把分享内容塞在 `intent.clipData`
    /// 里而不是 `EXTRA_TEXT`。只读 extras 会拿到 null，于是整条分享在我们这边
    /// **完全静默**（用户实测报的「有时候行、有时候不行」就是这个：
    /// 取决于那一次分享走的是哪条 extras/clipData 路径）。
    private fun sharedTextOf(intent: Intent): String? {
        val direct = textExtra(intent, Intent.EXTRA_TEXT)
            ?: textExtra(intent, Intent.EXTRA_SUBJECT)
        if (!direct.isNullOrBlank()) return direct
        return try {
            val item = intent.clipData?.getItemAt(0) ?: return null
            (item.coerceToText(this)?.toString() ?: item.text?.toString())
        } catch (_: Exception) {
            null
        }
    }

    private fun readSharedText(intent: Intent?): String? {
        if (intent == null || intent.action != Intent.ACTION_SEND) return null
        // 不写死 "text/plain"：部分分享方会带参数（如 text/plain;charset=utf-8），
        // 用相等比较会把这些全漏掉；按 text/ 前缀接更稳。
        val type = intent.type ?: ""
        if (!type.startsWith("text/")) return null
        val raw = sharedTextOf(intent)
        val text = raw?.trim()
        if (text.isNullOrEmpty()) return null
        // **不再在这里按域名过滤**。
        //
        // 以前只放行含 `livetrack.garmin.com` / `gar.mn` 的文本，理由是「不设闸门
        // 用户会在分享面板里看到 APRSlocus」—— 那个理由**是错的**：应用是否出现在
        // 分享面板只由 AndroidManifest 的 intent-filter（`text/plain`）决定，
        // 这里过滤不掉任何东西。它唯一的作用是把「佳明换了域名 / 分享的是别的形式」
        // 变成**静默丢弃**：Dart 侧连一次网络请求都没发出，用户和日志都看不到原因。
        //
        // 现在一律透传给 Dart：能识别就追踪，识别不了就如实提示
        // （见 AppState._onSharedIncoming 的 onGarminShareNoLink）。
        return text
    }

    /// 取字符串型 extra。
    ///
    /// 用 extras.get 而不是 getStringExtra：分享方常把 EXTRA_TEXT 塞成
    /// CharSequence（SpannableString，微信/浏览器很常见），这时 getStringExtra
    /// 会抛 ClassCastException —— 接收方直接崩，而「我分享了一下对方就闪退」
    /// 是最难归因的一类问题（用户根本不会想到是接收方崩的）。
    private fun textExtra(intent: Intent, key: String): String? = try {
        when (val v = intent.extras?.get(key)) {
            null -> null
            is CharSequence -> v.toString()
            else -> null
        }
    } catch (_: Exception) {
        null
    }

    override fun onPostResume() {
        super.onPostResume()
        // 权限请求统一由 Dart 侧按业务时机触发（OOBE 完成后 / 用户主动开启定位），
        // 避免首次启动向导期间系统权限弹窗突兀打断。
        // 这里仅兜底：如果 Dart 尚未请求但用户已回到前台且已有权限，就绪无需操作。
    }

    /**
     * 请求 ACTIVITY_RECOGNITION（计步）。Android 10 以下没有这条运行时权限，
     * 直接返回 true —— 免得在旧系统上弹一个不存在的权限、永远等不到回调。
     */
    private fun requestActivityPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 29) {
            result.success(true)
            return
        }
        if (checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            motion?.refreshStepsRegistration()
            result.success(true)
            return
        }
        motionPermCompleter = result
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.ACTIVITY_RECOGNITION),
            motionPermCode,
        )
    }

    private fun requestPermissionsNow() {
        val perms = mutableListOf<String>()
        if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            perms.add(Manifest.permission.ACCESS_FINE_LOCATION)
        }
        if (Build.VERSION.SDK_INT >= 33) {
            if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                perms.add(Manifest.permission.POST_NOTIFICATIONS)
            }
        }
        if (perms.isNotEmpty()) {
            ActivityCompat.requestPermissions(this, perms.toTypedArray(), 100)
        } else if (permCompleter != null) {
            permCompleter?.success(true)
            permCompleter = null
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == motionPermCode) {
            val ok = checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION) ==
                PackageManager.PERMISSION_GRANTED
            if (ok) motion?.refreshStepsRegistration()
            motionPermCompleter?.success(ok)
            motionPermCompleter = null
            return
        }
        // 蓝牙/录音权限请求走各自的 requestCode，勿与定位权限混淆
        tnc?.onRequestPermissionsResult(requestCode, grantResults)
        pkwdwpl?.onRequestPermissionsResult(requestCode, grantResults)
        box?.onRequestPermissionsResult(requestCode, grantResults)
        gps?.onRequestPermissionsResult(requestCode, grantResults)
        audio?.onRequestPermissionsResult(requestCode, grantResults)
        bleHr?.onRequestPermissionsResult(requestCode, grantResults)
        bleTnc?.onRequestPermissionsResult(requestCode, grantResults)
        gpsBle?.onRequestPermissionsResult(requestCode, grantResults)
        kissK10Ble?.onRequestPermissionsResult(requestCode, grantResults)
        k10Ble?.onRequestPermissionsResult(requestCode, grantResults)
        boxBle?.onRequestPermissionsResult(requestCode, grantResults)
        // 导出落盘的存储权限（仅 Android 9 及以下会走到这里）：拿到权限后把
        // 暂存的这次导出补做完。无论允许还是拒绝都要回一次 Result ——
        // 拒绝时 saveToDownloads 会退到私有目录，导出仍然成功，不会被卡住。
        if (requestCode == EXPORT_PERM_CODE) {
            val pending = pendingLegacyExport
            pendingLegacyExport = null
            if (pending != null) finishExport(pending)
            return
        }
        if (requestCode != 100) return
        val ok = hasPermissions()
        permCompleter?.success(ok)
        permCompleter = null
        // 授权成功后自动启动定位服务
        if (ok) {
            startLocationService()
        }
    }

    private fun hasPermissions(): Boolean {
        val fine = checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val coarse = checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        return fine || coarse
    }

    /**
     * 当前权限授予情况：启动体检用（**只查、不申请**）。
     *
     * 为什么不复用各链路自己的 `checkPermissions`：那些只回答「够不够我这一条路
     * 用」。权限有个很难自查的失败模式 —— 用户在系统设置里把它关掉之后，界面上
     * 什么都看不出来，只会在用到的那一刻失败（定位那条最坏：前台服务声明拿不到
     * 权限，服务直接结束）。启动时一次问清，界面才好如实说「缺哪一项、什么用不了」。
     *
     * 只报**核心功能**要用的两项：
     *   * `location`：地图定位与信标上报；
     *   * `notifications`：常驻通知、消息与生命守护强提醒（Android 13 起才是运行时权限，
     *     之前一律算已授予）。
     * 蓝牙 / 录音 / 计步这些是**按功能**要的，各自在用到的那一刻申请并提示
     * （见 `TncManager`、`AudioManager`、`MotionManager`），放进启动体检只会在用户
     * 根本没开那个功能时乱报「缺权限」。
     */
    private fun permissionReport(): Map<String, Boolean> {
        fun granted(p: String) = checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED
        return mapOf(
            "location" to hasPermissions(),
            "notifications" to (
                Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
                    granted("android.permission.POST_NOTIFICATIONS")
                ),
        )
    }

    /** 打开本应用的系统设置页（权限体检提示里的「去设置」）。 */
    private fun openAppSettings() {
        try {
            startActivity(
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.parse("package:$packageName")
                )
            )
        } catch (_: Exception) {
            // 极少数 ROM 没有这个页面：静默失败，用户仍可从系统设置自己进去
        }
    }

    private fun startLocationService(
        mode: String = LocationService.MODE_GPS_NETWORK,
        intervalMs: Int = 0
    ) {
        val intent = Intent(this, LocationService::class.java).apply {
            putExtra(LocationService.EXTRA_MODE, mode)
            // 0 = 没指定：保持服务里现有的值（Dart 侧每次启动都会带上）
            if (intervalMs > 0) putExtra(LocationService.EXTRA_INTERVAL, intervalMs)
        }
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
        } catch (_: Exception) {
            // 前台服务启动受限时静默失败，Dart 侧重试
        }
    }

    private fun stopLocationService() {
        stopService(Intent(this, LocationService::class.java))
    }

    /// 重新统计「还有没有蓝牙/USB 设备在用」，再同步给前台服务。
    ///
    /// 为什么收敛成一个函数：setBtActive(布尔) 原本由 TNC / PKWDWPL / USB 三处
    /// 各自传值调用，「断开时该传什么」各写各的 —— 已经踩过一次：先断开的那条
    /// 链路会把仍在工作的那条的 connectedDevice 声明撤掉，落回「退到后台就收不到
    /// 报文」的坑（Android 14+ 后台访问蓝牙必须有这个前台服务类型）。所以改成：
    /// **调用方都不传布尔值**，由这里统一统计五条链路里是否还有活着的。
    /// 任何「我这条链路断了所以整体不活跃」的判断都是错的，必须走这里。
    private fun refreshBtActive() {
        val anyActive = tnc?.isConnected() == true ||
            pkwdwpl?.isConnected() == true ||
            box?.isConnected() == true ||
            gps?.isConnected() == true ||
            usbSerial?.isConnected() == true ||
            k10UsbSerial?.isConnected() == true ||
            bleHr?.isConnected() == true ||
            bleTnc?.isConnected() == true ||
            gpsBle?.isConnected() == true ||
            kissK10Ble?.isConnected() == true ||
            k10Ble?.isConnected() == true ||
            boxBle?.isConnected() == true
        setBtActive(anyActive)
    }

    /// 把「是否有设备在使用蓝牙」推给前台服务（决定要不要声明 connectedDevice）。
    ///
    /// 与音频的 setAudioCaptureActive 对应：Android 14（API 34）起，前台服务中
    /// 访问蓝牙设备必须声明 connectedDevice 类型，否则系统会限制蓝牙访问 ——
    /// 症状正是「能发不能收」或「退到后台就收不到」。当初只修了音频，漏了蓝牙。
    ///
    /// **只应由 [refreshBtActive] 调用**（onDestroy 里那处显式 false 除外）。
    private fun setBtActive(active: Boolean) {
        try {
            LocationService.setBtActiveStatic(active)
            if (active) {
                // 服务可能尚未启动（纯 TNC 模式、未开定位）：确保前台服务存在，
                // 否则后台蓝牙读取没有前台服务兜底会被冻结。
                startLocationService()
            }
        } catch (_: Exception) {
        }
    }

    private fun updateServiceNotification(
        text: String,
        short: String = "",
        countdown: Long = 0
    ) {
        LocationService.updateNotificationStatic(text, short, countdown)
    }

    /// 音频采集会把麦克风带进前台服务：Android 14+ 必须让服务声明 microphone
    /// 类型，否则切到后台后系统直接掐断录音（表现为「后台收不到报文」）。
    /// 这里跟随音频 EventChannel 的监听状态切换 —— 有监听者就意味着音频链路在使用。
    private fun setAudioCaptureActive(active: Boolean) {
        try {
            LocationService.setAudioActiveStatic(active)
            if (active) {
                // 服务可能尚未启动（纯音频模式、未开定位）：确保前台服务存在，
                // 否则后台采集没有前台服务兜底会被冻结。
                startLocationService()
            }
        } catch (_: Exception) {
        }
    }

    private fun openInstallSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val intent = Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:$packageName")
            )
            try {
                startActivity(intent)
            } catch (_: Exception) {
                startActivity(Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES))
            }
        }
    }

    private fun canRequestPackageInstalls(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            packageManager.canRequestPackageInstalls()
        } else true
    }

    private fun installApk(path: String): Boolean {
        val file = File(path)
        if (!file.exists()) return false
        return launchInstall(file)
    }

    /// 把一个本地文件交给系统安装器（FileProvider 的 content:// URI）。
    ///
    /// 为什么不能直接分享 file://：Android 7 起应用向外发 file:// 会抛
    /// FileUriExposedException。安装器虽然是系统应用，也照样得走 content://。
    private fun launchInstall(file: File): Boolean {
        return try {
            val uri: Uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                FileProvider.getUriForFile(this, "$packageName.fileprovider", file)
            } else {
                Uri.fromFile(file)
            }
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, APK_MIME)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    /// 一次「从下载目录取包」的准备结果：要么给出可直接安装的本地文件，
    /// 要么给出失败原因（`no-file` / `sig-mismatch` / `failed`）。
    private class ApkPrep(val file: File?, val error: String?)

    /// 从系统「下载」目录取一个安装包：复制到 cacheDir/update（应用自己可读）
    /// → 校验证书与本机一致 → 交给系统安装器。
    ///
    /// 为什么不在下载目录里直接装：Android 10 起应用拿不到公共下载目录的
    /// 文件路径（scoped storage），FileProvider 也就读不到它；而从 MediaStore
    /// 的 content:// 直接交给安装器又依赖对外的 URI 授权，各系统实现不一致。
    /// 复制一份到 cache 是最稳的一条路，二十几 MB 拷一次不到一秒。
    private fun prepareDownloadsApk(name: String): ApkPrep {
        val safe = name.replace('/', '_').replace('\\', '_')
        val mine = ownSignature() ?: return ApkPrep(null, "failed")
        val dir = File(cacheDir, "update")
        if (!dir.exists() && !dir.mkdirs()) return ApkPrep(null, "failed")
        // 只留一份：上一次没装完的副本在这里清掉
        dir.listFiles()?.forEach { if (it.isFile) it.delete() }
        val target = File(dir, safe)
        if (!copyDownloadsTo(safe, target)) return ApkPrep(null, "no-file")
        val info = apkInfoOf(target.absolutePath)
        if (info == null) {
            target.delete()
            return ApkPrep(null, "failed")
        }
        val sig = info["sig"] as? String
        val pkg = info["package"] as? String
        if (sig == null || sig != mine || pkg != packageName) {
            target.delete()
            return ApkPrep(null, "sig-mismatch")
        }
        return ApkPrep(target, null)
    }

    /// 把「下载」里叫 [name] 的那一份复制到 [target]。
    private fun copyDownloadsTo(name: String, target: File): Boolean {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val uri = MediaStore.Downloads.EXTERNAL_CONTENT_URI
                val id = contentResolver.query(
                    uri,
                    arrayOf(MediaStore.MediaColumns._ID),
                    "${MediaStore.MediaColumns.DISPLAY_NAME}=?",
                    arrayOf(name),
                    "${MediaStore.MediaColumns.DATE_MODIFIED} DESC"
                )?.use { c -> if (c.moveToFirst()) c.getLong(0) else -1L } ?: -1L
                if (id < 0L) return false
                val row = ContentUris.withAppendedId(uri, id)
                val input = contentResolver.openInputStream(row) ?: return false
                input.use { ins -> target.outputStream().use { out -> ins.copyTo(out) } }
                return true
            }
            val pub = Environment.getExternalStoragePublicDirectory(
                Environment.DIRECTORY_DOWNLOADS
            )
            val f = File(pub, name)
            if (!f.exists()) return false
            f.inputStream().use { ins -> target.outputStream().use { out -> ins.copyTo(out) } }
            return true
        } catch (_: Exception) {
            return false
        }
    }

    /// 列出「下载」目录里以 [prefix] 开头的文件（更新页的「已下载」用）。
    private fun listDownloads(prefix: String): List<Map<String, Any?>> {
        val out = ArrayList<Map<String, Any?>>()
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val uri = MediaStore.Downloads.EXTERNAL_CONTENT_URI
                contentResolver.query(
                    uri,
                    arrayOf(
                        MediaStore.MediaColumns.DISPLAY_NAME,
                        MediaStore.MediaColumns.SIZE
                    ),
                    "${MediaStore.MediaColumns.DISPLAY_NAME} LIKE ?",
                    arrayOf("$prefix%"),
                    "${MediaStore.MediaColumns.DATE_MODIFIED} DESC"
                )?.use { c ->
                    while (c.moveToNext()) {
                        val n = c.getString(0) ?: continue
                        out.add(mapOf("name" to n, "size" to c.getLong(1)))
                    }
                }
            } else {
                val pub = Environment.getExternalStoragePublicDirectory(
                    Environment.DIRECTORY_DOWNLOADS
                )
                pub.listFiles()
                    ?.sortedByDescending { it.lastModified() }
                    ?.forEach { f ->
                        if (f.isFile && f.name.startsWith(prefix)) {
                            out.add(mapOf("name" to f.name, "size" to f.length()))
                        }
                    }
            }
        } catch (_: Exception) {
        }
        return out
    }

    /// 删掉「下载」目录里叫 [name] 的那一份。返回是否真的删掉了东西。
    private fun deleteDownload(name: String): Boolean {
        val safe = name.replace('/', '_').replace('\\', '_')
        var ok = false
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                // 先记下 id 再删：在游标未关时删同一张表，部分实现会报错。
                val uri = MediaStore.Downloads.EXTERNAL_CONTENT_URI
                val ids = ArrayList<Long>()
                contentResolver.query(
                    uri,
                    arrayOf(MediaStore.MediaColumns._ID),
                    "${MediaStore.MediaColumns.DISPLAY_NAME}=?",
                    arrayOf(safe),
                    null
                )?.use { c ->
                    while (c.moveToNext()) ids.add(c.getLong(0))
                }
                for (id in ids) {
                    try {
                        val row = ContentUris.withAppendedId(uri, id)
                        if (contentResolver.delete(row, null, null) > 0) ok = true
                    } catch (_: Exception) {
                    }
                }
            } else {
                val pub = Environment.getExternalStoragePublicDirectory(
                    Environment.DIRECTORY_DOWNLOADS
                )
                val f = File(pub, safe)
                if (f.exists()) ok = f.delete()
            }
        } catch (_: Exception) {
        }
        return ok
    }

    /// 本应用的签名摘要（SHA-256，多个签名按字典序用逗号连）。
    private fun ownSignature(): String? = ownInfo()?.get("sig") as? String

    /// 本应用的包名 / 版本号 / 签名摘要。
    @Suppress("DEPRECATION")
    private fun ownInfo(): Map<String, Any?>? {
        return try {
            val info = packageManager.getPackageInfo(packageName, signatureFlags())
            val code = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.longVersionCode
            } else {
                info.versionCode.toLong()
            }
            mapOf(
                "sig" to signatureDigestOf(info),
                "package" to info.packageName,
                "versionCode" to code
            )
        } catch (_: Exception) {
            null
        }
    }

    private fun signatureFlags(): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            PackageManager.GET_SIGNING_CERTIFICATES
        } else {
            @Suppress("DEPRECATION")
            PackageManager.GET_SIGNATURES
        }

    /// 一个包（已安装的、或磁盘上的 apk）到底用哪张证书签的。
    @Suppress("DEPRECATION")
    private fun signatureDigestOf(info: PackageInfo): String? {
        val sigs: List<Signature> = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val si = info.signingInfo ?: return null
            si.apkContentsSigners?.toList() ?: return null
        } else {
            info.signatures?.toList() ?: return null
        }
        if (sigs.isEmpty()) return null
        return sigs.map { sha256Hex(it.toByteArray()) }.sorted().joinToString(",")
    }

    private fun sha256Hex(data: ByteArray): String {
        return hex(MessageDigest.getInstance("SHA-256").digest(data))
    }

    private fun hex(d: ByteArray): String {
        val sb = StringBuilder(d.size * 2)
        for (b in d) {
            val v = b.toInt() and 0xFF
            if (v < 16) sb.append('0')
            sb.append(Integer.toHexString(v))
        }
        return sb.toString()
    }

    /// 一个文件的 SHA-256。联网校验拿它跟仓库里那份资产的 digest 比——
    /// 签名只说明「同一个证书签的」，摘要才说明「就是这一次发布的那个文件」。
    private fun sha256OfFile(f: File): String? {
        return try {
            val md = MessageDigest.getInstance("SHA-256")
            f.inputStream().use { ins ->
                val buf = ByteArray(1 shl 16)
                while (true) {
                    val n = ins.read(buf)
                    if (n <= 0) break
                    md.update(buf, 0, n)
                }
            }
            hex(md.digest())
        } catch (_: Exception) {
            null
        }
    }

    /// 读一个 apk 的包名 / 版本号 / 签名摘要（不安装）。
    @Suppress("DEPRECATION")
    private fun apkInfoOf(path: String): Map<String, Any?>? {
        return try {
            val f = File(path)
            if (!f.exists()) return null
            val info = packageManager.getPackageArchiveInfo(f.absolutePath, signatureFlags())
                ?: return null
            val code = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.longVersionCode
            } else {
                info.versionCode.toLong()
            }
            mapOf(
                "sig" to signatureDigestOf(info),
                "package" to info.packageName,
                "versionCode" to code,
                "versionName" to info.versionName,
                "size" to f.length(),
                "sha256" to sha256OfFile(f)
            )
        } catch (_: Exception) {
            null
        }
    }

    override fun onDestroy() {
        // 引擎销毁后没人处理小窗的发信标请求，必须一起收掉，别留个死按钮。
        SatOverlayBridge.detach()
        // USB 串口的读线程与连接句柄要显式释放：
        //   * 不释放时 reader 线程会一直挂在长超时的 bulkTransfer 上；
        //   * 连接句柄不关，界面里选了一根线、退出应用后那根线仍显示占用。
        try {
            usbSerial?.detach()
        } catch (_: Exception) {
        }
        usbSerial = null
        k10UsbSerial?.detach()
        k10UsbSerial = null
        try {
            tnc?.dispose()
        } catch (_: Exception) {
        }
        tnc = null
        try {
            box?.dispose()
            box = null
            pkwdwpl?.dispose()
            gps?.dispose()
        } catch (_: Exception) {
        }
        pkwdwpl = null
        gps = null
        // 传感器监听必须显式注销：否则 Activity 销毁后传感器仍在唤醒
        try {
            motion?.stop()
        } catch (_: Exception) {
        }
        motion = null
        try {
            audio?.dispose()
        } catch (_: Exception) {
        }
        audio = null
        // BLE 心率带：dispose 里会停扫描 + gatt.close()。
        // 不 close 的话系统的 GATT 客户端资源一直占着（上限约 32 个），
        // 下次进应用连心率带很容易直接 133 失败。
        try {
            bleHr?.dispose()
        } catch (_: Exception) {
        }
        bleHr = null
        // BLE TNC：dispose 里停扫描 + disconnect + gatt.close()。
        try {
            boxBle?.dispose()
            boxBle = null
            bleTnc?.dispose()
        } catch (_: Exception) {
        }
        bleTnc = null
        gpsBle?.dispose()
        kissK10Ble?.dispose()
        k10Ble?.dispose()
        gpsBle = null
        kissK10Ble = null
        k10Ble = null
        // 分享入口的 sink 必须清掉：Activity 都销毁了，EventChannel 已经没人听，
        // 留着会让下一次分享被推给一个失效的 sink（丢事件且不报错）
        shareInSink = null
        // 撤销蓝牙/音频的前台服务类型声明：Activity 销毁后不该再声称在用这些设备，
        // 否则服务会带着 connectedDevice/microphone 类型继续跑（系统可能因此在
        // 下次启动时要求额外权限，也浪费电）。
        setBtActive(false)
        try {
            LocationService.setAudioActiveStatic(false)
        } catch (_: Exception) {
        }
        LocationBus.sink = null
        super.onDestroy()
    }
}
