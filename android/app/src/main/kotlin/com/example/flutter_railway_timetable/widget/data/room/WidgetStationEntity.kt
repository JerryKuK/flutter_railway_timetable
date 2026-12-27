package com.example.flutter_railway_timetable.widget.data.room

import androidx.room.ColumnInfo
import androidx.room.Entity
import androidx.room.PrimaryKey

// 結構必須與 Flutter App 用 Drift 寫出來的一致（見 widget_station_database.dart）。
// 有兩處要對齊，Room 檢查結構時才不會報錯：
//
// 1. Drift 建表時 `sort_order` 帶 `DEFAULT 0`
//    （`integer().withDefault(const Constant(0))`），所以這裡也寫
//    `@ColumnInfo(defaultValue = "0")`，Room 記的預設值才與資料庫一致。
//
// 2. Drift 的 `uniqueKeys: [{name, system}]` 會變成寫在建表語句裡的
//    `UNIQUE("name","system")`，SQLite 用自動建立的索引
//    `sqlite_autoindex_widget_stations_1` 來保證唯一。Room 的 `TableInfo.read`
//    檢查時會略過 `sqlite_autoindex_*`，所以這裡不可以自己宣告 `indices = [...]`：
//    宣告了，Room 會去找一個不存在的索引。
@Entity(tableName = "widget_stations")
data class WidgetStationEntity(
    @PrimaryKey(autoGenerate = true) val id: Int = 0,
    val name: String,
    @ColumnInfo(name = "station_id") val stationId: String,
    val system: String,
    @ColumnInfo(name = "sort_order", defaultValue = "0") val sortOrder: Int = 0,
)
