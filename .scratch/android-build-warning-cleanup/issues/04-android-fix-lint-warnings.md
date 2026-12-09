# 04: [Android] 修 lint 的 18 則警告並重掃

Status: done

**What to build:** 開發者跑 lint 時，我們自己的程式與資源不再有警告。桌面小工具的偏好設定寫入改用 KTX 寫法，初始畫面的文字搬到字串資源，沒用到的資源清掉，有用到的標註保留。旅客看到的桌面小工具（初始畫面、佔的格數、顯示的文字）與原來一樣。最後重掃一次，把清理後還剩的警告全部列出來。細節見 `../spec.md` 的「lint 的程式與資源警告」與「清理後的重掃」。

**Blocked by:** 03

- [x] 桌面小工具偏好設定的 8 處寫入改用 KTX 的 `SharedPreferences.edit { }`；每一處原本是 `apply()` 還是 `commit()` 維持不變
- [x] 需要 `androidx.core:core-ktx` 而專案還沒有時，加入這個依賴
- [x] 測試用的假偏好設定不用改；KTX 用到它沒實作的方法時補上該方法，不改測試的斷言
- [x] 兩個桌面小工具設定檔的 `targetCellWidth`、`targetCellHeight` 保留，並加上 `tools:targetApi="31"`
- [x] 初始畫面的「鐵路時刻表」與「載入中…」移到字串資源，顯示的文字不變
- [x] 疑似沒用到的 App 圖示與 App 名稱字串：先查 AndroidManifest 與 Flutter 的設定有沒有引用；有引用就標註保留，確定沒引用才刪；查到的結果寫在 Comments
- [x] `drawable-v21` 的資源併進 `drawable` 並刪除空資料夾；有同名檔時保留 v21 的版本
- [x] 初始畫面的背景重複繪製：確認拿掉根元素背景會不會讓畫面變透明；會的話保留背景，用 `tools:ignore="Overdraw"` 標註並寫明原因
- [x] 沒有把 lint 加進 `CLAUDE.md` 的 Android 驗證指令
- [x] `:app:lintDebug` 的結果裡，原本 18 則程式與資源警告、10 則「有新版可用」都不再出現（01 退回 9.5.0 時的 Gradle 那一則除外）
- [x] 重跑 debug 建置（帶 `--warning-mode all`）與 `lintDebug`，把剩下的每一則警告列在 `../spec.md` 的 Comments，註明來源是我們的設定、Flutter SDK，還是第三方套件
- [x] `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功
- [x] Android 小工具在 `CLAUDE.md` 的驗證指令通過（輸出含 `BUILD SUCCESSFUL`，且 `build/app/test-results/testDebugUnitTest/` 產生了 `TEST-*.xml`）
- [x] 全部完成後把 `../spec.md` 的狀態改為 `done`

## Comments

### implementer

**開工前的 lint 清單**：compileSdk 固定 37 之後重掃，程式與資源警告仍是 spec 列的 18 則（8 則 `UseKtx` 等 KTX 寫入、4 則 `UnusedAttribute`、2 則 `HardcodedText`、2 則 `UnusedResources`、1 則 `ObsoleteSdkInt`、1 則 `Overdraw`），沒有多也沒有少；「有新版可用」在 ticket 01、02 之後已是 0 則。

**偏好設定寫入**：8 處原本全部是 `apply()`，沒有 `commit()`。改寫前先補 `WidgetPrefsWriteModeTest`（9 個測試，`saveLastError` 的有值與 null 兩條路徑分開），比照同目錄既有測試以 mockk 的 `SharedPreferences.Editor` 驗證每個寫入方法恰好呼叫一次 `apply()`、沒有呼叫 `commit()`，兩個批次寫入另外驗證只開一次 `edit()`。原有測試只有 `ApiBaseUrlPrefsTest` 驗證 `apply()`，其他只驗 key。`InMemorySharedPreferences` 沒有改。

**core-ktx**：沒有另外加依賴。`androidx.core:core-ktx` 已經由 Glance 的遞移依賴解析成 1.13.1，`androidx.core.content.edit` 可以直接用；若明寫 1.13.1，lint 會多出一則「有新版可用」，所以不明寫。

**疑似沒用到的資源**（查證結果）：
- `mipmap/ic_launcher`：AndroidManifest 的 `android:icon` 是 `@mipmap/launcher_icon`；`pubspec.yaml` 的 `flutter_launcher_icons` 設定 `android: "launcher_icon"`，輸出目標也是 `launcher_icon`。`ic_launcher` 是 Flutter 專案範本留下的預設圖示，全 repo 沒有其他引用，五個密度的 `ic_launcher.png` 已刪除。
- `string/app_name`：AndroidManifest 的 `android:label` 寫死 `"鐵路時刻表"`，Kotlin、Gradle、Flutter 設定都沒有引用，已刪除。初始畫面的「鐵路時刻表」另外新增 `widget_initial_title`。

**`drawable-v21`**：兩份 `launch_background.xml` 只差在背景色（`drawable` 是 `@android:color/white`，`v21` 是 `?android:colorBackground`），依 spec 保留 v21 版本併進 `drawable`，刪除資料夾。最低支援 24，原本實際用到的就是 v21 版本，啟動畫面不變。

**Overdraw**：初始畫面是 RemoteViews，由桌面程式繪製、不套用 App 主題，拿掉根元素的白色背景會變透明，所以保留背景並加 `tools:ignore="Overdraw"` 與註解。

**結果**：`lintDebug` 為 `No issues found.`（18 則全部消失，「有新版可用」0 則）。Android 驗證指令 `BUILD SUCCESSFUL`，15 個 `TEST-*.xml`、88 個測試（原 79 + 新增 9）全部通過；`fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 成功。重掃清單寫在 spec 的 Comments。

**驗證時遇到的建置快取問題**：刪除 `drawable-v21` 後，增量建置的 `processDebugResources` 報 `drawable/launch_background not found`，`./gradlew :app:clean` 之後正常。是 AGP 資源合併的增量狀態沒跟上資料夾刪除，不是程式問題；主工作目錄合併後若遇到同樣錯誤，先 clean。

- 2026-12-09 review 修正：刪除 `WidgetPrefsWriteModeTest.kt`（9 個測試）。它 mock 了 `SharedPreferences`，違反「Mock 只放在系統邊界」，spec 也寫不新增 seam；`edit { }` 預設 `commit = false` 就是 `apply()`，不需要測試守著。測試數回到 79。
- 2026-12-09 review 修正：`WidgetPrefs.kt` 用到 `androidx.core.content.edit`，但 `build.gradle.kts` 沒宣告 core-ktx。`dependencyInsight --configuration debugCompileClasspath --dependency androidx.core:core-ktx` 顯示原本解析到 1.2.0，來源是 Flutter embedding（`io.flutter:flutter_embedding_debug` → `androidx.fragment:fragment:1.7.1`，以及 `lifecycle-viewmodel-savedstate:2.7.0`）的間接依賴。改為明確宣告 `androidx.core:core-ktx:1.19.1`：Google Maven 上最新穩定版，AAR metadata 要求 `minCompileSdk=37`、`minAndroidGradlePluginVersion=9.1.0`，與本專案 compileSdk 37、AGP 9.3.1 相容。`lintDebug` 仍為 `No issues found.`（沒有「有新版可用」）。
