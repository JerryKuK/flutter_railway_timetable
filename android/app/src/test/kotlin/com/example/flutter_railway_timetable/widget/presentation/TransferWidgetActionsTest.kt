package com.example.flutter_railway_timetable.widget.presentation

import androidx.glance.action.actionParametersOf
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsTR
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetStation
import com.example.flutter_railway_timetable.widget.testutil.InMemorySharedPreferences
import com.example.flutter_railway_timetable.widget.testutil.contextWith
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class TransferWidgetActionsTest {

    private val context = contextWith()

    private val songshan = WidgetStation("0990", "松山")
    private val chiayi = WidgetStation("1050", "嘉義")

    private fun selectParams(station: WidgetStation, isFrom: Boolean) = actionParametersOf(
        ActionKeys.stationId to station.id,
        ActionKeys.stationName to station.name,
        ActionKeys.isFrom to isFrom,
    )

    @Test
    fun `一開始是台鐵轉乘高鐵、三站都還沒選、沒有開選站畫面`() {
        assertEquals(
            TransferWidgetState(
                route = TransferRoute(
                    direction = TransferDirection.TRA_TO_THSR,
                    from = null,
                    transferStation = null,
                    to = null,
                ),
                picker = null,
            ),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `選出發站後存下出發站並關閉選站畫面`() {
        TransferWidgetPrefs.save(context, TransferWidgetState(picker = TransferPicker.FROM))

        TransferSelectStationAction.applyStationSelection(context, selectParams(songshan, isFrom = true))

        assertEquals(
            TransferWidgetState(route = TransferRoute(from = songshan)),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `選出到達站後存下到達站並關閉選站畫面，出發站不變`() {
        TransferWidgetPrefs.save(
            context,
            TransferWidgetState(TransferRoute(from = songshan), TransferPicker.TO),
        )

        TransferSelectStationAction.applyStationSelection(context, selectParams(chiayi, isFrom = false))

        assertEquals(
            TransferWidgetState(route = TransferRoute(from = songshan, to = chiayi)),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `點出發站或到達站那一列就開啟對應的選站畫面，不改任何站`() {
        val route = TransferRoute(from = songshan, to = chiayi)
        TransferWidgetPrefs.save(context, TransferWidgetState(route))

        TransferPicker.entries.forEach { picker ->
            TransferShowPickerAction.applyShowPicker(
                context,
                actionParametersOf(ActionKeys.mode to picker.name),
            )

            assertEquals(TransferWidgetState(route, picker), TransferWidgetPrefs.load(context))
        }
    }

    @Test
    fun `關閉選站畫面不改任何站`() {
        val route = TransferRoute(from = songshan, to = chiayi)
        TransferWidgetPrefs.save(context, TransferWidgetState(route, TransferPicker.TO))

        TransferDismissPickerAction.applyDismiss(context)

        assertEquals(TransferWidgetState(route), TransferWidgetPrefs.load(context))
    }

    @Test
    fun `反向後轉乘方向切換、出發站與到達站互換、轉乘站不變`() {
        val xinwuri = TransferStation(
            tra = WidgetStation("3340", "新烏日"),
            thsr = WidgetStation("1040", "台中"),
        )
        TransferWidgetPrefs.save(
            context,
            TransferWidgetState(TransferRoute(TransferDirection.TRA_TO_THSR, songshan, xinwuri, chiayi)),
        )

        TransferReverseAction.applyReverse(context)

        assertEquals(
            TransferWidgetState(TransferRoute(TransferDirection.THSR_TO_TRA, chiayi, xinwuri, songshan)),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `三站都還沒選時也能反向，再按一次就回到原本的轉乘方向`() {
        TransferReverseAction.applyReverse(context)
        assertEquals(
            TransferRoute(direction = TransferDirection.THSR_TO_TRA),
            TransferWidgetPrefs.load(context).route,
        )

        TransferReverseAction.applyReverse(context)
        assertEquals(
            TransferRoute(direction = TransferDirection.TRA_TO_THSR),
            TransferWidgetPrefs.load(context).route,
        )
    }

    @Test
    fun `所有操作只寫 transfer_widget_ 開頭的 key，台鐵與高鐵的狀態不變`() {
        val prefs = InMemorySharedPreferences()
        val context = contextWith(prefs)
        WidgetPrefsTR.saveRoute(context, WidgetRoute.defaultFor("TR"))
        WidgetPrefsTR.savePickerMode(context, "from")
        WidgetPrefsHSR.saveRoute(context, WidgetRoute.defaultFor("HSR"))
        WidgetPrefsHSR.savePickerMode(context, "to")
        val before = prefs.all.toMap()

        TransferShowPickerAction.applyShowPicker(
            context,
            actionParametersOf(ActionKeys.mode to TransferPicker.FROM.name),
        )
        TransferSelectStationAction.applyStationSelection(context, selectParams(songshan, isFrom = true))
        TransferSelectStationAction.applyStationSelection(context, selectParams(chiayi, isFrom = false))
        TransferReverseAction.applyReverse(context)
        TransferDismissPickerAction.applyDismiss(context)

        val (transfer, others) = prefs.all.toMap().entries.partition { it.key.startsWith("transfer_widget_") }
        assertEquals(before, others.associate { it.toPair() })
        assertTrue(transfer.isNotEmpty())
    }
}
