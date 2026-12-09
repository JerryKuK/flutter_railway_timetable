# 01: [Flutter] 改用 material_ui 並收緊驗證指令

Status: ready-for-agent

**What to build:** 開發者執行 `fvm flutter analyze` 不帶任何旗標就得到 `No issues found!`。App 的 Material 元件改由獨立套件 `material_ui` 提供，桌面小工具車站資料庫的建構子改用 super parameter，18 則提示歸零。驗證指令從此不帶 `--no-fatal-infos`，之後任何新提示都會讓驗證失敗。旅客看到的四個畫面與原來一樣。細節見 `../spec.md` 的「改用 material_ui」「super parameter」「收緊驗證指令」。

**Blocked by:** None（可以立刻開始）

- [ ] 用官方自動遷移 `fvm dart fix --apply --code=migrate_design_widgets` 完成 import 的替換，`lib/` 與 `test/` 都涵蓋
- [ ] `pubspec.yaml` 有 `material_ui` 依賴；自動工具沒加時用 `fvm flutter pub add material_ui` 補上後再跑一次 `dart fix`
- [ ] 專案裡不再有 `package:flutter/material.dart` 的 import
- [ ] 遷移後編不過的地方對照 `material_ui` 的文件修正，沒有用 `// ignore` 蓋掉任何提示
- [ ] 桌面小工具車站資料庫的建構子改用 super parameter；`build_runner` 的產生檔有變動時重新產生並一起 commit
- [ ] `CLAUDE.md` 的 Flutter 驗證指令改成 `fvm flutter analyze && fvm flutter test`，並刪掉說明既存 info 級 lint 的那一條
- [ ] `README.md` 有同一道指令時一併更新
- [ ] 沒有新增或修改任何測試的斷言
- [ ] `fvm flutter analyze` 不帶旗標，輸出 `No issues found!`
- [ ] `fvm flutter test` 全數通過

## Comments
