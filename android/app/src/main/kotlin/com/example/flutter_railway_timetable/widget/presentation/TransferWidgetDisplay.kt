package com.example.flutter_railway_timetable.widget.presentation

import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.RailwaySystem
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferJourney
import com.example.flutter_railway_timetable.widget.domain.entity.TransferNotFound
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStationsError
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.util.TaipeiClock
import java.util.Locale

// 轉乘小工具同一時間只在其中一個畫面；判斷不依賴 Glance，方便單元測試。
internal sealed interface TransferScreen {
    data class EndStationPicker(
        val isFrom: Boolean,
        val system: RailwaySystem,
        val selectedId: String?,
    ) : TransferScreen

    // message 不是 null 時沒有膠囊可以選，改顯示這句。
    data class TransferStationPicker(
        val options: List<TransferStationOption>,
        val message: String?,
        val canRetry: Boolean,
    ) : TransferScreen

    data object Unset : TransferScreen

    data object RouteSetup : TransferScreen

    // 行程的欄位是 null 就不顯示。
    data class Timetable(
        val dateLabel: String?,
        val firstLeg: TransferLegRow,
        val transferLabel: String,
        val waitLabel: String?,
        val secondLeg: TransferLegRow,
        val updatedLabel: String,
        val totalLabel: String?,
    ) : TransferScreen
}

// 班次畫面的一段車程；train 是車種與車次，等連線時是「載入中…」。
// message 是查不到或失敗的文案，顯示在 train 的位置，只放在第一段。
internal data class TransferLegRow(
    val system: RailwaySystem,
    val from: String,
    val to: String,
    val dep: String?,
    val train: String?,
    val arr: String?,
    val message: String? = null,
)

internal data class TransferStationOption(
    val station: TransferStation,
    val label: String,
    val isSelected: Boolean,
)

private const val MAX_TRANSFER_STATIONS = 8

internal fun transferScreen(state: TransferWidgetState): TransferScreen {
    val route = state.route
    return when (state.picker) {
        TransferPicker.FROM ->
            TransferScreen.EndStationPicker(true, route.direction.firstSystem, route.from?.id)
        TransferPicker.TO ->
            TransferScreen.EndStationPicker(false, route.direction.secondSystem, route.to?.id)
        TransferPicker.TRANSFER_STATION -> transferStationPicker(state)
        null ->
            if (route.isComplete && state.isInRouteSetup) TransferScreen.RouteSetup
            else timetable(state) ?: TransferScreen.Unset
    }
}

// 路線不完整時回 null。
private fun timetable(state: TransferWidgetState): TransferScreen.Timetable? {
    val route = state.route
    val from = route.from ?: return null
    val pair = route.transferStation ?: return null
    val to = route.to ?: return null
    val first = route.direction.firstSystem
    val second = route.direction.secondSystem

    val message = when {
        state.error != null -> WidgetErrorText.display(state.error)
        state.result == TransferNotFound.NO_CONNECTION -> "3 小時內沒有接得上的班次"
        state.result == TransferNotFound.NO_TRAINS -> "暫無班次資料"
        else -> null
    }
    // 更新失敗時存著的還是上次的行程，要讓給錯誤文案。
    val journey = if (message == null) state.result as? TransferJourney else null

    fun legRow(system: RailwaySystem, from: String, to: String, leg: WidgetSchedule?) = TransferLegRow(
        system = system,
        from = from,
        to = to,
        dep = leg?.dep,
        train = when {
            leg != null -> trainLabel(leg)
            message == null -> "載入中…"
            else -> null
        },
        arr = leg?.arr,
    )

    return TransferScreen.Timetable(
        dateLabel = journey?.let { TaipeiClock.monthDayWeekday(it.serviceDate) },
        firstLeg = legRow(first, from.name, pair.on(first).name, journey?.firstLeg)
            .copy(message = message),
        transferLabel = transferStationLabel(pair, route.direction),
        waitLabel = journey?.let { "轉乘 ${it.transferMinutes} 分" },
        secondLeg = legRow(second, pair.on(second).name, to.name, journey?.secondLeg),
        updatedLabel = state.updatedAt?.let { "更新於 $it" } ?: "點此更新",
        totalLabel = journey?.let {
            String.format(Locale.US, "%dh %02dm", it.totalMinutes / 60, it.totalMinutes % 60)
        },
    )
}

// 台鐵車種名稱最後一組括號是車型說明，留著會把車次擠掉。
private fun trainLabel(leg: WidgetSchedule): String =
    "${leg.type.replace(Regex("\\([^()]*\\)$"), "")} ${leg.num}".trim()

private fun transferStationPicker(state: TransferWidgetState): TransferScreen.TransferStationPicker {
    val route = state.route
    val message = when (state.transferStationsError) {
        TransferStationsError.NO_BASE_URL -> WidgetErrorText.display(WidgetErrorText.ERR_NO_BASE_URL)
        TransferStationsError.LOAD_FAILED -> "轉乘站載入失敗"
        null -> if (state.transferStations.isEmpty()) "載入中…" else null
    }
    val options = if (message != null) emptyList() else state.transferStations
        .take(MAX_TRANSFER_STATIONS)
        .map { pair ->
            TransferStationOption(
                station = pair,
                label = transferStationLabel(pair, route.direction),
                // 站名可能改寫，用兩側的代碼認。
                isSelected = pair.tra.id == route.transferStation?.tra?.id &&
                    pair.thsr.id == route.transferStation.thsr.id,
            )
        }
    return TransferScreen.TransferStationPicker(
        options = options,
        message = message,
        canRetry = state.transferStationsError == TransferStationsError.LOAD_FAILED,
    )
}

// 選出發站與到達站時，拿掉目前轉乘站在那一側的車站。
internal fun selectableStations(
    route: TransferRoute,
    system: RailwaySystem,
    stations: List<PickerStation>,
): List<PickerStation> = stations.filter { it.stationId != route.transferStation?.on(system)?.id }

// 第一段的站名在前。
internal fun transferStationLabel(pair: TransferStation, direction: TransferDirection): String =
    "${pair.on(direction.firstSystem).name} : ${pair.on(direction.secondSystem).name}"

internal val RailwaySystem.displayName: String
    get() = when (this) {
        RailwaySystem.TR -> "台鐵"
        RailwaySystem.HSR -> "高鐵"
    }

// 選站畫面每列幾個膠囊，與台鐵、高鐵小工具相同。
internal val RailwaySystem.chipsPerRow: Int
    get() = when (this) {
        RailwaySystem.TR -> 5
        RailwaySystem.HSR -> 4
    }

internal fun transferTitle(direction: TransferDirection): String =
    "${direction.firstSystem.displayName}轉乘${direction.secondSystem.displayName}"
