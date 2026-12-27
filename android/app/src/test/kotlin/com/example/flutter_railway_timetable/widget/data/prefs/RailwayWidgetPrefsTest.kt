package com.example.flutter_railway_timetable.widget.data.prefs

import android.content.Context
import com.example.flutter_railway_timetable.widget.domain.entity.RailwayWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.StationPickerMode
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.testutil.contextWith
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Test

// 台鐵／高鐵小工具的狀態存在哪些 key、什麼格式。
class RailwayWidgetPrefsTest {

    private val context = contextWith()
    private val raw = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    private val trRoute = WidgetRoute("臺北", "1000", "高雄", "4400", "TR")
    private val hsrRoute = WidgetRoute("臺北", "1000", "左營", "1070", "HSR")

    @Test
    fun `舊版照原本格式存的五個 key，讀成一個狀態`() {
        raw.edit()
            .putString(
                "hsr_widget_route",
                """{"fromName":"臺北","fromId":"1000","toName":"左營","toId":"1070","system":"HSR"}""",
            )
            .putString("hsr_widget_picker_mode", "to")
            .putString("hsr_widget_schedules", """[{"dep":"09:06","arr":"11:09","type":"","num":"#617"}]""")
            .putString("hsr_widget_last_error", "ERR_QUERY_FAILED")
            .putString("hsr_widget_last_update", "07:30")
            .apply()

        assertEquals(
            RailwayWidgetState(
                route = hsrRoute,
                picker = StationPickerMode.TO,
                schedules = listOf(WidgetSchedule("09:06", "11:09", "", "#617")),
                lastError = "ERR_QUERY_FAILED",
                lastUpdate = "07:30",
            ),
            WidgetPrefsHSR.load(context),
        )
        assertEquals(RailwayWidgetState(), WidgetPrefsTR.load(context))
    }

    @Test
    fun `選站模式存的是 home 或認不得的字串時，選站畫面是關著的`() {
        for (stored in listOf("home", "sideways")) {
            raw.edit().putString("widget_picker_mode", stored).apply()
            assertNull(WidgetPrefsTR.load(context).picker)
        }
    }

    @Test
    fun `改狀態：台鐵的 key 沒有前綴，五個 key 的格式不變，高鐵的 key 不會被寫到`() {
        WidgetPrefsTR.update(context) {
            it.copy(
                route = trRoute,
                picker = StationPickerMode.FROM,
                schedules = listOf(WidgetSchedule("10:00", "14:00", "自強", "#152")),
                lastError = "ERR_NO_BASE_URL",
                lastUpdate = "08:42",
            )
        }

        val route = JSONObject(raw.getString("widget_route", null)!!)
        assertEquals(
            listOf("臺北", "1000", "高雄", "4400", "TR"),
            listOf("fromName", "fromId", "toName", "toId", "system").map(route::getString),
        )
        assertEquals("from", raw.getString("widget_picker_mode", null))
        val schedule = JSONArray(raw.getString("widget_schedules", null)!!).getJSONObject(0)
        assertEquals(listOf("10:00", "14:00", "自強", "#152"), listOf("dep", "arr", "type", "num").map(schedule::getString))
        assertEquals("ERR_NO_BASE_URL", raw.getString("widget_last_error", null))
        assertEquals("08:42", raw.getString("widget_last_update", null))
        assertFalse(raw.all.keys.any { it.startsWith("hsr_") })
    }

    @Test
    fun `改狀態：高鐵的五個 key 都以 hsr_ 開頭，台鐵的 key 不會被寫到`() {
        WidgetPrefsHSR.update(context) {
            it.copy(
                route = hsrRoute,
                picker = StationPickerMode.TO,
                schedules = listOf(WidgetSchedule("09:06", "11:09", "", "#617")),
                lastError = "ERR_QUERY_FAILED",
                lastUpdate = "07:30",
            )
        }

        assertEquals(
            setOf(
                "hsr_widget_route",
                "hsr_widget_picker_mode",
                "hsr_widget_schedules",
                "hsr_widget_last_error",
                "hsr_widget_last_update",
            ),
            raw.all.keys,
        )
        assertEquals("左營", JSONObject(raw.getString("hsr_widget_route", null)!!).getString("toName"))
        assertEquals("#617", JSONArray(raw.getString("hsr_widget_schedules", null)!!).getJSONObject(0).getString("num"))
        assertEquals("07:30", raw.getString("hsr_widget_last_update", null))
    }

    @Test
    fun `只寫有改到的 key：開選站畫面不會重寫路線、班次、錯誤與更新時間`() {
        WidgetPrefsHSR.update(context) { it.copy(picker = StationPickerMode.FROM) }

        assertEquals(setOf("hsr_widget_picker_mode"), raw.all.keys)
    }

    @Test
    fun `把錯誤改回沒有值時 key 被拿掉，選站畫面關著時存 home`() {
        WidgetPrefsHSR.update(context) { it.copy(picker = StationPickerMode.TO, lastError = "ERR_QUERY_FAILED") }

        WidgetPrefsHSR.update(context) { it.copy(picker = null, lastError = null) }

        assertEquals("home", raw.getString("hsr_widget_picker_mode", null))
        assertFalse(raw.contains("hsr_widget_last_error"))
    }
}
