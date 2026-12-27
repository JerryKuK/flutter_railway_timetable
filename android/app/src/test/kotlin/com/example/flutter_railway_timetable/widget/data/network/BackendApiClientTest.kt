package com.example.flutter_railway_timetable.widget.data.network

import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.TransferConnection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSideStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferTrain
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import kotlinx.coroutines.runBlocking
import mockwebserver3.MockResponse
import mockwebserver3.MockWebServer
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Before
import org.junit.Test

class BackendApiClientTest {

    private lateinit var server: MockWebServer
    private lateinit var client: BackendApiClient

    @Before
    fun setUp() {
        server = MockWebServer()
        server.start()
        client = BackendApiClient(server.url("/").toString())
    }

    @After
    fun tearDown() {
        server.close()
    }

    private fun enqueueJson(body: String, code: Int = 200) {
        server.enqueue(MockResponse(code = code, body = body))
    }

    @Test
    fun `台鐵查詢打後端時刻表端點並帶上 from to date after per_page 且不帶 Authorization`() = runBlocking {
        enqueueJson("""{"total":0,"trains":[]}""")

        client.fetchSchedules("TR", "1000", "4400", "2026-05-09", after = "08:15", perPage = 3)

        val request = server.takeRequest()
        val url = request.url
        assertEquals("/api/v1/tra/timetable", url.encodedPath)
        assertEquals("1000", url.queryParameter("from"))
        assertEquals("4400", url.queryParameter("to"))
        assertEquals("2026-05-09", url.queryParameter("date"))
        assertEquals("08:15", url.queryParameter("after"))
        assertEquals("3", url.queryParameter("per_page"))
        assertNull(request.headers["Authorization"])
    }

    @Test
    fun `高鐵查詢打 thsr 端點且 after 為 null 時不送 after`() = runBlocking {
        enqueueJson("""{"total":0,"trains":[]}""")

        client.fetchSchedules("HSR", "1000", "1070", "2026-05-10", after = null, perPage = 2)

        val url = server.takeRequest().url
        assertEquals("/api/v1/thsr/timetable", url.encodedPath)
        assertEquals("2026-05-10", url.queryParameter("date"))
        assertNull(url.queryParameter("after"))
        assertEquals("2", url.queryParameter("per_page"))
    }

    @Test
    fun `台鐵回應轉成台北時區 HH_mm 並帶後端給的車種`() = runBlocking {
        enqueueJson(
            """
            {"total":1,"page":1,"per_page":3,"trains":[{
              "train_no":"152","train_type_code":"3","train_type_name_zh":"自強",
              "departure_time":"2026-05-09T08:30:00+08:00",
              "arrival_time":"2026-05-09T11:45:00+08:00",
              "fares":{"adult":843}
            }]}
            """.trimIndent()
        )

        val result = client.fetchSchedules("TR", "1000", "4400", "2026-05-09", "08:00", 3)

        assertEquals(listOf(WidgetSchedule("08:30", "11:45", "自強", "#152")), result)
    }

    @Test
    fun `非台北時區的時間也換算成台北時間`() = runBlocking {
        enqueueJson(
            """{"total":1,"trains":[{"train_no":"1","train_type_name_zh":"區間",
            "departure_time":"2026-05-09T15:50:00Z","arrival_time":"2026-05-09T16:10:00+00:00"}]}"""
        )

        val result = client.fetchSchedules("TR", "1000", "1001", "2026-05-09", null, 3)

        assertEquals("23:50", result[0].dep)
        assertEquals("00:10", result[0].arr)
    }

    @Test
    fun `高鐵回應沒有車種名稱，車種留空`() = runBlocking {
        enqueueJson(
            """{"total":1,"trains":[{"train_no":"0617",
            "departure_time":"2026-05-09T16:20:00+08:00","arrival_time":"2026-05-09T16:28:00+08:00",
            "fares":null}]}"""
        )

        val result = client.fetchSchedules("HSR", "0990", "1000", "2026-05-09", null, 3)

        assertEquals(listOf(WidgetSchedule("16:20", "16:28", "", "#0617")), result)
    }

    @Test
    fun `空的 trains 回傳空清單`() = runBlocking {
        enqueueJson("""{"total":0,"page":1,"per_page":3,"trains":[]}""")

        val result = client.fetchSchedules("HSR", "1000", "1070", "2026-05-09", "23:00", 3)

        assertTrue(result.isEmpty())
    }

    @Test
    fun `404 丟出 DateUnavailableException`() = runBlocking {
        enqueueJson("""{"error":"timetable not available"}""", code = 404)

        try {
            client.fetchSchedules("TR", "1000", "4400", "2027-01-01", "08:00", 3)
            fail("expected DateUnavailableException")
        } catch (_: DateUnavailableException) {
        }
    }

    @Test
    fun `其他非 2xx 丟出一般例外而不是 DateUnavailableException`() = runBlocking {
        enqueueJson("""{"error":"upstream timeout"}""", code = 503)

        try {
            client.fetchSchedules("HSR", "1000", "1070", "2026-05-09", "08:00", 3)
            fail("expected exception")
        } catch (e: DateUnavailableException) {
            fail("503 must not be treated as date unavailable")
        } catch (_: Exception) {
        }
    }

    @Test
    fun `轉乘站清單打轉乘站端點，轉成成對的車站且順序照後端`() = runBlocking {
        enqueueJson(
            """
            {"transfer_stations":[
              {"tra":{"station_id":"1194","name_zh":"六家"},"thsr":{"station_id":"1030","name_zh":"新竹"}},
              {"tra":{"station_id":"1000","name_zh":"臺北"},"thsr":{"station_id":"1000","name_zh":"台北"}}
            ]}
            """.trimIndent()
        )

        val result = client.fetchTransferStations()

        assertEquals("/api/v1/transfers/stations", server.takeRequest().url.encodedPath)
        assertEquals(
            listOf(
                TransferStation(TransferSideStation("1194", "六家"), TransferSideStation("1030", "新竹")),
                TransferStation(TransferSideStation("1000", "臺北"), TransferSideStation("1000", "台北")),
            ),
            result,
        )
    }

