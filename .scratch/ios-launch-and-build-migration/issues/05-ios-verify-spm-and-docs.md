# 05: [iOS] 驗證 SPM 遷移、審建議設定的 diff、更新文件

Status: done

**What to build:** 開發者確認 iOS 已經完全改用 Swift Package Manager：桌面小工具經由 Swift Package 的 GRDB 照常讀車站清單，全部測試通過，建置輸出不再有 CocoaPods 相關警告。使用者在 04 用 Xcode 產生的專案設定變動經過審查後 commit，文件裡不再出現 `pod install`，遷移後還剩哪些警告都有記錄。細節見 `../spec.md` 的「Swift Package Manager 遷移」「零碎警告」「文件」。

**Blocked by:** 04

- [x] 審查 04 留在工作目錄的 Xcode 專案設定檔 diff：GRDB 的 package 引用只掛在桌面小工具 target，版本規則是從 6.0.0 起的 Up to Next Major
- [x] 審查「建議設定」造成的 diff：部署目標、Bundle ID、簽章、App Group 相關的設定沒有被改到；被改到的還原，並在 Comments 記錄還原了什麼
- [x] 審查通過的變動已 commit（含 Xcode 產生的 `Package.resolved`）
- [x] 桌面小工具測試 target 連得到 GRDB；連不到時在 Comments 寫明要使用者在 Xcode 把同一個 package product 掛到測試 target，不手改
- [x] GRDB 6.x 的 package 因部署目標或 Swift 版本編不過時，停下來回報，不自行升 7.x
- [x] `fvm flutter build ios --simulator --debug --dart-define-from-file=config/dev.json` 成功，輸出不含 UIScene 與 CocoaPods 兩則警告
- [x] `CLAUDE.md` 的新 worktree 準備步驟拿掉「iOS ticket：在 `ios/` 執行 `pod install`」，其餘步驟的編號順延
- [x] `README.md` 提到 `pod install` 或 CocoaPods 的地方已更新
- [x] 先 clean 再建置，重掃一次 `xcodebuild` 的 `warning:`，把剩下的每一則（原文與來源）列在 `../spec.md` 的 Comments；預期只剩 `RunnerTests` 的 AppIntents 提示
- [x] agent 記憶裡的三筆 iOS 待辦（版本號、UIScene、SPM）已刪除，`MEMORY.md` 的索引同步更新
- [x] iOS 小工具在 `CLAUDE.md` 的驗證指令通過（依據是 Swift Testing 的 `Test run with N tests … passed`）

## Comments

### 2026-12-09 implementer（ios-05）

依 spec 測試決策沒有新增測試，以既有桌面小工具測試與建置把關。

#### 審 04 的 Xcode diff

- **GRDB package**：`XCRemoteSwiftPackageReference "GRDB"` 指向 `https://github.com/groue/GRDB.swift`，`upToNextMajorVersion`、`minimumVersion = 6.0.0`。product `GRDB` 只掛在 `RailwayWidgetExtension`（`packageProductDependencies` 與 Frameworks 階段），其他 target 都沒有。`Package.resolved` 鎖在 6.29.3。
- **桌面小工具測試 target 連得到 GRDB**：`RailwayWidgetTests` 沒有明確掛 GRDB，但它編入桌面小工具原始碼的 `import GRDB` 解析得到（同一個建置產物目錄裡有 GRDB 模組），`AppGroupDataSourceTests` 經由 GRDB 讀真實 SQLite 通過。所以不必請使用者在 Xcode 另外掛 product。
- **建議設定造成的變動**：
  - **還原了**：Runner target 的 Debug、Release、Profile 三組設定被加上 `IPHONEOS_DEPLOYMENT_TARGET = "$(RECOMMENDED_IPHONEOS_DEPLOYMENT_TARGET)"`，實際把 Runner 的部署目標從 16.0（繼承專案層級）拉到 17.0。屬於部署目標，三行刪掉，`-showBuildSettings` 確認 Runner 回到 16.0。
  - **刪掉了（後經 review 補回）**：專案層級三組設定多出 `CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER = YES`。當時誤判為建議設定新加的，以為它讓 clean 建置在 Runner target 多出 55 則 `Flutter.framework/Headers/*.h: warning: double-quoted include "…" in framework header, expected angle-bracketed instead [-Wquoted-include-in-framework-header]`，所以把三行刪掉。實情是：這個設定原本就寫在 `RailwayWidgetExtension` 與 `RailwayWidgetTests` 兩個 target 的 Debug、Release、Profile 共 6 行，套建議設定時 Xcode 把它從 target 層級搬到專案層級（因此連 Runner 也繼承到）；刪掉專案層級後沒放回 target，等於淨消失。review 修正已把 6 行補回兩個 target 原本的位置、專案層級不加回，與 main 一致；clean 建置確認 Runner 沒有 `-Wquoted-include-in-framework-header` 警告，總數仍只有 1 則。Xcode 是否因此再跳出「Update to recommended settings」，由 06 在 Xcode 介面確認。
  - **接受**：`objectVersion` 54 → 70、同步資料夾（`PBXFileSystemSynchronizedRootGroup`）改成單行寫法與 exception set 的註解改名（識別碼與 membership 內容不變）、本機 package 參照的註解改成完整路徑、`LastUpgradeCheck` 1510 → 2720、專案層級加 `STRING_CATALOG_GENERATE_SYMBOLS = YES`。
  - Bundle ID、簽章（`DEVELOPMENT_TEAM`、`CODE_SIGN_*`）、App Group／entitlements 都沒有被改到。
