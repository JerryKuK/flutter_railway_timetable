package com.example.flutter_railway_timetable.widget.domain.entity

data class WidgetSchedule(
    val dep: String,
    val arr: String,
    val type: String,
    val num: String
)

data class WidgetRoute(
    val fromName: String,
    val fromId: String,
    val toName: String,
    val toId: String,
    val system: String
) {
    // 換掉出發站或到達站，另一站不變。
    fun replacing(end: StationPickerMode, station: RouteStation): WidgetRoute = when (end) {
        StationPickerMode.FROM -> copy(fromName = station.name, fromId = station.id)
        StationPickerMode.TO -> copy(toName = station.name, toId = station.id)
    }

    companion object {
        fun defaultFor(system: String): WidgetRoute = when (system) {
            "HSR" -> WidgetRoute("臺北", "1000", "左營", "1070", "HSR")
            else -> WidgetRoute("臺北", "1000", "高雄", "4400", "TR")
        }
    }
}

// 路線上的一個車站：代碼與站名。
data class RouteStation(val id: String, val name: String)

// 選站畫面正在選哪一站。
enum class StationPickerMode { FROM, TO }

// 台鐵或高鐵桌面小工具存下來的狀態。
data class RailwayWidgetState(
    // null：還沒選過車站
    val route: WidgetRoute? = null,
    // null：選站畫面關著
    val picker: StationPickerMode? = null,
    val schedules: List<WidgetSchedule> = emptyList(),
    // WidgetErrorText 的錯誤碼；null：上次沒有失敗
    val lastError: String? = null,
    // 上次成功取到班次的 HH:mm；null：從沒成功過
    val lastUpdate: String? = null,
) {
    // 換車站：清掉舊路線的班次（ADR-0004）與錯誤；更新時間不動。
    fun withRoute(route: WidgetRoute): RailwayWidgetState =
        copy(route = route, schedules = emptyList(), lastError = null)

    // 還沒選過車站時是 system 的預設路線。
    fun routeOrDefault(system: String): WidgetRoute = route ?: WidgetRoute.defaultFor(system)

    // 選站：換掉那一站並關閉選站畫面；還沒選過車站時從 system 的預設路線換。
    fun selectStation(end: StationPickerMode, station: RouteStation, system: String): RailwayWidgetState =
        withRoute(routeOrDefault(system).replacing(end, station)).copy(picker = null)
}
