# 01: [Android] 升級小版本依賴與 Gradle

Status: done

**What to build:** 開發者的 Android 建置用上目前的依賴：Glance、coroutines、mockk、org.json 升到 lint 回報的最新版，Gradle 試著從 9.5.0 升到 9.9.3。桌面小工具照常選車站、顯示班次，既有測試全數通過。Gradle 與 Flutter 3.50.2 不相容時退回 9.5.0 並記錄。細節見 `../spec.md` 的「依賴升版」。

**Blocked by:** None（可以立刻開始）

- [x] Glance appwidget 升到 1.2.0
- [x] kotlinx-coroutines 的 android 與 test 兩個套件升到 1.11.0
- [x] mockk 升到 1.14.13
- [x] 測試用的 org.json 升到 20260814
- [x] Gradle wrapper 升到 9.9.3；建置失敗且原因是與 Flutter 3.50.2 的 Gradle 外掛或 AGP 9.3.1 不相容時退回 9.5.0，把錯誤訊息記在 `../spec.md` 的 Comments
- [x] 每升一組就跑一次驗證指令，不一次全升
- [x] Glance 有 API 改名或行為變更時，以桌面小工具畫面不變為準修正
- [x] 沒有修改任何既有測試的斷言
- [x] Retrofit、OkHttp 與 MockWebServer 的版本沒有動（留給 02）
- [x] `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功
- [x] Android 小工具在 `CLAUDE.md` 的驗證指令通過（輸出含 `BUILD SUCCESSFUL`，且 `build/app/test-results/testDebugUnitTest/` 產生了 `TEST-*.xml`）

## Comments

- 2026-12-09 implementer：五組依賴依序升版（Glance 1.2.0 → coroutines 1.11.0 → mockk 1.14.13 → org.json 20260814 → Gradle 9.9.3），每組各跑一次驗證指令，79 個測試全數通過。Gradle 9.9.3 與 Flutter 3.50.2 的 Gradle 外掛、AGP 9.3.1 相容，不需退回 9.5.0。Glance 1.2.0 沒有帶出 API 改名或編譯警告，程式未改。`fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功。Gradle 只改了 `gradle-wrapper.properties` 的 `distributionUrl`，`gradlew` 與 `gradle-wrapper.jar` 未重新產生（兩者不在版控內）。
