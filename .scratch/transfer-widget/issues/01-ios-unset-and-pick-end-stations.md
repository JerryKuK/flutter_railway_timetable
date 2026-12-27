# 01: [iOS] 轉乘小工具：未設定畫面與選出發站、到達站

Status: done

**What to build:** 旅客在加入小工具的選單看到「轉乘時刻表」，加到主畫面是「尚未設定」，可以在小工具原位選出發站與到達站、按「反向」切換轉乘方向。這一張不連網，三站選齊後的班次留給後面的 ticket。細節見 `../spec.md` 的「加入與一開始」「選站」「轉乘方向」「畫面狀態」「儲存」「外觀」。

**Blocked by:** None (can start immediately)

- [x] 新的小工具種類（timeline provider、entry、畫面、AppIntent），照 ADR-0003 獨立一套；台鐵與高鐵既有的入口類別不改
- [x] 顯示名稱「轉乘時刻表」、說明「顯示台鐵與高鐵轉乘的下一趟行程」，大小 4×2
- [x] 未設定畫面照設計稿：雙色圓形圖示、「台鐵轉乘高鐵／高鐵轉乘台鐵」、「尚未設定」、「反向」、出發站／轉乘站／到達站三列（各標出台鐵、轉乘、高鐵）、「選好三站後才會顯示班次」
- [x] 一開始的轉乘方向是台鐵轉乘高鐵，三個車站都是還沒選
- [x] 點出發站或到達站那一列，原位換成選站畫面；車站來源與排版沿用現有選站畫面（台鐵 10 站、高鐵 12 站），出發站用第一段的鐵路系統、到達站用第二段的
- [x] 選站畫面標出目前選的那一個；點車站後寫入並關閉；關閉鈕不改任何站
- [x] 反向：轉乘方向切換、出發站與到達站互換、轉乘站不變；未設定時也能按
- [x] 狀態存在 App Group UserDefaults（測試用獨立 suite），key 前綴 `transfer_widget_`；台鐵與高鐵的 key 不受影響
- [x] 跟著系統切換深淺色，深色時台鐵藍與高鐵橘的文字用較亮的同色系
- [x] 轉乘站那一列先顯示「選擇轉乘站」，點了還沒有反應（下一張做）
- [x] 測試（操作）：選出發站、選到達站後存下的站與選站模式；關閉不改站；反向後的轉乘方向與兩站；只寫 `transfer_widget_` 開頭的 key
- [x] 測試（顯示判斷）：選站畫面開著 → 選站畫面；路線不完整 → 未設定畫面
- [x] iOS 驗證指令通過（`xcodebuild test … -only-testing:RailwayWidgetTests`，以 Swift Testing 的 `Test run with N tests … passed` 為準）

## Comments

- 測試 target 只編譯 `project.pbxproj` 例外清單列出的檔案，而這張不能改該檔，所以要測試的型別放在既有檔案的尾端：`WidgetRoute.swift`（`TransferRoute` 等）、`AppGroupDataSource.swift`（`TransferWidgetDataSource`）、`RailwayWidgetEntry.swift`（`TransferWidgetActions`、`TransferWidgetEntry`）。
- 驗證跑在開著的 iPhone 16 Pro（iOS 18.6），命令列加 `IPHONEOS_DEPLOYMENT_TARGET=17.0`，因為 `RailwayWidgetTests` 的部署目標是 26.4。還沒有在主畫面上實際操作過。
