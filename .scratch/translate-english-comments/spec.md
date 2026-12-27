# 程式裡的英文註解翻成繁體中文

Status: done

來自前幾輪審查「看到但沒動」的清單；使用者決定全部翻成中文，獨立一個分支，只動註解不動程式。

## 問題陳述

`CLAUDE.md` 規定程式碼註解一律用繁體中文，但三個平台還有 31 個檔留著早期寫的英文註解（Android 19、iOS 9、Flutter 3）。

## 解法

**平台範圍**：Flutter App、iOS 桌面小工具、Android 桌面小工具（含測試）。

## 驗收情境

- 這 31 個檔的英文註解都翻成繁體中文，含中文註解裡夾的英文單字（or、not），也含 Android 的建置設定、manifest 與圖示資源檔裡專案自己寫的註解；程式識別字、指令、套件與檔案名稱維持原文（例如 `build.gradle.kts` 裡只有套件名的分組標籤 Room、Retrofit + OkHttp、Coroutines）。
- 只動註解：把註解拿掉之後，每個檔與改之前一模一樣。
- 譯文要與程式現況相符。原文與現況不符的地方照現況寫：
  - 兩個平台的「取選站清單」原文寫「最多回 10 站」，實際上高鐵會回 12 站；譯文改成「不足 10 站時補到 10 站」。
  - Flutter 班次卡片的原文寫「TDX API 回的是 HH:MM」，App 已經不直接打 TDX，現在的行車時間是「3 時 42 分」這種寫法；譯文照程式實際做的寫：HH:MM 的換成 h、m 的寫法，其餘照原樣顯示。
  - Android 高鐵配色的原文寫「與 iOS 的 `RailwayPalette.hsr` 相同」，iOS 現在是 `RailwayPalette.of(.hsr)`。
  - Android 的 Room 資料庫原文寫「唯讀的 Room handle」，實際是一般方式開啟、只是 DAO 只有查詢；譯文寫「這邊只讀不寫」。
  - Android 的資料表原文寫「少了 `defaultValue`，Room 會回報結構不符」；Room 2.8.5 在這邊沒宣告預設值時不比對，譯文只寫「Room 記的預設值才與資料庫一致」。
  - Android 的 `ActionKeys` 原文寫「台鐵與高鐵共用」，轉乘小工具的參數也放在這裡；譯文寫「各個小工具的操作共用」。
  - Flutter 的預設車站原文只說要與 iOS 一致，Android 也有一份；譯文兩個平台都點名。
- 用語沿用既有註解：選站畫面的小按鈕叫「膠囊」。
- 三個平台的驗證指令都通過。

## 範圍之外

- 英文的測試名稱、字串與識別字（那些是程式不是註解）。
- Xcode 與 Flutter 範本產生的註解：檔頭、storyboard、`pubspec.yaml`、`analysis_options.yaml`、`styles.xml`、`launch_background.xml`、`RunnerTests.swift`、`AndroidManifest.xml` 裡範本附的說明，以及 `macos/`、`linux/`、`windows/` 底下的檔。
- 既有中文註解的改寫。
- 班次卡片裡處理 HH:MM 的那一段，現在的資料走不到；這次只動註解，沒有刪。
