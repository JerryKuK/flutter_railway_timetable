# 桌面小工具的狀態存在 key-value 儲存，依鐵路系統加前綴

桌面小工具的路線、班次、錯誤與最後更新時間存在 iOS 的 App Group UserDefaults 與 Android 的 SharedPreferences，不放進共享的 `widget_stations.db`：那個資料庫的 schema 由 Flutter 的 Drift 管理，原生端寫入會繞過 migration。台鐵與高鐵兩個桌面小工具以 key 前綴隔離，各自保有獨立的路線與班次。

## Consequences

- 前綴在兩個平台不對稱：iOS 是 `tr_widget_*` 與 `hsr_widget_*`；Android 的台鐵沿用最早的 `widget_*`，高鐵是 `hsr_widget_*`。
- iOS 拆出前綴時，舊的無前綴 key 直接捨棄、不搬遷，因為台鐵與高鐵的車站不重疊，搬過去也用不上。
