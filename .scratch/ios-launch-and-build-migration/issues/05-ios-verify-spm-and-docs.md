# 05: [iOS] 驗證 SPM 遷移、審建議設定的 diff、更新文件

Status: ready-for-agent

**What to build:** 開發者確認 iOS 已經完全改用 Swift Package Manager：桌面小工具經由 Swift Package 的 GRDB 照常讀車站清單，全部測試通過，建置輸出不再有 CocoaPods 相關警告。使用者在 04 用 Xcode 產生的專案設定變動經過審查後 commit，文件裡不再出現 `pod install`，遷移後還剩哪些警告都有記錄。細節見 `../spec.md` 的「Swift Package Manager 遷移」「零碎警告」「文件」。

**Blocked by:** 04

- [ ] 審查 04 留在工作目錄的 Xcode 專案設定檔 diff：GRDB 的 package 引用只掛在桌面小工具 target，版本規則是從 6.0.0 起的 Up to Next Major
- [ ] 審查「建議設定」造成的 diff：部署目標、Bundle ID、簽章、App Group 相關的設定沒有被改到；被改到的還原，並在 Comments 記錄還原了什麼
- [ ] 審查通過的變動已 commit（含 Xcode 產生的 `Package.resolved`）
- [ ] 桌面小工具測試 target 連得到 GRDB；連不到時在 Comments 寫明要使用者在 Xcode 把同一個 package product 掛到測試 target，不手改
- [ ] GRDB 6.x 的 package 因部署目標或 Swift 版本編不過時，停下來回報，不自行升 7.x
- [ ] `fvm flutter build ios --simulator --debug --dart-define-from-file=config/dev.json` 成功，輸出不含 UIScene 與 CocoaPods 兩則警告
- [ ] `CLAUDE.md` 的新 worktree 準備步驟拿掉「iOS ticket：在 `ios/` 執行 `pod install`」，其餘步驟的編號順延
- [ ] `README.md` 提到 `pod install` 或 CocoaPods 的地方已更新
- [ ] 先 clean 再建置，重掃一次 `xcodebuild` 的 `warning:`，把剩下的每一則（原文與來源）列在 `../spec.md` 的 Comments；預期只剩 `RunnerTests` 的 AppIntents 提示
- [ ] agent 記憶裡的三筆 iOS 待辦（版本號、UIScene、SPM）已刪除，`MEMORY.md` 的索引同步更新
- [ ] iOS 小工具在 `CLAUDE.md` 的驗證指令通過（依據是 Swift Testing 的 `Test run with N tests … passed`）

## Comments
