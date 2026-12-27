# lib/core/network 不引用 feature

Status: done

用語依 `GLOSSARY.md`。使用者的要求：`lib/core/network/` 引用 feature 違反乾淨架構，要修正。

## 問題陳述

上一步把時刻表與轉乘共用的後端班次回應搬到 `lib/core/network/`，但其中的轉換要用到班次（`Train`）與兩個例外（這天尚未提供、查詢失敗），這三個還留在時刻表的 domain，於是 core 回頭引用了 feature。依賴方向應該是 feature 引用 core，不能反過來。

## 解法

**平台範圍**：Flutter App。iOS 與 Android 桌面小工具不改。

把這三個也搬進 core，放在 `lib/core/domain/`；時刻表與轉乘都改成引用 core。行為完全不變。

## 驗收情境

- **`lib/core/network/` 不引用 feature**：底下找不到 `features/` 的引用；`lib/core/domain/` 也一樣。
- **轉乘的資料層仍然不引用時刻表的資料層**。
- **行為不變**：既有測試不改期望值，全部通過。

## 實作決策

- `Train`（連同產生檔）搬到 `lib/core/domain/entity/`，兩個例外搬到 `lib/core/domain/exception/`；檔名、類別名稱與內容不變，只改引用路徑。
- core 裡面的方向是 network（資料層）引用 domain，與各 feature 的分層一致。
- `lib/core/` 還有五個檔引用 feature，不在這次範圍：路由表、依賴注入（含產生檔）、外框是把各 feature 組裝起來；`lib/core/router/timetable_search.dart` 不是組裝，它引用轉乘 domain 的 `TransferQuery`，和這次是同一類問題，怎麼處理等使用者決定。

## 測試決策

行為不變的搬移，不新增測試；既有測試守著。搬完重跑 build_runner，產生檔一起 commit。

驗收條件包含 Flutter 的驗證指令通過（見 `CLAUDE.md`）。

## 範圍之外

- iOS 與 Android 桌面小工具。
- `Station`、`TrainPage` 與車站清單：共用的轉換沒有用到它們。
- `lib/core/` 其他資料夾對 feature 的引用（見實作決策）。

## 補充說明

- 取代 `shared-timetable-response-in-core` 的「兩個例外、`Train` 留在時刻表的 domain」與「搬過去的轉換因此會引用時刻表的 domain；`lib/core/` 引用 feature 在這個專案已有前例」：現在三個都搬進 core，`lib/core/network/` 不再引用 feature。
- 同一份的範圍之外「把 `Train`、`Station` 或兩個例外搬出時刻表的 domain。」與「轉乘的 domain 本來就引用時刻表的 domain（`Station`、`Train`）」：`Train` 與兩個例外已搬出，留在時刻表 domain 的只剩 `Station`。
- `paged-query` 的「模組放在時刻表的 presentation 層（轉乘本來就引用時刻表的例外與轉換）。」：例外與轉換現在都在 core，模組本身的位置沒有變。

## 驗證

- 搬之前與之後 `fvm flutter test` 都是 263 個全過，期望值沒有改；`fvm flutter analyze` 沒有問題。
- 搬完重跑了 `fvm dart run build_runner build --delete-conflicting-outputs`。
- `lib/core/network/` 與 `lib/core/domain/` 對 `features/` 的引用：搬之前 3 筆，搬之後 0 筆。
