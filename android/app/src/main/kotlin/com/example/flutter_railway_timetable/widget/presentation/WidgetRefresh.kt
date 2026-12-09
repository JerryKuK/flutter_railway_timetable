package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import com.example.flutter_railway_timetable.widget.data.network.BackendApiClient
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsBase
import com.example.flutter_railway_timetable.widget.data.repository.TrainScheduleRepositoryImpl
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.usecase.GetNextTrainsUseCase
import com.example.flutter_railway_timetable.widget.util.TaipeiClock

// 寫進 widget_last_error 的錯誤碼，顯示時由 WidgetErrorText 換成字樣。
object WidgetErrorText {
    const val ERR_NO_BASE_URL = "ERR_NO_BASE_URL"
    const val ERR_DATE_UNAVAILABLE = "ERR_DATE_UNAVAILABLE"
    const val QUERY_FAILED = "查詢失敗，請稍後再試"

    fun display(lastError: String): String = when (lastError) {
        ERR_NO_BASE_URL -> "請先開啟 App"
        ERR_DATE_UNAVAILABLE -> "這天的時刻表尚未提供"
        else -> lastError
    }
}

internal fun backendUseCase(baseUrl: String): GetNextTrainsUseCase =
    GetNextTrainsUseCase(TrainScheduleRepositoryImpl(BackendApiClient(baseUrl)))

// 台鐵與高鐵小工具共用的查詢流程：沒有後端網址就不發請求；
// 失敗只寫錯誤、不動上次的更新時間。
internal suspend fun refreshSchedules(
    context: Context,
    prefs: WidgetPrefsBase,
    route: WidgetRoute,
    system: String,
    createUseCase: (baseUrl: String) -> GetNextTrainsUseCase,
) {
    val baseUrl = ApiBaseUrlPrefs.load(context)
    if (baseUrl.isNullOrBlank()) {
        prefs.saveRefreshError(context, WidgetErrorText.ERR_NO_BASE_URL)
        return
    }
    try {
        val schedules = createUseCase(baseUrl)
            .execute(route.fromId, route.toId, TaipeiClock.todayDate(), system)
        prefs.saveRefreshResult(context, route, schedules, TaipeiClock.nowTime())
    } catch (_: DateUnavailableException) {
        prefs.saveRefreshError(context, WidgetErrorText.ERR_DATE_UNAVAILABLE)
    } catch (_: Exception) {
        prefs.saveRefreshError(context, WidgetErrorText.QUERY_FAILED)
    }
}
