# [iOS] 版本號、UIScene 與 Swift Package Manager 遷移

Status: ready-for-agent

升級 Flutter 3.50.2 之後的收尾，共三份 spec，這是 iOS 那一份。另外兩份是 `flutter-analyze-cleanup` 與 `android-build-warning-cleanup`。這次沒有新增領域用語，也沒有新的 ADR。

## 問題陳述

專案升到 Flutter 3.50.2、Xcode 27.2 之後，iOS 建置成功，但印出 15 則警告，其中三則是之後會真的出事的：

- **啟動流程**：Flutter 警告「UIScene lifecycle support will soon be required」。App 目前在 AppDelegate 的啟動回呼裡註冊套件與 MethodChannel，之後的 iOS 版本強制 UIScene 時，App 會啟動不了。
- **版本號**：桌面小工具 target 的版本號寫死成 `1.0`，主 App 讀 `pubspec.yaml` 得到 `1.0.0`。Xcode 現在只是警告，上架驗證時會被擋下來，而且 `pubspec.yaml` 每升一次版就會再對不上。
- **套件安裝方式**：Flutter 回報所有套件都已支援 Swift Package Manager，但專案的 Podfile 非標準，沒辦法自動遷移，每次建置都多跑一輪 CocoaPods。

其餘的警告：

- AppDelegate 的 MethodChannel 處理函式裡有一個沒用到的 `self`。
- `pod install` 印出 4 則設定警告。
- GRDB 套件內部 3 則編譯警告。
- App 圖示集有 6 張沒被引用的圖。
- `RunnerTests` 的部署目標 16.0 低於 Xcode 27 測試框架要求的 17.0，連結時 2 則警告。
- `RunnerTests` 的 AppIntents 中繼資料提示 1 則。

另外，專案上次套用 Xcode 建議設定是 Xcode 15.1 的版本，Xcode 介面會顯示「Update to recommended settings」。

## 解法

**平台範圍：只有 iOS（主 App 的 Runner target、桌面小工具 target、兩個測試 target）。Flutter 的 Dart 程式與 Android 不在這份 spec 內。**

依序做三件遷移，每件做完都跑一次桌面小工具測試：

1. **版本號**：桌面小工具的版本號改成跟主 App 一樣讀 `pubspec.yaml`，之後升版不用再手動對齊。
2. **UIScene**：App 改用 UIScene 生命週期啟動，套件註冊與 MethodChannel 搬到 Flutter 引擎初始化完成的回呼。
3. **Swift Package Manager**：GRDB 從 CocoaPods 改成 Swift Package，整個專案移除 CocoaPods。

另外清掉三件零碎的：刪除 6 張多餘圖示、`RunnerTests` 的部署目標改成 17.0、套用 Xcode 建議設定。

旅客看不到任何改變：App 照常啟動，桌面小工具照常顯示班次。

做完後 15 則警告預期剩 1 則（`RunnerTests` 的 AppIntents 提示，沒有設定可以關）。

## 使用者故事

### 旅客

1. As a 旅客, I want App 在之後強制 UIScene 的 iOS 版本上仍能啟動, so that 我升級系統後還能查班次。
2. As a 旅客, I want App 啟動後桌面小工具仍拿得到車站清單, so that 我能在桌面小工具選出發站與到達站。
3. As a 旅客, I want App 啟動後桌面小工具仍拿得到後端網址, so that 桌面小工具能顯示接下來的班次，而不是停在「請先開啟 App」。
4. As a 旅客, I want 在 App 更新車站後桌面小工具跟著重新整理, so that 兩邊看到的車站一致。
5. As a 旅客, I want 台鐵與高鐵兩個桌面小工具在遷移後都照常顯示班次, so that 我不用重新加入桌面小工具。
6. As a 旅客, I want App 從背景回到前景時畫面正常, so that 切換 App 不會看到空白畫面。

### 開發者

