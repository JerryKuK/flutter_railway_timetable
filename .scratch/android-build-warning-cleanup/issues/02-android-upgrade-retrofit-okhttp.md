# 02: [Android] 升級 Retrofit 3 與 OkHttp 5

Status: ready-for-agent

**What to build:** 桌面小工具向後端取班次的網路程式改用 Retrofit 3 與 OkHttp 5。旅客按「查詢」得到的班次、查不到與連不上時看到的訊息都與原來一樣。這兩個是大版本，動手前先查官方遷移說明，需要改的 API 一次改完。細節見 `../spec.md` 的「依賴升版」與「測試決策」。

**Blocked by:** 01

- [ ] 動手前查過 Retrofit 3 與 OkHttp 5 的官方遷移說明，在 Comments 記下影響到本專案的變更
- [ ] Retrofit 與它的 Gson converter 升到 3.0.0
- [ ] OkHttp 與 MockWebServer 升到 5.5.1；MockWebServer 的套件座標或 API 有變時，測試跟著遷移
- [ ] 後端 API 用戶端對外的介面（方法、回傳型別、錯誤對應）不變，repository 以上的各層沒有因為升版而改動
- [ ] 後端 API 用戶端的測試仍然對假伺服器發真實的 HTTP 請求，驗證的請求路徑、參數、回應解析、錯誤對應都不變
- [ ] 測試只調整了假伺服器的架設方式，沒有修改斷言；斷言需要改時停下來回報
- [ ] 編不過就修到過，不退回舊版
- [ ] `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功
- [ ] Android 小工具在 `CLAUDE.md` 的驗證指令通過（輸出含 `BUILD SUCCESSFUL`，且 `build/app/test-results/testDebugUnitTest/` 產生了 `TEST-*.xml`）

## Comments
