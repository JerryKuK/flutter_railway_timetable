package com.example.flutter_railway_timetable.widget.domain.entity

// 名稱（name）與 PickerStation.system 的值相同。
enum class RailwaySystem { TR, HSR }

// 轉乘方向：決定第一段與第二段各是哪個鐵路系統。
enum class TransferDirection(val firstSystem: RailwaySystem, val secondSystem: RailwaySystem) {
    TRA_TO_THSR(RailwaySystem.TR, RailwaySystem.HSR),
    THSR_TO_TRA(RailwaySystem.HSR, RailwaySystem.TR);

    val opposite: TransferDirection
        get() = if (this == TRA_TO_THSR) THSR_TO_TRA else TRA_TO_THSR
}

data class TransferSideStation(val id: String, val name: String)

// 轉乘站是一對車站；兩個鐵路系統的代碼會撞號，所以兩側分開存。
data class TransferStation(val tra: TransferSideStation, val thsr: TransferSideStation) {
    // 某個鐵路系統那一側的車站。
    fun on(system: RailwaySystem): TransferSideStation = when (system) {
        RailwaySystem.TR -> tra
        RailwaySystem.HSR -> thsr
    }
}

// 車站是 null 表示還沒選。
data class TransferRoute(
    val direction: TransferDirection = TransferDirection.TRA_TO_THSR,
    val from: TransferSideStation? = null,
    val transferStation: TransferStation? = null,
    val to: TransferSideStation? = null,
) {
    val isComplete: Boolean
        get() = from != null && transferStation != null && to != null

    // 反向：出發站與到達站互換，轉乘站不變。
    fun reversed() = copy(direction = direction.opposite, from = to, to = from)

    // 換轉乘站：出發站或到達站正好是新的那一對在同一側的車站時，清成還沒選。
    fun withTransferStation(pair: TransferStation) = copy(
        from = from?.takeIf { it.id != pair.on(direction.firstSystem).id },
        transferStation = pair,
        to = to?.takeIf { it.id != pair.on(direction.secondSystem).id },
    )
}

// 第一段的一班車，與轉乘站接得上的第二段（可能一班都沒有）。
data class TransferTrain(val firstLeg: WidgetSchedule, val connections: List<TransferConnection>)

// 轉乘分鐘數直接用後端的值。
data class TransferConnection(val secondLeg: WidgetSchedule, val transferMinutes: Int)

// 取班次成功的結果：一趟行程，或查不到的種類。
sealed interface TransferSearchResult

data class TransferJourney(
    val firstLeg: WidgetSchedule,
    val secondLeg: WidgetSchedule,
    val transferMinutes: Int,
    // 查詢的那一天，yyyy-MM-dd。
    val serviceDate: String,
) : TransferSearchResult {
    // 全程幾分鐘；到站時間比出發早就是跨過午夜。
    val totalMinutes: Int
        get() {
            val minutes = minuteOfDay(secondLeg.arr) - minuteOfDay(firstLeg.dep)
            return if (minutes < 0) minutes + 24 * 60 else minutes
        }

    private fun minuteOfDay(hourMinute: String): Int {
        val (hour, minute) = hourMinute.split(":").map(String::toInt)
        return hour * 60 + minute
    }
}

enum class TransferNotFound : TransferSearchResult { NO_CONNECTION, NO_TRAINS }

// 開著的選站畫面在選哪一站。
enum class TransferPicker { FROM, TRANSFER_STATION, TO }

// 轉乘站清單沒有東西可以顯示的原因。
enum class TransferStationsError { NO_BASE_URL, LOAD_FAILED }

// 轉乘小工具存下的全部狀態；預設值就是剛加到主畫面的樣子。
data class TransferWidgetState(
    val route: TransferRoute = TransferRoute(),
    val picker: TransferPicker? = null,
    val transferStations: List<TransferStation> = emptyList(),
    val transferStationsError: TransferStationsError? = null,
    // 目前路線上次取到的結果；null 是還沒取到。
    val result: TransferSearchResult? = null,
    // WidgetErrorText 的錯誤碼；失敗時 result 與 updatedAt 都不動。
    val error: String? = null,
    // 上次成功取到班次的時間，HH:mm（ADR-0006）。
    val updatedAt: String? = null,
    // 按了「設定」還沒按「顯示班次」；這段期間不取班次。
    val isInRouteSetup: Boolean = false,
    // 最後一次發出、還在等的取班次與取轉乘站清單；只有它可以寫回結果，寫完清成 null。
    val journeyRequestId: String? = null,
    val transferStationsRequestId: String? = null,
) {
    // 換路線：關掉選站畫面，並清掉屬於舊路線的結果、錯誤與還在等的取班次；路線不完整就離開路線設定。
    fun withRoute(route: TransferRoute) = copy(
        route = route,
        picker = null,
        result = null,
        error = null,
        journeyRequestId = null,
        isInRouteSetup = isInRouteSetup && route.isComplete,
    )
}
