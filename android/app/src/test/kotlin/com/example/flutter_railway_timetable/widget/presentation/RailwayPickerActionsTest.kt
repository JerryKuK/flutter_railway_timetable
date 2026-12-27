package com.example.flutter_railway_timetable.widget.presentation

import androidx.glance.action.actionParametersOf
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsTR
import com.example.flutter_railway_timetable.widget.domain.entity.RailwayWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.StationPickerMode
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.testutil.contextWith
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

// 台鐵／高鐵小工具開選站畫面、選站、關選站畫面之後存下的狀態。
class RailwayPickerActionsTest {

    // 沒有存後端網址：這三個操作都不向後端查詢。
    private val context = contextWith()

    private val taipeiToKaohsiung = WidgetRoute("臺北", "1000", "高雄", "4400", "TR")
    private val oldTrain = WidgetSchedule("06:00", "10:00", "自強", "#101")

    private fun station(name: String, id: String, isFrom: Boolean) = actionParametersOf(
        ActionKeys.stationName to name,
        ActionKeys.stationId to id,
        ActionKeys.isFrom to isFrom,
    )

    @Test
    fun `開選站畫面：記下正在選的是出發站還是到達站，沒帶時當成出發站`() {
        ShowPickerAction.applyShowPicker(context, actionParametersOf(ActionKeys.mode to "to"))
        HSRShowPickerAction.applyShowPicker(context, actionParametersOf())

        assertEquals(StationPickerMode.TO, WidgetPrefsTR.load(context).picker)
        assertEquals(StationPickerMode.FROM, WidgetPrefsHSR.load(context).picker)
    }

    @Test
    fun `關選站畫面：其他都不變，另一個鐵路系統的選站畫面不受影響`() {
        val before = RailwayWidgetState(
            route = taipeiToKaohsiung,
            picker = StationPickerMode.FROM,
            schedules = listOf(oldTrain),
            lastUpdate = "07:00",
        )
        WidgetPrefsTR.update(context) { before }
        WidgetPrefsHSR.update(context) { it.copy(picker = StationPickerMode.TO) }

        DismissPickerAction.applyDismiss(context)

        assertEquals(before.copy(picker = null), WidgetPrefsTR.load(context))
        assertEquals(StationPickerMode.TO, WidgetPrefsHSR.load(context).picker)

        HSRDismissPickerAction.applyDismiss(context)

        assertNull(WidgetPrefsHSR.load(context).picker)
    }

    @Test
    fun `台鐵選出發站：換掉出發站、到達站不變，清空班次與錯誤並關閉選站畫面，更新時間不動`() {
        WidgetPrefsTR.update(context) {
            RailwayWidgetState(
                route = taipeiToKaohsiung,
                picker = StationPickerMode.FROM,
                schedules = listOf(oldTrain),
                lastError = "ERR_QUERY_FAILED",
                lastUpdate = "07:00",
            )
        }

        SelectStationAction.applyStationSelection(context, station("臺中", "3300", isFrom = true))

        assertEquals(
            RailwayWidgetState(route = WidgetRoute("臺中", "3300", "高雄", "4400", "TR"), lastUpdate = "07:00"),
            WidgetPrefsTR.load(context),
        )
        assertEquals(RailwayWidgetState(), WidgetPrefsHSR.load(context))
    }

    @Test
    fun `高鐵還沒存過路線時選到達站：從預設路線換掉到達站，台鐵的資料不受影響`() {
        WidgetPrefsTR.update(context) { it.copy(picker = StationPickerMode.FROM) }

        HSRSelectStationAction.applyStationSelection(context, station("臺中", "1040", isFrom = false))

        assertEquals(
            RailwayWidgetState(route = WidgetRoute("臺北", "1000", "臺中", "1040", "HSR")),
            WidgetPrefsHSR.load(context),
        )
        assertEquals(RailwayWidgetState(picker = StationPickerMode.FROM), WidgetPrefsTR.load(context))
    }

    @Test
    fun `少了站名或代碼時什麼都不做`() {
        WidgetPrefsHSR.update(context) { it.copy(picker = StationPickerMode.TO, schedules = listOf(oldTrain)) }
        val before = WidgetPrefsHSR.load(context)

        HSRSelectStationAction.applyStationSelection(context, actionParametersOf(ActionKeys.stationId to "1040"))
        HSRSelectStationAction.applyStationSelection(context, actionParametersOf(ActionKeys.stationName to "臺中"))

        assertEquals(before, WidgetPrefsHSR.load(context))
    }
}
