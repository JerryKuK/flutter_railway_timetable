# 06: [iOS] 桌面小工具改向後端取班次

Status: done

**What to build:** 旅客在 iOS 的台鐵或高鐵桌面小工具按「查詢」時，班次來自後端：現在之後的 2 班，今天不夠就用隔天最早的補足。沒有班次、這天後端還沒有資料、還沒開過 App，各有各的顯示，不再混成查詢失敗。iOS 桌面小工具從此不接觸 TDX，認證程式與憑證一併移除。細節見 `../spec.md` 的「iOS 桌面小工具」。

**Blocked by:** 05

- [x] 台鐵與高鐵的查詢都打後端的時刻表端點，後端網址從 App Group 讀
- [x] 查今天：`date` 是今天、`after` 是現在的台北時間、`per_page` 是 2
- [x] 今天不足 2 班時查隔天：不帶 `after`，`per_page` 是還缺的數量；隔天查詢失敗就忽略，只顯示今天的
- [x] 班次的出發與到達時間顯示台北時區的 `HH:mm`；台鐵顯示後端給的車種，高鐵沿用預設字樣「標準」
- [x] 今天與隔天都沒有班次時顯示無班次，台鐵與高鐵一致
- [x] 今天的查詢收到 404 時寫入 `ERR_DATE_UNAVAILABLE`，顯示「這天的時刻表尚未提供」
- [x] App Group 裡沒有後端網址或是空字串時寫入 `ERR_NO_BASE_URL`，顯示「請先開啟 App」，不發出任何請求
- [x] 其他失敗沿用現有的查詢失敗顯示；失敗時不改動上次的更新時間
- [x] 回應的解碼只宣告用到的欄位，後端多給或少給沒用到的欄位都不影響解碼
- [x] Timeline 仍然不連網
- [x] API 用戶端的網路層可以從外部傳入（新的測試 seam），預設行為不變
- [x] API 用戶端的測試用假的網路層，涵蓋：送出的 URL 與參數、回應解析、空清單、404、非 2xx
- [x] 沒有後端網址時的錯誤碼有測試，用獨立的 App Group suite
- [x] 解碼測試改用後端的 JSON
- [x] `TDXAuthManager`、Info.plist 的兩個 TDX key、`Secrets.xcconfig` 的引用，以及 `ERR_NO_CREDENTIALS` 的處理都移除
- [x] iOS 小工具在 `CLAUDE.md` 的驗證指令通過（依據是 Swift Testing 的 `Test run with N tests … passed`）

## Comments

- implementer（ticket 06）：除了 `TDXAuthManager` 那一項，其餘都已完成。`TDXAuthManager.swift` 與 `Secrets.xcconfig` 仍列在 `project.pbxproj` 的 membership exceptions 裡，直接刪檔會讓建置失敗（Build input file cannot be found），所以檔案暫時保留（已無任何程式呼叫）。`Info.plist` 的兩個 TDX key、`Podfile` 注入 `Secrets.xcconfig` 的部分、`ERR_NO_CREDENTIALS` 都已移除。後端用戶端目前放在 `Data/Network/TDXAPIClient.swift`（型別名 `BackendAPIClient`），改檔名同樣要改 pbxproj。待主 agent 核可 pbxproj 修改後完成並把狀態改為 done。
- 「今天與隔天都沒有班次」照主 agent 指示比照 Android 07：空清單當成功、清掉錯誤，沿用既有的空狀態提示；是否另加「無班次」字樣待使用者決定。
- implementer（ticket 06）：主 agent 核可後已改 pbxproj：刪除 `TDXAuthManager.swift` 與其 exception、`TDXAPIClient.swift` 改名為 `BackendAPIClient.swift` 並同步 exception、移除 `Secrets.xcconfig` 的 exception。另依使用者故事 24，其他錯誤碼改顯示「查詢失敗，請稍後再試」，與 Android 一致。
