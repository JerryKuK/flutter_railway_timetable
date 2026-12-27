package com.example.flutter_railway_timetable.widget.data.room

import androidx.room.Dao
import androidx.room.Query

// 唯讀的 DAO。寫入由 Flutter App 用 Drift 負責；兩邊用的都是
// <dataDir>/databases/widget_stations.db（Room 預設的位置，
// 經 MainActivity 的 getAppGroupDir 告訴 Flutter）。
@Dao
interface WidgetStationDao {
    @Query("SELECT * FROM widget_stations WHERE system = :system ORDER BY sort_order ASC")
    suspend fun getAll(system: String): List<WidgetStationEntity>
}
