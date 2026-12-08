# 三個平台改向自家後端取資料

Status: ready-for-agent

用語依 `GLOSSARY.md`（這次新增「後端」「營運日」）。決策見 ADR-0007。

## 問題陳述

App 與兩個桌面小工具各自直接向 TDX 取 token、抓班次。TDX 的 client id 與 secret 因此打包在三個平台的安裝檔裡，三個平台各有一套認證流程，對「查不到」的處理也各不相同：台鐵查不到班次時，App 顯示無班次，iOS 與 Android 的桌面小工具卻顯示成查詢失敗。開發者也沒有辦法讓 App 在開發時連本機、發佈時連正式環境。

## 解法

**平台範圍：Flutter App、iOS 桌面小工具、Android 桌面小工具，三個都改。**

三個平台的車站、班次、票價都改向後端（`go_railway_timetable`）取，不再接觸 TDX。App 內的 TDX 用戶端、認證流程與憑證全部移除，不留備援。

後端的網址由建置時指定的 `config/dev.json` 或 `config/release.json` 決定，同一個檔同時決定 App 與兩個桌面小工具連到哪裡。

旅客看得到的改變：

- 時刻表一次顯示 20 個班次，往下滑到底再載入下一批。
- 查詢的日期後端還沒有資料時，顯示「這天的時刻表尚未提供」，跟「當天沒有班次」分開。
- 安裝後還沒開過 App 時，桌面小工具顯示「請先開啟 App」。
- 白天臨時停駛的班次要到隔天才會從結果裡消失（後端一天匯入一次）。

## 使用者故事

### 旅客（App）

1. As a 旅客, I want 選站畫面列出台鐵全部車站並能依縣市篩選, so that 我能像以前一樣找到車站。
2. As a 旅客, I want 選站畫面列出高鐵全部車站, so that 我能查高鐵的班次。
3. As a 旅客, I want 車站清單載入失敗時看到錯誤與重試按鈕, so that 網路恢復後不用重開 App。
4. As a 旅客, I want 查詢後先看到出發時間最早的 20 個班次, so that 結果很快就出現。
5. As a 旅客, I want 滑到清單底部時自動載入接下來的班次, so that 我不用按任何按鈕就能看完整天。
6. As a 旅客, I want 全部班次都載完後清單不再顯示載入中, so that 我知道已經到底了。
7. As a 旅客, I want 只看到我選的出發時間之後的班次, so that 我不用滑過已經開走的車。
8. As a 旅客, I want 每個班次顯示車次、車種、出發時間、到達時間與行車時間, so that 我能比較要搭哪一班。
9. As a 旅客, I want 台鐵班次顯示那個車種的成人票價, so that 我知道要付多少錢。
10. As a 旅客, I want 高鐵班次顯示自由座的成人票價, so that 顯示的金額跟以前一樣。
11. As a 旅客, I want 後端沒有票價時那個班次不顯示金額、其餘資訊照常顯示, so that 少了票價不會讓我查不到車。
12. As a 旅客, I want 當天這兩站之間沒有班次時看到「無班次」, so that 我知道不是 App 壞了。
13. As a 旅客, I want 查詢的日期後端還沒有資料時看到「這天的時刻表尚未提供」, so that 我知道要換一個比較近的日期。
14. As a 旅客, I want 連線逾時時看到「連線逾時，請檢查網路後重試」與重試按鈕, so that 我知道該怎麼做。
15. As a 旅客, I want 請求太頻繁被後端擋下時看到「API 請求頻率超限，請稍後再試」, so that 我知道等一下再試。
16. As a 旅客, I want 載入下一批失敗時已經看到的班次留在畫面上、底部出現重試, so that 我不用從頭再查。
17. As a 旅客, I want 跨過午夜才到達的班次行車時間算對, so that 深夜班次不會顯示成負的或 20 幾小時。

### 旅客（桌面小工具）

