package com.example.flutter_railway_timetable.widget.presentation

import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStationsError
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetStation
import org.junit.Assert.assertEquals
import org.junit.Test

class TransferWidgetDisplayTest {

    private val songshan = WidgetStation("0990", "松山")
    private val chiayi = WidgetStation("1050", "嘉義")

    @Test
    fun `路線不完整時是未設定畫面`() {
        assertEquals(TransferScreen.Unset, transferScreen(TransferWidgetState()))
        assertEquals(
            TransferScreen.Unset,
            transferScreen(TransferWidgetState(TransferRoute(from = songshan, to = chiayi))),
        )
    }

    @Test
    fun `選站畫面開著時，出發站選第一段的鐵路系統、到達站選第二段的，並標出目前選的站`() {
        val traToThsr = TransferRoute(TransferDirection.TRA_TO_THSR, from = songshan, to = chiayi)

        assertEquals(
            TransferScreen.EndStationPicker(isFrom = true, system = "TR", selectedId = "0990"),
            transferScreen(TransferWidgetState(traToThsr, TransferPicker.FROM)),
        )
        assertEquals(
            TransferScreen.EndStationPicker(isFrom = false, system = "HSR", selectedId = "1050"),
            transferScreen(TransferWidgetState(traToThsr, TransferPicker.TO)),
        )
    }

    @Test
    fun `高鐵轉乘台鐵時出發站選高鐵、到達站選台鐵，還沒選就不標`() {
        val thsrToTra = TransferRoute(TransferDirection.THSR_TO_TRA)

        assertEquals(
            TransferScreen.EndStationPicker(isFrom = true, system = "HSR", selectedId = null),
            transferScreen(TransferWidgetState(thsrToTra, TransferPicker.FROM)),
        )
        assertEquals(
            TransferScreen.EndStationPicker(isFrom = false, system = "TR", selectedId = null),
            transferScreen(TransferWidgetState(thsrToTra, TransferPicker.TO)),
        )
    }

    private val taipei = TransferStation(WidgetStation("1000", "臺北"), WidgetStation("1000", "台北"))
    private val hsinchu = TransferStation(WidgetStation("1194", "六家"), WidgetStation("1030", "新竹"))

    private fun transferStationPicker(state: TransferWidgetState) =
        transferScreen(state.copy(picker = TransferPicker.TRANSFER_STATION)) as TransferScreen.TransferStationPicker

    @Test
    fun `選轉乘站的膠囊照存下的順序，第一段的站名在前，標出目前選的那一對`() {
        val state = TransferWidgetState(
            route = TransferRoute(transferStation = hsinchu),
            transferStations = listOf(taipei, hsinchu),
        )

        assertEquals(
            TransferScreen.TransferStationPicker(
                options = listOf(
                    TransferStationOption(taipei, "臺北 : 台北", isSelected = false),
                    TransferStationOption(hsinchu, "六家 : 新竹", isSelected = true),
                ),
                message = null,
                canRetry = false,
            ),
            transferStationPicker(state),
        )
        assertEquals(
            listOf("台北 : 臺北", "新竹 : 六家"),
            transferStationPicker(state.copy(route = state.route.reversed())).options.map { it.label },
        )
    }

    @Test
    fun `轉乘站最多列 8 對`() {
        val pairs = (1..9).map { TransferStation(WidgetStation("t$it", "台$it"), WidgetStation("h$it", "高$it")) }

        val options = transferStationPicker(TransferWidgetState(transferStations = pairs)).options

        assertEquals(pairs.take(8), options.map { it.station })
    }

    @Test
    fun `轉乘站清單沒有東西可以選時顯示原因，載入失敗才能重試`() {
        assertEquals(
            TransferScreen.TransferStationPicker(emptyList(), "轉乘站載入失敗", canRetry = true),
            transferStationPicker(TransferWidgetState(transferStationsError = TransferStationsError.LOAD_FAILED)),
        )
        assertEquals(
            TransferScreen.TransferStationPicker(emptyList(), "請先開啟 App", canRetry = false),
            transferStationPicker(TransferWidgetState(transferStationsError = TransferStationsError.NO_BASE_URL)),
        )
        assertEquals(
            TransferScreen.TransferStationPicker(emptyList(), "載入中…", canRetry = false),
            transferStationPicker(TransferWidgetState()),
        )
    }

    @Test
    fun `選出發站與到達站的清單拿掉轉乘站在那一側的車站`() {
        val route = TransferRoute(TransferDirection.TRA_TO_THSR, transferStation = hsinchu)
        val traStations = listOf(
            PickerStation("臺北", "1000", "TR", 0),
            PickerStation("浮洲", "1030", "TR", 1),
            PickerStation("六家", "1194", "TR", 2),
        )
        val thsrStations = listOf(
            PickerStation("台北", "1000", "HSR", 0),
            PickerStation("新竹", "1030", "HSR", 1),
        )

        // 台鐵浮洲與高鐵新竹代碼都是 1030，只有同一側的才拿掉。
        assertEquals(listOf("臺北", "浮洲"), selectableStations(route, "TR", traStations).map { it.name })
        assertEquals(listOf("台北"), selectableStations(route, "HSR", thsrStations).map { it.name })
        assertEquals(traStations, selectableStations(TransferRoute(), "TR", traStations))
    }

    @Test
    fun `標題寫明轉乘方向`() {
        assertEquals("台鐵轉乘高鐵", transferTitle(TransferDirection.TRA_TO_THSR))
        assertEquals("高鐵轉乘台鐵", transferTitle(TransferDirection.THSR_TO_TRA))
    }
}
