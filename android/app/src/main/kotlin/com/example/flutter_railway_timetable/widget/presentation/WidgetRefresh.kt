package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import com.example.flutter_railway_timetable.widget.data.network.BackendApiClient
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsBase
import com.example.flutter_railway_timetable.widget.data.repository.TrainScheduleRepositoryImpl
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.repository.ITrainScheduleRepository
import com.example.flutter_railway_timetable.widget.domain.usecase.GetNextTrainsUseCase
import com.example.flutter_railway_timetable.widget.util.TaipeiClock
import java.util.Date

internal fun backendRepository(baseUrl: String): ITrainScheduleRepository =
    TrainScheduleRepositoryImpl(BackendApiClient(baseUrl))

// 台鐵與高鐵小工具共用的查詢流程：沒有後端網址就不發請求；
// 失敗只寫錯誤、不動上次的更新時間。
internal suspend fun refreshSchedules(
    context: Context,
    prefs: WidgetPrefsBase,
    route: WidgetRoute,
    system: String,
    createRepository: (baseUrl: String) -> ITrainScheduleRepository,
    now: Date,
) {
    // 失敗：清空班次、記下錯誤碼。
    fun fail(code: String) = prefs.update(context) { it.copy(schedules = emptyList(), lastError = code) }

    val baseUrl = ApiBaseUrlPrefs.load(context)
    if (baseUrl.isNullOrBlank()) {
        fail(WidgetErrorText.ERR_NO_BASE_URL)
        return
    }
    try {
        val schedules = GetNextTrainsUseCase(createRepository(baseUrl))
            .execute(route.fromId, route.toId, system, now)
        prefs.update(context) {
            it.copy(route = route, schedules = schedules, lastError = null, lastUpdate = TaipeiClock.nowTime(now))
        }
    } catch (_: DateUnavailableException) {
        fail(WidgetErrorText.ERR_DATE_UNAVAILABLE)
    } catch (_: Exception) {
        fail(WidgetErrorText.ERR_QUERY_FAILED)
    }
}