18. As a 旅客, I want 在 iOS 桌面小工具按「查詢」後看到現在之後的 2 個班次, so that 我不用開 App。
19. As a 旅客, I want 在 Android 桌面小工具按「查詢」後看到現在之後的 3 個班次, so that 我不用開 App。
20. As a 旅客, I want 今天剩下的班次不夠時用隔天最早的班次補足, so that 深夜時小工具不會是空的。
21. As a 旅客, I want 今天與隔天都沒有班次時小工具顯示無班次而不是查詢失敗, so that 台鐵與高鐵的小工具行為一致。
22. As a 旅客, I want 今天的時刻表後端還沒有資料時小工具顯示「這天的時刻表尚未提供」, so that 我知道不是我操作錯。
23. As a 旅客, I want 安裝後還沒開過 App 時小工具顯示「請先開啟 App」, so that 我知道下一步要做什麼。
24. As a 旅客, I want 查詢失敗時小工具顯示「查詢失敗，請稍後再試」而且不改動上次的更新時間, so that 我看得出資料不是剛更新的。
25. As a 旅客, I want 小工具只在我按「查詢」時才連網, so that 它的耗電與流量跟以前一樣（ADR-0004）。

### 開發者

26. As a 開發者, I want 用 `--dart-define-from-file=config/dev.json` 建置時三個平台都連本機的後端, so that 我能在模擬器上驗證。
27. As a 開發者, I want 用 `--dart-define-from-file=config/release.json` 建置時三個平台都連正式的後端, so that 發佈版不會連到開發環境。
28. As a 開發者, I want `config/dev.json` 有一個只給 Android 用的覆寫值, so that iOS 模擬器連 `https://localhost:8443`、Android 模擬器連 `http://10.0.2.2:8080` 可以同時成立。
29. As a 開發者, I want 兩個 config 檔都在版控裡, so that 新的 worktree 不用複製任何被 gitignore 的檔案就能建置。
30. As a 開發者, I want 建置時沒有指定 config 檔的 App 一啟動就明確報錯, so that 我不會對著一個連不到任何地方的 App 查半天。
31. As a 開發者, I want 桌面小工具的後端網址跟 App 來自同一個 config 檔, so that 三者不會連到不同環境。
32. As a 開發者, I want 專案裡不再有 TDX 的憑證、`envied` 與三套 token 程式, so that 沒有機密要保管，行為變更也不用同步三套認證。
33. As a 開發者, I want `CLAUDE.md` 與 `README.md` 不再要求準備 `.env`、`Secrets.xcconfig` 與 `local.properties` 裡的 TDX key, so that 文件跟實際一致。

## 實作決策

### 後端的 API 契約（三個平台共用）

後端不需要認證。所有回應是 JSON，欄位是 snake_case。錯誤一律是 `{"error": "<訊息>"}`。

| 用途 | 請求 | 用到的回應欄位 |
| --- | --- | --- |
| 台鐵車站 | `GET /api/v1/tra/stations` | `stations[]` 的 `station_id`、`name_zh`、`city` |
| 高鐵車站 | `GET /api/v1/thsr/stations` | `stations[]` 的 `station_id`、`name_zh` |
| 台鐵班次 | `GET /api/v1/tra/timetable` | `total`、`trains[]` 的 `train_no`、`train_type_name_zh`、`departure_time`、`arrival_time`、`fares.adult` |
| 高鐵班次 | `GET /api/v1/thsr/timetable` | `total`、`trains[]` 的 `train_no`、`departure_time`、`arrival_time`、`fares.unreserved` |

班次查詢的參數：`from`、`to`（四位數字的車站代碼）、`date`（`YYYY-MM-DD`，台北時區）、`after`（`HH:MM`，出發站的離站時間不早於它）、`page`（從 1 起）、`per_page`。

- `departure_time` 與 `arrival_time` 是帶 `+08:00` 的 RFC 3339 日期時間。顯示時取台北時區的 `HH:mm`；行車時間用兩個完整的日期時間相減。
- `fares` 可能是 `null`，高鐵的 `fares.unreserved` 也可能是 `null`：兩種都當成沒有票價。
- 高鐵的班次沒有車種名稱，三個平台沿用各自現有的預設字樣（App「高鐵」、桌面小工具「標準」）。
- `city` 來自後端專案的 `.scratch/tra-station-city/spec.md`，那份完成前後端不會回這個欄位。

狀態碼的意義，三個平台一致：

