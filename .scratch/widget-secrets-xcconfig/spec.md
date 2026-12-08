# iOS 桌面小工具的 TDX 憑證

Status: done

## 問題陳述

iOS 桌面小工具自己向 TDX 抓班次，需要 Client ID 與 Client Secret。它讀不到 Flutter 端的憑證，而憑證又不能進版控。

## 解法

開發者在本機建立一個不進版控的設定檔存放憑證，建置時注入桌面小工具，執行時由桌面小工具讀取。憑證缺少時顯示錯誤狀態而不是崩潰。README 說明設定步驟。

**平台範圍**：iOS 桌面小工具。

## 使用者故事

1. 身為開發者，我想要把 TDX 憑證放在不進版控的本機檔案，以便帳號不外洩。
2. 身為新加入的開發者，我想要照 README 在 10 分鐘內完成設定，以便桌面小工具在我的機器上能跑。
3. 身為旅客，我想要憑證沒設定好時桌面小工具顯示錯誤而不是崩潰，以便知道是設定問題。

## 驗收情境

### 以 Secrets.xcconfig 注入 TDX 憑證

- **Secrets.xcconfig 存在且包含必要鍵值**：當開發者在本機建立 `ios/RailwayWidget/Secrets.xcconfig`，則檔案含 `TDX_CLIENT_ID = <實際值>` 與 `TDX_CLIENT_SECRET = <實際值>` 兩行，且桌面小工具 target 的 Build Settings 引用這個檔。
- **Secrets.xcconfig 不入版控**：當查看 git 追蹤的檔案，則 `ios/RailwayWidget/Secrets.xcconfig` 列在 `ios/.gitignore`，不被追蹤。

### Info.plist 橋接 xcconfig 變數

- **Info.plist 包含 TDX 鍵值**：當桌面小工具 target 的 `Info.plist` 載入，則含有 `TDX_CLIENT_ID` 鍵（值為 `$(TDX_CLIENT_ID)`）與 `TDX_CLIENT_SECRET` 鍵（值為 `$(TDX_CLIENT_SECRET)`）。
- **執行時正確讀取憑證**：當桌面小工具的認證流程初始化，則從 bundle 的資訊字典取得非空的 `TDX_CLIENT_ID` 與 `TDX_CLIENT_SECRET`。
- **憑證缺失時明確錯誤**：當 `TDX_CLIENT_ID` 讀到空值、空字串或未展開的佔位值 `$(TDX_CLIENT_ID)`，則認證流程回報「缺少憑證」錯誤；按「查詢」時該錯誤被記錄成最後一次錯誤，桌面小工具顯示錯誤狀態而不崩潰。

### README 設定指引

- **README 包含 xcconfig 設定步驟**：當開發者閱讀 README 的「Widget Extension 本地設定」區段，則看到三個步驟：在 `ios/RailwayWidget/` 手動建立 `Secrets.xcconfig`、填入 TDX Client ID 與 Secret、確認 Xcode target 的 Build Settings 引用該檔。

## 實作決策

- 憑證檔：`ios/RailwayWidget/Secrets.xcconfig`，鍵為 `TDX_CLIENT_ID` 與 `TDX_CLIENT_SECRET`，列在 `ios/.gitignore`。
- 橋接方式：xcconfig 變數 → 桌面小工具的 `Info.plist` 同名鍵 → 執行時從 bundle 資訊字典讀取。
- 空值、空字串、未展開的 `$(…)` 佔位值都視為缺少憑證。

## 測試決策

沒有自動化測試；以建置後在模擬器按「查詢」能取得班次作為驗證。

## 範圍之外

CI 上的憑證注入、Flutter App 的憑證（見 `tdx-api-integration`）、Android 桌面小工具的憑證（見 `android-widget-credentials`）。

## 補充說明

由 OpenSpec 的 `widget-secrets-xcconfig` 能力規格遷移而來，原檔在 git 歷史的 `openspec/specs/`。
