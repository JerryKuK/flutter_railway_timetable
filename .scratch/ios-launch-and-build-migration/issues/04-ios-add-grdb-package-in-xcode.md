# 04: [iOS] 在 Xcode 加入 GRDB package 並套用建議設定

Status: done

**What to build:** 需要在 Xcode 介面操作的兩件事，由使用者執行。做完後桌面小工具重新連得到 GRDB，Xcode 不再顯示「Update to recommended settings」。這兩件事都會在 Xcode 專案設定檔寫入多段互相以識別碼對應的內容，不手改。

**Blocked by:** 03

開始前確認 03 已合併到目前的分支，然後用 Xcode 打開 `ios/Runner.xcworkspace`。

## 一、加入 GRDB 的 Swift Package

1. 選單 **File → Add Package Dependencies…**
2. 右上角搜尋欄貼上 `https://github.com/groue/GRDB.swift`
3. **Dependency Rule** 選 **Up to Next Major Version**，版本填 `6.0.0`（不要選到 7.x）
4. **Add to Project** 選 **Runner**，按 **Add Package**
5. 接著出現選 product 的視窗：
   - `GRDB` 那一列的 **Add to Target** 選 **RailwayWidgetExtension**
   - `GRDB-dynamic` 那一列選 **None**
6. 按 **Add Package**

檢查：

- [x] 左側 Project navigator 最下方的 **Package Dependencies** 看得到 GRDB，版本是 6.x
- [x] 點專案 → TARGETS → **RailwayWidgetExtension** → **General** → **Frameworks and Libraries** 裡有 `GRDB`
- [x] 選 Runner scheme 與任一台 iOS 17 以上的模擬器，按 ⌘B 建置成功

建置失敗時不用自己排查，把錯誤訊息貼在下面的 Comments，交給 05 處理。

## 二、套用 Xcode 建議設定

1. 按 ⌘5 打開 **Issue navigator**
2. 找到「**Update to recommended settings**」那一則，點它
3. 跳出的清單全部維持勾選，按 **Perform Changes**
4. 詢問是否建立 snapshot 時選 **Disable** 即可（有 git）

檢查：

- [x] Issue navigator 不再有「Update to recommended settings」
- [x] 再按一次 ⌘B，建置成功

清單裡列了哪些項目，簡單抄一下或截圖，記在 Comments，05 審 diff 時會用到。

## 三、收尾

- [x] 不用 commit，保留工作目錄的變動，把這張的狀態改為 `done`，跟 agent 說「繼續」

## Comments

- 2026-12-09 使用者回報兩段都完成、⌘B 建置成功（第一次誤在主工作目錄操作，已在整合分支 worktree 重做）。從 Xcode 直接執行看到白畫面是因為沒帶 `--dart-define-from-file`，`ApiConfig.resolve` 在 DI 初始化時拋錯，屬預期；實際啟動由 06 用 `fvm flutter run` 驗。Xcode 的建議設定另外改到了 `Runner.xcscheme`，05 審 diff 時一併看。
