# 02: [Flutter] 升級 path_provider 並重掃 Android 警告

Status: ready-for-agent

**What to build:** 開發者建置 Android 時，`path_provider_android` 帶來的 3 則警告有機會消失。`path_provider` 一家升到目前可解析的最新版，升完重掃 Android 的 debug 建置，把那 3 則警告各自的結果記下來。升到最新仍在的就是在等上游修，記錄後不再追。細節見 `../spec.md` 的「升級 path_provider」。

**Blocked by:** 01（兩張都會改 `pubspec.lock`）

- [ ] 只升 `path_provider` 與它的平台實作套件，用 `fvm flutter pub upgrade` 指名這幾個套件；其他套件的版本不變
- [ ] `pubspec.yaml` 沒有新增 `path_provider` 的直接依賴
- [ ] `pubspec.lock` 與 iOS 的 `Podfile.lock` 的變動一起 commit
- [ ] 升完重跑 Android 的 debug 建置（帶 `--warning-mode all`），在 `../spec.md` 的 Comments 逐一記錄三則警告是否消失：過時的 `libraryVariants` API、過時的 Kotlin Android 外掛寫法、manifest 的 `package` 屬性
- [ ] `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功
- [ ] `fvm flutter analyze` 不帶旗標，輸出 `No issues found!`
- [ ] `fvm flutter test` 全數通過
- [ ] 全部完成後把 `../spec.md` 的狀態改為 `done`

## Comments
