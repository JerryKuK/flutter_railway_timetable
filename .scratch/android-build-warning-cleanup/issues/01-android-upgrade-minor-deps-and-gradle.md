# 01: [Android] 升級小版本依賴與 Gradle

Status: ready-for-agent

**What to build:** 開發者的 Android 建置用上目前的依賴：Glance、coroutines、mockk、org.json 升到 lint 回報的最新版，Gradle 試著從 9.5.0 升到 9.9.3。桌面小工具照常選車站、顯示班次，既有測試全數通過。Gradle 與 Flutter 3.50.2 不相容時退回 9.5.0 並記錄。細節見 `../spec.md` 的「依賴升版」。

**Blocked by:** None（可以立刻開始）

- [ ] Glance appwidget 升到 1.2.0
- [ ] kotlinx-coroutines 的 android 與 test 兩個套件升到 1.11.0
- [ ] mockk 升到 1.14.13
- [ ] 測試用的 org.json 升到 20260814
- [ ] Gradle wrapper 升到 9.9.3；建置失敗且原因是與 Flutter 3.50.2 的 Gradle 外掛或 AGP 9.3.1 不相容時退回 9.5.0，把錯誤訊息記在 `../spec.md` 的 Comments
- [ ] 每升一組就跑一次驗證指令，不一次全升
- [ ] Glance 有 API 改名或行為變更時，以桌面小工具畫面不變為準修正
- [ ] 沒有修改任何既有測試的斷言
- [ ] Retrofit、OkHttp 與 MockWebServer 的版本沒有動（留給 02）
- [ ] `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功
- [ ] Android 小工具在 `CLAUDE.md` 的驗證指令通過（輸出含 `BUILD SUCCESSFUL`，且 `build/app/test-results/testDebugUnitTest/` 產生了 `TEST-*.xml`）

## Comments