| 狀態 | 意義 | 顯示 |
| --- | --- | --- |
| 200 且 `trains` 是空的 | 當天沒有班次 | 無班次 |
| 404（班次查詢） | 這個營運日的時刻表後端沒有保存 | 「這天的時刻表尚未提供」 |
| 429 | 超過流量限制 | 沿用現有的頻率超限或查詢失敗字樣 |
| 503、其他、連線失敗 | 後端逾時或錯誤 | 沿用現有的逾時或查詢失敗字樣 |

三個平台都不做自動重試，也不讀 `Retry-After`。

### 環境設定

- 新增 `config/dev.json` 與 `config/release.json`，都進版控。建置與執行時用 `--dart-define-from-file` 指定其中一個。
- key：`API_BASE_URL`（必填）與 `API_BASE_URL_ANDROID`（選填，只出現在 `dev.json`）。
- App 在 Android 上執行、而且 `API_BASE_URL_ANDROID` 不是空的時用它，其餘情況用 `API_BASE_URL`。這個判斷只做一次，結果是整個 App 唯一的後端網址來源。
- `dev.json` 的值：`API_BASE_URL` 是 `https://localhost:8443`，`API_BASE_URL_ANDROID` 是 `http://10.0.2.2:8080`。
- `release.json` 的 `API_BASE_URL` 先放空字串，等後端部署後填入。
- 後端網址是空的時，App 啟動就丟出說明要帶 config 檔的錯誤，不提供預設值。
- Android 的明文 HTTP 只在 debug 建置允許，而且只對 `10.0.2.2`。
- iOS 模擬器要信任本機代理的憑證，做法在後端專案的 README（`make simulator-cert`），這邊的 README 指過去即可。

### Flutter App

- 兩個 Retrofit 介面（台鐵、高鐵）改成後端的四支端點，base URL 由 DI 注入上面那個唯一來源，不再寫死。
- 移除 TDX 的認證攔截器。Dio 只留逾時、`Accept` 與 debug 的 log。
- repository 介面的班次查詢改成回傳「一頁」：這一頁的班次，加上全部的班次總數。參數多了出發時間與頁碼。
- 票價不再另外查。台鐵用 `fares.adult`，高鐵用 `fares.unreserved`；沒有票價時 `Train` 的票價是「沒有」，畫面不顯示金額（取代原本台鐵空票價表、高鐵 0 的降級）。
- 從車種名稱推算票種代碼的邏輯移除。
- 班次查詢收到 404 時，repository 丟出一個代表「這個營運日尚未提供」的領域例外；不再把 404 當成空清單。
- 台鐵車站的縣市用後端的 `city`。高鐵站名把「台」換成「臺」的處理保留。車站清單仍只快取在記憶體。
- 安裝 `infinite_scroll_pagination`。`TimetableBloc` 持有它的分頁狀態，畫面用它的 sliver 清單接進現有的捲動結構，不使用它的 controller。
- `TimetableBloc` 的事件：載入（第一頁）、載入下一頁、重試。狀態要能表達：第一頁載入中、有班次且還有下一頁、有班次且已載完、無班次、這天尚未提供、第一頁失敗、下一頁失敗（保留已載入的班次）。
- 每頁筆數不傳，跟後端的預設（20）。是否還有下一頁，看已載入的筆數是否小於 `total`。
- 選定的出發時間以 `after` 交給後端；BLoC 裡原本的時間篩選與排序移除，順序以後端為準。
- TDX 回應的 DTO 隨這次改動變成孤兒，一併刪除。`TrainTimetableDto` 與 `StationDto` 在這次之前就沒有被使用，屬於既有的死碼，這次不刪。

### 共用資料契約：把後端網址交給桌面小工具

- 既有的 MethodChannel（`com.jerry.railwaytimetable/app_group`）新增一個方法 `setApiBaseUrl`，參數是一個字串。
- iOS 端把它寫進 App Group 的 UserDefaults；Android 端寫進桌面小工具的 SharedPreferences。key 都是 `api_base_url`，不加 `tr_`／`hsr_` 前綴：它是兩個鐵路系統共用的設定，不是 ADR-0005 說的各小工具狀態。
- App 每次啟動都呼叫一次，傳入上面那個唯一來源的值（Android 上已經是套用覆寫之後的值）。
- `getAppGroupDir`、`reloadWidget` 與 `widget_stations.db` 的 schema 都不變。

