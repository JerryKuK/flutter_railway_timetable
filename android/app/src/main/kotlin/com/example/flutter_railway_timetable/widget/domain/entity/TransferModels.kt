package com.example.flutter_railway_timetable.widget.domain.entity

// 轉乘方向：決定第一段與第二段各是哪個鐵路系統（"TR" 或 "HSR"，與 PickerStation.system 相同）。
enum class TransferDirection(val firstSystem: String, val secondSystem: String) {
    TRA_TO_THSR("TR", "HSR"),
    THSR_TO_TRA("HSR", "TR");

    val opposite: TransferDirection
        get() = if (this == TRA_TO_THSR) THSR_TO_TRA else TRA_TO_THSR
}

data class WidgetStation(val id: String, val name: String)

// 轉乘站是一對車站；兩個鐵路系統的代碼會撞號，所以兩側分開存。
data class TransferStation(val tra: WidgetStation, val thsr: WidgetStation)

// 車站是 null 表示還沒選。
data class TransferRoute(
    val direction: TransferDirection = TransferDirection.TRA_TO_THSR,
    val from: WidgetStation? = null,
    val transferStation: TransferStation? = null,
    val to: WidgetStation? = null,
) {
    // 反向：出發站與到達站互換，轉乘站不變。
    fun reversed() = copy(direction = direction.opposite, from = to, to = from)
}

// 開著的選站畫面在選哪一站。
enum class TransferPicker { FROM, TO }

// 轉乘小工具存下的全部狀態；預設值就是剛加到主畫面的樣子。
data class TransferWidgetState(
    val route: TransferRoute = TransferRoute(),
    val picker: TransferPicker? = null,
)
