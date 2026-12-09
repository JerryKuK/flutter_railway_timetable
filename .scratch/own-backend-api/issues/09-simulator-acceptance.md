# 09: 兩個模擬器實測

Status: ready-for-human

**What to build:** 不寫程式的人工驗收。自動測試把後端換成假的，這張確認三個平台真的連得到在本機執行的後端。要啟動後端、開模擬器、操作桌面小工具，所以由使用者執行。

**Blocked by:** 03、08

照下面五段的順序做，每段做完再往下。後端的指令在後端專案 `go_railway_timetable` 執行，其餘在這個專案執行。

## 一、把後端跑起來

後端專案的 `.env` 要先準備好，做法見後端的 README。

1. **終端機 A**：`make docker-run`，起資料庫（前景執行，佔住這個視窗）。
2. **終端機 B**：`make import`，匯入資料。第一次約 25 到 30 分鐘，之後每天約 2 分鐘。
3. 匯入完成後，在終端機 B 執行 `make run`，起 API 伺服器。
4. **終端機 C**：`make proxy`，起 iOS 用的 HTTPS 代理。第一次使用時：
   - 先 `brew install caddy`
   - 後端的 `.env` 要有 `TRUSTED_PROXIES=127.0.0.1`
   - 代理執行中，另開一個視窗執行 `caddy trust`，會要求輸入系統密碼
5. 確認兩個網址都有回應：
   - `curl http://localhost:8080/health`
   - `curl https://localhost:8443/health`

## 二、找一個後端沒有資料的日期

App 的日期最多選到 30 天後；後端保存的營運日，台鐵約到 60 天後，高鐵約到 31 天後。所以 App 選得到的日期大多有資料，先查有沒有會回 404 的日期：

```bash
for i in $(seq 0 30); do d=$(date -v+${i}d +%F); printf "%s " $d; curl -s -o /dev/null -w "%{http_code}\n" "http://localhost:8080/api/v1/thsr/timetable?from=1000&to=1070&date=$d"; done
```

- 有日期回 `404`：記下來，後面測「這天的時刻表尚未提供」時選它。
- 全部是 `200`：那一項在 App 裡測不到，在 `## Comments` 記一句「30 天內都有資料，畫面無法觸發」即可；這個畫面有自動測試守著。

## 三、iOS 模擬器

準備：

1. 開一台 iOS 模擬器，在後端專案執行 `make simulator-cert`。
2. 在模擬器的 Safari 打開 `https://localhost:8443/health`，有回應才繼續。
3. `flutter run --dart-define-from-file=config/dev.json`，選 iOS 模擬器。

檢查：

- [ ] 選站畫面列得出台鐵車站，縣市篩選可用；列得出高鐵車站
- [ ] 查一條台鐵路線（例如臺北 → 高雄）：看得到班次與票價，滑到底會載入下一批，載完後停止
- [ ] 查一條高鐵路線（例如臺北 → 左營）：看得到班次與自由座票價
- [ ] 查第二段找到的日期：顯示「這天的時刻表尚未提供」
- [ ] 台鐵與高鐵的桌面小工具各按一次「查詢」：顯示現在之後的 2 班
  - 加小工具：回主畫面，長按空白處 → 左上「+」→ 搜尋 App 名稱，加入台鐵與高鐵各一個
- [ ] 刪除 App 後重裝，不開 App 直接加桌面小工具並按「查詢」：顯示「請先開啟 App」
  - 刪 App 時小工具會一起消失
  - 不要用 `flutter run`（會自動開 App），改成只安裝：
    ```bash
    flutter build ios --simulator --debug --dart-define-from-file=config/dev.json
    xcrun simctl install booted build/ios/iphonesimulator/Runner.app
    ```
- [ ] 在 Xcode 打開 `ios/Runner.xcworkspace`，點 `ApiBaseUrlStore.swift` 與 `WidgetErrorCode.swift`，右側的 Target Membership 顯示正常（這兩個檔的 target 歸屬是手改 `project.pbxproj` 加的）

## 四、Android 模擬器

Android 不經代理，直接連 `http://10.0.2.2:8080`，只要 `make run` 開著即可。

準備：開 Android 模擬器，`flutter run --dart-define-from-file=config/dev.json`，選 Android 模擬器。

檢查：

- [ ] 選站畫面列得出台鐵車站，縣市篩選可用；列得出高鐵車站
- [ ] 查一條台鐵路線：看得到班次與票價，滑到底會載入下一批，載完後停止
- [ ] 查一條高鐵路線：看得到班次與自由座票價
- [ ] 查第二段找到的日期：顯示「這天的時刻表尚未提供」
- [ ] 台鐵與高鐵的桌面小工具各按一次「查詢」：顯示現在之後的 3 班
  - 加小工具：長按主畫面 → 小工具 → 找到 App，加入台鐵與高鐵各一個；點站名選路線後再按「查詢」
- [ ] 清除 App 資料後，不開 App 直接按桌面小工具的「查詢」：顯示「請先開啟 App」
  - 清資料：`adb shell pm clear com.example.flutter_railway_timetable`
  - 這也會清掉小工具存的路線；路線是空的時先點站名選好，再按「查詢」

## 五、後端停掉（兩邊都要看）

1. 兩個模擬器的小工具各成功查詢一次，記下小工具上的更新時間。
2. 在終端機 B 按 `Ctrl-C` 停掉 `make run`（iOS 走的代理也會跟著連不到）。
3. 檢查：
   - [ ] App 重新查詢：顯示連線錯誤與重試按鈕
   - [ ] 桌面小工具按「查詢」：顯示「查詢失敗，請稍後再試」，更新時間與第 1 步記的相同
4. 重新 `make run`，按 App 的重試，確認恢復正常。

## 做完之後

- 發現的問題記在這張 ticket 的 `## Comments`：哪個平台、做了什麼、看到什麼。
- 全部通過就把 `Status:` 改成 `done`。

## Comments