### iOS 桌面小工具

- API 用戶端改打後端的兩支班次端點，base URL 從 App Group 讀。
- 查詢今天：`date` 是今天、`after` 是現在的台北時間、`per_page` 是 2。不足 2 班時查隔天：不帶 `after`，`per_page` 是還缺的數量；隔天失敗就忽略（規則不變）。
- API 用戶端的網路層改成可以從外部傳入，預設是共用的 session；這是為了測試新增的 seam。
- 回應的解碼只宣告用到的欄位，不把沒用到的欄位設成必填。
- App Group 裡沒有後端網址（或是空字串）時，寫入錯誤碼 `ERR_NO_BASE_URL`，顯示「請先開啟 App」。這取代 `ERR_NO_CREDENTIALS`。
- 今天的查詢收到 404 時寫入 `ERR_DATE_UNAVAILABLE`，顯示「這天的時刻表尚未提供」。
- 移除 `TDXAuthManager`、Info.plist 裡的兩個 TDX key，以及 `Secrets.xcconfig` 的引用。
- Timeline 仍然不連網。

### Android 桌面小工具

- Retrofit 介面改成後端的兩支班次端點，不再帶 `Authorization`。base URL 從 SharedPreferences 讀。
- 查詢規則同 iOS，數量是 3。
- 台鐵與高鐵對 404 與空清單的處理一致：空清單是無班次，404 是 `ERR_DATE_UNAVAILABLE`。
- 沒有後端網址時是 `ERR_NO_BASE_URL`，顯示「請先開啟 App」，取代 `ERR_NO_CREDENTIALS`。
- 移除 `KotlinTdxAuthManager`、`BuildConfig` 的兩個 TDX 欄位，以及 gradle 讀 `local.properties` 裡 TDX key 的部分。

### 移除與文件

- 移除 `envied`、`envied_generator`、`Env` 與 `.env` 的使用。
- `CLAUDE.md`：implement-spec 的 worktree 準備步驟刪掉複製 `.env`、產生 `env.g.dart`、複製 `Secrets.xcconfig` 的部分；build_runner 的套件清單拿掉 envied。新增一句：執行 App 要帶 `--dart-define-from-file`。
- `README.md`：資料來源改成後端，移除 TDX 憑證與 `Secrets.xcconfig` 的設定步驟，補上兩個 config 檔的用法。

## 測試決策

好的測試只看對外行為：事件進、狀態出；請求送出什麼、回應變成什麼班次。不檢查內部怎麼分工。Mock 只放在 repository 介面與 HTTP 用戶端。

**Flutter**

- `TimetableBloc`（最高的 seam）：mock repository 介面。涵蓋第一頁、載入下一頁、載完、無班次、這天尚未提供、第一頁逾時、頻率超限、下一頁失敗時保留已載入的班次、重試。既有測試是 mock use case，這次改成 mock repository。prior art：`test/features/timetable/presentation/timetable_bloc_test.dart`。
- `HomeBloc`：台鐵車站帶縣市、車站載入失敗。prior art：`test/features/home/presentation/bloc/home_bloc_test.dart`。
- 兩個 repository：mock Retrofit 介面。涵蓋班次與票價的轉換、`fares` 是 null、高鐵 `unreserved` 是 null、404 變成領域例外、跨午夜的行車時間、送出的 `after` 與 `page`。prior art：`test/features/timetable/data/timetable_repository_impl_test.dart`。
- 回應解析：用後端真實形狀的 JSON。prior art：`test/features/timetable/data/dto/`。
- 後端網址的選擇規則（Android 覆寫）與 `setApiBaseUrl` 的呼叫：假的 MethodChannel handler。prior art：`test/features/widget_config/data/`。

**Android**

