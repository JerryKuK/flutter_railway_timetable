# Android 桌面小工具的 TDX 憑證

Status: done

## 問題陳述

Android 桌面小工具自己向 TDX 抓班次，需要 Client ID 與 Client Secret。它讀不到 Flutter 端的憑證，而憑證又不能進版控。

## 解法

開發者把憑證寫在本機不進版控的 `local.properties`，建置時注入成編譯期常數，桌面小工具執行時讀取。憑證缺少時顯示錯誤狀態而不是崩潰。README 說明設定步驟。

**平台範圍**：Android 桌面小工具。

## 使用者故事

1. 身為開發者，我想要把 TDX 憑證放在不進版控的本機檔案，以便帳號不外洩。
2. 身為新加入的開發者，我想要照 README 在 5 分鐘內完成設定，以便桌面小工具在我的機器上能跑。
3. 身為旅客，我想要憑證沒設定好時桌面小工具顯示錯誤而不是崩潰，以便知道是設定問題。

## 驗收情境

### local.properties 存放 TDX 憑證

- **local.properties 包含必要鍵值**：當開發者在本機的 `android/local.properties` 設定憑證，則檔案含 `TDX_CLIENT_ID=<實際值>` 與 `TDX_CLIENT_SECRET=<實際值>` 兩行；建置腳本讀取這個檔，注入成 `BuildConfig.TDX_CLIENT_ID` 與 `BuildConfig.TDX_CLIENT_SECRET`。
- **local.properties 不入版控**：當查看 git 追蹤的檔案，則 `android/local.properties` 列在 `android/.gitignore`（Flutter 預設已包含），不被追蹤；CI 環境以環境變數或 secrets 注入。

### BuildConfig 橋接憑證至執行期

- **BuildConfig 包含 TDX 鍵值**：當 debug 建置完成，則 `BuildConfig.TDX_CLIENT_ID` 與 `BuildConfig.TDX_CLIENT_SECRET` 為非空字串，桌面小工具的認證流程能正確取得憑證。
- **缺少憑證時 BuildConfig 為空字串**：當 `local.properties` 沒有 `TDX_CLIENT_ID`，則 `BuildConfig.TDX_CLIENT_ID` 為空字串；認證流程偵測到空值後回報錯誤碼 `ERR_NO_CREDENTIALS`，桌面小工具顯示錯誤狀態而不崩潰。

### README 設定指引

- **README 包含 Android 桌面小工具設定步驟**：當開發者閱讀 README 的「Android Widget 本地設定」區段，則看到三個步驟：開啟 `android/local.properties`、加入 `TDX_CLIENT_ID` 與 `TDX_CLIENT_SECRET`、確認 `local.properties` 已列在 `android/.gitignore`。

## 實作決策

- 憑證檔：`android/local.properties`，鍵為 `TDX_CLIENT_ID` 與 `TDX_CLIENT_SECRET`。
- 橋接方式：`local.properties` → 建置時的 `BuildConfig` 同名欄位 → 執行時讀取。
- 鍵不存在時欄位為空字串，建置仍然成功；執行時以錯誤碼 `ERR_NO_CREDENTIALS` 回報。
- 台鐵與高鐵兩個桌面小工具共用同一組憑證。

## 測試決策

以桌面小工具的認證管理為 seam，驗證空憑證時回報 `ERR_NO_CREDENTIALS`。

## 範圍之外

CI 上的憑證注入實作、Flutter App 的憑證（見 `tdx-api-integration`）、iOS 桌面小工具的憑證（見 `widget-secrets-xcconfig`）。

## 補充說明

由 OpenSpec 的 `android-widget-credentials` 能力規格遷移而來，原檔在 git 歷史的 `openspec/specs/`。
