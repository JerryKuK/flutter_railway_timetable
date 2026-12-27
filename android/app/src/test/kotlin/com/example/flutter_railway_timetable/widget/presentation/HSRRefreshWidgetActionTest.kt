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

class HSRRefreshWidgetActionTest {

    private val context = contextWith().also {
        ApiBaseUrlPrefs.save(it, "http://10.0.2.2:8080")
    }
    private val repository = mockk<ITrainScheduleRepository>()
    private val hsrRoute = WidgetRoute("臺北", "1000", "左營", "1070", "HSR")
    private val schedules = listOf(
        WidgetSchedule("10:00", "11:30", "", "#617"),
        WidgetSchedule("10:30", "12:00", "", "#619"),
        WidgetSchedule("11:00", "12:30", "", "#621"),
    )

    private fun anyQuery() = coEvery { repository.getSchedules(any(), any(), any(), any(), any(), any()) }

    @Test
    fun `查詢時以 HSR 系統與路線查班次`() = runBlocking {
        anyQuery() returns schedules

        HSRRefreshWidgetAction.executeWith(context, hsrRoute, { repository })

        coVerify(exactly = 1) { repository.getSchedules("1000", "1070", any(), "HSR", any(), 3) }
        // HSR 的查詢不可走 TR
        coVerify(exactly = 0) { repository.getSchedules(any(), any(), any(), "TR", any(), any()) }
    }

    @Test
    fun `成功時寫入高鐵的查詢結果`() = runBlocking {
        anyQuery() returns schedules

        HSRRefreshWidgetAction.executeWith(context, hsrRoute, { repository })

        assertEquals(schedules, WidgetPrefsHSR.load(context).schedules)
        assertEquals(hsrRoute, WidgetPrefsHSR.load(context).route)
        assertNull(WidgetPrefsHSR.load(context).lastError)
    }

    @Test
    fun `用 SharedPreferences 的後端網址建立查詢`() = runBlocking {
        anyQuery() returns emptyList()
        var receivedBaseUrl: String? = null

        HSRRefreshWidgetAction.executeWith(context, hsrRoute, { baseUrl ->
            receivedBaseUrl = baseUrl
            repository
        })

        assertEquals("http://10.0.2.2:8080", receivedBaseUrl)
    }

    @Test
    fun `沒有後端網址時寫入 ERR_NO_BASE_URL 且不發出請求`() = runBlocking {
        val freshContext = contextWith()
        var created = false

        HSRRefreshWidgetAction.executeWith(freshContext, hsrRoute, { created = true; repository })

        assertEquals("ERR_NO_BASE_URL", WidgetPrefsHSR.load(freshContext).lastError)
        assertFalse("must not build a repository without base URL", created)
    }

    @Test
    fun `後端網址是空字串時寫入 ERR_NO_BASE_URL`() = runBlocking {
        ApiBaseUrlPrefs.save(context, "")

        HSRRefreshWidgetAction.executeWith(context, hsrRoute, { repository })

        assertEquals("ERR_NO_BASE_URL", WidgetPrefsHSR.load(context).lastError)
        coVerify(exactly = 0) { repository.getSchedules(any(), any(), any(), any(), any(), any()) }
    }

    @Test
    fun `今天尚未提供時寫入 ERR_DATE_UNAVAILABLE 且不寫入更新時間`() = runBlocking {
        anyQuery() throws DateUnavailableException("2026-05-09")

        HSRRefreshWidgetAction.executeWith(context, hsrRoute, { repository })

        assertEquals("ERR_DATE_UNAVAILABLE", WidgetPrefsHSR.load(context).lastError)
        assertNull(WidgetPrefsHSR.load(context).lastUpdate)
        assertNull(WidgetPrefsHSR.load(context).route)
    }

    @Test
    fun `今天與隔天都沒有班次時寫入成功結果而不是錯誤`() = runBlocking {
        anyQuery() returns emptyList()

        HSRRefreshWidgetAction.executeWith(context, hsrRoute, { repository })

        assertEquals(emptyList<WidgetSchedule>(), WidgetPrefsHSR.load(context).schedules)
        assertNull(WidgetPrefsHSR.load(context).lastError)
    }

    @Test
    fun `其他失敗寫入 ERR_QUERY_FAILED 且不寫入更新時間`() = runBlocking {
        anyQuery() throws RuntimeException("network down")

        HSRRefreshWidgetAction.executeWith(context, hsrRoute, { repository })

        assertEquals("ERR_QUERY_FAILED", WidgetPrefsHSR.load(context).lastError)
        assertNull(WidgetPrefsHSR.load(context).lastUpdate)
    }

    @Test
    fun `不論結果都不寫入台鐵的 key`() = runBlocking {
        anyQuery() returns emptyList()

        HSRRefreshWidgetAction.executeWith(context, hsrRoute, { repository })

        assertNull(WidgetPrefsTR.load(context).route)
        assertNull(WidgetPrefsTR.load(context).lastError)
        assertNull(WidgetPrefsTR.load(context).lastUpdate)
        assertEquals(emptyList<WidgetSchedule>(), WidgetPrefsTR.load(context).schedules)
    }

    @Test
    fun `resolveRoute returns saved route when available`() = runBlocking {
        WidgetPrefsHSR.update(context) { it.copy(route = hsrRoute) }

        val resolved = HSRRefreshWidgetAction.resolveRoute(context)

        assertEquals(hsrRoute, resolved)
    }

    // Regression guard: when no saved HSR route exists, fallback MUST be the
    // canonical 臺北 → 左營 (design.md Decision 5), NOT the first two picker
    // stations (which would be 南港 → 臺北 since HSR picker is fixed N→S).
    @Test
    fun `resolveRoute falls back to default when prefs are empty`() = runBlocking {
        val resolved = HSRRefreshWidgetAction.resolveRoute(context)

        assertEquals("HSR", resolved.system)
        assertEquals("臺北", resolved.fromName)
        assertEquals("左營", resolved.toName)
    }
}
