package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsTR
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.usecase.GetNextTrainsUseCase
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.every
import io.mockk.just
import io.mockk.mockk
import io.mockk.mockkObject
import io.mockk.Runs
import io.mockk.unmockkAll
import io.mockk.verify
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Before
import org.junit.Test

class HSRRefreshWidgetActionTest {

    private val context = mockk<Context>(relaxed = true)
    private val useCase = mockk<GetNextTrainsUseCase>()
    private val hsrRoute = WidgetRoute("臺北", "1000", "左營", "1070", "HSR")

    @Before
    fun setup() {
        mockkObject(WidgetPrefsHSR)
        mockkObject(WidgetPrefsTR)
        mockkObject(ApiBaseUrlPrefs)
        every { ApiBaseUrlPrefs.load(any()) } returns "http://10.0.2.2:8080"
        every { WidgetPrefsHSR.saveRefreshResult(any(), any(), any(), any()) } just Runs
        every { WidgetPrefsHSR.saveRefreshError(any(), any()) } just Runs
    }

    @After
    fun teardown() {
        unmockkAll()
    }

    @Test
    fun `successful fetch calls useCase with HSR system`() = runBlocking {
        val schedules = listOf(WidgetSchedule("10:00", "11:30", "標準", "#617"))
        coEvery { useCase.execute(any(), any(), any(), eq("HSR"), any()) } returns schedules

        HSRRefreshWidgetAction.executeWith(context, hsrRoute) { useCase }

        coVerify(exactly = 1) { useCase.execute(eq("1000"), eq("1070"), any(), eq("HSR"), any()) }
        // Critical: HSR refresh must NOT trigger TR system path.
        coVerify(exactly = 0) { useCase.execute(any(), any(), any(), eq("TR"), any()) }
    }

    @Test
    fun `successful fetch writes hsr_widget refresh result`() = runBlocking {
        val schedules = listOf(WidgetSchedule("10:00", "11:30", "標準", "#617"))
        coEvery { useCase.execute(any(), any(), any(), eq("HSR"), any()) } returns schedules

        HSRRefreshWidgetAction.executeWith(context, hsrRoute) { useCase }

        verify { WidgetPrefsHSR.saveRefreshResult(context, hsrRoute, schedules, any()) }
    }

    @Test
    fun `用 SharedPreferences 的後端網址建立查詢`() = runBlocking {
        coEvery { useCase.execute(any(), any(), any(), any(), any()) } returns emptyList()
        var receivedBaseUrl: String? = null

        HSRRefreshWidgetAction.executeWith(context, hsrRoute) { baseUrl ->
            receivedBaseUrl = baseUrl
            useCase
        }

        assert(receivedBaseUrl == "http://10.0.2.2:8080") { "got $receivedBaseUrl" }
    }

    @Test
    fun `沒有後端網址時寫入 ERR_NO_BASE_URL 且不發出請求`() = runBlocking {
        every { ApiBaseUrlPrefs.load(any()) } returns null
        var created = false

        HSRRefreshWidgetAction.executeWith(context, hsrRoute) { created = true; useCase }

        verify { WidgetPrefsHSR.saveRefreshError(context, "ERR_NO_BASE_URL") }
        assert(!created) { "must not build a use case without base URL" }
        coVerify(exactly = 0) { useCase.execute(any(), any(), any(), any(), any()) }
    }

    @Test
    fun `後端網址是空字串時寫入 ERR_NO_BASE_URL`() = runBlocking {
        every { ApiBaseUrlPrefs.load(any()) } returns ""

        HSRRefreshWidgetAction.executeWith(context, hsrRoute) { useCase }

        verify { WidgetPrefsHSR.saveRefreshError(context, "ERR_NO_BASE_URL") }
        coVerify(exactly = 0) { useCase.execute(any(), any(), any(), any(), any()) }
    }

    @Test
    fun `今天尚未提供時寫入 ERR_DATE_UNAVAILABLE 且不寫入更新時間`() = runBlocking {
        coEvery { useCase.execute(any(), any(), any(), eq("HSR"), any()) } throws
            DateUnavailableException("2026-05-09")

        HSRRefreshWidgetAction.executeWith(context, hsrRoute) { useCase }

        verify { WidgetPrefsHSR.saveRefreshError(context, "ERR_DATE_UNAVAILABLE") }
        verify(exactly = 0) { WidgetPrefsHSR.saveRefreshResult(any(), any(), any(), any()) }
        verify(exactly = 0) { WidgetPrefsHSR.saveLastUpdate(any(), any()) }
    }

    @Test
    fun `今天與隔天都沒有班次時寫入成功結果而不是錯誤`() = runBlocking {
        coEvery { useCase.execute(any(), any(), any(), eq("HSR"), any()) } returns emptyList()

        HSRRefreshWidgetAction.executeWith(context, hsrRoute) { useCase }

        verify { WidgetPrefsHSR.saveRefreshResult(context, hsrRoute, emptyList(), any()) }
        verify(exactly = 0) { WidgetPrefsHSR.saveRefreshError(any(), any()) }
    }

    @Test
    fun `generic Exception writes refresh error`() = runBlocking {
        coEvery { useCase.execute(any(), any(), any(), eq("HSR"), any()) } throws RuntimeException("network down")

        HSRRefreshWidgetAction.executeWith(context, hsrRoute) { useCase }

        verify { WidgetPrefsHSR.saveRefreshError(context, "查詢失敗，請稍後再試") }
        verify(exactly = 0) { WidgetPrefsHSR.saveLastUpdate(any(), any()) }
    }

    @Test
    fun `never writes through TR namespace regardless of outcome`() = runBlocking {
        coEvery { useCase.execute(any(), any(), any(), eq("HSR"), any()) } returns emptyList()

        HSRRefreshWidgetAction.executeWith(context, hsrRoute) { useCase }

        verify(exactly = 0) { WidgetPrefsTR.saveRefreshResult(any(), any(), any(), any()) }
        verify(exactly = 0) { WidgetPrefsTR.saveRefreshError(any(), any()) }
        verify(exactly = 0) { WidgetPrefsTR.saveRoute(any(), any()) }
        verify(exactly = 0) { WidgetPrefsTR.saveSchedules(any(), any()) }
    }

    @Test
    fun `resolveRoute returns saved route when available`() = runBlocking {
        every { WidgetPrefsHSR.loadRoute(context) } returns hsrRoute

        val resolved = HSRRefreshWidgetAction.resolveRoute(context)

        assert(resolved == hsrRoute)
    }

    // Regression guard: when no saved HSR route exists, fallback MUST be the
    // canonical 臺北 → 左營 (design.md Decision 5), NOT the first two picker
    // stations (which would be 南港 → 臺北 since HSR picker is fixed N→S).
    @Test
    fun `resolveRoute falls back to default when prefs are empty`() = runBlocking {
        every { WidgetPrefsHSR.loadRoute(context) } returns null

        val resolved = HSRRefreshWidgetAction.resolveRoute(context)

        assert(resolved.system == "HSR")
        assert(resolved.fromName == "臺北") { "expected 臺北, got ${resolved.fromName}" }
        assert(resolved.toName == "左營") { "expected 左營, got ${resolved.toName}" }
    }
}
