package com.example.flutter_railway_timetable.widget.presentation

import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState

// 轉乘小工具同一時間只在其中一個畫面；判斷不依賴 Glance，方便單元測試。
internal sealed interface TransferScreen {
    data class EndStationPicker(
        val isFrom: Boolean,
        val system: String,
        val selectedId: String?,
    ) : TransferScreen

    data object Unset : TransferScreen
}

internal fun transferScreen(state: TransferWidgetState): TransferScreen {
    val route = state.route
    return when (state.picker) {
        TransferPicker.FROM ->
            TransferScreen.EndStationPicker(true, route.direction.firstSystem, route.from?.id)
        TransferPicker.TO ->
            TransferScreen.EndStationPicker(false, route.direction.secondSystem, route.to?.id)
        // 轉乘站還不能選，路線不會完整，所以選站畫面以外都是未設定。
        null -> TransferScreen.Unset
    }
}

internal fun transferSystemName(system: String): String = if (system == "HSR") "高鐵" else "台鐵"

internal fun transferTitle(direction: TransferDirection): String =
    "${transferSystemName(direction.firstSystem)}轉乘${transferSystemName(direction.secondSystem)}"
