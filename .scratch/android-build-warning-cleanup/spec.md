# [Android] 清掉升級後的建置與 lint 警告

Status: done

升級 Flutter 3.50.2 之後的收尾，共三份 spec，這是 Android 那一份。另外兩份是 `flutter-analyze-cleanup` 與 `ios-launch-and-build-migration`。這次沒有新增領域用語，也沒有新的 ADR。

## 問題陳述

專案升到 Gradle 9.5.0、AGP 9.3.1、Kotlin 2.4.20 之後，Android 建置成功，桌面小工具的 Kotlin 程式也沒有編譯警告，但建置設定與 lint 各有一批警告。

**建置設定，7 則，都源自三個過時的開關：**

- `android.enableJetifier=true`、`android.builtInKotlin=false`、`android.newDsl=false` 各被 AGP 警告一次，AGP 10 會移除這三個開關。
- 因為後兩個開關把舊模式留著，舊的 Kotlin Android 外掛寫法繼續被套用，再帶出 4 則：過時的 `applicationVariants`、`testVariants`、`unitTestVariants` API，以及「`org.jetbrains.kotlin.android` 外掛已不需要」。
- 後兩個開關是上次升級時 Flutter 遷移器自動加上的，所以拿掉之後能不能建置，要實際試才知道。

**lint，28 則：**

- 我們的程式與資源 18 則：
  - 桌面小工具偏好設定的寫入可以改用 KTX 的 `edit` 擴充函式，8 則。
  - 兩個桌面小工具設定檔的 `targetCellWidth`、`targetCellHeight` 只在 API 31 以上生效，4 則。
  - 桌面小工具初始畫面有 2 段寫死的文字。
  - 疑似沒用到的資源 2 則（App 圖示、App 名稱字串）。
  - 多餘的 `drawable-v21` 資料夾 1 則（最低支援版本已是 24）。
  - 桌面小工具初始畫面的背景重複繪製 1 則。
- 「有新版可用」10 則：Gradle、Glance、Retrofit 與它的 Gson converter、OkHttp 與 MockWebServer、coroutines 與它的測試套件、mockk、org.json。

## 解法

**平台範圍：只有 Android（桌面小工具的 Kotlin 程式、資源與 Gradle 建置設定）。Flutter 的 Dart 程式與 iOS 不在這份 spec 內。**

- 三個過時開關逐一試著拿掉。拿得掉的拿掉，連帶的警告跟著消失；Flutter 3.50 還需要的就留著，並記錄是哪個、被什麼擋住。
- lint 的 18 則程式與資源警告全部修掉。
- 10 個有新版的依賴全部升到 lint 回報的最新版，包含 Retrofit 3 與 OkHttp 5 兩個大版本。

旅客看不到任何改變：台鐵與高鐵桌面小工具照常選車站、顯示接下來的班次。

## 使用者故事

### 旅客

1. As a 旅客, I want 桌面小工具升級後照常顯示接下來的班次, so that 我不用重新加入桌面小工具。
2. As a 旅客, I want 我在桌面小工具選好的出發站與到達站在升級後還在, so that 我不用重新設定路線。
3. As a 旅客, I want 桌面小工具重新整理時照常向後端取班次, so that 我看到的是最新的時刻。
4. As a 旅客, I want 後端回報查不到或連不上時桌面小工具顯示跟原來一樣的訊息, so that 我看得懂發生什麼事。
5. As a 旅客, I want 桌面小工具剛加到桌面時的初始畫面跟原來一樣, so that 我知道它正在載入。
6. As a 旅客, I want 桌面小工具在桌面上佔的格數跟原來一樣, so that 我的桌面排版不會跑掉。

### 開發者

