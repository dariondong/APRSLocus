package com.aprslocus.aprslocus

import android.Manifest
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattDescriptor
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.bluetooth.BluetoothStatusCodes
import android.bluetooth.le.BluetoothLeScanner
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

/**
 * BLE TNC（低功耗蓝牙 KISS 串口）链路管理。
 *
 * ── 为什么需要它 ──
 * [TncManager] 走的是**经典蓝牙 SPP（RFCOMM）**，只连「已配对设备」。而
 * Radtel RT-950 Pro 等新式电台的 KISS TNC 走的是 **BLE GATT**（设备名
 * `walkie-talkie`，串口服务 FFE0 / 特征 FFE1），不提供 SPP 服务。用 SPP
 * 去连会报 `read failed, socket might closed or timeout, read ret: -1`。
 *
 * 本类补齐这条 BLE 通路：扫描广播 → 连接 GATT → 找到串口特征 → 订阅通知
 * （收 KISS 字节）/ 写特征（发 KISS 字节）。原生侧**只搬字节**，KISS 组帧
 * 与 AX.25 编解码仍在 Dart 侧（lib/kiss.dart）—— 与 TncManager 同一分层。
 *
 * ── 事件协议 ──
 * 与 [TncManager] 完全一致（bytes / state / txok / txfail），因此 Dart 侧
 * 直接复用 `TncNativeBluetooth.wireEvents` 的解析。
 *
 * ── 与 SPP / 心率带的隔离 ──
 * 只用 BluetoothLeScanner，绝不调用 adapter.startDiscovery() / enable() /
 * disable()（那会打断正在工作的 SPP 连接）。不读写其它 manager 的状态。
 *
 * ── 特征 UUID ──
 * RT-950 Pro 用 HM-10 风格：服务 0000ffe0、特征 0000ffe1（收发共用，
 * 通知 + 写）。为兼容其它固件，发现服务时优先找 FFE1，找不到再退回
 * 「同时支持 WRITE 与 NOTIFY」的第一个特征。
 */
