# 06: [iOS] 模擬器實測

Status: done

**What to build:** 不寫程式的人工驗收。啟動流程與套件安裝方式都沒有自動測試接得到，這張確認 App 在 UIScene 之下真的啟動得了，而且 App 交給桌面小工具的車站清單與後端網址仍然送得到。要開模擬器、操作桌面小工具，所以由使用者執行。

**Blocked by:** 05

## 一、準備

後端要先在本機跑起來，iOS 還要 HTTPS 代理與模擬器憑證。作法與 `own-backend-api` 的 ticket 09 相同，照它的「一、把後端跑起來」與「三、iOS 模擬器」的準備步驟做。

## 二、全新安裝

先把模擬器裡的舊 App 刪掉（桌面小工具會一起消失），再執行：

```bash
fvm flutter run --dart-define-from-file=config/dev.json
```

選 iOS 模擬器。

- [x] 終端機的輸出沒有「UIScene lifecycle support will soon be required」
- [x] 終端機的輸出沒有「project still has CocoaPods integration」
- [x] App 啟動後看得到首頁，不是白畫面或黑畫面

## 三、App 與桌面小工具之間的三條通道

這三項分別對應 MethodChannel 的三個方法，它們的註冊位置在這次搬過。

- [x] 在 App 查一條台鐵路線、一條高鐵路線，都看得到班次
- [x] 回主畫面加入台鐵與高鐵桌面小工具各一個（長按空白處 → 左上「+」→ 搜尋 App 名稱）
- [x] 兩個桌面小工具都能打開選站清單並列出車站（車站清單的位置有送到）
- [x] 兩個桌面小工具各按一次「查詢」，顯示現在之後的班次，不是「請先開啟 App」（後端網址有送到）
- [x] 回到 App 再開一次選站畫面後回主畫面，桌面小工具仍正常顯示（重新整理通知沒有讓它壞掉）

## 四、前景與背景

- [x] App 開著時回主畫面，再點 App 圖示回來，畫面停在原本的頁面，內容正常
- [x] 從 App 切換器把 App 滑掉後重新開啟，看得到首頁

## 五、Xcode 建議設定

- [x] 用 Xcode 開 `ios/Runner.xcworkspace`，Issue navigator（左側欄的三角形驚嘆號圖示）不再有「Update to recommended settings」

## 六、收尾

- [x] 全部通過：把這張與 `../spec.md` 的狀態改為 `done`
- [x] 有任何一項不過：不用排查，把看到的畫面或終端機訊息記在 Comments，交給 agent

## Comments

- 2026-12-09 使用者回報全部項目通過。過程中重裝 App 後小工具一度從小工具清單消失（模擬器日誌為 `Launchd job spawn failed`，發生在系統建立程序階段）；刪除 App、重開模擬器後重裝即恢復（使用者確認），是模擬器重裝後的狀態問題，不是程式造成。之後重裝 App 遇到小工具消失，先重開模擬器。