7. As a 開發者, I want 桌面小工具的版本號自動跟著 `pubspec.yaml`, so that 上架時不會因為版本不一致被擋。
8. As a 開發者, I want 升版時只改 `pubspec.yaml` 一處, so that 不用記得去 Xcode 改桌面小工具的設定。
9. As a 開發者, I want `fvm flutter run` 不再印出 UIScene 警告, so that 我知道遷移已經完成。
10. As a 開發者, I want `fvm flutter build ios` 不再印出 CocoaPods 遷移警告, so that 建置輸出是乾淨的。
11. As a 開發者, I want iOS 建置不再經過 CocoaPods, so that 建置比較快，worktree 也不用先跑 `pod install`。
12. As a 開發者, I want GRDB 維持 6.x, so that 這次只換安裝方式，資料庫讀取的行為不變。
13. As a 開發者, I want 新 worktree 的準備步驟與實際一致, so that agent 不會去跑已經不存在的 `pod install`。
14. As a 開發者, I want AppDelegate 沒有編譯警告, so that 之後新出現的警告不會被舊的淹沒。
15. As a 開發者, I want App 圖示集沒有未引用的圖, so that Xcode 不再回報「unassigned children」。
16. As a 開發者, I want `RunnerTests` 的部署目標符合 Xcode 27 的測試框架, so that 連結時沒有版本警告。
17. As a 開發者, I want 專案套用目前 Xcode 的建議設定, so that Xcode 介面不再顯示升級提示。
18. As a 開發者, I want 要我在 Xcode 動手的步驟寫成逐步說明, so that 我照著做不用猜。
19. As a 開發者, I want 一份模擬器實測清單, so that 我能確認單元測試接不到的啟動流程確實沒壞。
20. As a 開發者, I want spec 記下遷移後還剩哪些警告, so that 我知道哪些是修不掉的。

## 實作決策

### 順序與驗證節奏

- 三件遷移依序做：版本號 → UIScene → Swift Package Manager。三件都會動到 Xcode 專案設定檔或啟動流程，不並行。
- 每件做完都跑一次 iOS 的驗證指令（桌面小工具測試）。
- 這份 spec 要等 `flutter-analyze-cleanup` 合併後才開工，那一份會升 `path_provider` 而改到 `Podfile.lock`。

### 版本號

- 桌面小工具 target 的 `MARKETING_VERSION` 改成 `$(FLUTTER_BUILD_NAME)`，`CURRENT_PROJECT_VERSION` 改成 `$(FLUTTER_BUILD_NUMBER)`，Debug、Release、Profile 三組設定都改。這與 Runner target 現有的寫法相同。
- 由 agent 直接修改 Xcode 專案設定檔裡的這兩個值，屬於純文字值替換。
- 只改桌面小工具 target。專案裡只有一個桌面小工具 target，高鐵桌面小工具與台鐵的編在同一個 target 裡。
- `RunnerTests` 與 `RailwayWidgetTests` 兩個測試 target 不會上架，版本號不動。
- 這兩個變數由 Flutter 產生的 xcconfig 提供。改完要確認桌面小工具 target 讀得到：建置後讀出主 App 與內嵌桌面小工具兩份 Info.plist 的 `CFBundleShortVersionString` 與 `CFBundleVersion`，兩邊必須一致。讀不到時（值變成空字串或原樣輸出變數名），讓桌面小工具 target 的設定引入同一份 Flutter 產生的 xcconfig。
- 改完後 Xcode 的「app extension 版本必須與 parent app 一致」警告要消失。

### UIScene 遷移

依 Flutter 官方遷移指南（<https://flutter.dev/to/uiscene-migration>）的作法：

- Runner 的 Info.plist 加入 `UIApplicationSceneManifest`：不支援多場景，場景 delegate 用 Flutter 提供的 `FlutterSceneDelegate`，storyboard 沿用 `Main`。
- 不新增自訂的 SceneDelegate 類別。App 沒有需要攔截的場景事件。
- AppDelegate 加上 `FlutterImplicitEngineDelegate`，套件註冊與 MethodChannel 的建立從啟動回呼搬到 `didInitializeImplicitFlutterEngine`：
  - 套件註冊改用引擎橋接提供的 plugin registry。
  - MethodChannel 的 binary messenger 改由引擎橋接的 application registrar 取得，不再從 `window.rootViewController` 取。UIScene 之下，啟動回呼執行時 window 還不存在。
