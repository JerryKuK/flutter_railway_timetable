package com.example.flutter_railway_timetable.widget.presentation

import androidx.glance.action.ActionParameters

// 各個小工具的操作共用的 Glance ActionCallback 參數 key。台鐵與高鐵帶的參數相同
// （選了哪一站、選站模式），所以收在這裡，不放在其中一個操作類別上讓另一個去拿。
object ActionKeys {
    val stationName = ActionParameters.Key<String>("stationName")
    val stationId = ActionParameters.Key<String>("stationId")
    val isFrom = ActionParameters.Key<Boolean>("isFrom")
    val mode = ActionParameters.Key<String>("mode")

    // 轉乘小工具選轉乘站時，兩側的車站一起帶。
    val traStationId = ActionParameters.Key<String>("traStationId")
    val traStationName = ActionParameters.Key<String>("traStationName")
    val thsrStationId = ActionParameters.Key<String>("thsrStationId")
    val thsrStationName = ActionParameters.Key<String>("thsrStationName")
}
