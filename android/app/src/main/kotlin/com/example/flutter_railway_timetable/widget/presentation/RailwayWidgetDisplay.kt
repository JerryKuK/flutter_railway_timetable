package com.example.flutter_railway_timetable.widget.presentation

import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.RailwayWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.StationPickerMode
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule

// 台鐵／高鐵小工具同一時間只在其中一個畫面；判斷不依賴 Glance，方便單元測試。
internal sealed interface RailwayScreen {
    // isFrom 是選站時帶回給入口類別的參數。
    data class Picker(
        val title: String,
        val isFrom: Boolean,
        val options: List<RailwayStationOption>,
        // 頁尾的另一站：「到達」或「出發」，後面接站名。
        val otherLabel: String,
        val otherName: String,
    ) : RailwayScreen

    // updatedLabel 是 null 就不顯示；message 是沒有班次時的提示或錯誤字樣，有班次時是 null。
    data class Timetable(
        val fromName: String,
        val toName: String,
        val updatedLabel: String?,
        val trains: List<WidgetSchedule>,
        val message: String?,
    ) : RailwayScreen
}

// 選站畫面上的一個膠囊。
internal data class RailwayStationOption(val station: PickerStation, val isSelected: Boolean)

// 還沒選過車站時用 system 的預設路線。
internal fun railwayScreen(
    state: RailwayWidgetState,
    system: String,
    stations: List<PickerStation>,
): RailwayScreen {
    val route = state.route ?: WidgetRoute.defaultFor(system)
    return when (state.picker) {
        StationPickerMode.FROM -> RailwayScreen.Picker(
            title = "選擇出發站",
            isFrom = true,
            options = stations.map { RailwayStationOption(it, it.name == route.fromName) },
            otherLabel = "到達",
            otherName = route.toName,
        )
        StationPickerMode.TO -> RailwayScreen.Picker(
            title = "選擇到達站",
            isFrom = false,
            options = stations.map { RailwayStationOption(it, it.name == route.toName) },
            otherLabel = "出發",
            otherName = route.fromName,
        )
        null -> RailwayScreen.Timetable(
            fromName = route.fromName,
            toName = route.toName,
            updatedLabel = state.lastUpdate?.let { "更新 $it" },
            trains = state.schedules,
            message = when {
                state.schedules.isNotEmpty() -> null
                state.lastError != null -> WidgetErrorText.display(state.lastError)
                else -> "點站名選路線，再按查詢"
            },
        )
    }
}