class BleTncManager(
    private val activity: Activity,
    /** 链路状态变化 → MainActivity 重算前台服务 connectedDevice 声明。 */
    private val onLinkChanged: () -> Unit,
    private val k10Only: Boolean = false,
    private val pluginRequest: Int? = null,
    /** APRSlocusBOX 蓝牙串口（NUS 服务）；与 K10 一样是独立通道/独立实例。 */
    private val boxOnly: Boolean = false,
    private val scanAllBleDevices: Boolean = false,
) {
    companion object {
        const val METHOD_CHANNEL = "com.aprslocus/bletnc"
        const val EVENT_CHANNEL = "com.aprslocus/bletnc_events"
        const val K10_CHANNEL = "com.aprslocus/k10ble"
        const val BOX_CHANNEL = "com.aprslocus/blebox"

        /** 权限请求码：不得与其它所有请求码冲突（TNC 0x7A31、PKWDWPL
         * 0x7A32、BOX 0x7A33、GPS 0x7A34、心率带 4919、定位 100…）。 */
        const val PERM_REQUEST = 4920

        /** HM-10 / RT-950 Pro KISS 串口特征 */
        private val SPP_SERVICE: UUID =
            UUID.fromString("0000ffe0-0000-1000-8000-00805f9b34fb")
        private val SPP_CHAR: UUID =
            UUID.fromString("0000ffe1-0000-1000-8000-00805f9b34fb")
        private val K10_SERVICE: UUID =
            UUID.fromString("0000ff12-0000-1000-8000-00805f9b34fb")
        private val K10_NOTIFY_CHAR: UUID =
            UUID.fromString("0000fff3-0000-1000-8000-00805f9b34fb")
        private val K10_WRITE_CHAR: UUID =
            UUID.fromString("0000fff2-0000-1000-8000-00805f9b34fb")
        private val K8_NAME = Regex("^(UV[- ]?)?K8", RegexOption.IGNORE_CASE)
        private val CCCD: UUID =
            UUID.fromString("00002902-0000-1000-8000-00805f9b34fb")

        /** APRSlocusBOX 固件广播的 BLE 串口（Nordic UART Service）。 */
        private val NUS_SERVICE: UUID =
            UUID.fromString("6e400001-b5a3-f393-e0a9-e50e24dcca9e")
        private val NUS_RX: UUID =
            UUID.fromString("6e400002-b5a3-f393-e0a9-e50e24dcca9e")
        private val NUS_TX: UUID =
            UUID.fromString("6e400003-b5a3-f393-e0a9-e50e24dcca9e")
        private const val BOX_NAME = "APRSlocusBOX"

        /** BF_Writer 类 K 头蓝牙写频器：模块把 BLE 透传到电台 K 头 UART（38400 8N1）。
         *  FF00 服务里 FF02(写) → FF01(indicate) 是数据通道；AE01/AE02 是模块的 BLE 回环
         *  （写什么回显什么，不到电台）；AE10 是模块 UART 波特率（u32 小端，上电为 0、
         *  掉电归零），必须写 38400，模块才会开始转发。 */
        private val KHEAD_SERVICE: UUID =
            UUID.fromString("0000ff00-0000-1000-8000-00805f9b34fb")
        private val KHEAD_WRITE_CHAR: UUID =
            UUID.fromString("0000ff02-0000-1000-8000-00805f9b34fb")
        private val KHEAD_NOTIFY_CHAR: UUID =
            UUID.fromString("0000ff01-0000-1000-8000-00805f9b34fb")
        private val KHEAD_BAUD_CHAR: UUID =
            UUID.fromString("0000ae10-0000-1000-8000-00805f9b34fb")
        private val KHEAD_BAUD_38400 = byteArrayOf(0x00, 0x96.toByte(), 0x00, 0x00)
        private const val KHEAD_BAUD_WAIT_MS = 300L

        /** 扫描时长：BLE 广播通常几百毫秒一轮，6 秒足够发现附近电台。 */
        private const val SCAN_MS = 6000L
        /** 连接超时（发现服务 + 订阅完成才算成功）。 */
        private const val CONNECT_TIMEOUT_MS = 20000L
        private const val K10_MTU = 253
        private const val K10_MTU_TIMEOUT_MS = 2000L
        private const val K10_NOTIFY_SETTLE_MS = 300L
        private const val K10_WRITE_TIMEOUT_MS = 15000L
        /** 默认 ATT MTU 23 → 有效负载 20 字节；协商失败时按此分片。 */
        private const val DEFAULT_WRITE_CHUNK = 20
    }

    private val main = Handler(Looper.getMainLooper())
    private val permissionRequest = when {
        k10Only -> pluginRequest ?: 4921
        boxOnly -> 4922
        else -> PERM_REQUEST
    }
    private var sink: EventChannel.EventSink? = null
    private var scanner: BluetoothLeScanner? = null
    private var scanning = false
    private var scanStop: Runnable? = null
    private var scanResult: MethodChannel.Result? = null
    private val found = LinkedHashMap<String, Map<String, Any?>>()
    private var pendingConnect: MethodChannel.Result? = null
    private var connectTimeout: Runnable? = null
    private enum class K10Setup { LINK, SERVICES, MTU, NOTIFICATIONS, SETTLING }
    private var k10Setup: K10Setup? = null
    private var k10MtuTimeout: Runnable? = null

    private var gatt: BluetoothGatt? = null
    private var txChar: BluetoothGattCharacteristic? = null
    private var writeChar: BluetoothGattCharacteristic? = null
    private var mtu = DEFAULT_WRITE_CHUNK
    private var connected = false

    /** 待写分片队列：BLE 写入必须串行，且每片之间留间隔，否则部分模块会丢帧。 */
    private data class WriteChunk(val data: ByteArray, val ackSize: Int, val first: Boolean)
    private val writeQueue = java.util.LinkedList<WriteChunk>()
    private var writing = false
    private var k10WriteAwaitingCallback = false
    private var k10WriteFrame = 0

    /** 写队列的代次：看门狗与回调谁先到都只推进一次。 */
    private var writeSeq = 0

    private var activeAckSize = 0

    private val adapter: BluetoothAdapter?
        get() = (activity.getSystemService(Activity.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter

    // ─── 生命周期 / 事件 ───

    fun setEventSink(s: EventChannel.EventSink?) {
        sink = s
    }

    fun isSupported(): Boolean = try {
        adapter != null && activity.packageManager.hasSystemFeature("android.hardware.bluetooth_le")
    } catch (_: Exception) {
        false
    }

    fun isConnected(): Boolean = connected && gatt != null

    fun connectedAddress(): String? = try {
        if (isConnected()) gatt?.device?.address else null
    } catch (_: SecurityException) {
        null
    }

    fun dispose() {
        stopScanSilently()
        scanResult = null
        pendingConnect?.error("DISPOSED", "界面已关闭", null)
        pendingConnect = null
        connectTimeout?.let { main.removeCallbacks(it) }
        connectTimeout = null
        clearK10Setup()
        connected = false
        clearWrites()
        try {
            gatt?.disconnect()
            gatt?.close()
        } catch (_: Exception) {
        }
        gatt = null
        txChar = null
        writeChar = null
        sink = null
        onLinkChanged()
    }

    private fun emit(map: Map<String, Any?>) {
        main.post { sink?.success(map) }
    }

    // ─── 权限 ───

    private fun neededPermissions(): List<String> =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            listOf(Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT)
        } else {
            listOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }

    private fun hasPermission(): Boolean = neededPermissions().all {
        ContextCompat.checkSelfPermission(activity, it) == PackageManager.PERMISSION_GRANTED
    }

    fun requestPermissions(result: MethodChannel.Result) {
        if (!isSupported()) {
            result.success(false)
            return
        }
        val missing = neededPermissions().filter {
            ContextCompat.checkSelfPermission(activity, it) != PackageManager.PERMISSION_GRANTED
        }
        if (missing.isEmpty()) {
            result.success(true)
            return
        }
        // 复用一个字段即可：同一时刻只会有一个权限请求在飞（扫描/连接都先查权限）
        pendingPermResult = result
        ActivityCompat.requestPermissions(activity, missing.toTypedArray(), permissionRequest)
    }

    private var pendingPermResult: MethodChannel.Result? = null

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray) {
        if (requestCode != permissionRequest) return
        val ok = hasPermission()
        pendingPermResult?.success(ok)
        pendingPermResult = null
    }

    // ─── 扫描 ───

    private val scanCallback = object : ScanCallback() {
        override fun onScanResult(callbackType: Int, result: ScanResult) {
            val dev = result.device ?: return
            val name = try {
                result.scanRecord?.deviceName ?: dev.name
            } catch (_: SecurityException) {
                null
            } catch (_: Exception) {
                null
            }
            val advertisesK10 = result.scanRecord?.serviceUuids?.any {
                it.uuid == K10_SERVICE
            } == true
            val namedK10 = name?.contains("K10", ignoreCase = true) == true
            // The GPS/KISS plugin pickers only add likely K10 devices to their lists.
            // The dedicated K10 picker accepts all advertisements and checks GATT on connect.
            val namedK8 = name != null && K8_NAME.containsMatchIn(name.trim())
            if (k10Only && !scanAllBleDevices && !advertisesK10 && !namedK10 && !namedK8) return
            if (!k10Only && (advertisesK10 || namedK10)) return
            if (boxOnly) {
                val advertisesNus = result.scanRecord?.serviceUuids?.any {
                    it.uuid == NUS_SERVICE
                } == true
                val namedBox = name?.contains(BOX_NAME, ignoreCase = true) == true
                if (!advertisesNus && !namedBox) return
            }
            val key = dev.address
            val priorRssi = (found[key]?.get("rssi") as? Number)?.toInt() ?: Int.MIN_VALUE
            if (result.rssi <= priorRssi && found.containsKey(key)) return
            found[key] = mapOf(
                "id" to key,
                "name" to (name ?: ""),
                "kind" to if (pluginRequest != null) "k10-plugin-ble" else "ble",
                "paired" to true,
                "rssi" to result.rssi,
            )
        }

        override fun onScanFailed(errorCode: Int) {
            scanning = false
            val r = scanResult
            scanResult = null
            if (r != null) {
                r.error("SCAN_FAILED", "BLE 扫描失败（$errorCode）", null)
            }
        }
    }

    /** 扫描并把结果一次性返回给 Dart（配合设备页「扫描设备」按钮）。 */
    fun scanDevices(result: MethodChannel.Result) {
        if (!isSupported()) {
            result.success(emptyList<Map<String, Any?>>())
            return
        }
        if (!hasPermission()) {
            result.error("NO_PERMISSION", "缺少蓝牙权限", null)
            return
        }
        val sc = adapter?.bluetoothLeScanner
        if (sc == null) {
            result.success(emptyList<Map<String, Any?>>())
            return
        }
        stopScanSilently()
        found.clear()
        scanner = sc
        scanResult = result
        val settings = ScanSettings.Builder()
            .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY)
            .build()
        // 不做服务过滤：不同固件 / 不同电台的 KISS 服务 UUID 不一样，
        // 全收再按名字（walkie-talkie 优先）与信号强度排序，交给用户挑。
        try {
            sc.startScan(null, settings, scanCallback)
            scanning = true
            val stop = Runnable { finishScan() }
            scanStop = stop
            main.postDelayed(stop, SCAN_MS)
        } catch (_: SecurityException) {
            scanResult = null
            result.error("NO_PERMISSION", "缺少蓝牙权限", null)
        }
    }

    private fun finishScan() {
        stopScanSilently()
        val r = scanResult ?: return
        scanResult = null
        // walkie-talkie（RT-950 Pro）排前面，其余按信号强度降序
        val list = found.values.sortedWith(
            compareByDescending<Map<String, Any?>> {
                val n = it["name"] as String
                if (boxOnly) {
                    n.contains(BOX_NAME, ignoreCase = true)
                } else {
                    n.contains("walkie", ignoreCase = true) ||
                        n.contains("talkie", ignoreCase = true)
                }
            }.thenByDescending { (it["rssi"] as? Number)?.toInt() ?: Int.MIN_VALUE }
        )
        r.success(list)
    }

    private fun stopScanSilently() {
        if (scanning) {
            try {
                scanner?.stopScan(scanCallback)
            } catch (_: Exception) {
            }
        }
        scanning = false
        scanStop?.let { main.removeCallbacks(it) }
        scanStop = null
    }

    // ─── 连接 / GATT ───

    private fun dispatchGattCallback(action: () -> Unit) {
        if (k10Only) main.post { action() } else action()
    }

    private val gattCallback = object : BluetoothGattCallback() {
        override fun onConnectionStateChange(
            g: BluetoothGatt?,
            status: Int,
            newState: Int,
        ) = dispatchGattCallback {
            if (g == null || g !== gatt) return@dispatchGattCallback
            if (newState == BluetoothProfile.STATE_CONNECTED) {
                if (k10Only) {
                    if (k10Setup != K10Setup.LINK) return@dispatchGattCallback
                    if (status != BluetoothGatt.GATT_SUCCESS) {
                        failK10Setup("CONNECT_FAILED", "BLE connect status=$status")
                        return@dispatchGattCallback
                    }
                    k10Setup = K10Setup.SERVICES
                }
                emit(mapOf("type" to "state", "state" to "connecting"))
                try {
                    if (!g.discoverServices() && k10Only) {
                        failK10Setup("SERVICES_FAILED", "BLE service discovery rejected")
                    }
                } catch (_: SecurityException) {
                    if (k10Only) failK10Setup("NO_PERMISSION", "BLUETOOTH_CONNECT")
                }
            } else if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                val wasConnecting = pendingConnect != null
                val stage = k10Setup
                clearK10Setup()
                connected = false
                txChar = null
                writeChar = null
                clearWrites()
                try {
                    g.close()
                } catch (_: Exception) {
                }
                if (gatt === g) gatt = null
                connectTimeout?.let { main.removeCallbacks(it) }
                connectTimeout = null
                if (wasConnecting) {
                    val reason = when {
                        stage != null -> "BLE disconnected during ${stage.name}, status=$status"
                        status == BluetoothGatt.GATT_SUCCESS -> "连接已断开"
                        else -> "连接失败（$status）"
                    }
                    pendingConnect?.error("CONNECT_FAILED", reason, null)
                    pendingConnect = null
                }
                emit(mapOf(
                    "type" to "state", "state" to "closed", "reason" to "已断开",
                    "detail" to if (k10Only) "GATT status=$status" else null,
                ))
                onLinkChanged()
            }
        }

        override fun onServicesDiscovered(g: BluetoothGatt?, status: Int) = dispatchGattCallback {
            if (g == null || g !== gatt) return@dispatchGattCallback
            if (k10Only && k10Setup != K10Setup.SERVICES) return@dispatchGattCallback
            if (status != BluetoothGatt.GATT_SUCCESS) {
                if (k10Only) failK10Setup("SERVICES_FAILED", "BLE service discovery status=$status")
                else failConnect("SERVICES_FAILED", "发现服务失败（$status）")
                return@dispatchGattCallback
            }
            val k10Service = g.getService(K10_SERVICE)
            if (k10Only) {
                val notify = k10Service?.getCharacteristic(K10_NOTIFY_CHAR)?.takeIf {
                    it.properties and BluetoothGattCharacteristic.PROPERTY_NOTIFY != 0
                }
                val write = k10Service?.getCharacteristic(K10_WRITE_CHAR)?.takeIf {
                    it.properties and BluetoothGattCharacteristic.PROPERTY_WRITE != 0
                }
                if (notify == null || write == null) {
                    failK10Setup("NOT_K10", "Missing K10 BLE service or characteristics (FF12 / FFF2 / FFF3)")
                    return@dispatchGattCallback
                }
                txChar = notify
                writeChar = write
                startK10Mtu(g)
                return@dispatchGattCallback
            }
            if (boxOnly) {
                val svc = g.getService(NUS_SERVICE)
                val notify = svc?.getCharacteristic(NUS_TX)?.takeIf {
                    it.properties and BluetoothGattCharacteristic.PROPERTY_NOTIFY != 0
                }
                val write = svc?.getCharacteristic(NUS_RX)?.takeIf {
                    it.properties and
                        (BluetoothGattCharacteristic.PROPERTY_WRITE or
                            BluetoothGattCharacteristic.PROPERTY_WRITE_NO_RESPONSE) != 0
                }
                if (notify == null || write == null) {
                    failConnect("NOT_BOX", "未找到 APRSlocusBOX 的 BLE 串口服务（NUS 6E400001/2/3）")
                    try { g.disconnect() } catch (_: Exception) {}
                    return@dispatchGattCallback
                }
                txChar = notify
                writeChar = write
                try {
                    // 订阅通知（手机 ← 盒子），再申请大 MTU 减少分片。
                    g.setCharacteristicNotification(notify, true)
                    notify.getDescriptor(CCCD)?.let { d ->
                        val value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            g.writeDescriptor(d, value)
                        } else {
                            @Suppress("DEPRECATION")
                            d.value = value
                            g.writeDescriptor(d)
                        }
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                        g.requestMtu(517)
                    }
                } catch (_: SecurityException) {
                }
                finishConnect()
                return@dispatchGattCallback
            }
            if (k10Service != null) {
                failConnect("K10_DEVICE", "请使用 UV-K10 Pro 专用设备页")
                disconnect()
                return@dispatchGattCallback
            }
            // BF_Writer 类 K 头蓝牙写频器（FF00：FF02 写 / FF01 indicate，AE10 写波特率）。
            // 通用逻辑按「第一个可通知 + 第一个可写」会选到 1800/2a00 与回环对 AE01/AE02，
            // 连上也无数据；因此四者齐全（svc FF00、FF02 可写、FF01 可通知、AE10 可写）
            // 才走本分支，否则留给下面的通用逻辑。
            val kheadService = g.getService(KHEAD_SERVICE)
            val kheadWrite = kheadService?.getCharacteristic(KHEAD_WRITE_CHAR)?.takeIf {
                it.properties and (BluetoothGattCharacteristic.PROPERTY_WRITE or
                    BluetoothGattCharacteristic.PROPERTY_WRITE_NO_RESPONSE) != 0
            }
            val kheadNotify = kheadService?.getCharacteristic(KHEAD_NOTIFY_CHAR)?.takeIf {
                it.properties and (BluetoothGattCharacteristic.PROPERTY_NOTIFY or
                    BluetoothGattCharacteristic.PROPERTY_INDICATE) != 0
            }
            val kheadBaud = kheadService?.getCharacteristic(KHEAD_BAUD_CHAR)?.takeIf {
                it.properties and (BluetoothGattCharacteristic.PROPERTY_WRITE or
                    BluetoothGattCharacteristic.PROPERTY_WRITE_NO_RESPONSE) != 0
            }
            if (kheadService != null && kheadWrite != null &&
                kheadNotify != null && kheadBaud != null) {
                txChar = kheadNotify
                writeChar = kheadWrite
                try {
                    // FF01 是 indication，CCCD 必须写 ENABLE_INDICATION_VALUE。
                    g.setCharacteristicNotification(kheadNotify, true)
                    kheadNotify.getDescriptor(CCCD)?.let { d ->
                        val value = BluetoothGattDescriptor.ENABLE_INDICATION_VALUE
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            g.writeDescriptor(d, value)
                        } else {
                            @Suppress("DEPRECATION")
                            d.value = value
                            @Suppress("DEPRECATION")
                            g.writeDescriptor(d)
                        }
                    }
                    // 把模块 UART 波特率写成 38400：不写 AE10，模块不转发任何数据。
                    // onCharacteristicWrite 收到 AE10 回调会提前 finishConnect，下方看门狗兜底。
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        g.writeCharacteristic(kheadBaud, KHEAD_BAUD_38400,
                            BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT)
                    } else {
                        @Suppress("DEPRECATION")
                        kheadBaud.value = KHEAD_BAUD_38400
                        kheadBaud.writeType = BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT
                        @Suppress("DEPRECATION")
                        g.writeCharacteristic(kheadBaud)
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                        g.requestMtu(517)
                    }
                } catch (_: SecurityException) {
                }
                main.postDelayed({ if (pendingConnect != null) finishConnect() }, KHEAD_BAUD_WAIT_MS)
                return@dispatchGattCallback
            }
            // 优先 FFE1；退而求其次分别找「可通知」和「可写」特征。
            var notify: BluetoothGattCharacteristic? = null
            var write: BluetoothGattCharacteristic? = null
            for (svc in g.services ?: emptyList()) {
                for (c in svc.characteristics ?: emptyList()) {
                    val p = c.properties
                    val canNotify = (p and BluetoothGattCharacteristic.PROPERTY_NOTIFY != 0) ||
                        (p and BluetoothGattCharacteristic.PROPERTY_INDICATE != 0)
                    val canWrite = (p and BluetoothGattCharacteristic.PROPERTY_WRITE != 0) ||
                        (p and BluetoothGattCharacteristic.PROPERTY_WRITE_NO_RESPONSE != 0)
                    if (c.uuid == SPP_CHAR) {
                        if (canNotify) notify = c
                        if (canWrite) write = c
                    }
                    if (notify == null && canNotify) notify = c
                    if (write == null && canWrite) write = c
                }
            }
            // 只有一个特征时，收/发都用它（旧模块 FFE1 就是这种）。
            val n = notify ?: write
            if (n == null) {
                failConnect("NO_CHAR", "该设备没有可读写的 BLE 串口特征")
                try { g.disconnect() } catch (_: Exception) {}
                return@dispatchGattCallback
            }
            val w = write ?: n
            txChar = n
            writeChar = w
            try {
                // 订阅通知：本地开关 + CCCD，两者缺一不可
                g.setCharacteristicNotification(n, true)
                n.getDescriptor(CCCD)?.let { d ->
                    d.value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
                    g.writeDescriptor(d)
                }
                // 申请大 MTU：KISS 帧常超 20 字节，不协商就只能分片很多次
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                    g.requestMtu(517)
                }
            } catch (_: SecurityException) {
            }
            // 通知/CCCD 是异步写，但成功概率极高；这里直接判成功，
            // 真收不到字节时用户会在日志里看到「连上但无数据」再排查 UUID。
            finishConnect()
        }

        override fun onMtuChanged(g: BluetoothGatt?, mtu: Int, status: Int) = dispatchGattCallback {
            if (g == null || g !== gatt) return@dispatchGattCallback
            if (status == BluetoothGatt.GATT_SUCCESS) {
                this@BleTncManager.mtu = (mtu - 3).coerceAtLeast(DEFAULT_WRITE_CHUNK)
            }
            if (k10Setup == K10Setup.MTU) subscribeK10Notifications(g)
        }

        override fun onDescriptorWrite(
            g: BluetoothGatt?,
            descriptor: BluetoothGattDescriptor?,
            status: Int,
        ) {
            if (!k10Only) return
            main.post {
                if (g == null || g !== gatt || k10Setup != K10Setup.NOTIFICATIONS) return@post
                if (descriptor?.uuid != CCCD ||
                    descriptor.characteristic?.uuid != K10_NOTIFY_CHAR ||
                    descriptor.characteristic?.service?.uuid != K10_SERVICE) return@post
                if (status == BluetoothGatt.GATT_SUCCESS) {
                    finishK10Notifications(g)
                } else {
                    failK10Setup("NOTIFICATIONS_FAILED", "BLE FFF3 CCCD status=$status")
                }
            }
        }

        @Suppress("DEPRECATION")
        override fun onCharacteristicChanged(
            g: BluetoothGatt?,
            ch: BluetoothGattCharacteristic?,
        ) {
            if (g == null || g !== gatt) return
            val c = txChar ?: return
            if (ch?.uuid != c.uuid) return
            val data = ch.value?.copyOf() ?: return
            if (data.isEmpty()) return
            main.post {
                if (g === gatt) sink?.success(mapOf("type" to "bytes", "data" to data))
            }
        }

        @Suppress("DEPRECATION")
        override fun onCharacteristicWrite(
            g: BluetoothGatt?,
            ch: BluetoothGattCharacteristic?,
            status: Int,
        ) {
            main.post {
                if (g == null || g !== gatt) return@post
                if (!k10Only && ch?.uuid == KHEAD_BAUD_CHAR) {
                    // K 头适配器 AE10（模块 UART 波特率）写完成：可提前判连接成功
                    if (pendingConnect != null) finishConnect()
                    return@post
                }
                if (k10Only && (ch?.uuid != K10_WRITE_CHAR || ch.service?.uuid != K10_SERVICE)) {
                    return@post
                }
                if (k10WriteAwaitingCallback) {
                    k10WriteAwaitingCallback = false
                    return@post
                }
                if (!writing) return@post
                writeSeq++
                writing = false
                if (status == BluetoothGatt.GATT_SUCCESS) {
                    if (activeAckSize > 0) {
                        if (k10Only) k10WriteFrame++
                        sink?.success(mapOf("type" to "txok", "size" to activeAckSize))
                    }
                } else {
                    emit(mapOf("type" to "txfail", "message" to "BLE 写入失败（$status）"))
                    if (k10Only) {
                        disconnect()
                        return@post
                    }
                }
                pumpWrite()
            }
        }
    }

    private fun startK10Mtu(g: BluetoothGatt) {
        k10Setup = K10Setup.MTU
        val requested = try {
            g.requestMtu(K10_MTU)
        } catch (_: SecurityException) {
            failK10Setup("NO_PERMISSION", "BLUETOOTH_CONNECT")
            return
        }
        if (!requested) {
            subscribeK10Notifications(g)
            return
        }
        // MTU 回调超时后可用默认分片继续，仍要等 CCCD 写入成功。
        val timeout = Runnable { subscribeK10Notifications(g) }
        k10MtuTimeout = timeout
        main.postDelayed(timeout, K10_MTU_TIMEOUT_MS)
    }

    @Suppress("DEPRECATION")
    private fun subscribeK10Notifications(g: BluetoothGatt) {
        if (g !== gatt || k10Setup != K10Setup.MTU) return
        k10MtuTimeout?.let { main.removeCallbacks(it) }
        k10MtuTimeout = null
        val notify = txChar ?: return
        try {
            if (!g.setCharacteristicNotification(notify, true)) {
                failK10Setup("NOTIFICATIONS_FAILED", "BLE FFF3 notification registration rejected")
                return
            }
            val descriptor = notify.getDescriptor(CCCD)
            if (descriptor == null) {
                finishK10Notifications(g)
                return
            }
            k10Setup = K10Setup.NOTIFICATIONS
            val value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
            val requested = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                g.writeDescriptor(descriptor, value) == BluetoothStatusCodes.SUCCESS
            } else {
                descriptor.value = value
                g.writeDescriptor(descriptor)
            }
            if (!requested) failK10Setup("NOTIFICATIONS_FAILED", "BLE FFF3 CCCD write rejected")
        } catch (_: SecurityException) {
            failK10Setup("NO_PERMISSION", "BLUETOOTH_CONNECT")
        }
    }

    private fun finishK10Notifications(g: BluetoothGatt) {
        k10Setup = K10Setup.SETTLING
        main.postDelayed({
            if (g === gatt && k10Setup == K10Setup.SETTLING) finishConnect()
        }, K10_NOTIFY_SETTLE_MS)
    }

    private fun clearK10Setup() {
        k10MtuTimeout?.let { main.removeCallbacks(it) }
        k10MtuTimeout = null
        k10Setup = null
    }

    private fun finishConnect() {
        val result = pendingConnect ?: return
        pendingConnect = null
        clearK10Setup()
        connectTimeout?.let { main.removeCallbacks(it) }
        connectTimeout = null
        connected = true
        emit(mapOf("type" to "state", "state" to "connected"))
        result.success(true)
        onLinkChanged()
    }

    private fun failK10Setup(code: String, message: String) {
        failConnect(code, message)
        disconnect()
    }

    fun connect(address: String, result: MethodChannel.Result) {
        if (!hasPermission()) {
            result.error("NO_PERMISSION", "缺少蓝牙权限", null)
            return
        }
        val a = adapter ?: run {
            result.error("NOT_SUPPORTED", "本机没有蓝牙适配器", null)
            return
        }
        if (k10Only && pendingConnect != null) {
            result.error("CONNECT_BUSY", "BLE connection in progress", null)
            return
        }
        finishScan()
        clearK10Setup()
        try {
            gatt?.close()
        } catch (_: Exception) {
        }
        gatt = null
        txChar = null
        writeChar = null
        connected = false
        clearWrites()
        mtu = DEFAULT_WRITE_CHUNK
        val dev = try {
            a.getRemoteDevice(address)
        } catch (_: Exception) {
            result.error("BAD_ADDRESS", "设备地址无效", null)
            return
        }
        pendingConnect = result
        if (k10Only) k10Setup = K10Setup.LINK
        connectTimeout?.let { main.removeCallbacks(it) }
        val to = Runnable {
            if (pendingConnect != null) {
                if (k10Only) {
                    failK10Setup("CONNECT_TIMEOUT", "BLE connection timeout: ${k10Setup?.name}")
                } else {
                    failConnect("CONNECT_TIMEOUT", "连接超时（20 秒）")
                    try { gatt?.disconnect() } catch (_: Exception) {}
                }
            }
        }
        connectTimeout = to
        main.postDelayed(to, CONNECT_TIMEOUT_MS)
        emit(mapOf("type" to "state", "state" to "connecting"))
        try {
            gatt = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                dev.connectGatt(activity, false, gattCallback, BluetoothDevice.TRANSPORT_LE)
            } else {
                @Suppress("DEPRECATION")
                dev.connectGatt(activity, false, gattCallback)
            }
        } catch (_: SecurityException) {
            if (k10Only) failK10Setup("NO_PERMISSION", "BLUETOOTH_CONNECT")
            else failConnect("NO_PERMISSION", "缺少蓝牙权限")
        }
        if (gatt == null && pendingConnect != null) {
            if (k10Only) failK10Setup("GATT_FAILED", "BLE connectGatt failed")
            else failConnect("GATT_FAILED", "无法发起 BLE 连接")
        }
    }

    private fun failConnect(code: String, msg: String) {
        connectTimeout?.let { main.removeCallbacks(it) }
        connectTimeout = null
        pendingConnect?.error(code, msg, null)
        pendingConnect = null
    }

    fun disconnect() {
        connectTimeout?.let { main.removeCallbacks(it) }
        connectTimeout = null
        clearK10Setup()
        pendingConnect?.error("DISCONNECTED", "已断开", null)
        pendingConnect = null
        connected = false
        mtu = DEFAULT_WRITE_CHUNK
        clearWrites()
        try {
            gatt?.disconnect()
            gatt?.close()
        } catch (_: Exception) {
        }
        gatt = null
        txChar = null
        writeChar = null
        emit(mapOf("type" to "state", "state" to "closed", "reason" to "已断开"))
        onLinkChanged()
    }

    // ─── 发送（分片 + 串行）───

    private fun clearWrites() {
        writeQueue.clear()
        writing = false
        k10WriteAwaitingCallback = false
        k10WriteFrame++
    }

    @Suppress("DEPRECATION")
    fun send(data: ByteArray) {
        if (!connected || txChar == null) {
            emit(mapOf("type" to "txfail", "message" to "BLE 未连接，丢弃 ${data.size} 字节"))
            return
        }
        if (data.isEmpty()) return
        if (k10WriteAwaitingCallback) {
            emit(mapOf("type" to "txfail", "message" to "BLE 上一次写入仍在等待应答"))
            return
        }
        val chunk = mtu.coerceAtLeast(DEFAULT_WRITE_CHUNK)
        var off = 0
        while (off < data.size) {
            val len = minOf(chunk, data.size - off)
            val end = off + len
            val ackSize = if (!k10Only) len else if (end == data.size) data.size else 0
            writeQueue.add(WriteChunk(data.copyOfRange(off, end), ackSize, off == 0))
            off += len
        }
        pumpWrite()
    }

    @Suppress("DEPRECATION")
    private fun pumpWrite() {
        if (writing || !connected) return
        val c = writeChar ?: txChar ?: return
        val next = writeQueue.poll() ?: return
        writing = true
        activeAckSize = next.ackSize
        val seq = ++writeSeq
        try {
            c.value = next.data
            // 优先无应答写（更快）；不支持则退回普通写
            if (!k10Only && c.properties and BluetoothGattCharacteristic.PROPERTY_WRITE_NO_RESPONSE != 0) {
                c.writeType = BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE
            } else {
                c.writeType = BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT
            }
            val ok = gatt?.writeCharacteristic(c)
            if (ok != true) {
                writing = false
                emit(mapOf("type" to "txfail", "message" to "BLE 写入入队失败"))
                if (k10Only) disconnect()
                else main.postDelayed({ pumpWrite() }, 20)
            } else if (k10Only) {
                if (next.first) startK10WriteTimeout()
            } else {
                // 无应答写（WRITE_TYPE_NO_RESPONSE）在部分 ROM 上**不会**回调
                // onCharacteristicWrite；只等回调会让队列在第一片之后永久卡住。
                // 看门狗：回调先到会 ++writeSeq 让这里失效；没回调就自己推进。
                main.postDelayed({
                    if (writing && writeSeq == seq) {
                        writing = false
                        emit(mapOf("type" to "txok", "size" to activeAckSize))
                        pumpWrite()
                    }
                }, 150L)
            }
        } catch (_: SecurityException) {
            writing = false
            if (k10Only) clearWrites()
            emit(mapOf("type" to "txfail", "message" to "缺少蓝牙权限"))
        }
    }

    private fun startK10WriteTimeout() {
        val frame = ++k10WriteFrame
        main.postDelayed({
            if (writing && k10WriteFrame == frame) {
                // Keep notifications active while Android finishes the outstanding ATT write.
                writing = false
                k10WriteAwaitingCallback = true
                writeQueue.clear()
                emit(mapOf("type" to "txfail", "message" to "BLE 写入应答超时"))
            }
        }, K10_WRITE_TIMEOUT_MS)
    }
}
