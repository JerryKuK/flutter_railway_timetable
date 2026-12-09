# 05: [Android] 模擬器實測

Status: done

**What to build:** 不寫程式的人工驗收。這份 spec 把 Glance 升到 1.2、網路層換成 Retrofit 3 與 OkHttp 5（Android 端改走 `okhttp-android`）、compileSdk 固定 37、拿掉建置開關、搬動與刪除資源。JVM 單元測試碰不到真正的桌面小工具畫面與網路堆疊，這張確認旅客看到的桌面小工具與原來一樣（使用者故事 1–6）。要開模擬器、操作桌面小工具，所以由使用者執行。

**Blocked by:** 04

## 一、準備

後端要先在本機跑起來。作法與 `own-backend-api` 的 ticket 09 相同，照它的「一、把後端跑起來」與「四、Android 模擬器」的準備步驟做。

增量建置若報 `launch_background not found`，先在 `android/` 跑一次 `./gradlew :app:clean`（ticket 04 刪了 `drawable-v21`）。

## 二、升級安裝（不刪舊 App）

先在模擬器裝好 `main` 上的舊版、加好桌面小工具並選好出發站與到達站，再切到這條分支執行：

```bash
fvm flutter run --dart-define-from-file=config/dev.json
```

- [x] 桌面小工具還在，照常顯示接下來的班次（故事 1）
- [x] 先前選的出發站與到達站還在（故事 2）
- [x] 按重新整理會向後端取到最新班次（故事 3）

## 三、全新加入桌面小工具

- [x] 剛加到桌面時的初始畫面（標題「鐵路時刻表」與載入文字、背景）跟原來一樣（故事 5）
- [x] 佔的格數跟原來一樣（故事 6）

## 四、錯誤訊息

照 `own-backend-api` ticket 09 的「二、找一個後端沒有資料的日期」與「五、後端停掉」操作。

- [x] 查不到班次時顯示的訊息跟原來一樣（故事 4）
- [x] 後端停掉時顯示的訊息跟原來一樣（故事 4）

## 五、收尾

- [x] 全部通過後，這張與 `../spec.md` 的狀態改為 `done`；有失敗就把現象寫進 Comments

## Comments

- 2026-12-09 使用者回報 Android 模擬器全部項目通過。
