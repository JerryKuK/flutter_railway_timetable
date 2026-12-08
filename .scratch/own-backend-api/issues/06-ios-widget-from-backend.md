# 06: [iOS] 桌面小工具改向後端取班次

Status: ready-for-agent

**What to build:** 旅客在 iOS 的台鐵或高鐵桌面小工具按「查詢」時，班次來自後端：現在之後的 2 班，今天不夠就用隔天最早的補足。沒有班次、這天後端還沒有資料、還沒開過 App，各有各的顯示，不再混成查詢失敗。iOS 桌面小工具從此不接觸 TDX，認證程式與憑證一併移除。細節見 `../spec.md` 的「iOS 桌面小工具」。

**Blocked by:** 05

- [ ] 台鐵與高鐵的查詢都打後端的時刻表端點，後端網址從 App Group 讀
- [ ] 查今天：`date` 是今天、`after` 是現在的台北時間、`per_page` 是 2
- [ ] 今天不足 2 班時查隔天：不帶 `after`，`per_page` 是還缺的數量；隔天查詢失敗就忽略，只顯示今天的
- [ ] 班次的出發與到達時間顯示台北時區的 `HH:mm`；台鐵顯示後端給的車種，高鐵沿用預設字樣「標準」
- [ ] 今天與隔天都沒有班次時顯示無班次，台鐵與高鐵一致
- [ ] 今天的查詢收到 404 時寫入 `ERR_DATE_UNAVAILABLE`，顯示「這天的時刻表尚未提供」
- [ ] App Group 裡沒有後端網址或是空字串時寫入 `ERR_NO_BASE_URL`，顯示「請先開啟 App」，不發出任何請求
- [ ] 其他失敗沿用現有的查詢失敗顯示；失敗時不改動上次的更新時間
- [ ] 回應的解碼只宣告用到的欄位，後端多給或少給沒用到的欄位都不影響解碼
- [ ] Timeline 仍然不連網
- [ ] API 用戶端的網路層可以從外部傳入（新的測試 seam），預設行為不變
- [ ] API 用戶端的測試用假的網路層，涵蓋：送出的 URL 與參數、回應解析、空清單、404、非 2xx
- [ ] 沒有後端網址時的錯誤碼有測試，用獨立的 App Group suite
- [ ] 解碼測試改用後端的 JSON
- [ ] `TDXAuthManager`、Info.plist 的兩個 TDX key、`Secrets.xcconfig` 的引用，以及 `ERR_NO_CREDENTIALS` 的處理都移除
- [ ] iOS 小工具在 `CLAUDE.md` 的驗證指令通過（依據是 Swift Testing 的 `Test run with N tests … passed`）
