# 01: [iOS] 桌面小工具版本號跟著 pubspec.yaml，並清零碎警告

Status: done

**What to build:** 開發者升版時只改 `pubspec.yaml` 一處，主 App 與內嵌的桌面小工具版本號自動一致，上架不會因為版本不一致被擋。同一張順手清掉兩件彼此無關的小警告：App 圖示集裡 6 張沒被引用的圖、`RunnerTests` 低於測試框架要求的部署目標。細節見 `../spec.md` 的「版本號」與「零碎警告」。

**Blocked by:** `flutter-analyze-cleanup` 的 02（它升 `path_provider` 會改到 `Podfile.lock`）

- [x] 桌面小工具 target 的 `MARKETING_VERSION` 是 `$(FLUTTER_BUILD_NAME)`、`CURRENT_PROJECT_VERSION` 是 `$(FLUTTER_BUILD_NUMBER)`，Debug、Release、Profile 三組都改
- [x] `RunnerTests` 與 `RailwayWidgetTests` 兩個測試 target 的版本號沒有被改動
- [x] 建置後讀出主 App 與內嵌桌面小工具兩份 Info.plist 的 `CFBundleShortVersionString` 與 `CFBundleVersion`，兩邊一致，值等於 `pubspec.yaml` 的版本；讀出的值貼在 Comments
- [x] 桌面小工具 target 讀不到 Flutter 的版本變數時，讓它的設定引入同一份 Flutter 產生的 xcconfig，並在 Comments 記錄
- [x] `xcodebuild` 不再印出「CFBundleShortVersionString of an app extension … must match that of its containing parent app」
- [x] App 圖示集裡沒被 `Contents.json` 引用的 6 張圖已刪除（50×50、57×57、72×72 的 @1x 與 @2x），`xcodebuild` 不再印出「unassigned children」
- [x] `RunnerTests` target 三組設定的部署目標是 17.0；Runner 與專案層級維持 16.0；連結時不再有「built for newer version 17.0」
- [x] Xcode 專案設定檔只改了上述的值，沒有動到 scheme 檔
- [x] iOS 小工具在 `CLAUDE.md` 的驗證指令通過（依據是 Swift Testing 的 `Test run with N tests … passed`）

## Comments

### 2026-12-09 implementer（ios-01）

- **版本號**：桌面小工具 target（`RailwayWidgetExtension`）三組設定改成 `MARKETING_VERSION = "$(FLUTTER_BUILD_NAME)"`、`CURRENT_PROJECT_VERSION = "$(FLUTTER_BUILD_NUMBER)"`。
- **讀不到 Flutter 變數**：只改值時，建置後桌面小工具 Info.plist 的 `CFBundleShortVersionString`、`CFBundleVersion` 都是空字串。原因是桌面小工具 target 的 base configuration 是 `Pods-RailwayWidgetExtension.*.xcconfig`，沒有引入 `Flutter/Generated.xcconfig`。
  - 處理方式：把**專案層級**（PBXProject "Runner"）的 Debug、Release、Profile 三組設定的 `baseConfigurationReference` 指向既有的 `Generated.xcconfig` 檔案參照（`9740EEB31CF90195004384FC`）。target 層級的 base configuration 仍留給 CocoaPods，所以不用新增檔案或新的識別碼。
  - 影響：四個 target 都會從專案層級繼承 Flutter 變數（`FLUTTER_*`、`EXCLUDED_ARCHS` 等），Runner 原本就有這些變數。驗證指令與建置都正常。
  - 給 SPM 那張 ticket：移除 Pods xcconfig 之後，可以考慮把桌面小工具 target 的 base configuration 直接改成 `Generated.xcconfig`，並撤掉專案層級的設定。
- **建置產物讀出的值**（`fvm flutter build ios --debug --no-codesign`，`pubspec.yaml` 為 `1.0.0+1`）：
  - `Runner.app/Info.plist`：`CFBundleShortVersionString = 1.0.0`、`CFBundleVersion = 1`
  - `Runner.app/PlugIns/RailwayWidgetExtension.appex/Info.plist`：`CFBundleShortVersionString = 1.0.0`、`CFBundleVersion = 1`
- **RunnerTests**：三組設定新增 `IPHONEOS_DEPLOYMENT_TARGET = 17.0`。Runner 與專案層級維持 16.0。`RunnerTests`、`RailwayWidgetTests` 的版本號沒有動。
- **App 圖示**：刪除 50×50、57×57、72×72 的 @1x、@2x，共 6 張（`Contents.json` 都沒有引用）。
- **xcodebuild 重掃**（iOS 驗證指令的輸出）：app extension 版本不一致、unassigned children、built for newer version 17.0 三則警告都已消失。剩下的警告屬於後續 ticket 的範圍：GRDB 3 則、AppDelegate 的 `self` 未使用與 rootViewController 棄用、AppIntents 提示；`pod install` 有 4 則。
- **驗證**：`✔ Test run with 46 tests in 8 suites passed`；`fvm flutter build ios --debug --no-codesign` 成功。沒有改到 scheme 檔。
