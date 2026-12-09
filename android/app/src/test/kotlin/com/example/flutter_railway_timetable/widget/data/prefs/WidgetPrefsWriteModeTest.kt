package com.example.flutter_railway_timetable.widget.data.prefs

import android.content.Context
import android.content.SharedPreferences
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import io.mockk.every
import io.mockk.mockk
import io.mockk.verify
import org.junit.Before
import org.junit.Test

// 偏好設定的每一處寫入都以非同步的 apply() 落地、不用同步的 commit()；
// 改寫成 KTX 的 edit { } 時，這組測試確保寫入方式沒有跟著變。
class WidgetPrefsWriteModeTest {

    private val context = mockk<Context>()
    private val prefs = mockk<SharedPreferences>(relaxed = true)
    private val editor = mockk<SharedPreferences.Editor>(relaxed = true)

    private val route = WidgetRoute("臺北", "1000", "高雄", "4400", "TR")
    private val schedules = listOf(WidgetSchedule("08:00", "10:00", "自強", "#100"))

    @Before
    fun setup() {
        every { context.getSharedPreferences(any(), any()) } returns prefs
        every { prefs.edit() } returns editor
        every { editor.putString(any(), any()) } returns editor
        every { editor.remove(any()) } returns editor
    }

    private fun assertAppliedOnceWithoutCommit() {
        verify(exactly = 1) { editor.apply() }
        verify(exactly = 0) { editor.commit() }
    }

    @Test
    fun `saveRoute applies without commit`() {
        WidgetPrefsTR.saveRoute(context, route)
        assertAppliedOnceWithoutCommit()
    }

    @Test
    fun `saveSchedules applies without commit`() {
        WidgetPrefsTR.saveSchedules(context, schedules)
        assertAppliedOnceWithoutCommit()
    }

    @Test
    fun `saveLastError with value applies without commit`() {
        WidgetPrefsTR.saveLastError(context, "查詢失敗")
        assertAppliedOnceWithoutCommit()
    }

    @Test
    fun `saveLastError null applies without commit`() {
        WidgetPrefsTR.saveLastError(context, null)
        assertAppliedOnceWithoutCommit()
    }

    @Test
    fun `saveLastUpdate applies without commit`() {
        WidgetPrefsTR.saveLastUpdate(context, "08:30")
        assertAppliedOnceWithoutCommit()
    }

    @Test
    fun `savePickerMode applies without commit`() {
        WidgetPrefsHSR.savePickerMode(context, "from")
        assertAppliedOnceWithoutCommit()
    }

    @Test
    fun `saveRefreshResult applies all fields in one edit without commit`() {
        WidgetPrefsHSR.saveRefreshResult(context, route, schedules, "08:30")
        verify(exactly = 1) { prefs.edit() }
        assertAppliedOnceWithoutCommit()
    }

    @Test
    fun `saveRefreshError applies both fields in one edit without commit`() {
        WidgetPrefsHSR.saveRefreshError(context, "查詢失敗")
        verify(exactly = 1) { prefs.edit() }
        assertAppliedOnceWithoutCommit()
    }

    @Test
    fun `ApiBaseUrlPrefs save applies without commit`() {
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")
        assertAppliedOnceWithoutCommit()
    }
}
