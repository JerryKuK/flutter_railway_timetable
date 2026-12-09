# 03: [Android] 移除過時的建置開關

Status: ready-for-agent

**What to build:** 開發者的建置設定不再依賴 AGP 10 會移除的三個開關，連帶的 7 則建置警告跟著消失。三個開關逐一試著拿掉：拿得掉的拿掉；Flutter 3.50.2 還需要的留著，並記下是哪個、被什麼擋住。驗收看的是「每一個都有結果」，不是「三個都拿掉」。細節見 `../spec.md` 的「三個過時開關」。

**Blocked by:** 02

- [ ] `android.enableJetifier=true`：先確認依賴裡沒有還在用舊 support library 的套件，再刪除並跑建置與測試
- [ ] `android.newDsl=false` 與 `android.builtInKotlin=false` 一起拿掉，並移除設定檔裡宣告的 `org.jetbrains.kotlin.android` 外掛；Compose 外掛與 KSP 保留
- [ ] 查清楚目前是誰替 app 模組套用舊的 Kotlin Android 外掛，寫進 `../spec.md` 的 Comments
- [ ] 拿掉後建置失敗、且原因是 Flutter 3.50.2 的 Gradle 外掛還需要舊模式時：把該開關加回去並保留遷移器的註解，在 `../spec.md` 的 Comments 記錄哪個開關、錯誤訊息、在等 Flutter 的什麼
- [ ] 三個開關各有結果：已拿掉，或留著且有記錄
- [ ] 重跑 debug 建置（帶 `--warning-mode all`），在 `../spec.md` 的 Comments 記錄原本 7 則建置設定警告各自是否消失
- [ ] `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功
- [ ] Android 小工具在 `CLAUDE.md` 的驗證指令通過（輸出含 `BUILD SUCCESSFUL`，且 `build/app/test-results/testDebugUnitTest/` 產生了 `TEST-*.xml`）

## Comments
