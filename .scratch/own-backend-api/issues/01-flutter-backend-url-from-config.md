# 01: [Flutter] 用 config 檔決定後端網址

Status: ready-for-agent

**What to build:** 開發者用 `--dart-define-from-file` 指定 `config/dev.json` 或 `config/release.json` 來建置與執行 App，App 由此知道後端在哪。整個 App 只有一個地方回答「後端網址是什麼」，之後的 ticket 都從這裡拿。這張不改任何既有的 API 呼叫。細節見 `../spec.md` 的「環境設定」。

**Blocked by:** None (can start immediately)

- [ ] `config/dev.json` 與 `config/release.json` 存在並進版控；key 是 `API_BASE_URL`，`dev.json` 另有 `API_BASE_URL_ANDROID`
- [ ] `dev.json` 的值是 `https://localhost:8443` 與 `http://10.0.2.2:8080`；`release.json` 的 `API_BASE_URL` 是空字串
- [ ] 在 Android 上執行、而且 `API_BASE_URL_ANDROID` 不是空的時，後端網址是它；其餘情況是 `API_BASE_URL`。這條選擇規則有測試
- [ ] 後端網址是空的時，App 啟動就丟出說明要帶 config 檔的錯誤，不提供預設值
- [ ] 後端網址透過 DI 取得，供後續 ticket 注入 API 用戶端
- [ ] Android 的明文 HTTP 只在 debug 建置允許，而且只對 `10.0.2.2`
- [ ] 既有的 TDX 呼叫與認證不動，App 帶 `config/dev.json` 啟動後行為與現在相同
- [ ] `flutter analyze --no-fatal-infos && flutter test` 通過
