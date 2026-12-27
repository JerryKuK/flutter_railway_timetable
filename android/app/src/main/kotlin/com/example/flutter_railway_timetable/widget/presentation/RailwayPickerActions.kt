package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.action.ActionParameters
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsBase
import com.example.flutter_railway_timetable.widget.domain.entity.RouteStation
import com.example.flutter_railway_timetable.widget.domain.entity.StationPickerMode
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute

// 台鐵與高鐵小工具共用的選站操作。入口類別各一份（ADR-0003），
// 這裡只把參數翻成對狀態的操作；都不向後端查詢（ADR-0004）。

// 沒帶是哪一站時當成出發站。
internal fun showRailwayPicker(context: Context, prefs: WidgetPrefsBase, parameters: ActionParameters) {
    val mode = if (parameters[ActionKeys.mode] == "to") StationPickerMode.TO else StationPickerMode.FROM
    prefs.update(context) { it.copy(picker = mode) }
}

internal fun dismissRailwayPicker(context: Context, prefs: WidgetPrefsBase) {
    prefs.update(context) { it.copy(picker = null) }
}

// 少了站名或代碼時什麼都不做。
internal fun selectRailwayStation(context: Context, prefs: WidgetPrefsBase, system: String, parameters: ActionParameters) {
    val station = RouteStation(
        id = parameters[ActionKeys.stationId] ?: return,
        name = parameters[ActionKeys.stationName] ?: return,
    )
    val end = if (parameters[ActionKeys.isFrom] ?: true) StationPickerMode.FROM else StationPickerMode.TO
    prefs.update(context) { it.selectStation(end, station, WidgetRoute.defaultFor(system)) }
}
