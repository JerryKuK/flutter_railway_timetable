# 01: [iOS] 桌面小工具版本號跟著 pubspec.yaml，並清零碎警告

Status: ready-for-agent

**What to build:** 開發者升版時只改 `pubspec.yaml` 一處，主 App 與內嵌的桌面小工具版本號自動一致，上架不會因為版本不一致被擋。同一張順手清掉兩件彼此無關的小警告：App 圖示集裡 6 張沒被引用的圖、`RunnerTests` 低於測試框架要求的部署目標。細節見 `../spec.md` 的「版本號」與「零碎警告」。

**Blocked by:** `flutter-analyze-cleanup` 的 02（它升 `path_provider` 會改到 `Podfile.lock`）

- [ ] 桌面小工具 target 的 `MARKETING_VERSION` 是 `$(FLUTTER_BUILD_NAME)`、`CURRENT_PROJECT_VERSION` 是 `$(FLUTTER_BUILD_NUMBER)`，Debug、Release、Profile 三組都改
- [ ] `RunnerTests` 與 `RailwayWidgetTests` 兩個測試 target 的版本號沒有被改動
- [ ] 建置後讀出主 App 與內嵌桌面小工具兩份 Info.plist 的 `CFBundleShortVersionString` 與 `CFBundleVersion`，兩邊一致，值等於 `pubspec.yaml` 的版本；讀出的值貼在 Comments
- [ ] 桌面小工具 target 讀不到 Flutter 的版本變數時，讓它的設定引入同一份 Flutter 產生的 xcconfig，並在 Comments 記錄
- [ ] `xcodebuild` 不再印出「CFBundleShortVersionString of an app extension … must match that of its containing parent app」
- [ ] App 圖示集裡沒被 `Contents.json` 引用的 6 張圖已刪除（50×50、57×57、72×72 的 @1x 與 @2x），`xcodebuild` 不再印出「unassigned children」
- [ ] `RunnerTests` target 三組設定的部署目標是 17.0；Runner 與專案層級維持 16.0；連結時不再有「built for newer version 17.0」
- [ ] Xcode 專案設定檔只改了上述的值，沒有動到 scheme 檔
- [ ] iOS 小工具在 `CLAUDE.md` 的驗證指令通過（依據是 Swift Testing 的 `Test run with N tests … passed`）

## Comments