    @Test
    fun `轉乘站清單非 2xx 時丟出例外`() = runBlocking {
        enqueueJson("""{"error":"upstream timeout"}""", code = 503)

        val result = runCatching { client.fetchTransferStations() }

        assertTrue(result.isFailure)
    }

    @Test
    fun `台鐵轉乘高鐵打對應的端點，回應轉成第一段與接得上的第二段`() = runBlocking {
        enqueueJson(
            """
            {"total":2,"page":1,"per_page":20,"service_date":"2026-12-27","trains":[
              {"train_no":"421","train_type_name_zh":"自強(3000)(EMU3000 型電車)",
               "departure_time":"2026-12-27T16:45:00+08:00","arrival_time":"2026-12-27T16:52:00+08:00",
               "second_legs":[]},
              {"train_no":"1234","train_type_name_zh":"區間",
               "departure_time":"2026-12-27T16:50:00+08:00","arrival_time":"2026-12-27T16:58:00+08:00",
               "second_legs":[{"train_no":"0845","transfer_minutes":13,"total_minutes":124,"fares":{"standard":1080},
                 "departure_time":"2026-12-27T17:11:00+08:00","arrival_time":"2026-12-27T18:54:00+08:00"}]}
            ]}
            """.trimIndent()
        )

        val result = client.fetchTransferTrains(
            TransferDirection.TRA_TO_THSR, "0990", "1000", "1050", "2026-12-27", after = "16:45"
        )

        val url = server.takeRequest().url
        assertEquals("/api/v1/transfers/tra-to-thsr/timetable", url.encodedPath)
        assertEquals("0990", url.queryParameter("from"))
        assertEquals("1000", url.queryParameter("via"))
        assertEquals("1050", url.queryParameter("to"))
        assertEquals("2026-12-27", url.queryParameter("date"))
        assertEquals("16:45", url.queryParameter("after"))
        assertNull("每頁筆數用後端預設", url.queryParameter("per_page"))
        assertEquals(
            listOf(
                TransferTrain(WidgetSchedule("16:45", "16:52", "自強(3000)(EMU3000 型電車)", "#421"), emptyList()),
                TransferTrain(
                    WidgetSchedule("16:50", "16:58", "區間", "#1234"),
                    listOf(TransferConnection(WidgetSchedule("17:11", "18:54", "", "#0845"), 13, 124)),
                ),
            ),
            result,
        )
    }

    @Test
    fun `高鐵轉乘台鐵打對應的端點，第一段沒有車種，after 為 null 時不送`() = runBlocking {
        enqueueJson(
            """
            {"trains":[{"train_no":"0802",
              "departure_time":"2026-12-28T06:10:00+08:00","arrival_time":"2026-12-28T07:52:00+08:00",
              "second_legs":[{"train_no":"152","train_type_name_zh":"普悠瑪(普悠瑪)","transfer_minutes":8,"total_minutes":117,
                "departure_time":"2026-12-28T08:00:00+08:00","arrival_time":"2026-12-28T08:07:00+08:00"}]}]}
            """.trimIndent()
        )

        val result = client.fetchTransferTrains(
            TransferDirection.THSR_TO_TRA, "1050", "1000", "0990", "2026-12-28", after = null
        )

        val url = server.takeRequest().url
        assertEquals("/api/v1/transfers/thsr-to-tra/timetable", url.encodedPath)
        assertNull(url.queryParameter("after"))
        assertEquals(
            listOf(
                TransferTrain(
                    WidgetSchedule("06:10", "07:52", "", "#0802"),
                    listOf(TransferConnection(WidgetSchedule("08:00", "08:07", "普悠瑪(普悠瑪)", "#152"), 8, 117)),
                ),
            ),
            result,
        )
    }

    @Test
    fun `第二段缺全程分鐘數時當成接不上，不自己算`() = runBlocking {
        enqueueJson(
            """
            {"trains":[{"train_no":"0802",
              "departure_time":"2026-12-28T06:10:00+08:00","arrival_time":"2026-12-28T07:52:00+08:00",
              "second_legs":[{"train_no":"152","train_type_name_zh":"區間","transfer_minutes":8,
                "departure_time":"2026-12-28T08:00:00+08:00","arrival_time":"2026-12-28T08:07:00+08:00"}]}]}
            """.trimIndent()
        )

        val result = client.fetchTransferTrains(
            TransferDirection.THSR_TO_TRA, "1050", "1000", "0990", "2026-12-28", after = null
        )

        assertEquals(listOf(TransferTrain(WidgetSchedule("06:10", "07:52", "", "#0802"), emptyList())), result)
    }

    @Test
    fun `轉乘時刻表 404 是尚未提供，其他非 2xx 是一般例外`() = runBlocking {
        suspend fun fetchFailure() = runCatching {
            client.fetchTransferTrains(TransferDirection.TRA_TO_THSR, "0990", "1000", "1050", "2028-12-27", null)
        }.exceptionOrNull()

        enqueueJson("""{"error":"no timetable"}""", code = 404)
        assertTrue(fetchFailure() is DateUnavailableException)

        enqueueJson("""{"error":"upstream timeout"}""", code = 503)
        val failure = fetchFailure()
        assertTrue(failure != null && failure !is DateUnavailableException)
    }
}