- **`Runner.xcscheme`**（沒有改，照規定不手改）：`LastUpgradeVersion` 1510 → 2720、`version` 1.3 → 1.7，`LaunchAction` 新增 `<MetalAPIValidationSettings isEnabled = "No">`（從 Xcode 以 Debug 執行時關掉 Metal API Validation；原本就有 `enableGPUValidationMode = "1"`）。只影響從 Xcode 啟動的除錯執行，不影響建置與測試，判斷沒有問題。
- `Package.resolved` 有兩份，內容相同（GRDB 6.29.3）：`Runner.xcworkspace/xcshareddata/swiftpm/`（Xcode 產生）與 `Runner.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/`（`fvm flutter build ios` 產生）。兩份都 commit，免得每次建置後留下未追蹤檔，兩條建置路徑也都鎖同一版。

#### 驗證

- iOS 驗證指令：`✔ Test run with 46 tests in 8 suites passed`（還原兩項設定後重跑一次仍是 46）。
- `RunnerTests`：`xcodebuild clean build-for-testing`（Runner scheme，全部 test target）`** TEST BUILD SUCCEEDED **`，log 裡有 `RunnerTests` target 的編譯步驟。
- `fvm flutter build ios --simulator --debug --dart-define-from-file=config/dev.json` 成功，輸出沒有 UIScene、CocoaPods 警告（整份輸出沒有任何 warning）。
- `fvm flutter build ios --debug --no-codesign` 與 `--release --no-codesign`（各帶 `config/dev.json`、`config/release.json`）都成功；兩次的建置產物 `Runner.app/Info.plist` 與 `Runner.app/PlugIns/RailwayWidgetExtension.appex/Info.plist` 的 `CFBundleShortVersionString`／`CFBundleVersion` 都是 `1.0.0`／`1`，等於 `pubspec.yaml` 的 `1.0.0+1`。輸出只有 Flutter 對 `--no-codesign` 的固定提示「Building for device with codesigning disabled…」。
- 剩餘 `xcodebuild` 警告清單寫在 `../spec.md` 的 Comments。

#### 文件與設定

- `CLAUDE.md`：刪掉準備步驟第 4 項（`pod install`）；它是最後一項，前三項編號不變。
- `README.md`：沒有提到 `pod install` 或 CocoaPods，不用改。
- `ios/.gitignore`：刪掉 CocoaPods 專用的 `**/Pods/`、`**/.symlinks/`（Podfile 建立的套件 symlink，SPM 建置後不再產生）、`Flutter/Flutter.podspec`。
- agent 記憶：刪掉版本號、UIScene、SPM 三筆待辦檔，`MEMORY.md` 索引同步刪掉三行。
- `macos/Podfile` 仍在，macOS 不在這份 spec 範圍內，沒有動。