- MethodChannel 的名稱與三個方法（`getAppGroupDir`、`reloadWidget`、`setApiBaseUrl`）的行為、參數、錯誤碼都不變。這是 Flutter 與原生共用的資料契約，這次只搬註冊位置。
- 搬移時把處理函式裡沒用到的 `self` 捕捉拿掉，消掉那則編譯警告。
- 啟動回呼只留下呼叫父類別的那一行。

### Swift Package Manager 遷移

- GRDB 改成 Swift Package，來源是官方 repo `https://github.com/groue/GRDB.swift`，版本規則「Up to Next Major」從 6.0.0 起，等同現在的 `~> 6.0`。這次不升 7.x。
- 把 package 加進專案並掛到桌面小工具 target 這一步，由使用者在 Xcode 介面操作（`ready-for-human` ticket，附逐步說明）。這會在專案設定檔新增多段互相以識別碼對應的內容，不手改。
- 其餘由 agent 做：
  - 在 `ios/` 執行 `pod deintegrate`，移除 CocoaPods 對專案的整合。
  - 刪除 `Podfile`、`Podfile.lock`，以及 workspace 對 Pods 專案的引用。
  - 移除 Flutter 的 Debug、Release xcconfig 對 Pods xcconfig 的引入。
  - Flutter 套件改由 Flutter 產生的 Swift Package 整合；目前的 Flutter 套件（`path_provider_foundation` 等）都已支援。
- Podfile 的 `post_install` 有一段自訂邏輯，把 pod 的部署目標拉到 16.0。改成 Swift Package 後由各 package 自己宣告，這段邏輯不需要搬。若 GRDB 6.x 的 package 在 Xcode 27.2 因部署目標而編不過，停下來回報，不自行升 7.x。
- 桌面小工具測試 target 用 `@testable import` 測桌面小工具的程式，遷移後它要仍然連得到 GRDB。連不到時把同一個 package product 也掛到測試 target（同樣由使用者在 Xcode 操作）。
- 遷移後 `pod install` 的 4 則警告消失。GRDB 內部的 3 則編譯警告預期不再顯示（Xcode 不顯示遠端 package 內部的警告），實際結果以遷移後重掃為準。
- `fvm flutter build ios` 不再印出「project still has CocoaPods integration」。

### 零碎警告

- **App 圖示**：刪除圖示集裡沒被 `Contents.json` 引用的 6 張圖（50×50 的 @1x、@2x，57×57 的 @1x、@2x，72×72 的 @1x、@2x）。
- **`RunnerTests` 部署目標**：在 `RunnerTests` target 的三組設定明確設成 17.0，由 agent 直接改專案設定檔。Runner 與專案層級維持 16.0。
- **Xcode 建議設定**：由使用者在 Xcode 的 Issue navigator 按「Update to recommended settings」套用，與加入 GRDB package 併在同一張 `ready-for-human` ticket。套用後 agent 審查產生的 diff：
  - 部署目標、Bundle ID、簽章、App Group 相關的設定不應該被改到；被改到的要還原並回報。
  - 其餘變更接受後跑一次驗證指令。

### 文件

- `CLAUDE.md` 的 implement-spec 一節，新 worktree 準備步驟拿掉「iOS ticket：在 `ios/` 執行 `pod install`」。Swift Package 由 Xcode 在建置時自行解析。
- `README.md` 若提到 `pod install` 或 CocoaPods，一併更新。
- 遷移完成後，agent 記憶裡的三筆待辦（版本號、UIScene、SPM）刪除。

## 測試決策

- 好的測試只驗證外部看得到的行為。這份 spec 改的是啟動流程、建置設定與套件安裝方式，三者都沒有單元測試接得到的地方，所以不新增測試，也不新增 seam。
- 不為了測試把 MethodChannel 的處理邏輯從 AppDelegate 抽成獨立型別。三個方法各只有一兩行，抽出來是為測試而生的結構。
- 既有的桌面小工具測試是回歸把關，每件遷移做完都要通過：
  - `AppGroupDataSourceTests` 用真實的 SQLite 檔經由 GRDB 讀車站清單，是 SPM 遷移後 GRDB 仍然可用的直接證據。
  - `ApiBaseUrlStoreTests` 用獨立的 `UserDefaults` suite，涵蓋 `setApiBaseUrl` 寫入的那一端。
  - `BackendAPIClientTests`、`GetNextTrainsUseCaseTests`、`RailwayWidgetEntryTests` 等涵蓋桌面小工具的其餘行為。
