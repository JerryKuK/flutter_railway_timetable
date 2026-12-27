package com.example.flutter_railway_timetable.widget.data.network

import android.content.Context
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.domain.entity.BackendFailure
import com.example.flutter_railway_timetable.widget.domain.entity.BackendResult
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.withTimeoutOrNull

// 一次向後端取資料最多等多久。Glance 執行操作用的是系統給廣播接收器的時間（前景廣播 10 到 20 秒），
// 自己沒有上限；超過會被系統中止，錯誤來不及寫下，畫面就停在上一個樣子。留 2 秒給前後的重畫。
// 取班次最多連兩次（今天、隔天），共用這個上限。
private const val REQUEST_TIMEOUT_MS = 8_000L

// 向後端取資料的入口。後端網址讀 App 存下的設定；沒有（還沒開過 App）就不建立 repository、不發請求。
// 建立 repository 與 fetch 丟出的例外分成「這天尚未提供」與「其他失敗」；被取消不算失敗，照樣往外丟。
// fetch 超過時間上限：先用 keepIfTimedOut 交出過到那時為止的結果就回那一份，沒交出過算「其他失敗」。
// 失敗之後怎麼辦由呼叫端決定。
suspend fun <R, T> fetchFromBackend(
    context: Context,
    createRepository: (baseUrl: String) -> R,
    fetch: suspend (repository: R, keepIfTimedOut: (T) -> Unit) -> T,
): BackendResult<T> {
    val baseUrl = ApiBaseUrlPrefs.load(context)
    if (baseUrl.isNullOrBlank()) return BackendResult.Failure(BackendFailure.NO_BASE_URL)
    var kept: BackendResult.Success<T>? = null
    return try {
        val repository = createRepository(baseUrl)
        // withTimeoutOrNull 只在自己的上限到了才回 null；外層的取消照樣往外丟。
        withTimeoutOrNull(REQUEST_TIMEOUT_MS) {
            BackendResult.Success(fetch(repository) { kept = BackendResult.Success(it) })
        } ?: kept ?: BackendResult.Failure(BackendFailure.QUERY_FAILED)
    } catch (_: DateUnavailableException) {
        BackendResult.Failure(BackendFailure.DATE_UNAVAILABLE)
    } catch (e: CancellationException) {
        throw e
    } catch (_: Exception) {
        BackendResult.Failure(BackendFailure.QUERY_FAILED)
    }
}
