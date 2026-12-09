# [Flutter] 清掉升級後的靜態分析提示

Status: ready-for-human

升級 Flutter 3.50.2 之後的收尾，共三份 spec，這是 Flutter 那一份。另外兩份是 `ios-launch-and-build-migration` 與 `android-build-warning-cleanup`。這次沒有新增領域用語，也沒有新的 ADR。

## 問題陳述

專案升到 Flutter 3.50.2 之後，`fvm flutter analyze` 回報 18 則 info 級提示：

- 17 則是 `package:flutter/material.dart` 已被標為過時，要改用獨立套件 `material_ui`。Flutter 之後移除舊路徑時，App 會直接編不過。
- 1 則是桌面小工具車站資料庫的建構子參數可以改寫成 super parameter。

因為這些提示一直存在，驗證指令只好帶著 `--no-fatal-infos`。結果是之後新冒出來的提示也不會讓驗證失敗，開發者看不到。

另外，Android 建置時 `path_provider_android` 2.2.19 會印出 3 則警告（過時的 variant API、過時的 Kotlin 外掛寫法、manifest 的 `package` 屬性），它是 Dart 套件帶進來的，只能從 Flutter 這一側升版處理。

## 解法

**平台範圍：只有 Flutter App。iOS 與 Android 的原生程式不在這份 spec 內。**

- App 的 Material 元件改由 `material_ui` 套件提供，畫面與行為不變。
- 18 則提示全數清掉，`fvm flutter analyze` 不帶任何旗標也回傳 0。
- 驗證指令拿掉 `--no-fatal-infos`，之後任何新提示都會讓驗證失敗。
- `path_provider` 一家升到目前可解析的最新版，升完重掃 Android 建置，記錄那 3 則警告是否消失。

旅客看不到任何改變。

## 使用者故事

1. As a 開發者, I want App 改用 `material_ui` 套件, so that Flutter 移除內建的 Material 函式庫時 App 仍然編得過。
2. As a 開發者, I want `fvm flutter analyze` 不帶旗標就回傳 0, so that 我一眼就知道專案沒有任何分析提示。
3. As a 開發者, I want 驗證指令在出現新提示時失敗, so that 過時的 API 一出現我就會處理，而不是累積到下次升級。
4. As a 開發者, I want `CLAUDE.md` 的 Flutter 驗證指令與實際一致, so that agent 與我跑的是同一道驗證。
5. As a 開發者, I want 桌面小工具車站資料庫的建構子用 super parameter, so that 寫法符合目前的 lint 規則。
6. As a 開發者, I want `path_provider` 一家升到最新, so that Android 建置時它帶來的警告有機會消失。
7. As a 開發者, I want spec 記下升版後還剩哪些第三方警告, so that 我知道哪些是在等上游修。
8. As a 旅客, I want 首頁、時刻表、我的車票、個人檔案四個畫面升級後長得跟原來一樣, so that 我不用重新適應。
9. As a 旅客, I want 選站、選日期時間、切換鐵路系統的操作升級後照常運作, so that 我查班次不受影響。

## 實作決策

### 改用 material_ui

- 用官方的自動遷移：`fvm dart fix --apply --code=migrate_design_widgets`。它會把 `package:flutter/material.dart` 的 import 改成 `package:material_ui/material_ui.dart`，並把 `material_ui` 加進 `pubspec.yaml`。
- 自動工具沒有把套件加進 `pubspec.yaml` 時（官方文件記載的已知問題），先執行 `fvm flutter pub add material_ui`，再跑一次 `dart fix`。
- App 沒有用到 Cupertino 元件的 import，不加 `cupertino_ui`。`dart fix` 若自己加了，保留它加的結果，不手動移除。
- 測試檔裡的 `material.dart` import 也一併遷移，以 `dart fix` 的結果為準。
- 遷移後若有 API 名稱對不上而編不過，逐一對照 `material_ui` 的文件修正，不用 `// ignore` 蓋掉。

### super parameter

- 桌面小工具車站資料庫的建構子，把轉交給父類別的 `executor` 參數改成 super parameter。
- 這個類別有 drift 標註。改完若 `build_runner` 的產生檔有變動，重新產生並一起 commit。

