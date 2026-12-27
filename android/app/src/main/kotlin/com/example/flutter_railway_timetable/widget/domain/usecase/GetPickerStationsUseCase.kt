package com.example.flutter_railway_timetable.widget.domain.usecase

import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.PickerStationDefaults
import com.example.flutter_railway_timetable.widget.domain.repository.IWidgetStationRepository

// 與 iOS 的 GetPickerStationsUseCase 相同：回傳排好順序的選站清單。
// 資料庫讀不到或沒有資料時用 PickerStationDefaults；不足預設清單的站數（台鐵 10、高鐵 12）時用它補滿。
class GetPickerStationsUseCase(private val repository: IWidgetStationRepository) {

    suspend fun execute(system: String): List<PickerStation> {
        val defaults = PickerStationDefaults.stations(system)
        return try {
            val db = repository.getStations(system)
            when {
                db.isEmpty() -> defaults
                db.size < defaults.size -> {
                    val existingNames = db.map { it.name }.toSet()
                    val extras = defaults.filter { it.name !in existingNames }
                    (db + extras).take(defaults.size)
                }
                else -> db
            }
        } catch (_: Exception) {
            defaults
        }
    }
}
