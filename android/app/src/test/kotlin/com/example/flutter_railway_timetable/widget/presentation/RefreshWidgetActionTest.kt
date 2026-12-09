package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsTR
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.usecase.GetNextTrainsUseCase
import io.mockk.Runs
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.every
import io.mockk.just
import io.mockk.mockk
import io.mockk.mockkObject
import io.mockk.unmockkAll
import io.mockk.verify
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Before
import org.junit.Test

class RefreshWidgetActionTest {

    private val context = mockk<Context>(relaxed = true)
    private val useCase = mockk<GetNextTrainsUseCase>()
    private val trRoute = WidgetRoute("臺北", "1000", "高雄", "4400", "TR")

    @Before
    fun setup() {
        mockkObject(WidgetPrefsTR)
        mockkObject(WidgetPrefsHSR)
        mockkObject(ApiBaseUrlPrefs)
        every { ApiBaseUrlPrefs.load(any()) } returns "https://localhost:8443"
        every { WidgetPrefsTR.saveRefreshResult(any(), any(), any(), any()) } just Runs
        every { WidgetPrefsTR.saveRefreshError(any(), any()) } just Runs
    }

    @After
    fun teardown() {
        unmockkAll()
    }

    @Test
    fun `成功時寫入台鐵的查詢結果`() = runBlocking {
        val schedules = listOf(WidgetSchedule("10:00", "14:00", "自強", "#152"))
        coEvery { useCase.execute("1000", "4400", any(), "TR", any()) } returns schedules

        RefreshWidgetAction.executeWith(context, trRoute) { useCase }

        verify { WidgetPrefsTR.saveRefreshResult(context, trRoute, schedules, any()) }
        verify(exactly = 0) { WidgetPrefsHSR.saveRefreshResult(any(), any(), any(), any()) }
    }

    @Test
    fun `今天與隔天都沒有班次時寫入成功結果而不是錯誤`() = runBlocking {
        coEvery { useCase.execute(any(), any(), any(), any(), any()) } returns emptyList()

        RefreshWidgetAction.executeWith(context, trRoute) { useCase }

        verify { WidgetPrefsTR.saveRefreshResult(context, trRoute, emptyList(), any()) }
        verify(exactly = 0) { WidgetPrefsTR.saveRefreshError(any(), any()) }
    }

    @Test
    fun `沒有後端網址時寫入 ERR_NO_BASE_URL 且不發出請求`() = runBlocking {
        every { ApiBaseUrlPrefs.load(any()) } returns null
        var created = false

        RefreshWidgetAction.executeWith(context, trRoute) { created = true; useCase }

        verify { WidgetPrefsTR.saveRefreshError(context, "ERR_NO_BASE_URL") }
        assert(!created) { "must not build a use case without base URL" }
    }

    @Test
    fun `今天尚未提供時寫入 ERR_DATE_UNAVAILABLE 且不寫入更新時間`() = runBlocking {
        coEvery { useCase.execute(any(), any(), any(), any(), any()) } throws
            DateUnavailableException("2026-05-09")

        RefreshWidgetAction.executeWith(context, trRoute) { useCase }

        verify { WidgetPrefsTR.saveRefreshError(context, "ERR_DATE_UNAVAILABLE") }
        verify(exactly = 0) { WidgetPrefsTR.saveRefreshResult(any(), any(), any(), any()) }
        verify(exactly = 0) { WidgetPrefsTR.saveLastUpdate(any(), any()) }
    }

    @Test
    fun `其他失敗寫入查詢失敗字樣且不寫入更新時間`() = runBlocking {
        coEvery { useCase.execute(any(), any(), any(), any(), any()) } throws RuntimeException("HTTP 503")

        RefreshWidgetAction.executeWith(context, trRoute) { useCase }

        verify { WidgetPrefsTR.saveRefreshError(context, "查詢失敗，請稍後再試") }
        verify(exactly = 0) { WidgetPrefsTR.saveLastUpdate(any(), any()) }
        coVerify(exactly = 1) { useCase.execute(any(), any(), any(), any(), any()) }
    }
}
