# 03: [iOS] 移除 CocoaPods

Status: done

**What to build:** iOS 專案不再經過 CocoaPods：Flutter 套件改由 Flutter 產生的 Swift Package 整合，Podfile 與相關設定全部拿掉。這張做完時桌面小工具暫時找不到 GRDB，iOS 建置不過是預期的；要等使用者在 04 用 Xcode 加入 GRDB 的 Swift Package 才恢復，測試在 05 才驗。03、04、05 是一組。細節見 `../spec.md` 的「Swift Package Manager 遷移」。

**Blocked by:** 02

- [x] 在 `ios/` 執行過 `pod deintegrate`，Xcode 專案設定檔裡沒有殘留的 Pods 建置階段、框架引用與 xcconfig 基底設定
- [x] `Podfile` 與 `Podfile.lock` 已刪除，workspace 不再引用 Pods 專案
- [x] Flutter 的 Debug、Release xcconfig 不再引入 Pods 的 xcconfig
- [x] Flutter 套件由 Flutter 產生的 Swift Package 整合：`fvm flutter build ios --simulator --debug --dart-define-from-file=config/dev.json` 的輸出不再有「project still has CocoaPods integration」
- [x] Podfile 的 `post_install` 自訂邏輯（把 pod 的部署目標拉到 16.0）沒有搬到別處
- [x] 沒有手動在 Xcode 專案設定檔加入 GRDB 的 package 引用（留給 04）
- [x] 沒有動到 scheme 檔
- [x] 建置失敗的原因只剩「桌面小工具找不到 GRDB 模組」；把實際的錯誤訊息貼在 Comments，有其他錯誤就停下來回報
- [x] 這張不驗 iOS 的驗證指令（由 05 驗）

## Comments

### 2026-12-09 implementer（ios-03）

- **基準**：遷移前先 `pod install`，`fvm flutter build ios --simulator --debug --dart-define-from-file=config/dev.json` 成功，輸出含「project still has CocoaPods integration」與移除 Pods include 的提示。
- **pod deintegrate**：移除 3 個 `[CP] Check Pods Manifest.lock` 建置階段、3 個 `Pods_*.framework` 的檔案參照與 Frameworks 階段項目、9 個 `Pods-*.xcconfig` 檔案參照，以及 `RunnerTests` 三組設定的 Pods base configuration。deintegrate 留下一個空的 `Pods` group，一併手動刪掉。
- **刪除的檔案與設定**：`ios/Podfile`、`ios/Podfile.lock`；`Runner.xcworkspace` 對 `Pods/Pods.xcodeproj` 的引用；`Flutter/Debug.xcconfig`、`Flutter/Release.xcconfig` 的 `#include? "Pods/..."` 行（只留 `#include "Generated.xcconfig"`）。`ios/.gitignore` 裡的 `**/Pods/` 等忽略規則沒有動。
- **Swift Package Manager**：Flutter 3.44 起預設開啟（Flutter 官方 pubspec 文件），全域 `flutter config` 與 `pubspec.yaml` 都沒設定 `enable-swift-package-manager`，所以不必改任何設定。專案原本就已有 `FlutterGeneratedPluginSwiftPackage` 的本機 package 參照並掛在 Runner。遷移後建置輸出不再出現「CocoaPods integration」，xcodebuild 的 `Resolved source packages` 只有 `FlutterFramework` 與 `FlutterGeneratedPluginSwiftPackage`。
- **桌面小工具的 base configuration**：取代 ticket 01 的做法。專案層級（PBXProject "Runner"）三組設定的 `baseConfigurationReference` 拿掉，改把 `RailwayWidgetExtension` 的 Debug、Release、Profile 三組設定掛 `Flutter/Generated.xcconfig`（沿用既有檔案參照 `9740EEB31CF90195004384FC`，沒有新增識別碼）。`xcodebuild -showBuildSettings` 確認三組設定的 `MARKETING_VERSION = 1.0.0`、`CURRENT_PROJECT_VERSION = 1`，與 `pubspec.yaml` 的 `1.0.0+1` 一致。建置產物的 Info.plist 留給 05 驗。
- **其他 target 的 base configuration**：Runner 維持 `Debug.xcconfig`／`Release.xcconfig`；`RunnerTests` 與 `RailwayWidgetTests` 現在都沒有 base configuration（`RailwayWidgetTests` 在 01 之前本來就沒有）。
- **post_install**：把 pod 部署目標拉到 16.0 的邏輯隨 Podfile 一起刪掉，沒有搬到別處。
- **建置失敗（預期）**：`flutter clean`、`pub get` 後重建，唯一的錯誤：

  ```
  Swift Compiler Error (Xcode): Unable to resolve module dependency: 'GRDB'
  /Users/jerry/Documents/My%20Code/railway-wt/ios-03/ios/RailwayWidget/Data/Database/WidgetStationDatabase.swift:0:7
  ```

  直接跑 xcodebuild（Runner scheme、iOS Simulator）時，`error:` 只有 `WidgetStationDatabase.swift:1:8: error: Unable to resolve module dependency: 'GRDB' (in target 'RailwayWidgetExtension' from project 'Runner')`（另外附 `PickerStationRepositoryImpl.swift` 也 import 了 GRDB 的 note），沒有其他錯誤。
- **沒有動到**：scheme 檔、GRDB 的 package 參照、`CLAUDE.md` 與 `README.md` 的 `pod install` 說明（屬於 05）。

#### 給 04（使用者在 Xcode 操作）的前提狀態

- 開 `ios/Runner.xcworkspace`（workspace 裡只剩 `Runner.xcodeproj`）。專案已有一個本機 package `FlutterGeneratedPluginSwiftPackage`，由 Flutter 管理，不要移除。
- `RailwayWidgetExtension` 的 Frameworks 階段目前只有 `WidgetKit.framework`、`SwiftUI.framework`；GRDB 的 product 要加到這裡。`RailwayWidgetTests` 的 Frameworks 階段是空的。
- 開 Xcode 前若 `ios/Flutter/ephemeral/Packages/` 不存在，先在 repo 根目錄跑一次 `fvm flutter pub get` 或 `fvm flutter build ios --simulator --debug --dart-define-from-file=config/dev.json`，否則 Xcode 會找不到 `FlutterGeneratedPluginSwiftPackage`。
- 主工作目錄若還留著舊的 `ios/Pods/` 資料夾（被 gitignore，不會隨合併消失），可以直接刪掉。
