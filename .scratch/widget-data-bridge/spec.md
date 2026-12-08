# 桌面小工具資料橋接

Status: done

## 問題陳述

桌面小工具執行時用不到 Flutter，卻需要知道旅客在 App 裡常查哪些車站，才能把選站清單排成他習慣的順序。App 查詢後也要能通知桌面小工具重繪。

## 解法

Flutter App 在 App 與桌面小工具共用的目錄維護一個選站資料庫，並透過一條原生通道取得該目錄路徑、觸發桌面小工具重繪。

**平台範圍**：Flutter App、iOS 桌面小工具。

## 使用者故事

1. 身為使用桌面小工具的旅客，我想要桌面小工具的選站清單跟著我在 App 的查詢更新，以便常用的車站排在前面。
2. 身為第一次使用的旅客，我想要選站清單一開始就有預設車站，以便還沒查詢過也能選站。
3. 身為旅客，我想要 App 查詢後桌面小工具跟著重繪，以便不必手動重新整理。
4. 身為旅客，我想要共用目錄設定有問題時 App 仍然正常，以便桌面小工具的問題不會拖垮查詢功能。

## 驗收情境

### Flutter 端以共享 SQLite 維護選站清單

- **App 啟動時初始化選站資料庫**：當 Flutter App 啟動，則透過原生通道取得共用目錄的路徑，在該目錄建立 `widget_stations.db`；資料表沒有資料時，寫入台鐵與高鐵各 10 個預設車站（與桌面小工具內建的預設清單完全對應）。
- **首頁查詢後更新車站排序**：當使用者在首頁選好出發站與到達站並進入時刻表畫面，則把這條路線的出發站與到達站移到所屬鐵路系統清單的最前面，總數維持不超過 10 個，接著觸發桌面小工具重繪。
- **資料庫尚未就緒時靜默跳過**：當要更新排序時，該鐵路系統在資料表裡的車站數少於 10，則直接返回，不修改資料庫，不丟例外。

### 原生通道提供共用目錄路徑

- **取得有效路徑**：當 Flutter 呼叫通道 `com.jerry.railwaytimetable/app_group` 的 `getAppGroupDir`，則原生端回傳 App Group `group.com.jerry.railwaytimetable.widget` 的容器路徑，路徑不為空，可在該目錄建立資料庫檔。
- **App Group 未正確設定時靜默降級**：當 `getAppGroupDir` 回傳空值或空字串，則跳過資料庫初始化；之後的排序更新都靜默跳過，App 不崩潰。

### App Group 設定與桌面小工具重繪

- **App target 啟用 App Group**：當檢查主 App target 的 Capabilities，則 App Group `group.com.jerry.railwaytimetable.widget` 已啟用。
- **桌面小工具 target 啟用相同的 App Group**：當檢查桌面小工具 target 的 Capabilities，則使用與主 App 相同的 App Group，確保資料庫檔共享。
- **透過通道觸發重繪**：當 Flutter 要求重繪桌面小工具，則透過同一條通道呼叫 `reloadWidget`，原生端要求系統重新載入 kind 為 `RailwayWidget` 的時間軸。

## 實作決策

- 共享資料庫檔名為 `widget_stations.db`，由 Flutter 端寫入並管理 schema，原生端唯讀（見 ADR-0002）。
- 每個鐵路系統固定 10 個車站，以排序欄位 `sort_order` 決定顯示順序。
- 原生通道契約：
  - 通道名稱：`com.jerry.railwaytimetable/app_group`
  - `getAppGroupDir`：回傳共用目錄路徑
  - `reloadWidget`：要求系統重繪桌面小工具
- iOS 的 App Group 識別碼：`group.com.jerry.railwaytimetable.widget`，主 App 與桌面小工具兩個 target 都要啟用。
- 所有 Flutter 與原生端的通訊都走這一條通道，不依賴第三方套件。
- 共用目錄不可用時整個橋接靜默停用，不影響 App 其他功能。

## 測試決策

- 以「更新選站清單」的 use case 為 seam，驗證移到最前、總數不超過 10、資料不足時跳過。
- 以選站清單的 repository 為 seam，用 in-memory 的真實資料庫驗證預設值寫入與排序。

## 範圍之外

把班次資料從 App 傳給桌面小工具（桌面小工具自己抓，見 ADR-0001）、桌面小工具回寫資料給 App。

## 補充說明

由 OpenSpec 的 `widget-data-bridge` 能力規格遷移而來，原檔在 git 歷史的 `openspec/specs/`。原規格只描述 iOS；Android 以同名通道回傳 App 的資料庫目錄，桌面小工具從那裡讀同一個檔，細節見 `android-tr-widget`。
