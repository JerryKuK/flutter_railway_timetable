# 組裝用的檔搬到 lib/app

Status: done

用語依 `GLOSSARY.md`。使用者的要求：`lib/core/` 不能引用 feature。決定（子任務問題 #345）：搬到新的 `lib/app/`（組裝層，可以引用 core 與所有 feature）；`getIt` 那一行留在 `lib/core/di/` 給各頁面用。

## 問題陳述

`lib/core/` 還有四個檔引用 feature：路由表、外框、依賴注入的模組與產生檔。它們的工作是把各 feature 組裝起來，一定要認得 feature，但放在 core 就讓 core 依賴 feature。

## 解法

**平台範圍**：Flutter App。iOS 與 Android 桌面小工具不改。

新增 `lib/app/` 這一層放組裝：它可以引用 core 與所有 feature，core 與 feature 都不引用它（`lib/` 裡只有 `lib/main.dart` 引用）。行為完全不變。

## 驗收情境

- **`lib/core/` 底下沒有任何檔引用 feature**，產生檔也算。
- **`lib/core/` 與 `lib/features/` 底下沒有任何檔引用 `lib/app/`**。
- **行為不變**：既有測試不改期望值，全部通過。

## 實作決策

- 路由表 `app_router.dart` 搬到 `lib/app/router/`，外框 `app_shell.dart` 搬到 `lib/app/widgets/`，依賴注入的模組 `app_module.dart` 搬到 `lib/app/di/`；內容不變，只改引用路徑；外框裡三行 core 的引用因為路徑變了，移到 feature 的引用之前。
- `lib/core/di/injection.dart` 原本有兩樣東西：`getIt` 與啟動時註冊所有依賴的 `configureDependencies`。`getIt` 留在原檔（時刻表頁、轉乘結果頁與外框都從這裡拿）；`configureDependencies` 搬到新檔 `lib/app/di/configure_dependencies.dart`，產生檔跟著變成 `configure_dependencies.config.dart`。
- `lib/main.dart` 改成從 `lib/app/` 引用路由表與 `configureDependencies`。
- 路由表的測試跟著搬到 `test/app/router/`。
- `README.md` 專案結構圖裡因這次搬移而不對的幾行（`core/router/`、`core/widgets/`）一起更新；圖裡原本就沒列的資料夾不補。

## 測試決策

行為不變的搬移，不新增測試；既有測試守著（路由表的測試會經過外框與 `getIt`）。搬完重跑 build_runner，產生檔一起 commit。

驗收條件包含 Flutter 的驗證指令通過（見 `CLAUDE.md`）。

## 範圍之外

- iOS 與 Android 桌面小工具。
- feature 引用 feature（子任務問題 #353，使用者決定不處理）。
- `lib/main.dart` 裡的 `App` 與啟動流程。

## 補充說明

- 取代 `timetable-search-in-home-domain` 驗收情境的「`lib/core/` 引用 feature 的只剩組裝用的四個檔」與 `core-network-no-feature-imports` 實作決策的「`lib/core/` 還有五個檔引用 feature，不在這次範圍」：現在 `lib/core/` 不引用 feature。
- 同樣被取代的還有 `timetable-search-in-home-domain` 範圍之外的「路由表、外框、依賴注入這四個組裝用的檔要不要搬出 `lib/core/`（子任務問題 #345，等使用者決定）。」「feature 引用 feature（子任務問題 #353，等使用者決定）。」與補充說明的「`lib/core/` 還引用 feature 的剩四個檔」，以及 `core-network-no-feature-imports` 範圍之外的「`lib/core/` 其他資料夾對 feature 的引用（見實作決策）。」：四個檔已搬到 `lib/app/`；feature 引用 feature 使用者決定不處理。

## 驗證

- 搬之前與之後 `fvm flutter test` 都是 263 個全過，期望值沒有改；`fvm flutter analyze` 沒有問題。
- 搬完重跑了 `fvm dart run build_runner build --delete-conflicting-outputs`；新的產生檔註冊的依賴與舊的一樣是 13 筆。
- `lib/core/` 引用 feature 的檔：搬之前 4 個，搬之後 0 個；`lib/core/` 與 `lib/features/` 引用 `lib/app/`：0 筆。
