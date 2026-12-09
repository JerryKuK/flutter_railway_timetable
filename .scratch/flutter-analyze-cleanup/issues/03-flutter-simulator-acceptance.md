# 03: [Flutter] Android 與 iOS 模擬器實測

Status: ready-for-human

**What to build:** 不寫程式的人工驗收。ticket 02 把 `path_provider` 升到改走 JNI（Android）與 FFI（iOS）的版本，App 的資料庫靠它找存放路徑（`lib/core/database/app_database.dart` 的 `driftDatabase`），桌面小工具的車站資料庫也一樣。自動測試與 debug 建置都碰不到裝置上的路徑解析，這張確認 App 在兩個平台上真的開得起資料庫、畫面與操作照舊（使用者故事 8、9）。要開模擬器，所以由使用者執行。

**Blocked by:** 02

## 一、準備

後端要先在本機跑起來。作法與 `own-backend-api` 的 ticket 09 相同，照它的「一、把後端跑起來」與對應平台模擬器的準備步驟做。

每個平台都先把模擬器裡的舊 App 刪掉，再執行：

```bash
fvm flutter run --dart-define-from-file=config/dev.json
```

## 二、Android 模擬器

- [ ] App 啟動後看得到首頁，終端機沒有 `MissingPluginException`、`JniException` 或找不到路徑的錯誤
- [ ] 首頁、時刻表、我的車票、個人檔案四個畫面長得跟升級前一樣
- [ ] 選站、選日期時間、切換台鐵／高鐵都照常運作，查得到班次
- [ ] 關掉 App 再開，上次的選擇或存下的資料還在（確認資料庫寫在固定位置）
- [ ] 桌面小工具選得到車站、顯示得出班次
- [ ] Release 版：刪掉 App 後改跑 `fvm flutter run --release --dart-define-from-file=config/release.json`，App 能開到首頁、查得到班次。R8 會刪掉它認為沒用到的類別，JNI 從原生端反射呼叫的類別可能被誤刪；release APK 已確認建置得出來，但只有實際執行才看得出問題

## 三、iOS 模擬器

- [ ] App 啟動後看得到首頁，終端機沒有 `objective_c` 或 FFI 相關錯誤
- [ ] 首頁、時刻表、我的車票、個人檔案四個畫面長得跟升級前一樣
- [ ] 選站、選日期時間、切換台鐵／高鐵都照常運作，查得到班次
- [ ] 關掉 App 再開，上次的選擇或存下的資料還在
- [ ] 桌面小工具選得到車站、顯示得出班次

## 四、收尾

- [ ] 全部通過後，這張與 `../spec.md` 的狀態改為 `done`；有失敗就把現象寫進 Comments

## Comments
