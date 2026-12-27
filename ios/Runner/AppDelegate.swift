import Flutter
import UIKit
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var appGroupChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // UIScene 生命週期下，啟動回呼執行時 window 還不存在，
  // 套件註冊與 MethodChannel 都要等 Flutter 引擎初始化完成後在這裡建立。
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    appGroupChannel = FlutterMethodChannel(
      name: "com.jerry.railwaytimetable/app_group",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    appGroupChannel?.setMethodCallHandler { call, result in
      switch call.method {
      case "getAppGroupDir":
        result(AppDelegate.appGroupContainerURL?.path)
      case "reloadWidget":
        if #available(iOS 14.0, *) {
          // App 更新了共用車站資料庫裡的順序：台鐵與轉乘的選站畫面要重讀。高鐵的清單固定，刻意不重畫。
          WidgetCenter.shared.reloadTimelines(ofKind: "RailwayWidget")
          WidgetCenter.shared.reloadTimelines(ofKind: "TransferWidget")
        }
        result(nil)
      case "setApiBaseUrl":
        guard let url = call.arguments as? String else {
          result(FlutterError(code: "INVALID_ARGUMENT", message: "setApiBaseUrl 需要一個字串", details: nil))
          return
        }
        ApiBaseUrlStore().save(url)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  static var appGroupContainerURL: URL? {
    FileManager.default.containerURL(
      forSecurityApplicationGroupIdentifier: AppGroup.id
    )
  }
}
