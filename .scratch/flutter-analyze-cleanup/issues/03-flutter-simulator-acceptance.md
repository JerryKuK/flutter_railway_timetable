# 03: [Flutter] Android 與 iOS 模擬器實測

Status: done

**What to build:** 不寫程式的人工驗收。ticket 02 把 `path_provider` 升到改走 JNI（Android）與 FFI（iOS）的版本，App 的資料庫靠它找存放路徑（`lib/core/database/app_database.dart` 的 `driftDatabase`），桌面小工具的車站資料庫也一樣。自動測試與 debug 建置都碰不到裝置上的路徑解析，這張確認 App 在兩個平台上真的開得起資料庫、畫面與操作照舊（使用者故事 8、9）。要開模擬器，所以由使用者執行。

**Blocked by:** 02

## 一、準備

後端要先在本機跑起來。作法與 `own-backend-api` 的 ticket 09 相同，照它的「一、把後端跑起來」與對應平台模擬器的準備步驟做。

每個平台都先把模擬器裡的舊 App 刪掉，再執行：

```bash
fvm flutter run --dart-define-from-file=config/dev.json
```

## 二、Android 模擬器

- [x] App 啟動後看得到首頁，終端機沒有 `MissingPluginException`、`JniException` 或找不到路徑的錯誤
- [x] 首頁、時刻表、我的車票、個人檔案四個畫面長得跟升級前一樣
- [x] 選站、選日期時間、切換台鐵／高鐵都照常運作，查得到班次
- [x] 關掉 App 再開，上次的選擇或存下的資料還在（確認資料庫寫在固定位置）
- [x] 桌面小工具選得到車站、顯示得出班次
- [x] Release 版：刪掉 App 後改跑 `fvm flutter run --release --dart-define-from-file=config/dev.json`（正式網址還沒有，`config/release.json` 是空的，所以用 dev 的網址）。App 能開到首頁、終端機沒有 `ClassNotFoundException` 或 JNI 相關錯誤；選好的站關掉 App 再開還在。R8 會刪掉它認為沒用到的類別，JNI 從原生端反射呼叫的類別可能被誤刪，而 `path_provider` 在開資料庫時就會用到 JNI，所以這幾項就能看出問題。**查班次在這裡會失敗是預期的**：允許明文 HTTP 的設定只放在 debug 版，release 版連不到 `http://10.0.2.2:8080`，這跟 R8 無關，不算不通過

## 三、iOS 模擬器

- [x] App 啟動後看得到首頁，終端機沒有 `objective_c` 或 FFI 相關錯誤
- [x] 首頁、時刻表、我的車票、個人檔案四個畫面長得跟升級前一樣
- [x] 選站、選日期時間、切換台鐵／高鐵都照常運作，查得到班次
- [x] 關掉 App 再開，上次的選擇或存下的資料還在
- [x] 桌面小工具選得到車站、顯示得出班次

## 四、收尾

- [x] 全部通過後，這張與 `../spec.md` 的狀態改為 `done`；有失敗就把現象寫進 Comments

## Comments

- 2026-12-09 使用者回報 Android（含 release 版）與 iOS 模擬器全部項目通過。
