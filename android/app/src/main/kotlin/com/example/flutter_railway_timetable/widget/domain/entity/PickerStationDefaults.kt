package com.example.flutter_railway_timetable.widget.domain.entity

// 與 iOS 的 PickerStationDefaults 相同。代碼必須一致，因為兩個平台讀的是
// 同一種由 Drift 寫出來的 widget_stations.db。
object PickerStationDefaults {

    private val tr = listOf(
        "臺北" to "1000", "板橋" to "1020", "桃園" to "1080", "新竹" to "1210",
        "臺中" to "3300", "臺南" to "4220", "高雄" to "4400", "花蓮" to "7000",
        "臺東" to "6000", "基隆" to "0900",
    )

    // 高鐵 12 站，由北到南。與 iOS 的 PickerStationDefaults.stations(for: "HSR") 相同，
    // 也符合 ios-hsr-widget spec 的要求：高鐵的選站清單不依最近查過的路線重排。
    private val hsr = listOf(
        "南港" to "0990", "臺北" to "1000", "板橋" to "1010", "桃園" to "1020",
        "新竹" to "1030", "苗栗" to "1035", "臺中" to "1040", "彰化" to "1043",
        "雲林" to "1047", "嘉義" to "1050", "臺南" to "1060", "左營" to "1070",
    )

    fun stations(system: String): List<PickerStation> {
        val pairs = if (system == "HSR") hsr else tr
        return pairs.mapIndexed { i, (name, id) ->
            PickerStation(name = name, stationId = id, system = system, sortOrder = i)
        }
    }
}
