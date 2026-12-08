# Android 台鐵桌面小工具

Status: done

## 問題陳述

iOS 已經有桌面小工具，Android 的旅客卻還要開 App 才能看到常搭路線的下一班車。

## 解法

在 Android 主畫面提供 4×2 的「鐵路時刻表」桌面小工具，顯示某條台鐵路線接下來最多三個班次。旅客直接在桌面小工具上按「查詢」更新班次、點站名換車站，全程不必開 App。外觀與行為盡量與 iOS 的台鐵桌面小工具一致。

**平台範圍**：Android 桌面小工具。

## 使用者故事

1. 身為通勤的旅客，我想要在主畫面看到常搭路線接下來的班次，以便不開 App 就知道幾點有車。
2. 身為旅客，我想要按一下「查詢」就更新班次，以便拿到最新資料。
3. 身為旅客，我想要直接在桌面小工具上換出發站與到達站，以便臨時改路線時不必開 App。
4. 身為旅客，我想要今天的班次不夠時看到隔天最早的班次，以便末班車後也有資訊可看。
5. 身為旅客，我想要常用的車站排在選站畫面前面，以便少點幾下。
6. 身為旅客，我想要查詢失敗時馬上看到錯誤而不是舊的班次，以便不被過期資料誤導。
7. 身為第一次加入桌面小工具的旅客，我想要看到預設路線與操作提示，以便知道下一步要做什麼。
8. 身為旅客，我想要桌面小工具不會自己在背景更新，以便省電。
9. 身為同時使用高鐵桌面小工具的旅客，我想要兩個桌面小工具互不干擾，以便各自維持我的設定。
10. 身為開發者，我想要 App 升級資料庫時桌面小工具不會把 App 的資料清掉，以便旅客的選站清單不遺失。

## 驗收情境

### 4×2 桌面小工具的視覺呈現

- **顯示班次**：當 `widget_route` 是台鐵路線且 `widget_schedules` 有資料，則顯示白底卡片；頂部左側為台鐵藍漸層圓圈（`#5FA6E0 → #2E72B8`）、「台鐵 時刻表」（15sp 粗體）與「出發站 → 到達站」（12sp 強調色、可點擊）；右側為更新時間標籤與「查詢」按鈕（淡強調色底）；下方最多 3 列班次（出發時間 16sp 粗體強調色、灰底 `#F3F4F6` 車種標籤、12sp 灰色車次、12sp 灰色「→ 抵達時間」）。
- **尚無班次資料顯示提示**：當 `widget_schedules` 為空且 `widget_last_error` 沒有值，則顯示「點站名選路線，再按查詢」（13sp `#9CA3AF`），不顯示班次列。
- **API 失敗顯示錯誤訊息**：當 `widget_last_error` 有值且 `widget_schedules` 為空，則顯示 `widget_last_error` 的內容，查詢按鈕仍可點擊。
- **路線未設定時使用預設路線**：當 `widget_route` 不存在或無法解析，則以台鐵的預設路線「臺北 → 高雄」顯示，並顯示空班次提示。
- **高鐵桌面小工具存在不影響台鐵**：當使用者同時釘住「鐵路時刻表」與「高鐵時刻表」，則台鐵的只讀寫不加前綴的 `widget_route`、`widget_schedules`、`widget_last_error`、`widget_last_update`、`widget_picker_mode`；高鐵寫入 `hsr_widget_*` 不影響台鐵顯示的內容。

### 「查詢」觸發 API 更新

- **點擊查詢按鈕**：當使用者點擊右上角的「查詢」，則先讀已存的路線；沒有的話取選站清單的前兩個車站當路線，再沒有就用預設路線；接著以台北時區的今天日期取接下來的班次。全程不啟動主 App。
- **成功取得班次後更新**：當取得班次列表，則存下使用的路線、最多 3 筆班次、目前的 `HH:mm` 作為更新時間，清除錯誤，並重繪桌面小工具。
- **API 失敗不崩潰**：當取班次的過程丟出例外，則認證類的錯誤寫入其錯誤碼（如 `ERR_NO_CREDENTIALS`），其他錯誤寫入「查詢失敗，請稍後再試」；重繪為錯誤狀態，不崩潰。

### 內嵌選站

