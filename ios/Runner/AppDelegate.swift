import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private static var notificationDelegate: NotificationDelegate?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let launched = super.application(
      application, didFinishLaunchingWithOptions: launchOptions)
    // issue #40：此前 iOS 从不申请通知权限，消息/订阅通知到不了。
    // 启动时申请一次；已授权/已拒绝时系统立即返回，不会重复弹窗。
    Self.setupNotifications()
    return launched
  }

  private static func setupNotifications() {
    let center = UNUserNotificationCenter.current()
    let delegate = NotificationDelegate()
    notificationDelegate = delegate
    center.delegate = delegate
    center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // 注册定位通道（原生 GPS）。
    //
    // 此前 iOS 侧未实现该通道，而 Dart 端 iOS 走的是原生分支
    // → checkPermissions 抛 MissingPluginException 被当作「未授权」，
    // 表现为一直停在「请授予定位权限…」，即用户反馈的「iOS 无法定位」。
    //
    // 这里用 applicationRegistrar 的 messenger：按引擎头文件说明，
    // 它是面向「应用级方法通道」的入口（FlutterImplicitEngineBridge
    // 的 applicationRegistrar 属性，专为注册应用级通道/服务而设）。
    let messenger = engineBridge.applicationRegistrar.messenger()
    LocationPlugin.register(with: messenger)
    // 运动传感器（CoreMotion）：加速度计 + 指南针，供轨迹打点更准。
    MotionPlugin.register(with: messenger)
    // 蓝牙心率带（CoreBluetooth）：BLE 标准心率服务 0x180D。
    BleHrPlugin.register(with: messenger)
    // 声卡 TNC（AVAudioEngine）：AFSK 采集 / 播放 PCM16。
    AudioPlugin.register(with: messenger)
    // 灵动岛 / 锁屏实时活动（iOS 16.2+）：与 Android 16 的状态栏胶囊是同一件事。
    // 低版本系统里 ActivityKit 根本不存在，所以整体包在可用性判断里。
    if #available(iOS 16.2, *) {
      LiveActivityPlugin.register(with: messenger)
    }
  }
}

/// 前台也把通知显示成横幅/列表（默认前台会被系统吞掉）。
/// 单独一个对象，避免和 FlutterAppDelegate 自身的代理协议冲突。
private final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler:
      @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if #available(iOS 14.0, *) {
      completionHandler([.banner, .list, .sound])
    } else {
      completionHandler([.alert, .sound])
    }
  }
}
