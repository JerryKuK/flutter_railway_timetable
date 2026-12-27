package com.example.flutter_railway_timetable.widget.presentation

import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsTR
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.RailwayWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.repository.ITrainScheduleRepository
import com.example.flutter_railway_timetable.widget.testutil.contextWith
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.mockk
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Test
import java.util.Date
import kotlin.time.Duration.Companion.seconds

class HSRRefreshWidgetActionTest {

    private val context = contextWith().also {
        ApiBaseUrlPrefs.save(it, "http://10.0.2.2:8080")
    }
    private val repository = mockk<ITrainScheduleRepository>()
    private val schedules = listOf(
        WidgetSchedule("10:00", "11:30", "", "#617"),
        WidgetSchedule("10:30", "12:00", "", "#619"),
        WidgetSchedule("11:00", "12:30", "", "#621"),
    )

    private fun anyQuery() = coEvery { repository.getSchedules(any(), any(), any(), any(), any(), any()) }

    @Test
    fun `沒選過車站時用預設路線「臺北 → 左營」查，系統是 HSR`() = runBlocking {
        anyQuery() returns schedules

        HSRRefreshWidgetAction.executeWith(context, { repository })

        coVerify(exactly = 1) { repository.getSchedules("1000", "1070", any(), "HSR", any(), 3) }
        // HSR 的查詢不可走 TR
        coVerify(exactly = 0) { repository.getSchedules(any(), any(), any(), "TR", any(), any()) }
    }

    @Test
    fun `成功時寫入高鐵的查詢結果，路線不存回去`() = runBlocking {
        anyQuery() returns schedules

        HSRRefreshWidgetAction.executeWith(context, { repository })

        assertEquals(schedules, WidgetPrefsHSR.load(context).schedules)
        assertNull(WidgetPrefsHSR.load(context).route)
        assertNull(WidgetPrefsHSR.load(context).lastError)
    }

    @Test
    fun `更新時間記的是寫入結果的時間；查詢用的「現在之後」仍是發出查詢那一刻`() = runBlocking {
        // 1970-01-01 的台北時間 08:00 發出查詢，08:01 才回來。
        var clock = Date(0)
        anyQuery() coAnswers {
            clock = Date(60_000)
            schedules
        }

        HSRRefreshWidgetAction.executeWith(context, { repository }, { clock })

        coVerify { repository.getSchedules("1000", "1070", "1970-01-01", "HSR", "08:00", 3) }
        assertEquals("08:01", WidgetPrefsHSR.load(context).lastUpdate)
    }

    @Test
    fun `用 SharedPreferences 的後端網址建立查詢`() = runBlocking {
        anyQuery() returns emptyList()
        var receivedBaseUrl: String? = null

        HSRRefreshWidgetAction.executeWith(context, { baseUrl ->
            receivedBaseUrl = baseUrl
            repository
        })

        assertEquals("http://10.0.2.2:8080", receivedBaseUrl)
    }

    @Test
    fun `沒有後端網址時寫入 ERR_NO_BASE_URL 且不發出請求`() = runBlocking {
        val freshContext = contextWith()
        var created = false

        HSRRefreshWidgetAction.executeWith(freshContext, { created = true; repository })

        assertEquals("ERR_NO_BASE_URL", WidgetPrefsHSR.load(freshContext).lastError)
        assertFalse("must not build a repository without base URL", created)
    }

    @Test
    fun `後端網址是空字串時寫入 ERR_NO_BASE_URL`() = runBlocking {
        ApiBaseUrlPrefs.save(context, "")

        HSRRefreshWidgetAction.executeWith(context, { repository })

        assertEquals("ERR_NO_BASE_URL", WidgetPrefsHSR.load(context).lastError)
        coVerify(exactly = 0) { repository.getSchedules(any(), any(), any(), any(), any(), any()) }
    }

    @Test
    fun `今天尚未提供時寫入 ERR_DATE_UNAVAILABLE 且不寫入更新時間`() = runBlocking {
        anyQuery() throws DateUnavailableException("2026-05-09")

        HSRRefreshWidgetAction.executeWith(context, { repository })

        assertEquals("ERR_DATE_UNAVAILABLE", WidgetPrefsHSR.load(context).lastError)
        assertNull(WidgetPrefsHSR.load(context).lastUpdate)
        assertNull(WidgetPrefsHSR.load(context).route)
    }

    @Test
    fun `今天與隔天都沒有班次時寫入成功結果而不是錯誤`() = runBlocking {
        anyQuery() returns emptyList()

        HSRRefreshWidgetAction.executeWith(context, { repository })

        assertEquals(emptyList<WidgetSchedule>(), WidgetPrefsHSR.load(context).schedules)
        assertNull(WidgetPrefsHSR.load(context).lastError)
    }

    @Test
    fun `其他失敗寫入 ERR_QUERY_FAILED 且不寫入更新時間`() = runBlocking {
        anyQuery() throws RuntimeException("network down")

        HSRRefreshWidgetAction.executeWith(context, { repository })

        assertEquals("ERR_QUERY_FAILED", WidgetPrefsHSR.load(context).lastError)
        assertNull(WidgetPrefsHSR.load(context).lastUpdate)
    }

    @Test
    fun `查詢超過時間上限當成查詢失敗`() = runTest(timeout = 5.seconds) {
        anyQuery() coAnswers { awaitCancellation() }

        HSRRefreshWidgetAction.executeWith(context, { repository })

        assertEquals("ERR_QUERY_FAILED", WidgetPrefsHSR.load(context).lastError)
        assertNull(WidgetPrefsHSR.load(context).lastUpdate)
    }

    @Test
    fun `不論結果都不寫入台鐵的 key`() = runBlocking {
        anyQuery() returns emptyList()

        HSRRefreshWidgetAction.executeWith(context, { repository })

        assertNull(WidgetPrefsTR.load(context).route)
        assertNull(WidgetPrefsTR.load(context).lastError)
        assertNull(WidgetPrefsTR.load(context).lastUpdate)
        assertEquals(emptyList<WidgetSchedule>(), WidgetPrefsTR.load(context).schedules)
    }

    @Test
    fun `選過車站就查存下的那條路線`() = runBlocking {
        val banqiaoToTaichung = WidgetRoute("板橋", "1010", "臺中", "1040", "HSR")
        WidgetPrefsHSR.update(context) { it.copy(route = banqiaoToTaichung) }
        anyQuery() returns emptyList()

        HSRRefreshWidgetAction.executeWith(context, { repository })

        coVerify { repository.getSchedules("1010", "1040", any(), "HSR", any(), any()) }
        coVerify(exactly = 0) { repository.getSchedules("1000", any(), any(), any(), any(), any()) }
        assertEquals(banqiaoToTaichung, WidgetPrefsHSR.load(context).route)
    }

    @Test
    fun `等連線時旅客換了車站：查到的班次丟掉，畫面維持換站後的樣子`() = runBlocking {
        val banqiaoToTaichung = WidgetRoute("板橋", "1010", "臺中", "1040", "HSR")
        anyQuery() coAnswers {
            WidgetPrefsHSR.update(context) { it.withRoute(banqiaoToTaichung) }
            schedules
        }

        HSRRefreshWidgetAction.executeWith(context, { repository })

        assertEquals(RailwayWidgetState(route = banqiaoToTaichung), WidgetPrefsHSR.load(context))
    }
}
