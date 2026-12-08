# 桌面小工具在原生端直接向 TDX 抓班次

桌面小工具更新時 Flutter 引擎不在執行：iOS 是獨立的 Extension 程序，Android 是沒有啟動引擎的 receiver。所以 iOS（Swift）與 Android（Kotlin）各自實作一套精簡的分層與 TDX 用戶端，使用者按「查詢」時不必開啟 App 就能抓到班次。

## Consequences

抓班次、認證、票種對應的邏輯在 Flutter、iOS、Android 各有一份，行為變更要三邊同步。
