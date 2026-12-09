# 02: [Flutter] 升級 path_provider 並重掃 Android 警告

Status: done

**What to build:** 開發者建置 Android 時，`path_provider_android` 帶來的 3 則警告有機會消失。`path_provider` 一家升到目前可解析的最新版，升完重掃 Android 的 debug 建置，把那 3 則警告各自的結果記下來。升到最新仍在的就是在等上游修，記錄後不再追。細節見 `../spec.md` 的「升級 path_provider」。

**Blocked by:** 01（兩張都會改 `pubspec.lock`）

- [x] 只升 `path_provider` 與它的平台實作套件，用 `fvm flutter pub upgrade` 指名這幾個套件；其他套件的版本不變
- [x] `pubspec.yaml` 沒有新增 `path_provider` 的直接依賴
- [x] `pubspec.lock` 與 iOS 的 `Podfile.lock` 的變動一起 commit
- [x] 升完重跑 Android 的 debug 建置（帶 `--warning-mode all`），在 `../spec.md` 的 Comments 逐一記錄三則警告是否消失：過時的 `libraryVariants` API、過時的 Kotlin Android 外掛寫法、manifest 的 `package` 屬性
- [x] `fvm flutter build apk --debug --dart-define-from-file=config/dev.json` 建置成功
- [x] `fvm flutter analyze` 不帶旗標，輸出 `No issues found!`
- [x] `fvm flutter test` 全數通過
- [x] 全部完成後把 `../spec.md` 的狀態改為 `done`

## Comments

### 實作紀錄（implementer）

- 指令：`fvm flutter pub upgrade path_provider path_provider_android path_provider_foundation path_provider_linux path_provider_platform_interface path_provider_windows`。`pubspec.yaml` 未變動。
- 版本：`path_provider` 2.1.5 → 2.1.6、`path_provider_android` 2.2.19 → 2.3.1、`path_provider_foundation` 2.4.2 → 2.6.0、`path_provider_linux` 2.2.1 → 2.2.2、`path_provider_platform_interface` 2.1.2 → 2.1.3、`path_provider_windows` 不變。
- 既有套件版本都沒變；新版改走 FFI／JNI，因此 `pubspec.lock` 新增了四個間接依賴：`jni` 1.2.1、`jni_flutter` 1.1.0、`jni_util` 1.0.0、`objective_c` 9.6.4。
- `pub get` 連帶改了三個由 Flutter 產生的外掛註冊檔，與 lock 檔一致，一起 commit：`macos/Flutter/GeneratedPluginRegistrant.swift`（`path_provider_foundation` 不再是 method channel 外掛）、`linux/` 與 `windows/` 的 `generated_plugins.cmake`（加入 FFI 外掛 `jni`）。
- 三則警告的結果見 `../spec.md` 的 Comments。重點是：`path_provider_android` 2.3.1 已經沒有 `android/` 原生專案，它本身的 3 則警告都消失了；但它新帶進來的 `jni`、`jni_flutter` 印出同類型的警告，等上游修。
- `fvm flutter build apk --debug --dart-define-from-file=config/dev.json`：成功。
- iOS `Podfile.lock`：在 `ios/` 跑 `pod install` 後 `git diff ios/Podfile.lock` 沒有變動（`Podfile.lock` 原本只有 Flutter 與 GRDB，path_provider 不走 CocoaPods），不用 commit。另外跑了 `fvm flutter build ios --debug --no-codesign` 也成功。
- ticket 01 帶進來的 `cupertino_ui` 1.1.8：套件裡沒有 `ios/`、`android/` 目錄，`pubspec.yaml` 也沒有 `flutter: plugin:` 段落，是純 Dart 套件，不影響 `Podfile.lock`。
- `fvm flutter analyze`：No issues found!；`fvm flutter test`：119 則全數通過。