- **點站名開啟選站**：當使用者點擊頂部的出發站或到達站名稱，則把 `widget_picker_mode` 設為 `from` 或 `to`，桌面小工具切到選站畫面：每列 5 個車站的格狀清單，標題為「選擇出發站」或「選擇到達站」。
- **選站寫回路線**：當使用者在選站畫面點擊一個車站，則把該站寫回 `widget_route` 的對應欄位、清空 `widget_schedules`、把 `widget_picker_mode` 設回 `home`，回到班次畫面。
- **關閉選站**：當使用者點擊選站畫面右上角的「×」，則把 `widget_picker_mode` 設回 `home`，回到班次畫面。
- **選站清單的來源**：當桌面小工具進入選站模式，則從共享資料庫（唯讀）讀取目前鐵路系統的車站；不足 10 筆時以內建預設清單補滿；資料庫不可用時整批改用預設清單。

### TDX 認證與 API 用戶端

- **權杖快取**：當需要權杖而它不存在或已過期，則在背景執行緒上以互斥鎖確保一次只有一個請求：向 TDX 權杖端點發出 client_credentials 請求，快取 `access_token` 與到期時間（`expires_in` 減 60 秒）；有效期內的後續呼叫直接回傳快取。台鐵與高鐵桌面小工具共用同一份快取。
- **憑證缺失時回報可識別的錯誤**：當 `BuildConfig.TDX_CLIENT_ID` 或 `BuildConfig.TDX_CLIENT_SECRET` 為空字串，則認證流程回報錯誤碼 `ERR_NO_CREDENTIALS`；台鐵與高鐵的查詢各自把它寫入 `widget_last_error` 或 `hsr_widget_last_error`，不崩潰。
- **台鐵時刻表 API 呼叫**：當取台鐵班次，則向 `GET /api/basic/v3/Rail/TRA/DailyTrainTimetable/OD/{fromId}/to/{toId}/{date}?$format=JSON` 發出請求，解析 `TrainTimetables` 陣列成班次清單（保留 API 原順序，排序交給上層），格式為出發 `HH:mm`、抵達 `HH:mm`、車種取 `TrainTypeName.Zh_tw`、車次為 `#` 加 `TrainNo`。
- **高鐵時刻表 API 呼叫**：當取高鐵班次，則向 `GET /api/basic/v2/Rail/THSR/DailyTimetable/OD/{fromId}/to/{toId}/{date}?$format=JSON` 發出請求；HTTP 404 視為當天沒有班次並回傳空清單，其他 4xx 與 5xx 丟出例外給上層。
- **過濾並回傳前 3 班**：當取某條路線接下來的班次，則濾掉出發時間早於現在（台北時區）的班次、依出發時間由早到晚排序後取前 3 筆；今天不足 3 筆時再查隔天補滿，隔天查詢失敗則靜默忽略；鐵路系統為 `TR` 時走台鐵 API，`HSR` 時走高鐵 API。

### 以 SharedPreferences 存取狀態

- **路線的存取**：當存下台鐵路線，則以 JSON `{"fromName":"…","fromId":"…","toName":"…","toId":"…","system":"TR|HSR"}` 寫入 `widget_route`；讀取時能正確解析成路線，解析失敗回傳空值。
- **班次的存取**：當存下台鐵班次，則以 JSON 陣列 `[{"dep":"HH:mm","arr":"HH:mm","type":"…","num":"#…"}]` 寫入 `widget_schedules`；讀取時能正確解析成班次清單。
- **錯誤存空值即移除**：當以空值存下台鐵的最後錯誤，則 `widget_last_error` 從儲存中移除，讀取時回傳空值。
- **選站模式的存取**：當存下選站模式（`from`、`to` 或 `home`），則寫入 `widget_picker_mode`；沒有值時讀取預設回傳 `home`。
- **查詢成功一次寫入**：當記錄一次成功的查詢，則在同一次寫入中存下 `widget_route`、`widget_schedules`、`widget_last_update` 並移除 `widget_last_error`，只排程一次磁碟寫入。
- **查詢失敗一次寫入**：當記錄一次失敗的查詢，則在同一次寫入中把 `widget_schedules` 寫成 `[]` 並把錯誤訊息寫入 `widget_last_error`，確保桌面小工具立即顯示錯誤。
- **高鐵的命名空間不污染台鐵**：當高鐵桌面小工具存下路線，則寫入 `hsr_widget_route`，`widget_route` 完全不受影響，台鐵下次讀取仍是原值；反過來台鐵存路線也不影響 `hsr_widget_route`。

