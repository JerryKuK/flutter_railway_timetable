package com.example.flutter_railway_timetable.widget.data.network

import android.content.Context
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.domain.entity.BackendFailure
import com.example.flutter_railway_timetable.widget.domain.entity.BackendResult
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException

// 向後端取資料的入口。後端網址讀 App 存下的設定；沒有（還沒開過 App）就不建立 repository、不發請求。
// 建立 repository 與 fetch 丟出的例外分成「這天尚未提供」與「其他失敗」。失敗之後怎麼辦由呼叫端決定。
suspend fun <R, T> fetchFromBackend(
    context: Context,
    createRepository: (baseUrl: String) -> R,
    fetch: suspend (R) -> T,
): BackendResult<T> {
    val baseUrl = ApiBaseUrlPrefs.load(context)
    if (baseUrl.isNullOrBlank()) return BackendResult.Failure(BackendFailure.NO_BASE_URL)
    return try {
        BackendResult.Success(fetch(createRepository(baseUrl)))
    } catch (_: DateUnavailableException) {
        BackendResult.Failure(BackendFailure.DATE_UNAVAILABLE)
    } catch (_: Exception) {
        BackendResult.Failure(BackendFailure.QUERY_FAILED)
    }
}