### 升級 path_provider

- 只升 `path_provider` 與它的平台實作套件（`path_provider_android`、`path_provider_foundation` 等），其他可升級的套件不動。
- `path_provider` 是間接依賴，由 `drift_flutter` 帶進來，用 `fvm flutter pub upgrade` 指名這幾個套件，不在 `pubspec.yaml` 新增直接依賴。
- 升完會改到 `pubspec.lock` 與 iOS 的 `Podfile.lock`，兩者一起 commit。
- 升完重跑 Android 的 debug 建置（帶 `--warning-mode all`），把 `path_provider_android` 那 3 則警告各自是否消失，寫進這份 spec 的 Comments。

### 收緊驗證指令

- `CLAUDE.md`「平台與驗證」的 Flutter 指令改成 `fvm flutter analyze && fvm flutter test`，並刪掉說明「既存的 info 級 lint 會讓 analyze 回傳非 0」的那一條。
- `README.md` 若有同一道指令，一併更新。

### 實作順序

這份 spec 要在 iOS 那份開工前合併：升 `path_provider` 會改到 `Podfile.lock`，與 iOS 那份的 SPM 遷移同時進行會衝突。

## 測試決策

- 這份 spec 不改任何行為，所以不新增測試，也不新增 seam。好的驗證是「既有測試在遷移前後都通過」。
- Flutter 端最高的 seam 是 BLoC（event 進、state 出），既有的 `home_bloc_test`、`timetable_bloc_test`、`my_tickets_bloc_test`、`profile_bloc_test` 已涵蓋四個畫面的邏輯。
- `widget_test` 會實際建出 App 的元件樹，是 `material_ui` 遷移有沒有把畫面弄壞的把關。
- 桌面小工具車站資料庫的改動由 `widget_station_repository_impl_test` 把關，它用的是真實的 in-memory 資料庫。
- 驗收條件：
  - `fvm flutter analyze` 不帶旗標，輸出 `No issues found!`。
  - `fvm flutter test` 全數通過。
  - `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功，確認升版後 Android 仍編得過。

## 範圍之外

- iOS 與 Android 的原生程式與建置設定，分別在另外兩份 spec。
- `path_provider` 以外的 Dart 套件升版（`go_router` 18、`get_it` 9、`flutter_lints` 6 等）。
- Flutter SDK 本身的升版。
- 把 lint 規則調得更嚴，或新增自訂規則。
- 畫面樣式的任何調整。

## 補充說明

- `path_provider_android` 的 3 則警告是「試著用升版消除」：升到最新仍在的，就是在等上游修，記錄後不再追。
- 收緊驗證指令的代價：往後升 Flutter 時，新的過時提示會直接讓 commit 前的驗證失敗，要當下處理或明確地在分析設定裡豁免。
- 這份 spec 沒有取代任何既有 spec 記錄的行為。

## Comments

### path_provider 升版後的 Android 警告重掃（ticket 02）

`path_provider_android` 2.2.19 → 2.3.1，`cd android && ./gradlew assembleDebug --warning-mode all --rerun-tasks`，BUILD SUCCESSFUL。2.3.1 改用 JNI，套件裡已經沒有 `android/` 原生專案，所以建置輸出完全沒有 `path_provider` 的字樣。不過它新帶進來的 `jni` 1.2.1 與 `jni_flutter` 1.1.0 是 Android 外掛，印出同類型的警告：

1. 過時的 `libraryVariants` API：`path_provider_android` 那則消失了，改由 `:jni` 印出一則。
2. 過時的 Kotlin Android 外掛寫法（`org.jetbrains.kotlin.android`）：`path_provider_android` 那則消失了，改由 `:jni` 與 `:jni_flutter` 各印一則（`:app` 那則屬於 `android-build-warning-cleanup` 的範圍）。
3. manifest 的 `package` 屬性：`path_provider_android` 那則消失了，改由 `jni`、`jni_flutter` 的 `AndroidManifest.xml` 各印一則。

結論：這三類警告是上游 `jni`／`jni_flutter` 的問題，要等上游修，記錄到此不再追。
