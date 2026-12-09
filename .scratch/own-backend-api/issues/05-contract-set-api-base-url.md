# 05: [契約] App 啟動時把後端網址交給桌面小工具

Status: done

**What to build:** 桌面小工具更新時 Flutter 引擎不在執行，自己讀不到建置時指定的 config。所以 App 每次啟動時，透過既有的 MethodChannel 把後端網址寫進桌面小工具讀得到的儲存。這張只建立這條路，桌面小工具還不讀它（06、07 才讀）。

這是 Flutter 與兩個原生平台共用的資料契約，涵蓋三邊的 App 端程式。細節見 `../spec.md` 的「共用資料契約」。

**Blocked by:** 01

- [x] MethodChannel `com.jerry.railwaytimetable/app_group` 新增方法 `setApiBaseUrl`，參數是一個字串
- [x] iOS 的 App 端把它寫進 App Group 的 UserDefaults，key 是 `api_base_url`
- [x] Android 的 App 端把它寫進桌面小工具的 SharedPreferences，key 是 `api_base_url`
- [x] key 不加 `tr_`／`hsr_` 前綴：它是兩個鐵路系統共用的設定
- [x] App 每次啟動呼叫一次 `setApiBaseUrl`，傳入 01 的後端網址（Android 上是套用覆寫之後的值）
- [x] 原生端沒有實作這個方法或寫入失敗時，App 照常啟動
- [x] `getAppGroupDir`、`reloadWidget` 與 `widget_stations.db` 的 schema 不變
- [x] Flutter 端的測試用假的 MethodChannel handler，驗證啟動時送出的方法名稱與值
- [x] Android 的 SharedPreferences 讀寫有測試，寫法比照既有的 prefs 測試
- [x] iOS 的 App Group 讀寫有測試，用獨立的 suite，寫法比照既有的 App Group 測試
- [x] 三個平台在 `CLAUDE.md` 的驗證指令都通過
