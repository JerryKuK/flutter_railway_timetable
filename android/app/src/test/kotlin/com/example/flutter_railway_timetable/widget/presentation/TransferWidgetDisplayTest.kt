package com.example.flutter_railway_timetable.widget.presentation

import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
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

    @Test
    fun `標題寫明轉乘方向`() {
        assertEquals("台鐵轉乘高鐵", transferTitle(TransferDirection.TRA_TO_THSR))
        assertEquals("高鐵轉乘台鐵", transferTitle(TransferDirection.THSR_TO_TRA))
    }
}
