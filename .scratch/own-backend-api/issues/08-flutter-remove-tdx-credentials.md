# 08: [Flutter] 移除 TDX 認證與 `envied`，更新 `CLAUDE.md` 與 `README.md`

Status: ready-for-agent

**What to build:** 專案裡不再有任何 TDX 的憑證或認證程式，開發者建置任何一個平台都不需要準備機密檔。文件改成描述實際的做法：資料來自後端，用 config 檔選環境。細節見 `../spec.md` 的「移除與文件」。

這張排在最後：02、04 做完 Flutter 才不再呼叫 TDX；06、07 做完原生端才不再讀憑證。

**Blocked by:** 02、04、06、07

- [ ] Flutter 的 TDX 認證攔截器移除；Dio 只留逾時、`Accept` 與 debug 的 log
- [ ] `envied`、`envied_generator`、`Env` 與它的產生檔移除；專案裡沒有任何程式讀 `.env`
- [ ] 專案裡搜尋不到 `tdx.transportdata.tw`、`TDX_CLIENT_ID`、`TDX_CLIENT_SECRET`（`.scratch/` 與 `docs/adr/` 的歷史文件除外）
- [ ] 全新的 worktree 只跑 `flutter pub get` 與 build_runner，不複製任何被 gitignore 的機密檔，三個平台的驗證指令都通過
- [ ] `CLAUDE.md`：implement-spec 的 worktree 準備步驟刪掉複製 `.env`、產生 `env.g.dart`、複製 `Secrets.xcconfig` 的部分；build_runner 的套件清單拿掉 envied；新增一句說明執行 App 要帶 `--dart-define-from-file`
- [ ] `README.md`：資料來源改成後端；移除 TDX 憑證與 `Secrets.xcconfig` 的設定步驟；補上兩個 config 檔的用法；iOS 模擬器信任本機代理憑證的做法指向後端專案的 README
- [ ] 產生檔重新產生並一起 commit
- [ ] `flutter analyze --no-fatal-infos && flutter test` 通過

`CLAUDE.md` 與 `README.md` 的修改不涉及機密內容。若過程中發現既有的 markdown 檔含有機密資料，依 `CLAUDE.md` 的規定先通知使用者，得到回覆後才修改。
