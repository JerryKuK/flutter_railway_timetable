package com.example.flutter_railway_timetable.widget.data.network

import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.domain.entity.BackendFailure
import com.example.flutter_railway_timetable.widget.domain.entity.BackendResult
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.testutil.contextWith
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.withTimeoutOrNull
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Test
import kotlin.time.Duration.Companion.seconds

// 向後端取資料的入口：有沒有後端網址、取到什麼、失敗分成哪一種。
class BackendFetchTest {

    private val context = contextWith()

    @Test
    fun `沒存過後端網址或存的是空白時回沒有後端網址，不建立 repository`() = runBlocking {
        listOf(null, "", "  ").forEach { saved ->
            saved?.let { ApiBaseUrlPrefs.save(context, it) }
            var created = false

            val result = fetchFromBackend(context, { created = true; "repository" }) { _, _ -> "不該執行" }

            assertEquals(BackendResult.Failure(BackendFailure.NO_BASE_URL), result)
            assertFalse("沒有後端網址時不可建立 repository", created)
        }
    }

    @Test
    fun `有後端網址時用它建立 repository，回取到的值`() = runBlocking {
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")

        val result = fetchFromBackend(context, { baseUrl -> "repository@$baseUrl" }) { repository, _ -> "$repository 的班次" }

        assertEquals(BackendResult.Success("repository@http://10.0.2.2:8080 的班次"), result)
    }

    @Test
    fun `取的過程丟出這天尚未提供時回這天尚未提供`() = runBlocking {
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")

        val result = fetchFromBackend<String, String>(context, { "repository" }) { _, _ ->
            throw DateUnavailableException("2026-12-28")
        }

        assertEquals(BackendResult.Failure(BackendFailure.DATE_UNAVAILABLE), result)
    }

    @Test
    fun `其他例外一律回其他失敗，建立 repository 時丟的也算`() = runBlocking {
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")

        val whileFetching = fetchFromBackend<String, String>(context, { "repository" }) { _, _ -> error("HTTP 503") }
        val whileCreating = fetchFromBackend<String, String>(context, { error("網址格式不對") }) { _, _ -> "不該執行" }

        assertEquals(BackendResult.Failure(BackendFailure.QUERY_FAILED), whileFetching)
        assertEquals(BackendResult.Failure(BackendFailure.QUERY_FAILED), whileCreating)
    }

    @Test
    fun `超過時間上限：先交出過結果就回那一份，沒交出過算其他失敗`() = runTest(timeout = 5.seconds) {
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")

        val kept = fetchFromBackend<String, String>(context, { "repository" }) { _, keepIfTimedOut ->
            keepIfTimedOut("今天的班次")
            awaitCancellation()
        }
        val nothingKept = fetchFromBackend<String, String>(context, { "repository" }) { _, _ -> awaitCancellation() }

        assertEquals(BackendResult.Success("今天的班次"), kept)
        assertEquals(BackendResult.Failure(BackendFailure.QUERY_FAILED), nothingKept)
    }

    @Test
    fun `取的過程被取消：往外丟，不轉成失敗，交出過的結果也不用`() = runBlocking {
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")
        var result: BackendResult<String>? = null

        val job = launch(start = CoroutineStart.UNDISPATCHED) {
            result = fetchFromBackend<String, String>(context, { "repository" }) { _, keepIfTimedOut ->
                keepIfTimedOut("今天的班次")
                awaitCancellation()
            }
        }
        job.cancelAndJoin()

        assertNull(result)
    }

    @Test
    fun `外層先到的時間上限不算自己的：照取消處理`() = runTest(timeout = 5.seconds) {
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")
        var result: BackendResult<String>? = null

        withTimeoutOrNull(1_000) {
            result = fetchFromBackend<String, String>(context, { "repository" }) { _, keepIfTimedOut ->
                keepIfTimedOut("今天的班次")
                awaitCancellation()
            }
        }

        assertNull(result)
    }

    @Test
    fun `交出過結果之後丟出別的例外，照樣算失敗`() = runBlocking {
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")

        val result = fetchFromBackend<String, String>(context, { "repository" }) { _, keepIfTimedOut ->
            keepIfTimedOut("今天的班次")
            error("HTTP 503")
        }

        assertEquals(BackendResult.Failure(BackendFailure.QUERY_FAILED), result)
    }
}
