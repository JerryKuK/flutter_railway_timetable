package com.example.flutter_railway_timetable.widget.presentation

import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsTR
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.repository.ITrainScheduleRepository
import com.example.flutter_railway_timetable.widget.testutil.contextWith
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.mockk
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Test
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

class RefreshWidgetActionTest {

    private val context = contextWith().also {
        ApiBaseUrlPrefs.save(it, "https://localhost:8443")
    }
    private val repository = mockk<ITrainScheduleRepository>()
    private val trRoute = WidgetRoute("臺北", "1000", "高雄", "4400", "TR")

    private fun atTaipei(yyyyMMddHHmmss: String) =
        SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US)
            .apply { timeZone = TimeZone.getTimeZone("Asia/Taipei") }
            .parse(yyyyMMddHHmmss)!!

    private fun anyQuery() = coEvery { repository.getSchedules(any(), any(), any(), any(), any(), any()) }

    @Test
    fun `成功時寫入台鐵的查詢結果與更新時間，清掉錯誤`() = runBlocking {
        val schedules = listOf(
            WidgetSchedule("10:00", "14:00", "自強", "#152"),
            WidgetSchedule("10:30", "14:30", "自強", "#154"),
            WidgetSchedule("11:00", "15:00", "自強", "#156"),
        )
        coEvery { repository.getSchedules("1000", "4400", "2026-05-08", "TR", "09:41", 3) } returns schedules

        RefreshWidgetAction.executeWith(context, trRoute, { repository }, atTaipei("2026-05-08 09:41:00"))

        assertEquals(schedules, WidgetPrefsTR.loadSchedules(context))
        assertEquals(trRoute, WidgetPrefsTR.loadRoute(context))
        assertEquals("09:41", WidgetPrefsTR.loadLastUpdate(context))
        assertNull(WidgetPrefsTR.loadLastError(context))
        assertNull(WidgetPrefsHSR.loadRoute(context))
    }

    @Test
    fun `跨午夜前一刻查詢時，日期與 after 取自同一個現在`() = runBlocking {
        anyQuery() returns emptyList()

        RefreshWidgetAction.executeWith(context, trRoute, { repository }, atTaipei("2026-05-08 23:59:59"))

        coVerify { repository.getSchedules("1000", "4400", "2026-05-08", "TR", "23:59", 3) }
        coVerify { repository.getSchedules("1000", "4400", "2026-05-09", "TR", null, 3) }
        coVerify(exactly = 2) { repository.getSchedules(any(), any(), any(), any(), any(), any()) }
    }

    @Test
    fun `今天與隔天都沒有班次時寫入成功結果而不是錯誤`() = runBlocking {
        anyQuery() returns emptyList()

        RefreshWidgetAction.executeWith(context, trRoute, { repository })

        assertEquals(emptyList<WidgetSchedule>(), WidgetPrefsTR.loadSchedules(context))
        assertNull(WidgetPrefsTR.loadLastError(context))
        assertEquals(trRoute, WidgetPrefsTR.loadRoute(context))
    }

    @Test
    fun `沒有後端網址時寫入 ERR_NO_BASE_URL 且不發出請求`() = runBlocking {
        val freshContext = contextWith()
        var created = false

        RefreshWidgetAction.executeWith(freshContext, trRoute, { created = true; repository })

        assertEquals("ERR_NO_BASE_URL", WidgetPrefsTR.loadLastError(freshContext))
        assertFalse("must not build a repository without base URL", created)
    }

    @Test
    fun `今天尚未提供時寫入 ERR_DATE_UNAVAILABLE 且不寫入更新時間`() = runBlocking {
        anyQuery() throws DateUnavailableException("2026-05-09")

        RefreshWidgetAction.executeWith(context, trRoute, { repository })

        assertEquals("ERR_DATE_UNAVAILABLE", WidgetPrefsTR.loadLastError(context))
        assertEquals("", WidgetPrefsTR.loadLastUpdate(context))
        assertNull(WidgetPrefsTR.loadRoute(context))
    }

    @Test
    fun `其他失敗寫入 ERR_QUERY_FAILED 且不寫入更新時間`() = runBlocking {
        anyQuery() throws RuntimeException("HTTP 503")

        RefreshWidgetAction.executeWith(context, trRoute, { repository })

        assertEquals("ERR_QUERY_FAILED", WidgetPrefsTR.loadLastError(context))
        assertEquals("", WidgetPrefsTR.loadLastUpdate(context))
        coVerify(exactly = 1) { repository.getSchedules(any(), any(), any(), any(), any(), any()) }
    }
}
