package com.example.flutter_railway_timetable.widget.data.room

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase

// 開啟 Flutter App 用 Drift 寫的 SQLite 檔；這邊只讀不寫（DAO 只有查詢）。
// Activity 與 Glance 的 receiver 是同一個 UID、共用同一個資料目錄，所以路徑相同。
// 刻意不開 fallbackToDestructiveMigration：Room 發現結構不符時要直接報錯，
// 不可以把 Flutter 那邊寫的資料清掉。
@Database(entities = [WidgetStationEntity::class], version = 1, exportSchema = false)
abstract class WidgetStationRoomDatabase : RoomDatabase() {

    abstract fun widgetStationDao(): WidgetStationDao

    companion object {
        private const val DB_NAME = "widget_stations.db"

        @Volatile private var INSTANCE: WidgetStationRoomDatabase? = null

        fun getInstance(context: Context): WidgetStationRoomDatabase =
            INSTANCE ?: synchronized(this) {
                INSTANCE ?: Room.databaseBuilder(
                    context.applicationContext,
                    WidgetStationRoomDatabase::class.java,
                    DB_NAME
                )
                    .build()
                    .also { INSTANCE = it }
            }
    }
}