- 自動驗證的驗收條件：
  - iOS 驗證指令通過，依據是 Swift Testing 的 `Test run with N tests … passed`。
  - `fvm flutter build ios --simulator --debug --dart-define-from-file=config/dev.json` 成功，輸出不含 UIScene 與 CocoaPods 兩則警告。
  - 建置產物裡主 App 與桌面小工具的版本號一致。
  - 遷移全部完成後重掃一次 `xcodebuild` 的警告，把剩下的每一則列在這份 spec 的 Comments。
- 另開一張 `ready-for-human` 的模擬器實測 ticket，由使用者確認：
  - App 能啟動並顯示首頁。
  - `fvm flutter run` 的輸出沒有 UIScene 警告。
  - 在 App 查一次班次後，台鐵與高鐵桌面小工具都能選車站並顯示班次（證明 `getAppGroupDir`、`setApiBaseUrl`、`reloadWidget` 三個方法在新的註冊位置仍然運作）。
  - App 切到背景再回來，畫面正常。
  - 作法比照 `own-backend-api` 的 ticket 09。

## 範圍之外

- GRDB 升到 7.x。
- Release、Profile 建置與 Archive 的警告掃描。Archive 需要使用者的簽章憑證；版本號的修正由建置產物與日後的上架驗證把關。
- `RunnerTests` 的「Metadata extraction skipped, no AppIntents.framework dependency found」提示。這是 Xcode 對測試 target 的固定輸出，沒有設定可以關。
- 刪除 `RunnerTests` target。它是 Flutter 範本附的空測試，留著不影響。
- `RailwayWidgetTests` 的部署目標（目前 26.4）。它不是警告來源。
- 支援多視窗（multiple scenes）。
- Flutter 的 Dart 程式與 Android，分別在另外兩份 spec。
- Bundle ID 仍是範本預設的 `com.example.…`，這次不處理。

## 補充說明

- ADR-0002 記錄桌面小工具以 GRDB 讀共用的車站資料庫。這份 spec 只把 GRDB 的安裝方式從 CocoaPods 換成 Swift Package，讀取行為與資料契約不變，ADR 不需要改。
- `own-backend-api` 的共用資料契約一節記錄 MethodChannel 的 `setApiBaseUrl`。這份 spec 只把 MethodChannel 的註冊位置從啟動回呼搬到引擎初始化回呼，契約不變。
- App 圖示由 `flutter_launcher_icons` 產生，目前鎖在 0.13.1。之後重新產生圖示時，那 6 張舊尺寸的圖可能再被產生出來，到時再刪一次，或先升這個工具的版本。
- Xcode 的 scheme 檔不手改；需要改 scheme 或新增 target 時，由使用者在 Xcode 操作。
- 建置時的兩則 `note:`（Runner 的兩個 script phase 每次建置都會執行）不是警告，由 Flutter 的範本決定，不處理。

## Comments

### 2026-12-09 implementer（ios-05）：遷移後的警告重掃

`xcodebuild clean build-for-testing -workspace ios/Runner.xcworkspace -scheme Runner -destination 'platform=iOS Simulator,name=iPhone 17'`（含 Runner、RailwayWidgetExtension、RunnerTests、RailwayWidgetTests 與 GRDB、Flutter 的 package），剩下 1 則 `warning:`，符合預期：

- `appintentsmetadataprocessor … warning: Metadata extraction skipped, no AppIntents.framework dependency found`，來源：`ExtractAppIntentsMetadata (in target 'RunnerTests' from project 'Runner')`。

GRDB 內部的 3 則編譯警告與 `pod install` 的 4 則警告都已消失。04 套用建議設定時，Xcode 把 `RailwayWidgetExtension` 與 `RailwayWidgetTests` 的 `CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER = YES`（6 行）搬到專案層級，Runner 因此繼承到，多出 55 則 Flutter 引擎標頭的 `-Wquoted-include-in-framework-header` 警告。05 刪掉專案層級那三行，review 修正再把 6 行補回兩個 target 原處，Runner 不再繼承、警告仍只有上面 1 則（詳見 05 的 Comments）。
