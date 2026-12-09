# 03: [iOS] 移除 CocoaPods

Status: ready-for-agent

**What to build:** iOS 專案不再經過 CocoaPods：Flutter 套件改由 Flutter 產生的 Swift Package 整合，Podfile 與相關設定全部拿掉。這張做完時桌面小工具暫時找不到 GRDB，iOS 建置不過是預期的；要等使用者在 04 用 Xcode 加入 GRDB 的 Swift Package 才恢復，測試在 05 才驗。03、04、05 是一組。細節見 `../spec.md` 的「Swift Package Manager 遷移」。

**Blocked by:** 02

- [ ] 在 `ios/` 執行過 `pod deintegrate`，Xcode 專案設定檔裡沒有殘留的 Pods 建置階段、框架引用與 xcconfig 基底設定
- [ ] `Podfile` 與 `Podfile.lock` 已刪除，workspace 不再引用 Pods 專案
- [ ] Flutter 的 Debug、Release xcconfig 不再引入 Pods 的 xcconfig
- [ ] Flutter 套件由 Flutter 產生的 Swift Package 整合：`fvm flutter build ios --simulator --debug --dart-define-from-file=config/dev.json` 的輸出不再有「project still has CocoaPods integration」
- [ ] Podfile 的 `post_install` 自訂邏輯（把 pod 的部署目標拉到 16.0）沒有搬到別處
- [ ] 沒有手動在 Xcode 專案設定檔加入 GRDB 的 package 引用（留給 04）
- [ ] 沒有動到 scheme 檔
- [ ] 建置失敗的原因只剩「桌面小工具找不到 GRDB 模組」；把實際的錯誤訊息貼在 Comments，有其他錯誤就停下來回報
- [ ] 這張不驗 iOS 的驗證指令（由 05 驗）

## Comments
