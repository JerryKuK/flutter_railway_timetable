# TimetableSearch 搬到首頁的 domain

Status: done

用語依 `GLOSSARY.md`。使用者的決定（子任務問題 #344）：把 `TimetableSearch` 搬到首頁的 domain（它是首頁送出的那一筆查詢），路由與外框改成引用首頁。

## 問題陳述

`TimetableSearch`（時刻表分頁要顯示的一次查詢）放在 `lib/core/router/`，裡面裝著轉乘 domain 的 `TransferQuery`，首頁的 BLoC 與 state 又回頭引用它：feature → core → feature。core 不該依賴 feature。

## 解法

**平台範圍**：Flutter App。iOS 與 Android 桌面小工具不改。

把 `TimetableSearch` 搬到 `lib/features/home/domain/entity/`。首頁改成引用自己的 domain，路由表與外框改成引用首頁。行為完全不變。

## 驗收情境

- **`lib/core/router/timetable_search.dart` 不存在**，`lib/features/` 底下找不到 `core/router` 的引用。
- **`lib/core/` 引用 feature 的只剩組裝用的四個檔**：路由表 `app_router.dart`、外框 `app_shell.dart`、依賴注入的 `app_module.dart`，以及 `injection.dart` 的產生檔 `injection.config.dart`。
- **行為不變**：既有測試不改期望值，全部通過。

## 實作決策

- 搬的是 `timetable_search.dart`（連同產生檔），檔名、類別名稱與內容不變，只改引用路徑。
- 首頁的 domain 因此引用轉乘 domain 的 `TransferQuery`，這是首頁 domain 第一次引用別的 feature。feature 引用 feature 在這個專案已有（首頁、轉乘都引用時刻表的 `Station`；首頁與轉乘、首頁與時刻表的 presentation 互相引用），要不要整理是另一題。
- 它的測試跟著搬到 `test/features/home/domain/entity/`。

## 測試決策

行為不變的搬移，不新增測試；既有測試守著。搬完重跑 build_runner，產生檔一起 commit。

驗收條件包含 Flutter 的驗證指令通過（見 `CLAUDE.md`）。

## 範圍之外

- iOS 與 Android 桌面小工具。
- 路由表、外框、依賴注入這四個組裝用的檔要不要搬出 `lib/core/`（子任務問題 #345，等使用者決定）。
- feature 引用 feature（子任務問題 #353，等使用者決定）。

## 補充說明

- 取代 `core-network-no-feature-imports` 實作決策的「`lib/core/router/timetable_search.dart` 不是組裝……怎麼處理等使用者決定」：現在搬到首頁的 domain，`lib/core/` 還引用 feature 的剩四個檔。

## 驗證

- 搬之前與之後 `fvm flutter test` 都是 263 個全過，期望值沒有改；`fvm flutter analyze` 沒有問題。
- 搬完重跑了 `fvm dart run build_runner build --delete-conflicting-outputs`。
- `lib/core/` 引用 feature 的檔：搬之前 5 個，搬之後 4 個；`lib/features/` 對 `core/router` 的引用：2 筆變 0 筆。