7. As a 開發者, I want 建置設定不再使用 AGP 10 會移除的開關, so that 之後升 AGP 時不會突然建置失敗。
8. As a 開發者, I want 拿不掉的開關有記錄原因, so that 我知道它在等 Flutter 的哪個支援。
9. As a 開發者, I want 桌面小工具的網路程式用目前的 Retrofit 與 OkHttp, so that 安全性修正與之後的升版都跟得上。
10. As a 開發者, I want coroutines、Glance、mockk、org.json 升到最新, so that 依賴不會越落越遠。
11. As a 開發者, I want Gradle 升到最新的 9.x, so that 建置工具本身的修正也拿得到。
12. As a 開發者, I want Gradle 與 Flutter 3.50 不相容時留在原版並記錄, so that 專案仍然建置得起來。
13. As a 開發者, I want 偏好設定的寫入用 KTX 的寫法, so that 程式比較短，也不會漏掉 `apply()`。
14. As a 開發者, I want 桌面小工具初始畫面的文字放在字串資源, so that 文字集中在一處。
15. As a 開發者, I want 沒用到的資源被清掉、有用到的被標註保留, so that lint 不再誤報。
16. As a 開發者, I want 既有的桌面小工具測試在升版前後都通過, so that 我有把握行為沒變。
17. As a 開發者, I want spec 記下清理後 lint 與建置各剩幾則警告, so that 我知道哪些是修不掉的。

## 實作決策

### 順序

三組改動互相獨立，但都要跑完整建置，依序做比較好定位問題：

1. 依賴與 Gradle 升版（風險最高，先做）。
2. 三個過時開關。
3. lint 的程式與資源警告。

### 依賴升版

全部升到 lint 回報的最新版：

| 依賴 | 現在 | 目標 |
| --- | --- | --- |
| Retrofit、Gson converter | 2.9.0 | 3.0.0 |
| OkHttp、MockWebServer | 4.12.0 | 5.5.1 |
| kotlinx-coroutines（android、test） | 1.7.3 | 1.11.0 |
| Glance appwidget | 1.0.0 | 1.2.0 |
| mockk | 1.13.8 | 1.14.13 |
| org.json（測試用） | 20231013 | 20260814 |
| Gradle wrapper | 9.5.0 | 9.9.3 |

- Retrofit 3 與 OkHttp 5 是大版本。動手前先查兩者的官方遷移說明，對照桌面小工具的後端 API 用戶端與它的測試，需要改的 API 一次改完。
- OkHttp 5 的 MockWebServer 換了套件座標與 API，測試跟著遷移。遷移只改測試怎麼架設假伺服器，不改測試在驗證的行為。
- 後端 API 用戶端對外的介面（方法、回傳型別、錯誤對應）不變，repository 以上的各層不應該因為升版而改動。
- Glance 1.0 → 1.2 若有 API 改名或行為變更，以桌面小工具畫面不變為準。
- Gradle 9.9.3 若與 Flutter 3.50.2 的 Gradle 外掛或 AGP 9.3.1 不相容而建置失敗，退回 9.5.0，並在 Comments 記錄錯誤訊息。其餘依賴不設退路：編不過就修到過。
- 升版時每升一組就跑一次驗證指令，不一次全升。

### 三個過時開關

- 逐一處理，每拿掉一個就跑建置與測試：
  1. `android.enableJetifier=true`：直接刪除。先確認依賴裡沒有還在用舊 support library 的套件。
  2. `android.newDsl=false` 與 `android.builtInKotlin=false`：兩者連動，一起拿掉。拿掉後 AGP 改用內建的 Kotlin 支援，設定檔裡宣告的 `org.jetbrains.kotlin.android` 外掛也要一併移除；Compose 外掛與 KSP 保留。
- 目前是誰替 app 模組套用舊的 Kotlin 外掛沒有查證（app 模組自己的 plugins 區塊沒有套用它），推測是 Flutter 的 Gradle 外掛在舊模式下套用的。拿掉開關時一併查清楚，寫進 Comments。
- 拿掉後建置失敗、且原因是 Flutter 3.50.2 的 Gradle 外掛還需要舊模式時，把該開關加回去，保留遷移器的註解，並在 Comments 記錄：哪個開關、錯誤訊息、在等 Flutter 的什麼。
- 驗收不以「三個都拿掉」為準，而是「每一個都有結果」：拿掉了，或留著且有記錄。

### lint 的程式與資源警告

