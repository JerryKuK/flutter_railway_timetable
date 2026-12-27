package com.example.flutter_railway_timetable.widget.domain.usecase

import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.PickerStationDefaults
import com.example.flutter_railway_timetable.widget.domain.repository.IWidgetStationRepository

// 與 iOS 的 GetPickerStationsUseCase 相同：回傳排好順序的選站清單。
// 資料庫讀不到或沒有資料時用 PickerStationDefaults；不足 10 站時用它補到 10 站。
class GetPickerStationsUseCase(private val repository: IWidgetStationRepository) {

    suspend fun execute(system: String): List<PickerStation> {
        return try {
            val db = repository.getStations(system)
            when {
                db.isEmpty() -> PickerStationDefaults.stations(system)
                db.size < MAX_STATIONS -> {
                    val existingNames = db.map { it.name }.toSet()
                    val extras = PickerStationDefaults.stations(system)
                        .filter { it.name !in existingNames }
                    (db + extras).take(MAX_STATIONS)
                }
                else -> db
            }
        } catch (_: Exception) {
            PickerStationDefaults.stations(system)
        }
    }

    private companion object {
        const val MAX_STATIONS = 10
    }
}
