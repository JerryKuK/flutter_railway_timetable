# 選站清單用共享 SQLite，Flutter 寫入、原生端唯讀

桌面小工具可選的車站清單存在 `widget_stations.db`，由 Flutter App 以 Drift 寫入並管理 schema，iOS（GRDB）與 Android（Room）只讀。選 SQLite 而不是在 key-value 儲存放 JSON 陣列，是因為 WAL 模式讓 App 寫入時桌面小工具仍可同時讀取，而且排序欄位讓「最近查過的車站排在前面」容易維護。

## Consequences

- Schema 只由 Flutter 端變更，原生端不做 migration。Android 刻意不啟用破壞式 migration：schema 對不上時丟例外，而不是清空 Flutter 寫入的資料。
- Flutter、iOS、Android 三邊的預設車站清單必須一致，變更時一起改。
