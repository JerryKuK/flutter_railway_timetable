# 時刻表與轉乘共用的後端班次回應搬到 core

Status: done

用語依 `GLOSSARY.md`。使用者的決定（Q28 的後續）：把共用的班次轉換、回應格式與錯誤轉換整組搬到 `lib/core/`。

## 問題陳述

轉乘的資料層引用了時刻表的資料層兩個地方：後端班次的回應格式（轉乘的第一段、第二段繼承它），以及把回應轉成 App 的班次、把網路失敗換成 App 例外的那一段。一個 feature 的資料層伸手進另一個 feature 的資料層。

## 解法

**平台範圍**：Flutter App。iOS 與 Android 桌面小工具不改。

把這兩個檔從時刻表的資料層搬到 `lib/core/network/`，時刻表與轉乘都改成引用 core。行為完全不變。

## 驗收情境

- **轉乘的資料層不再引用時刻表的資料層**：`lib/features/transfer/` 底下找不到 `timetable/data` 的引用。
- **行為不變**：既有測試不改期望值，全部通過。

## 實作決策

- 搬的是 `timetable_response_dto.dart`（連同產生檔）與 `timetable_response_mapping.dart`，檔名與內容不變，只改引用路徑。
- 「這天尚未提供」與「查詢失敗」兩個例外、`Train` 留在時刻表的 domain：轉乘的 domain 本來就引用時刻表的 domain（`Station`、`Train`），這次只處理資料層對資料層的引用。
- 搬過去的轉換因此會引用時刻表的 domain；`lib/core/` 引用 feature 在這個專案已有前例（路由、依賴注入、外框）。
- 回應格式的測試跟著搬到 `test/core/network/`。

## 測試決策

行為不變的搬移，不新增測試；既有的 repository 與 DTO 測試守著。搬完重跑 build_runner，產生檔一起 commit。

驗收條件包含 Flutter 的驗證指令通過（見 `CLAUDE.md`）。

## 範圍之外

- iOS 與 Android 桌面小工具。
- 把 `Train`、`Station` 或兩個例外搬出時刻表的 domain。

## 補充說明

- 取代 `flutter-failure-messages` 的「沒有做的」一段：那時只打算搬錯誤轉換，拿不掉引用所以沒搬；這次整組搬。
- `own-backend-api` 測試決策的「回應解析：用後端真實形狀的 JSON。prior art：`test/features/timetable/data/dto/`。」：班次回應的測試搬到 `test/core/network/`，車站回應的測試還在原處。

## 驗證

- 搬之前與之後 `fvm flutter test` 都是 263 個全過，期望值沒有改；`fvm flutter analyze` 沒有問題。
- 搬完重跑了 `fvm dart run build_runner build --delete-conflicting-outputs`，產生檔一起 commit。
- `grep -rn "timetable/data" lib/features/transfer`：搬之前 2 筆，搬之後 0 筆。
