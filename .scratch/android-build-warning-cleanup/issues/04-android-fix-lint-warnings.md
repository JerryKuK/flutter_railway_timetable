# 04: [Android] 修 lint 的 18 則警告並重掃

Status: ready-for-agent

**What to build:** 開發者跑 lint 時，我們自己的程式與資源不再有警告。桌面小工具的偏好設定寫入改用 KTX 寫法，初始畫面的文字搬到字串資源，沒用到的資源清掉，有用到的標註保留。旅客看到的桌面小工具（初始畫面、佔的格數、顯示的文字）與原來一樣。最後重掃一次，把清理後還剩的警告全部列出來。細節見 `../spec.md` 的「lint 的程式與資源警告」與「清理後的重掃」。

**Blocked by:** 03

- [ ] 桌面小工具偏好設定的 8 處寫入改用 KTX 的 `SharedPreferences.edit { }`；每一處原本是 `apply()` 還是 `commit()` 維持不變
- [ ] 需要 `androidx.core:core-ktx` 而專案還沒有時，加入這個依賴
- [ ] 測試用的假偏好設定不用改；KTX 用到它沒實作的方法時補上該方法，不改測試的斷言
- [ ] 兩個桌面小工具設定檔的 `targetCellWidth`、`targetCellHeight` 保留，並加上 `tools:targetApi="31"`
- [ ] 初始畫面的「鐵路時刻表」與「載入中…」移到字串資源，顯示的文字不變
- [ ] 疑似沒用到的 App 圖示與 App 名稱字串：先查 AndroidManifest 與 Flutter 的設定有沒有引用；有引用就標註保留，確定沒引用才刪；查到的結果寫在 Comments
- [ ] `drawable-v21` 的資源併進 `drawable` 並刪除空資料夾；有同名檔時保留 v21 的版本
- [ ] 初始畫面的背景重複繪製：確認拿掉根元素背景會不會讓畫面變透明；會的話保留背景，用 `tools:ignore="Overdraw"` 標註並寫明原因
- [ ] 沒有把 lint 加進 `CLAUDE.md` 的 Android 驗證指令
- [ ] `:app:lintDebug` 的結果裡，原本 18 則程式與資源警告、10 則「有新版可用」都不再出現（01 退回 9.5.0 時的 Gradle 那一則除外）
- [ ] 重跑 debug 建置（帶 `--warning-mode all`）與 `lintDebug`，把剩下的每一則警告列在 `../spec.md` 的 Comments，註明來源是我們的設定、Flutter SDK，還是第三方套件
- [ ] `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功
- [ ] Android 小工具在 `CLAUDE.md` 的驗證指令通過（輸出含 `BUILD SUCCESSFUL`，且 `build/app/test-results/testDebugUnitTest/` 產生了 `TEST-*.xml`）
- [ ] 全部完成後把 `../spec.md` 的狀態改為 `done`

## Comments
