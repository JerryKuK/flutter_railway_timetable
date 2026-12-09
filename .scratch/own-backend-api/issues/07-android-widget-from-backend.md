# 07: [Android] 桌面小工具改向後端取班次

Status: done

**What to build:** 旅客在 Android 的台鐵或高鐵桌面小工具按「查詢」時，班次來自後端：現在之後的 3 班，今天不夠就用隔天最早的補足。沒有班次、這天後端還沒有資料、還沒開過 App，各有各的顯示，台鐵與高鐵一致。Android 桌面小工具從此不接觸 TDX，認證程式與憑證一併移除。細節見 `../spec.md` 的「Android 桌面小工具」。

**Blocked by:** 05

- [x] 台鐵與高鐵的查詢都打後端的時刻表端點，不帶 `Authorization`；後端網址從 SharedPreferences 讀
- [x] 查今天：`date` 是今天、`after` 是現在的台北時間、`per_page` 是 3
- [x] 今天不足 3 班時查隔天：不帶 `after`，`per_page` 是還缺的數量；隔天查詢失敗就忽略，只顯示今天的
- [x] 班次的出發與到達時間顯示台北時區的 `HH:mm`；台鐵顯示後端給的車種，高鐵沿用預設字樣「標準」
- [x] 今天與隔天都沒有班次時顯示無班次，台鐵與高鐵一致（使用者決定：沿用既有空狀態提示，見 Comments）
- [x] 今天的查詢收到 404 時寫入 `ERR_DATE_UNAVAILABLE`，顯示「這天的時刻表尚未提供」，台鐵與高鐵一致
- [x] SharedPreferences 裡沒有後端網址或是空字串時寫入 `ERR_NO_BASE_URL`，顯示「請先開啟 App」，不發出任何請求
- [x] 其他失敗沿用「查詢失敗，請稍後再試」；失敗時不改動上次的更新時間
- [x] API 用戶端的測試對 MockWebServer，涵蓋：送出的路徑與參數、回應解析、空清單、404、非 2xx
- [x] 「取接下來幾班、不足查隔天」的測試 mock repository
- [x] 查詢動作寫入的錯誤碼與字樣有測試，含沒有後端網址
- [x] `KotlinTdxAuthManager` 與它的測試、`BuildConfig` 的兩個 TDX 欄位、gradle 讀 `local.properties` 裡 TDX key 的部分，以及 `ERR_NO_CREDENTIALS` 的處理都移除
- [x] Android 小工具在 `CLAUDE.md` 的驗證指令通過（依據是輸出含 `BUILD SUCCESSFUL`，且產生了 `TEST-*.xml`）

## Comments

- implementer（07）：今天與隔天都沒有班次時，台鐵與高鐵都當成成功寫入空清單、清掉錯誤（不再顯示「查詢失敗」），畫面沿用既有的空狀態字樣「點站名選路線，再按查詢」，沒有新增「無班次」字樣。要顯示獨立的「無班次」得在 SharedPreferences 多存一個「已查過且為空」的狀態（選站時會清空班次但保留更新時間，無法用現有欄位判斷），超出 spec 的描述，留給主代理決定，所以這一項未勾。
- implementer（07）：`TrainScheduleRepositoryImplTest` 隨舊的 `TdxApiClient` 一起刪除；新的 repository 只是把參數轉給 `BackendApiClient`，spec 的測試決策沒有列這個 seam，未補測試。
- 主 agent（2026-12-09）：使用者決定今天與隔天都沒有班次時沿用既有的空狀態提示，不新增「無班次」字樣與狀態；重點是不再顯示「查詢失敗」。iOS 的 06 採同樣做法。