- API 用戶端對 MockWebServer：送出的路徑與參數、回應解析、空清單、404、非 2xx。MockWebServer 的寫法取自即將刪除的 `KotlinTdxAuthManagerTest.kt`。
- 「取接下來幾班、不足查隔天」：mock repository。prior art：`GetNextTrainsUseCaseTest.kt`。
- 查詢動作寫入的錯誤碼與字樣，含沒有後端網址。prior art：`HSRRefreshWidgetActionTest.kt`。
- SharedPreferences 的後端網址讀寫。prior art：`WidgetPrefsHSRPrefixTest.kt`。

**iOS**

- API 用戶端（新 seam）：傳入假的網路層，驗送出的 URL 與參數、回應解析、空清單、404、非 2xx。iOS 目前沒有任何網路測試，這是唯一新增的 seam。
- App Group 的後端網址讀取，以及沒有時的錯誤碼：用獨立的 suite。prior art：`ios/RailwayWidgetTests/AppGroupDataSourceTests.swift`。
- 解碼測試改用後端的 JSON。prior art：`ios/RailwayWidgetTests/HSRDecodeTests.swift`。

三個平台的 token 測試隨 token 流程一起刪除。

每張 ticket 的驗收條件包含該平台在 `CLAUDE.md` 的驗證指令通過。

**人工驗收**：後端在本機跑起來後，用 `config/dev.json` 在 iOS 與 Android 模擬器各查一次台鐵與高鐵，並各按一次桌面小工具的「查詢」。

## 範圍之外

- 後端的 Cloud Run 部署，以及 `config/release.json` 裡正式網址的實際值。**後端部署完成前，這個分支不上架。**
- 後端加上縣市欄位的實作（在後端專案的 `.scratch/tra-station-city/`）。
- 即時誤點、到離站看板、營運通阻、以車次查停靠站。
- 提高後端的匯入頻率來縮短資料延遲。
- 自動重試、依 `Retry-After` 等待、離線快取。
- App 到後端的身分驗證。
- 高鐵票價改成顯示標準車廂。這次維持自由座。
- `reloadWidget` 目前只重新載入台鐵的桌面小工具，這是既有行為，這次不改。

## 補充說明

這份規格取代下列既有規格的這些部分：

- `.scratch/tdx-api-integration/spec.md`：六支 TDX API 的契約、OAuth 與 token 快取、票價失敗的降級、404 當成沒有班次、憑證從 `.env` 注入。全部取代。
- `.scratch/thsr-timetable/spec.md`：高鐵 API 的存取方式與回應結構、票價另外查詢的部分。顯示的票價仍是自由座（該規格寫「標準車廂」，與程式不符，以程式為準）。
- `.scratch/timetable-screen/spec.md`：一次列出整天班次的部分，改成分頁載入。
- `.scratch/widget-secrets-xcconfig/spec.md`、`.scratch/android-widget-credentials/spec.md`：全部取代，憑證不再存在；`ERR_NO_CREDENTIALS` 由 `ERR_NO_BASE_URL` 取代。
- `.scratch/ios-widget-extension/spec.md`、`.scratch/ios-hsr-widget/spec.md`、`.scratch/android-tr-widget/spec.md`、`.scratch/android-hsr-widget/spec.md`：token 的取得與快取、向 TDX 抓整天再自己篩的部分。顯示幾班、不足查隔天的規則不變。
- `.scratch/widget-data-bridge/spec.md`：MethodChannel 多一個 `setApiBaseUrl`，原有兩個方法不變。

ticket 在 `issues/`，共 9 張，誰擋誰寫在各張的 `Blocked by`：

- 01 與後端專案的縣市那張可以立刻開工。
- 01 完成後，02（時刻表）與 05（共用資料契約）並行；03（往下滑載入）接在 02 之後，兩張要在同一個 integration branch 連著完成。
- 04（車站清單）另外要等後端專案的縣市那張。
- 05 完成後，06（iOS）與 07（Android）並行，各自移除自己平台的 TDX 認證與憑證。
- 08 移除 Flutter 的 TDX 認證與 `envied` 並更新文件，排在 02、04、06、07 之後。
- 09 是人工的模擬器實測，狀態是 `ready-for-human`。

02 到 08 之間，App 會同時連 TDX 與後端：舊的認證要留到 08 才刪。

已知的代價（ADR-0007）：資料最多延遲一天；後端停擺時三個平台都沒有資料來源。
