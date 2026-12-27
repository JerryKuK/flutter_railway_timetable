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
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Test
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone
import kotlin.time.Duration.Companion.seconds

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
    fun `成功時寫入台鐵的查詢結果與更新時間，清掉錯誤，路線不存回去`() = runBlocking {
        val schedules = listOf(
            WidgetSchedule("10:00", "14:00", "自強", "#152"),
            WidgetSchedule("10:30", "14:30", "自強", "#154"),
            WidgetSchedule("11:00", "15:00", "自強", "#156"),
        )
        coEvery { repository.getSchedules("1000", "4400", "2026-05-08", "TR", "09:41", 3) } returns schedules

        RefreshWidgetAction.executeWith(context, { repository }, { atTaipei("2026-05-08 09:41:00") })

        assertEquals(schedules, WidgetPrefsTR.load(context).schedules)
        assertNull(WidgetPrefsTR.load(context).route)
        assertEquals("09:41", WidgetPrefsTR.load(context).lastUpdate)
        assertNull(WidgetPrefsTR.load(context).lastError)
        assertNull(WidgetPrefsHSR.load(context).route)
    }

    @Test
    fun `更新時間記的是寫入結果的時間；查詢用的「現在之後」仍是發出查詢那一刻`() = runBlocking {
        val schedules = listOf(
            WidgetSchedule("10:00", "14:00", "自強", "#152"),
            WidgetSchedule("10:30", "14:30", "自強", "#154"),
            WidgetSchedule("11:00", "15:00", "自強", "#156"),
        )
        var clock = atTaipei("2026-05-08 09:41:55")
        anyQuery() coAnswers {
            clock = atTaipei("2026-05-08 09:42:02")
            schedules
        }

        RefreshWidgetAction.executeWith(context, { repository }, { clock })

        coVerify { repository.getSchedules("1000", "4400", "2026-05-08", "TR", "09:41", 3) }
        assertEquals("09:42", WidgetPrefsTR.load(context).lastUpdate)
    }

    @Test
    fun `沒選過車站時用預設路線「臺北 → 高雄」查`() = runBlocking {
        anyQuery() returns emptyList()

        RefreshWidgetAction.executeWith(context, { repository })

        coVerify { repository.getSchedules("1000", "4400", any(), "TR", any(), any()) }
    }

    @Test
    fun `選過車站就查存下的那條路線`() = runBlocking {
        val keelungToHsinchu = WidgetRoute("基隆", "0900", "新竹", "1210", "TR")
        WidgetPrefsTR.update(context) { it.copy(route = keelungToHsinchu) }
        anyQuery() returns emptyList()

        RefreshWidgetAction.executeWith(context, { repository })

        coVerify { repository.getSchedules("0900", "1210", any(), "TR", any(), any()) }
        coVerify(exactly = 0) { repository.getSchedules("1000", any(), any(), any(), any(), any()) }
        assertEquals(keelungToHsinchu, WidgetPrefsTR.load(context).route)
    }

    @Test
    fun `跨午夜前一刻查詢時，日期與 after 取自同一個現在`() = runBlocking {
        anyQuery() returns emptyList()

        RefreshWidgetAction.executeWith(context, { repository }, { atTaipei("2026-05-08 23:59:59") })

        coVerify { repository.getSchedules("1000", "4400", "2026-05-08", "TR", "23:59", 3) }
        coVerify { repository.getSchedules("1000", "4400", "2026-05-09", "TR", null, 3) }
        coVerify(exactly = 2) { repository.getSchedules(any(), any(), any(), any(), any(), any()) }
    }

    @Test
    fun `今天與隔天都沒有班次時寫入成功結果而不是錯誤`() = runBlocking {
        anyQuery() returns emptyList()

        RefreshWidgetAction.executeWith(context, { repository })

        assertEquals(emptyList<WidgetSchedule>(), WidgetPrefsTR.load(context).schedules)
        assertNull(WidgetPrefsTR.load(context).lastError)
    }

    @Test
    fun `沒有後端網址時寫入 ERR_NO_BASE_URL 且不發出請求`() = runBlocking {
        val freshContext = contextWith()
        var created = false

        RefreshWidgetAction.executeWith(freshContext, { created = true; repository })

        assertEquals("ERR_NO_BASE_URL", WidgetPrefsTR.load(freshContext).lastError)
        assertFalse("must not build a repository without base URL", created)
    }

    @Test
    fun `今天尚未提供時寫入 ERR_DATE_UNAVAILABLE 且不寫入更新時間`() = runBlocking {
        anyQuery() throws DateUnavailableException("2026-05-09")

        RefreshWidgetAction.executeWith(context, { repository })

        assertEquals("ERR_DATE_UNAVAILABLE", WidgetPrefsTR.load(context).lastError)
        assertNull(WidgetPrefsTR.load(context).lastUpdate)
        assertNull(WidgetPrefsTR.load(context).route)
    }

    @Test
    fun `查過之後再查詢失敗：清空班次、記下錯誤碼，路線與更新時間不變`() = runBlocking {
        WidgetPrefsTR.update(context) {
            it.copy(route = trRoute, schedules = listOf(WidgetSchedule("10:00", "14:00", "自強", "#152")), lastUpdate = "08:42")
        }
        anyQuery() throws RuntimeException("HTTP 503")

        RefreshWidgetAction.executeWith(context, { repository })

        assertEquals(
            RailwayWidgetState(route = trRoute, lastError = "ERR_QUERY_FAILED", lastUpdate = "08:42"),
            WidgetPrefsTR.load(context),
        )
    }

    @Test
    fun `等連線時旅客換了車站：查到的班次丟掉，畫面維持換站後的樣子`() = runBlocking {
        val keelungToHsinchu = WidgetRoute("基隆", "0900", "新竹", "1210", "TR")
        WidgetPrefsTR.update(context) { it.copy(route = trRoute, lastUpdate = "08:42") }
        anyQuery() coAnswers {
            WidgetPrefsTR.update(context) { it.withRoute(keelungToHsinchu) }
            listOf(WidgetSchedule("10:00", "14:00", "自強", "#152"))
        }

        RefreshWidgetAction.executeWith(context, { repository })

        assertEquals(RailwayWidgetState(route = keelungToHsinchu, lastUpdate = "08:42"), WidgetPrefsTR.load(context))
    }

    @Test
    fun `等連線時旅客換了車站：查詢失敗的錯誤也丟掉`() = runBlocking {
        val keelungToHsinchu = WidgetRoute("基隆", "0900", "新竹", "1210", "TR")
        WidgetPrefsTR.update(context) { it.copy(route = trRoute, lastUpdate = "08:42") }
        anyQuery() coAnswers {
            WidgetPrefsTR.update(context) { it.withRoute(keelungToHsinchu) }
            throw RuntimeException("HTTP 503")
        }

        RefreshWidgetAction.executeWith(context, { repository })

        assertEquals(RailwayWidgetState(route = keelungToHsinchu, lastUpdate = "08:42"), WidgetPrefsTR.load(context))
    }

    private val expressTrains = listOf(
        WidgetSchedule("10:00", "14:00", "自強", "#152"),
        WidgetSchedule("10:30", "14:30", "自強", "#154"),
        WidgetSchedule("11:00", "15:00", "自強", "#156"),
    )
    private val chuKuangTrains = listOf(
        WidgetSchedule("10:05", "14:05", "莒光", "#52"),
        WidgetSchedule("10:35", "14:35", "莒光", "#54"),
        WidgetSchedule("11:05", "15:05", "莒光", "#56"),
    )

    // 第一次查詢等後端時先跑完 meanwhile 才回 first；之後的查詢回 later。
    private fun firstQueryAnswersAfter(
        meanwhile: suspend () -> Unit,
        first: () -> List<WidgetSchedule>,
        later: () -> List<WidgetSchedule>,
    ) {
        var calls = 0
        anyQuery() coAnswers {
            if (calls++ == 0) {
                meanwhile()
                first()
            } else {
                later()
            }
        }
    }

    @Test
    fun `同一條路線連按兩次查詢，先按的那次晚回來：留下後按那次的班次與更新時間`() = runBlocking {
        firstQueryAnswersAfter(
            meanwhile = { RefreshWidgetAction.executeWith(context, { repository }, { atTaipei("2026-05-08 09:45:00") }) },
            first = { expressTrains },
            later = { chuKuangTrains },
        )

        RefreshWidgetAction.executeWith(context, { repository }, { atTaipei("2026-05-08 09:41:00") })

        assertEquals(RailwayWidgetState(schedules = chuKuangTrains, lastUpdate = "09:45"), WidgetPrefsTR.load(context))
    }

    @Test
    fun `連按兩次查詢，先按的那次晚回來而且失敗：錯誤不寫入，後按那次的班次留著`() = runBlocking {
        firstQueryAnswersAfter(
            meanwhile = { RefreshWidgetAction.executeWith(context, { repository }) },
            first = { throw RuntimeException("HTTP 503") },
            later = { chuKuangTrains },
        )

        RefreshWidgetAction.executeWith(context, { repository })

        assertEquals(chuKuangTrains, WidgetPrefsTR.load(context).schedules)
        assertNull(WidgetPrefsTR.load(context).lastError)
    }

    @Test
    fun `後按的那次失敗，先按的那次晚回來而且成功：留下後按那次的查詢失敗`() = runBlocking {
        firstQueryAnswersAfter(
            meanwhile = { RefreshWidgetAction.executeWith(context, { repository }) },
            first = { expressTrains },
            later = { throw RuntimeException("HTTP 503") },
        )

        RefreshWidgetAction.executeWith(context, { repository })

        assertEquals(RailwayWidgetState(lastError = "ERR_QUERY_FAILED"), WidgetPrefsTR.load(context))
    }

    @Test
    fun `後按的那次還在等時，先按的那次先回來：不寫入，等後按的回來才寫`() = runBlocking {
        WidgetPrefsTR.update(context) { it.copy(lastUpdate = "08:42") }
        val secondStarted = CompletableDeferred<Unit>()
        val secondMayFinish = CompletableDeferred<Unit>()
        var calls = 0
        anyQuery() coAnswers {
            if (calls++ == 0) {
                secondStarted.await()
                throw RuntimeException("HTTP 503")
            } else {
                secondStarted.complete(Unit)
                secondMayFinish.await()
                chuKuangTrains
            }
        }

        val first = launch(start = CoroutineStart.UNDISPATCHED) { RefreshWidgetAction.executeWith(context, { repository }) }
        val second = launch(start = CoroutineStart.UNDISPATCHED) { RefreshWidgetAction.executeWith(context, { repository }) }
        first.join()
        assertEquals(RailwayWidgetState(lastUpdate = "08:42"), WidgetPrefsTR.load(context))

        secondMayFinish.complete(Unit)
        second.join()
        assertEquals(chuKuangTrains, WidgetPrefsTR.load(context).schedules)
    }

    @Test
    fun `等台鐵查詢時查了高鐵：台鐵的結果照常寫入`() = runBlocking {
        firstQueryAnswersAfter(
            meanwhile = { HSRRefreshWidgetAction.executeWith(context, { repository }) },
            first = { expressTrains },
            later = { chuKuangTrains },
        )

        RefreshWidgetAction.executeWith(context, { repository })

        assertEquals(expressTrains, WidgetPrefsTR.load(context).schedules)
        assertEquals(chuKuangTrains, WidgetPrefsHSR.load(context).schedules)
    }

    @Test
    fun `查詢超過時間上限當成查詢失敗：清空班次，更新時間不變`() = runTest(timeout = 5.seconds) {
        WidgetPrefsTR.update(context) {
            it.copy(schedules = listOf(WidgetSchedule("10:00", "14:00", "自強", "#152")), lastUpdate = "08:42")
        }
        anyQuery() coAnswers { awaitCancellation() }

        RefreshWidgetAction.executeWith(context, { repository })

        assertEquals(RailwayWidgetState(lastError = "ERR_QUERY_FAILED", lastUpdate = "08:42"), WidgetPrefsTR.load(context))
    }

    @Test
    fun `時間上限是 8 秒：差一點到 8 秒回來的照常寫入，超過就算失敗`() = runTest(timeout = 5.seconds) {
        val schedules = listOf(
            WidgetSchedule("10:00", "14:00", "自強", "#152"),
            WidgetSchedule("10:30", "14:30", "自強", "#154"),
            WidgetSchedule("11:00", "15:00", "自強", "#156"),
        )
        anyQuery() coAnswers { delay(7_999); schedules }

        RefreshWidgetAction.executeWith(context, { repository }, { atTaipei("2026-05-08 09:41:00") })
        assertEquals(RailwayWidgetState(schedules = schedules, lastUpdate = "09:41"), WidgetPrefsTR.load(context))

        anyQuery() coAnswers { delay(8_001); schedules }

        RefreshWidgetAction.executeWith(context, { repository }, { atTaipei("2026-05-08 09:50:00") })
        assertEquals(RailwayWidgetState(lastError = "ERR_QUERY_FAILED", lastUpdate = "09:41"), WidgetPrefsTR.load(context))
    }

    @Test
    fun `今天不夠三班、補查隔天時超過時間上限：只顯示今天查到的，更新時間照常寫入`() = runTest(timeout = 5.seconds) {
        val todayOnly = listOf(WidgetSchedule("23:10", "03:10", "莒光", "#52"))
        WidgetPrefsTR.update(context) { it.copy(lastError = "ERR_QUERY_FAILED", lastUpdate = "08:42") }
        coEvery { repository.getSchedules(any(), any(), "2026-05-08", any(), any(), any()) } returns todayOnly
        coEvery { repository.getSchedules(any(), any(), "2026-05-09", any(), any(), any()) } coAnswers { awaitCancellation() }

        RefreshWidgetAction.executeWith(context, { repository }, { atTaipei("2026-05-08 23:00:00") })

        assertEquals(RailwayWidgetState(schedules = todayOnly, lastUpdate = "23:00"), WidgetPrefsTR.load(context))
    }

    @Test
    fun `時間上限是今天與隔天合計 8 秒：今天等 5 秒、隔天再等 5 秒，只顯示今天查到的`() = runTest(timeout = 5.seconds) {
        val todayOnly = listOf(WidgetSchedule("23:10", "03:10", "莒光", "#52"))
        coEvery { repository.getSchedules(any(), any(), "2026-05-08", any(), any(), any()) } coAnswers {
            delay(5_000)
            todayOnly
        }
        coEvery { repository.getSchedules(any(), any(), "2026-05-09", any(), any(), any()) } coAnswers {
            delay(5_000)
            listOf(WidgetSchedule("05:00", "09:00", "自強", "#102"))
        }

        RefreshWidgetAction.executeWith(context, { repository }, { atTaipei("2026-05-08 23:00:00") })

        assertEquals(RailwayWidgetState(schedules = todayOnly, lastUpdate = "23:00"), WidgetPrefsTR.load(context))
    }

    @Test
    fun `補查隔天時超過時間上限、其間旅客換了車站：今天查到的也丟掉`() = runTest(timeout = 5.seconds) {
        val keelungToHsinchu = WidgetRoute("基隆", "0900", "新竹", "1210", "TR")
        WidgetPrefsTR.update(context) { it.copy(route = trRoute, lastUpdate = "08:42") }
        coEvery { repository.getSchedules(any(), any(), "2026-05-08", any(), any(), any()) } returns
            listOf(WidgetSchedule("23:10", "03:10", "莒光", "#52"))
        coEvery { repository.getSchedules(any(), any(), "2026-05-09", any(), any(), any()) } coAnswers {
            WidgetPrefsTR.update(context) { it.withRoute(keelungToHsinchu) }
            awaitCancellation()
        }

        RefreshWidgetAction.executeWith(context, { repository }, { atTaipei("2026-05-08 23:00:00") })

        assertEquals(RailwayWidgetState(route = keelungToHsinchu, lastUpdate = "08:42"), WidgetPrefsTR.load(context))
    }

    @Test
    fun `今天一班都沒有、補查隔天時超過時間上限：班次是空的，不算失敗`() = runTest(timeout = 5.seconds) {
        coEvery { repository.getSchedules(any(), any(), "2026-05-08", any(), any(), any()) } returns emptyList()
        coEvery { repository.getSchedules(any(), any(), "2026-05-09", any(), any(), any()) } coAnswers { awaitCancellation() }

        RefreshWidgetAction.executeWith(context, { repository }, { atTaipei("2026-05-08 23:00:00") })

        assertEquals(RailwayWidgetState(lastUpdate = "23:00"), WidgetPrefsTR.load(context))
    }

    @Test
    fun `查詢進行中被取消：班次、錯誤與更新時間都不動`() = runBlocking {
        val before = RailwayWidgetState(
            route = trRoute,
            schedules = listOf(WidgetSchedule("10:00", "14:00", "自強", "#152")),
            lastUpdate = "08:42",
        )
        WidgetPrefsTR.update(context) { before }
        anyQuery() coAnswers { awaitCancellation() }

        val job = launch(start = CoroutineStart.UNDISPATCHED) { RefreshWidgetAction.executeWith(context, { repository }) }
        job.cancelAndJoin()

        assertEquals(before, WidgetPrefsTR.load(context))
    }

    @Test
    fun `補查隔天時被取消：今天查到的也不寫`() = runBlocking {
        val before = RailwayWidgetState(route = trRoute, lastUpdate = "08:42")
        WidgetPrefsTR.update(context) { before }
        coEvery { repository.getSchedules(any(), any(), "2026-05-08", any(), any(), any()) } returns
            listOf(WidgetSchedule("23:10", "03:10", "莒光", "#52"))
        coEvery { repository.getSchedules(any(), any(), "2026-05-09", any(), any(), any()) } coAnswers { awaitCancellation() }

        val job = launch(start = CoroutineStart.UNDISPATCHED) {
            RefreshWidgetAction.executeWith(context, { repository }, { atTaipei("2026-05-08 23:00:00") })
        }
        job.cancelAndJoin()

        assertEquals(before, WidgetPrefsTR.load(context))
    }

    @Test
    fun `其他失敗寫入 ERR_QUERY_FAILED 且不寫入更新時間`() = runBlocking {
        anyQuery() throws RuntimeException("HTTP 503")

        RefreshWidgetAction.executeWith(context, { repository })

        assertEquals("ERR_QUERY_FAILED", WidgetPrefsTR.load(context).lastError)
        assertNull(WidgetPrefsTR.load(context).lastUpdate)
        coVerify(exactly = 1) { repository.getSchedules(any(), any(), any(), any(), any(), any()) }
    }
}
