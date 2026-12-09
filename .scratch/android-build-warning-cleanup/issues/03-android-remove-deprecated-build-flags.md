# 03: [Android] 移除過時的建置開關

Status: done

**What to build:** 開發者的建置設定不再依賴 AGP 10 會移除的三個開關，連帶的 7 則建置警告跟著消失。三個開關逐一試著拿掉：拿得掉的拿掉；Flutter 3.50.2 還需要的留著，並記下是哪個、被什麼擋住。驗收看的是「每一個都有結果」，不是「三個都拿掉」。細節見 `../spec.md` 的「三個過時開關」。

**Blocked by:** 02

- [x] `android.enableJetifier=true`：先確認依賴裡沒有還在用舊 support library 的套件，再刪除並跑建置與測試
- [x] `android.newDsl=false` 與 `android.builtInKotlin=false` 一起拿掉，並移除設定檔裡宣告的 `org.jetbrains.kotlin.android` 外掛；Compose 外掛與 KSP 保留
- [x] 查清楚目前是誰替 app 模組套用舊的 Kotlin Android 外掛，寫進 `../spec.md` 的 Comments
- [x] 拿掉後建置失敗、且原因是 Flutter 3.50.2 的 Gradle 外掛還需要舊模式時：把該開關加回去並保留遷移器的註解，在 `../spec.md` 的 Comments 記錄哪個開關、錯誤訊息、在等 Flutter 的什麼（不適用：沒有開關因舊模式需求而建置失敗；遷移器會補回開關的情況見 Comments）
- [x] 三個開關各有結果：已拿掉，或留著且有記錄
- [x] 重跑 debug 建置（帶 `--warning-mode all`），在 `../spec.md` 的 Comments 記錄原本 7 則建置設定警告各自是否消失
- [x] `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功
- [x] Android 小工具在 `CLAUDE.md` 的驗證指令通過（輸出含 `BUILD SUCCESSFUL`，且 `build/app/test-results/testDebugUnitTest/` 產生了 `TEST-*.xml`）

## Comments

### 實作紀錄（implementer）

各開關的結果（細節與警告逐則對照寫在 `../spec.md` 的 Comments）：

- `android.enableJetifier=true`：**已拿掉**。`:app` 與 `:path_provider_android` 的 `dependencies` 都沒有 `com.android.support` 或 `android.arch` 套件，刪除後建置與測試通過。
- `android.newDsl=false`、`android.builtInKotlin=false`：**舊模式已關閉，但 key 改成明寫 `=true`，沒有整行刪除**。整行刪除後 Gradle 建置正常，可是 Flutter 3.50.2 的 `DisableNewDslMigration`、`DisableBuiltInKotlinMigration` 會在 key 不存在時，每次 `flutter build` 都自動補回 `=false`（實測會印出「Upgrading gradle.properties」並寫回檔案）。明寫成 `=true`（等同 AGP 9 預設值）時遷移器會跳過，AGP 也不會警告。檔案裡加了註解說明原因。
- settings 裡的 `org.jetbrains.kotlin.android` 外掛宣告：**保留**（偏離 ticket）。它是 `apply false`，只把 KGP 2.4.20 放上建置 classpath，沒有套用到任何模組。刪掉以後 settings classpath 解析失敗：`Could not resolve org.jetbrains:annotations:{strictly 13.0}`（約束來源是 Gradle 的「Pinned to the embedded Kotlin」，跟 AGP 9.3.1 傳遞依賴的 annotations 23.0.0 衝突）。這是 classpath 的問題，與 Flutter 的舊模式無關。新模式下沒有模組套用它，所以「`org.jetbrains.kotlin.android` 外掛已不需要」的警告已經消失。
- 舊 Kotlin 外掛是誰套用的：Flutter 的 Gradle 外掛。`FlutterPluginUtils.detectApplyingKotlinGradlePlugin`（`FlutterPlugin.kt:49` 呼叫）在 `isBuiltInKotlinEnabled` 為 false（`android.builtInKotlin=false`）時，會替每個沒有自己套用 KGP 的 Android 子專案執行 `pluginManager.apply("kotlin-android")`。
- 額外：`app/build.gradle.kts:10` 的 `'fun Project.android(configure: Action<BaseAppModuleExtension>): Unit' is deprecated` 是 Kotlin DSL script 的編譯警告，只有在 script 重新編譯時才印出（有快取時看不到）。修改前強制重編可重現；改完後強制重編就**不再出現**。

驗證：
- `./gradlew :app:testDebugUnitTest`：BUILD SUCCESSFUL，14 個 `TEST-*.xml`，79 個測試、0 失敗、0 錯誤。
- `fvm flutter build apk --debug --dart-define-from-file=config/dev.json`：成功，而且沒有改動 `gradle.properties`。
