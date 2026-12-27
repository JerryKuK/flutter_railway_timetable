package com.example.flutter_railway_timetable.widget.presentation

import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.RailwayWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.StationPickerMode
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import org.junit.Assert.assertEquals
import org.junit.Test

// 台鐵／高鐵小工具的顯示判斷：已存的狀態決定顯示什麼。
class RailwayWidgetDisplayTest {

    private val taipeiToTaichung = WidgetRoute("臺北", "1000", "臺中", "3300", "TR")
    private val train = WidgetSchedule("08:15", "12:10", "自強", "#171")

    private fun stations(vararg names: String) =
        names.mapIndexed { index, name -> PickerStation(name, "id-$index", "TR", index) }

    private fun timetable(state: RailwayWidgetState, system: String = "TR") =
        railwayScreen(state, system, emptyList()) as RailwayScreen.Timetable

    @Test
    fun `還沒選過車站時顯示預設路線`() {
        assertEquals("臺北" to "高雄", timetable(RailwayWidgetState(), "TR").let { it.fromName to it.toName })
        assertEquals("臺北" to "左營", timetable(RailwayWidgetState(), "HSR").let { it.fromName to it.toName })
    }

    @Test
    fun `還沒查過時顯示存著的路線與按查詢的提示，不顯示更新時間`() {
        assertEquals(
            RailwayScreen.Timetable(
                fromName = "臺北",
                toName = "臺中",
                updatedLabel = null,
                trains = emptyList(),
                message = "點站名選路線，再按查詢",
            ),
            railwayScreen(RailwayWidgetState(route = taipeiToTaichung), "TR", emptyList()),
        )
    }

    @Test
    fun `查詢失敗時顯示錯誤碼對應的字樣`() {
        val expected = mapOf(
            "ERR_NO_BASE_URL" to "請先開啟 App",
            "ERR_DATE_UNAVAILABLE" to "這天的時刻表尚未提供",
            "ERR_QUERY_FAILED" to "查詢失敗，請稍後再試",
        )
        for ((code, message) in expected) {
            assertEquals(message, timetable(RailwayWidgetState(lastError = code)).message)
        }
    }

    @Test
    fun `有班次時顯示班次，不顯示提示，就算同時存著錯誤`() {
        val shown = timetable(RailwayWidgetState(schedules = listOf(train), lastError = "ERR_QUERY_FAILED"))

        assertEquals(listOf(train), shown.trains)
        assertEquals(null, shown.message)
    }

    @Test
    fun `存著更新時間時顯示「更新 HH：mm」`() {
        assertEquals("更新 08:02", timetable(RailwayWidgetState(lastUpdate = "08:02")).updatedLabel)
    }

    @Test
    fun `選出發站：站名與出發站相同的標成選中，頁尾顯示到達站`() {
        val list = stations("臺北", "板橋", "臺中")

        assertEquals(
            RailwayScreen.Picker(
                title = "選擇出發站",
                isFrom = true,
                options = listOf(
                    RailwayStationOption(list[0], isSelected = true),
                    RailwayStationOption(list[1], isSelected = false),
                    RailwayStationOption(list[2], isSelected = false),
                ),
                otherLabel = "到達",
                otherName = "臺中",
            ),
            railwayScreen(RailwayWidgetState(taipeiToTaichung, StationPickerMode.FROM), "TR", list),
        )
    }

    @Test
    fun `選到達站：站名與到達站相同的標成選中，頁尾顯示出發站`() {
        val list = stations("臺北", "板橋", "臺中")

        val shown = railwayScreen(RailwayWidgetState(taipeiToTaichung, StationPickerMode.TO), "TR", list)
            as RailwayScreen.Picker

        assertEquals("選擇到達站", shown.title)
        assertEquals(false, shown.isFrom)
        assertEquals(listOf(false, false, true), shown.options.map { it.isSelected })
        assertEquals("出發" to "臺北", shown.otherLabel to shown.otherName)
    }

    @Test
    fun `還沒選過車站就開選站畫面：以預設路線標選中與另一站`() {
        val shown = railwayScreen(
            RailwayWidgetState(picker = StationPickerMode.TO), "HSR", stations("臺北", "臺中", "左營"),
        ) as RailwayScreen.Picker

        assertEquals(listOf(false, false, true), shown.options.map { it.isSelected })
        assertEquals("臺北", shown.otherName)
    }
}
