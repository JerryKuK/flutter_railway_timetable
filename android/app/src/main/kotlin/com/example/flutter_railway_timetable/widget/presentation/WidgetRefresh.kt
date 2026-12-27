package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import com.example.flutter_railway_timetable.widget.data.network.BackendApiClient
import com.example.flutter_railway_timetable.widget.data.network.fetchFromBackend
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsBase
import com.example.flutter_railway_timetable.widget.data.repository.TrainScheduleRepositoryImpl
import com.example.flutter_railway_timetable.widget.domain.entity.BackendResult
import com.example.flutter_railway_timetable.widget.domain.repository.ITrainScheduleRepository
import com.example.flutter_railway_timetable.widget.domain.usecase.GetNextTrainsUseCase
import com.example.flutter_railway_timetable.widget.util.TaipeiClock
import java.util.Date

internal fun backendRepository(baseUrl: String): ITrainScheduleRepository =
    TrainScheduleRepositoryImpl(BackendApiClient(baseUrl))

// 台鐵與高鐵小工具共用的查詢流程：查存著的路線，還沒選過車站就查預設路線；
// 沒有後端網址就不發請求。成功只寫班次與更新時間、路線不動；
// 失敗清空班次、記下錯誤，不動上次的更新時間。
// 等連線時又按了一次查詢，先按的這次什麼都不寫。
internal suspend fun refreshSchedules(
    context: Context,
    prefs: WidgetPrefsBase,
    system: String,
    createRepository: (baseUrl: String) -> ITrainScheduleRepository,
    now: () -> Date,
) {
    val queryId = prefs.beginQuery(context)
    val route = prefs.load(context).routeOrDefault(system)
    val queryTime = now()
    val result = fetchFromBackend(context, createRepository) { repository, keepIfTimedOut ->
        GetNextTrainsUseCase(repository).execute(route.fromId, route.toId, system, queryTime, keepIfTimedOut)
    }
    prefs.updateIfLatestQuery(context, queryId) {
        // 等連線時旅客換了車站：這次的結果與錯誤都丟掉。
        if (it.routeOrDefault(system) != route) return@updateIfLatestQuery it
        when (result) {
            is BackendResult.Success -> it.copy(
                schedules = result.value,
                lastError = null,
                lastUpdate = TaipeiClock.nowTime(now()),
            )
            // 失敗：清空班次、記下錯誤碼。
            is BackendResult.Failure -> it.copy(schedules = emptyList(), lastError = WidgetErrorText.code(result.reason))
        }
    }
}
