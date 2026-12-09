# 02: [iOS] 啟動流程遷移到 UIScene

Status: ready-for-agent

**What to build:** App 在之後強制 UIScene 的 iOS 版本上仍能啟動，`fvm flutter run` 與 `fvm flutter build ios` 不再印出「UIScene lifecycle support will soon be required」。套件註冊與 MethodChannel 搬到 Flutter 引擎初始化完成的回呼，App 交給桌面小工具的車站清單位置、後端網址與重新整理通知都照常運作。作法依官方遷移指南 <https://flutter.dev/to/uiscene-migration>，細節見 `../spec.md` 的「UIScene 遷移」。

**Blocked by:** 01

- [ ] Runner 的 Info.plist 有 `UIApplicationSceneManifest`：不支援多場景，場景 delegate 是 Flutter 提供的 `FlutterSceneDelegate`，storyboard 是 `Main`
- [ ] 沒有新增自訂的 SceneDelegate 類別
- [ ] AppDelegate 採用 `FlutterImplicitEngineDelegate`，套件註冊在 `didInitializeImplicitFlutterEngine` 裡用引擎橋接的 plugin registry 完成
- [ ] MethodChannel 在同一個回呼裡建立，binary messenger 來自引擎橋接的 application registrar，不再從 `window.rootViewController` 取
- [ ] MethodChannel 的名稱與 `getAppGroupDir`、`reloadWidget`、`setApiBaseUrl` 三個方法的行為、參數、錯誤碼都不變
- [ ] 啟動回呼只剩呼叫父類別的那一行
- [ ] AppDelegate 沒有編譯警告（原本處理函式裡沒用到的 `self` 已拿掉）
- [ ] 沒有為了測試把 MethodChannel 的處理邏輯抽成獨立型別
- [ ] `fvm flutter build ios --simulator --debug --dart-define-from-file=config/dev.json` 成功，輸出不含 UIScene 警告
- [ ] iOS 小工具在 `CLAUDE.md` 的驗證指令通過（依據是 Swift Testing 的 `Test run with N tests … passed`）

## Comments
