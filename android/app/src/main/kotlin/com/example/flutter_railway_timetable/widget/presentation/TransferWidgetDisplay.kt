package com.example.flutter_railway_timetable.widget.presentation

import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStationsError
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState

// 轉乘小工具同一時間只在其中一個畫面；判斷不依賴 Glance，方便單元測試。
internal sealed interface TransferScreen {
    data class EndStationPicker(
        val isFrom: Boolean,
        val system: String,
        val selectedId: String?,
    ) : TransferScreen

    // message 不是 null 時沒有膠囊可以選，改顯示這句。
    data class TransferStationPicker(
        val options: List<TransferStationOption>,
        val message: String?,
        val canRetry: Boolean,
    ) : TransferScreen

    data object Unset : TransferScreen
}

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
        // 班次畫面還沒做，三站選齊後也先留在未設定畫面。
        null -> TransferScreen.Unset
    }
}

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
    system: String,
    stations: List<PickerStation>,
): List<PickerStation> = stations.filter { it.stationId != route.transferStation?.on(system)?.id }

// 第一段的站名在前。
internal fun transferStationLabel(pair: TransferStation, direction: TransferDirection): String =
    "${pair.on(direction.firstSystem).name} : ${pair.on(direction.secondSystem).name}"

internal fun transferSystemName(system: String): String = if (system == "HSR") "高鐵" else "台鐵"

internal fun transferTitle(direction: TransferDirection): String =
    "${transferSystemName(direction.firstSystem)}轉乘${transferSystemName(direction.secondSystem)}"
