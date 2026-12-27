# 鐵路系統變成時刻表查詢的參數

Status: done

用語依 `GLOSSARY.md`。沒有新的 ADR。

## 問題陳述

App 的台鐵與高鐵時刻表 repository 是同一份 54 行寫了兩次，只差三行（端點、班次怎麼轉、類別名稱）。「查的是哪個鐵路系統」不是查詢的一部分，而是由頁面在 `build` 裡挑哪一個 repository 物件決定；首頁的 BLoC 也因此同時握著兩個。高鐵那個 repository 介面是空的，只為了讓 get_it 分得出兩個物件。時刻表的 use case 只是把五個參數原樣交給 repository。

## 解法

鐵路系統變成 repository 兩個方法的參數。台鐵與高鐵的差異（端點、班次的車種與票價怎麼取）收在 repository 實作裡的兩個小 adapter。平台範圍：Flutter App。

旅客看到的行為完全不變。

## 使用者故事

1. 身為維護者，我想要快取與錯誤轉換只寫一次，以便改一處就兩個鐵路系統都生效。
2. 身為維護者，我想要查詢自己帶著鐵路系統，以便頁面不必知道有幾個 repository。

## 驗收情境

- **台鐵查詢**：當以台鐵查時刻表，則向台鐵端點查詢，班次的車種用後端給的名稱、票價用成人價；不碰高鐵端點。
- **高鐵查詢**：當以高鐵查時刻表，則向高鐵端點查詢，班次的車種一律是「高鐵」、票價用自由座；不碰台鐵端點。
- **錯誤轉換**：當後端回 404，則丟出「這天尚未提供」的領域例外；回 429 則丟出帶頻率超限訊息的例外；兩個鐵路系統相同。
- **車站清單各自快取**：當分別取台鐵與高鐵的車站清單，則各向後端取一次，之後各自用記憶體裡的那份，不會拿到對方的清單。
- **時刻表 BLoC**：當載入事件帶著某個鐵路系統，則查第一頁、下一頁、重試都用同一個鐵路系統向 repository 查詢。
- **首頁 BLoC**：當載入車站，則向同一個 repository 分別取台鐵與高鐵的清單。
- **還沒查過就進時刻表頁**：當頁面沒有鐵路系統，則照舊當成台鐵。

## 實作決策

- `TimetableRepository` 的 `getDailyTimetable` 多一個必填的 `railwayType`，`getStations` 改成收 `railwayType`。
- 實作只留一個 `TimetableRepositoryImpl`，收台鐵與高鐵兩個 API 用戶端。兩個 adapter 是同一個檔裡的私有類別，各自知道端點與班次、車站怎麼轉；repository 自己負責錯誤轉換與車站快取。
- 刪除 `ThsrTimetableRepository`、`ThsrTimetableRepositoryImpl`、`GetDailyTimetableUseCase`。時刻表 BLoC 直接用 repository，跟轉乘結果的 BLoC 一樣。
- `TimetableEvent.load` 多一個必填的 `railwayType`。
- 首頁 BLoC 的建構子從兩個 repository 變成一個。

## 測試決策

- **repository 介面，API 用戶端用 mock**：兩份 repository 測試併成一份。高鐵只留它獨有的（走高鐵端點、車種與票價、車站）；兩個鐵路系統共用的錯誤轉換、跨午夜、不帶出發時間只在台鐵那組測一次。新增「不碰對方端點」與「車站清單各自快取」。
- **BLoC（event 進、state 出），repository 用 mock**：時刻表 BLoC 補「鐵路系統交給 repository」；首頁 BLoC 的 mock 從兩個變一個。
- use case 的測試隨 use case 刪除。
- 「還沒查過就進時刻表頁」沒有測試：repo 沒有頁面測試的 seam，這條只靠讀程式確認，而且下一個改動會讓這個情況不再向後端查詢。

## 範圍之外

- iOS 與 Android 桌面小工具。
- 轉乘的 repository。
- 首頁表單與送出查詢的搬動（另一個候選）。

## 補充說明

- 取代「高鐵有自己的 repository」的寫法：現在是同一個 repository，以鐵路系統為參數，兩份 repository 測試也併成一份。提到舊寫法的有 `thsr-timetable`、`own-backend-api`、`tdx-api-integration`（「以台鐵與高鐵的時刻表 repository 為 seam」）、`station-list-module`（「三個取車站的 repository」「三份 repository 的測試」，現在是兩個、兩份）、`station-picker-city-rail` 與 `transfer` 當成 prior art 的高鐵 repository 測試。
- 取代 `own-backend-api` 的「既有測試是 mock use case」：時刻表的 use case 已刪除，時刻表 BLoC 的測試直接 mock repository。