### 以唯讀方式讀取共享的選站資料庫

- **資料表結構對齊 Flutter 端**：當桌面小工具開啟 `widget_stations.db`，則它宣告的結構為 `id INTEGER` 主鍵自動遞增、`name TEXT`、`station_id TEXT`、`system TEXT`、`sort_order INTEGER NOT NULL` 且預設值為 `0`；不另外宣告索引，因為 Flutter 端的唯一鍵（`name` 加 `system`）已產生 SQLite 自動索引，多宣告反而會造成結構驗證失敗。
- **共用資料庫路徑**：當 Flutter 透過通道 `com.jerry.railwaytimetable/app_group` 呼叫 `getAppGroupDir`，則 Android 原生端回傳 App 資料目錄下的 `databases/`，讓 Flutter 寫入的檔與桌面小工具讀取的是同一個。
- **結構不對齊時不破壞 Flutter 端的資料**：當 Flutter 端升級了資料表結構而桌面小工具沒有同步，則開檔失敗時丟出例外由上層處理，不會清空 Flutter 寫入的資料。

### 桌面小工具的宣告設定

- **尺寸設定**：當使用者在加入桌面小工具的畫面選取「鐵路時刻表」，則設定檔 `railway_widget_info.xml` 指定目標格數寬 4、高 2，最小寬 294dp、最小高 110dp，`updatePeriodMillis` 為 0（不自動更新，只由使用者觸發）。
- **receiver 正確宣告**：當系統發出桌面小工具更新的廣播，則 Manifest 裡的 `.widget.presentation.RailwayWidgetReceiver` 接收並驅動桌面小工具更新。

## 實作決策

- 顯示名稱「鐵路時刻表」；receiver 為 `.widget.presentation.RailwayWidgetReceiver`；尺寸 4×2。
- 桌面小工具自己向 TDX 抓班次，不經過 Flutter（見 ADR-0001）。
- 只有按「查詢」才抓班次，`updatePeriodMillis` 為 0（見 ADR-0004）；換車站只清空班次。
- 狀態存在 SharedPreferences，檔名 `com.example.flutter_railway_timetable.widget_prefs`，台鐵與高鐵共用同一個檔。台鐵的 key 不加前綴（見 ADR-0005）：
  - `widget_route`：`{"fromName","fromId","toName","toId","system"}`
  - `widget_schedules`：`[{"dep","arr","type","num"}]`
  - `widget_last_error`：錯誤訊息或錯誤碼
  - `widget_last_update`：`HH:mm`，台北時區（見 ADR-0006）
  - `widget_picker_mode`：`from`、`to` 或 `home`
- 錯誤字串：缺少憑證為 `ERR_NO_CREDENTIALS`，其他為「查詢失敗，請稍後再試」。
- 預設路線：臺北 → 高雄；一次顯示最多 3 個班次；選站畫面每列 5 個、共 10 個車站。
- 權杖提前 60 秒視為過期，台鐵與高鐵共用。
- 選站清單以唯讀方式讀 Flutter 寫入的 `widget_stations.db`，不啟用破壞式 migration（見 ADR-0002）。
- 這裡的認證、API 用戶端、取下一班與選站清單是台鐵與高鐵桌面小工具共用的基礎；入口類別各自一份（見 ADR-0003）。

## 測試決策

- 以「取接下來的班次」與「取選站清單」兩個 use case 為 seam，mock repository 介面。
- 以班次 repository 與 API 用戶端為 seam，用 MockWebServer 模擬 TDX 回應。
- 以認證管理為 seam，驗證權杖快取與缺少憑證的錯誤碼。
- 以狀態儲存為 seam，驗證台鐵沿用不加前綴的 key。

## 範圍之外

其他尺寸的桌面小工具、背景定時更新、把班次存進資料庫。

## 補充說明

由 OpenSpec 的 `android-tr-widget` 能力規格遷移而來，原檔在 git 歷史的 `openspec/specs/`。