- **偏好設定寫入（8 則）**：桌面小工具偏好設定的類別改用 KTX 的 `SharedPreferences.edit { }`。每一處原本是 `apply()` 還是 `commit()` 要維持不變。需要 `androidx.core:core-ktx` 而專案還沒有時，加入這個依賴。
- **`targetCellWidth`、`targetCellHeight`（4 則）**：屬性保留，API 31 以上靠它決定預設格數，舊版系統會忽略它並沿用既有的 `minWidth`、`minHeight`。在兩個桌面小工具設定檔加上 `tools:targetApi="31"` 表明這是刻意的。
- **寫死的文字（2 則）**：「鐵路時刻表」與「載入中…」移到字串資源，畫面顯示的文字不變。
- **疑似沒用到的資源（2 則）**：先查 AndroidManifest 與 Flutter 的設定有沒有引用 App 圖示與 App 名稱字串。
  - 有引用（lint 誤判）：用 `tools:keep` 或 lint 設定標註保留，不刪。
  - 確定沒引用：刪除。App 圖示由 `flutter_launcher_icons` 產生，刪除前確認不是它的輸出目標。
- **`drawable-v21`（1 則）**：把裡面的資源併進 `drawable`，刪除空資料夾。`drawable` 已有同名檔時，比對內容後保留 v21 的版本（最低支援 24，一律會選到它）。
- **背景重複繪製（1 則）**：桌面小工具初始畫面是 RemoteViews，推斷出的主題不適用。先確認拿掉根元素的背景會不會讓初始畫面變透明；會的話保留背景，用 `tools:ignore="Overdraw"` 標註並寫明原因。

### 清理後的重掃

- 全部做完後重跑一次 debug 建置（帶 `--warning-mode all`）與 `lintDebug`，把剩下的每一則警告列在 Comments，註明來源是我們的設定、Flutter SDK，還是第三方套件。
- 預期一定會剩下的：Flutter SDK 自己的 6 則（Flutter 的 Gradle 外掛原始碼 5 則 Kotlin 警告，加上 `Task.project` 的 Gradle 棄用警告）。

## 測試決策

- 好的測試只驗證外部看得到的行為。這份 spec 不改行為，所以不新增 seam，既有測試是回歸把關。
- 既有測試涵蓋這次會動到的每一塊：
  - `BackendApiClientTest` 用 MockWebServer 對後端 API 用戶端發真實的 HTTP 請求，是 Retrofit 3 與 OkHttp 5 升版後行為不變的直接證據。升版後它驗證的請求路徑、回應解析、錯誤對應都不能變。
  - `WidgetPrefsHSRPrefixTest`、`WidgetPrefsTrBackwardCompatTest`、`ApiBaseUrlPrefsTest` 用 `InMemorySharedPreferences` 涵蓋偏好設定的讀寫，是 KTX 改寫的把關。
  - `GetNextTrainsUseCaseTest`、`RefreshWidgetActionTest`、`HSRRefreshWidgetActionTest` 等用到 coroutines 測試套件與 mockk，是這兩者升版的把關。
- `InMemorySharedPreferences` 是測試用的假實作。KTX 的 `edit { }` 最後仍是呼叫 `edit()` 再 `apply()` 或 `commit()`，它應該不用改；若 KTX 用到它沒實作的方法，補上該方法，不改測試的斷言。
- MockWebServer 的遷移若需要調整測試的架設方式，只動架設，不動斷言。斷言需要改時停下來回報，那表示行為變了。
- 驗收條件：
  - Android 驗證指令通過：輸出含 `BUILD SUCCESSFUL`，且 `build/app/test-results/testDebugUnitTest/` 產生了 `TEST-*.xml`。
  - `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 成功，確認 Flutter 的建置流程在新設定下仍然走得通。
  - `:app:lintDebug` 的結果裡，上面 18 則程式與資源警告、10 則「有新版可用」都不再出現（退回 9.5.0 的 Gradle 那一則除外）。
- 桌面小工具的畫面（初始畫面、格數）沒有自動測試接得到。資源改動由 agent 以「產生的資源內容與原本等價」自行確認，不另開實機驗收 ticket。

## 範圍之外

- 把 lint 加進 Android 的驗證指令。「有新版可用」這類規則會讓驗證不定期自己失敗，與程式對錯無關。
- Release 建置（含 R8 程式碼壓縮）的警告掃描。
- Flutter SDK 自己的 6 則建置警告，等 Flutter 出新版。
- `path_provider_android` 的 3 則警告，由 `flutter-analyze-cleanup` 以升級 Dart 套件處理。
- AGP、Kotlin、KSP、Room 的升版。lint 沒有回報它們有新版。
- 最低支援版本（目前 24）的調整。
- Flutter 的 Dart 程式與 iOS，分別在另外兩份 spec。

## 補充說明

- Kotlin 外掛的警告原文寫的是「Remove both `android.builtInKotlin=true` and `android.newDsl=false`」，與設定檔實際的 `builtInKotlin=false` 不一致。這是外掛訊息的筆誤，要處理的開關以設定檔實際內容為準。
- 不把 lint 加進驗證指令的代價：往後的 lint 警告要偶爾手動跑 `lintDebug` 才看得到。
- `own-backend-api` 記錄桌面小工具向後端取班次的行為與錯誤對應。這份 spec 只升網路函式庫的版本，那些行為不變。
- 這份 spec 沒有取代任何既有 spec 記錄的行為。

## Comments

### ticket 03：三個過時開關（implementer）

**誰替 app 套用舊的 Kotlin Android 外掛**：Flutter 3.50.2 的 Gradle 外掛。`FlutterPluginUtils.detectApplyingKotlinGradlePlugin` 在 `android.builtInKotlin=false` 時，會替每個沒有自己套用 KGP 的 Android 子專案（含 `:app`、`:path_provider_android`）執行 `pluginManager.apply("kotlin-android")`。

**各開關結果**

- `android.enableJetifier=true`：已刪除。依賴樹裡沒有舊 support library。
- `android.newDsl`、`android.builtInKotlin`：已改為新模式。因為 Flutter 3.50.2 的 `DisableNewDslMigration`、`DisableBuiltInKotlinMigration` 會在 key 不存在時，每次 `flutter build` 都補回 `=false`，所以兩個 key 明寫為 `=true`（等同 AGP 9 預設、不會觸發 AGP 警告），並加註解說明。等 Flutter 移除這兩個遷移器後，就可以整行刪掉。
- settings 的 `id("org.jetbrains.kotlin.android") version "2.4.20" apply false`：保留。刪掉後 settings classpath 解析失敗（`org.jetbrains:annotations:{strictly 13.0}`，Pinned to the embedded Kotlin），原因是 classpath，不是 Flutter 的舊模式。它沒有套用到任何模組，不會產生警告。

**原本 7 則建置設定警告**（以 `./gradlew :app:assembleDebug --warning-mode all` 對照）

| 警告 | 結果 |
| --- | --- |
| `android.enableJetifier=true` is deprecated | 消失 |
| `android.builtInKotlin=false` is deprecated | 消失 |
| `android.newDsl=false` is deprecated | 消失 |
| `applicationVariants` obsolete | 消失 |
| `testVariants` obsolete | 消失 |
| `unitTestVariants` obsolete | 消失 |
| `org.jetbrains.kotlin.android` plugin usage（`:app`） | 消失 |

連帶消失的還有：`:path_provider_android` 的 `libraryVariants` obsolete 與它的 `org.jetbrains.kotlin.android` plugin usage 兩則，以及 `app/build.gradle.kts:10` 的 `Project.android(...)` 棄用（Kotlin DSL script 編譯警告，script 有快取時不會印出）。

仍然存在（改動前就有，與這三個開關無關）：`Configuration.setVisible(boolean)` 棄用（AGP 9.3.1 內部的 `BasePlugin`、`SourceSetManager` 等呼叫）、`Using a Project object as a dependency notation`（Flutter 的 `PluginHandler.kt:116`）、`Task.project at execution time`（Flutter 的 `BaseFlutterTaskHelper.kt:158`）。

### ticket 04：清理後的重掃（implementer）

指令：`./gradlew :app:clean` 後跑 `./gradlew :app:assembleDebug --warning-mode all --rerun-tasks`（`--rerun-tasks` 讓 Flutter 的 Gradle 外掛重新編譯，才看得到它的 Kotlin 警告）與 `./gradlew :app:lintDebug`。

**lintDebug**：`No issues found.`，0 則。

**debug 建置剩下 13 則，沒有一則來自我們的程式**：

| # | 警告 | 來源 |
| --- | --- | --- |
| 1–4 | `ANNOTATION_WILL_BE_APPLIED_ALSO_TO_PROPERTY_OR_FIELD`，`Deeplink.kt:13/15/17/19` | Flutter SDK（Gradle 外掛原始碼） |
| 5–8 | `DEPRECATION` `val properties` is deprecated，`FlutterPlugin.kt:57/228/236`、`VersionFetcher.kt:60` | Flutter SDK（Gradle 外掛原始碼） |
| 9 | `SENSELESS_COMPARISON`，`FlutterPluginUtils.kt:777` | Flutter SDK（Gradle 外掛原始碼） |
| 10 | `Invocation of Task.project at execution time`（依 ticket 03 查證，`BaseFlutterTaskHelper.kt:158`） | Flutter SDK |
| 11 | `Using a Project object as a dependency notation`（依 ticket 03 查證，`PluginHandler.kt:116`） | Flutter SDK |
| 12 | `Configuration.setVisible(boolean)` deprecated | 第三方：AGP 9.3.1 內部。堆疊最上層顯示 `build.gradle.kts:16`，那是我們的 `evaluationDependsOn(":app")` 觸發 `:app` 的設定階段，實際呼叫者是 AGP |
| 13 | `path_provider_android` 2.2.19 的 AndroidManifest 仍寫 `package=` | 第三方套件（這條分支沒有 Flutter 端的升版，照實記錄） |

**與 spec 預期的差異**：
- spec 預期 Flutter SDK 6 則（Kotlin 5 則 + `Task.project`）。這次 Flutter 外掛的 Kotlin 警告數到 9 則，加上 `Task.project` 與 `Project` 當依賴寫法，共 11 則都屬「預期一定會剩下的」Flutter SDK 警告。Kotlin 的則數差異推測是先前的掃描沒有強制重新編譯外掛、只看到部分輸出。
- `Configuration.setVisible`（AGP）不在 spec 原本的清單中，ticket 03 已記錄它在改動前就存在，同樣歸為修不掉、要等上游。
- `path_provider_android` 這次只看到 1 則（manifest 的 `package=`），不是 spec 寫的 3 則；等 `flutter-analyze-cleanup` 升版後應該消失。

### 兩條線合回 main 後的重掃（主代理，2026-12-09）

`flutter-analyze-cleanup` 與本分支都 merge 進 `main` 後，在 `android/` 跑 `./gradlew :app:assembleDebug --warning-mode all --rerun-tasks`，BUILD SUCCESSFUL，共 12 則警告，全部不是我們的程式：

| 來源 | 則數 | 內容 |
| --- | --- | --- |
| Flutter SDK 的 Gradle 外掛（Kotlin 編譯） | 9 | `Deeplink.kt` 4 則、`FlutterPlugin.kt` 3 則、`FlutterPluginUtils.kt` 1 則、`VersionFetcher.kt` 1 則 |
| Flutter SDK（Gradle 棄用） | 2 | `Task.project`、Project 當依賴寫法 |
| AGP 內部 | 1 | `Configuration.setVisible` |

- Flutter 端升版帶進來的 `jni`、`jni_flutter` 5 則（`libraryVariants`、舊 Kotlin 外掛、manifest `package`）在合併後都沒有出現：ticket 03 改用新 DSL 與內建 Kotlin 後，Flutter 不再對外掛套用舊 Kotlin 外掛。
- 本分支單獨重掃時剩的 `path_provider_android` 2.2.19 manifest `package` 1 則，因 Flutter 端已升到 2.3.1（沒有 `android/` 原生專案）而消失。
- 合併後驗證：`fvm flutter analyze` No issues found!、`fvm flutter test` 119 通過、Android 單元測試 79 通過。
