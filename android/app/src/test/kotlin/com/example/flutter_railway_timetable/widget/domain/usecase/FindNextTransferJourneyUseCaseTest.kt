package com.example.flutter_railway_timetable.widget.domain.usecase

import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.TransferConnection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferJourney
import com.example.flutter_railway_timetable.widget.domain.entity.TransferNotFound
import com.example.flutter_railway_timetable.widget.domain.entity.TransferTrain
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.repository.ITransferRepository
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.mockk
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

class FindNextTransferJourneyUseCaseTest {

    private val repository = mockk<ITransferRepository>()
    private val useCase = FindNextTransferJourneyUseCase(repository)

    private val now = SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.US)
        .apply { timeZone = TimeZone.getTimeZone("Asia/Taipei") }
        .parse("2026-12-31 21:41")!!

    private val first = WidgetSchedule("22:00", "22:08", "區間", "#1")
    private val laterFirst = WidgetSchedule("22:10", "22:18", "自強", "#2")
    private val second = WidgetSchedule("22:31", "23:50", "標準", "#801")
    private val laterSecond = WidgetSchedule("22:46", "23:59", "標準", "#803")

    // 今天帶現在的台北時間，隔天不帶時間。
    private fun today() = coEvery {
        repository.getTransferTrains(TransferDirection.TRA_TO_THSR, "0990", "1000", "1050", "2026-12-31", "21:41")
    }

    private fun tomorrow() = coEvery {
        repository.getTransferTrains(TransferDirection.TRA_TO_THSR, "0990", "1000", "1050", "2027-01-01", null)
    }

    private fun verifyTomorrowNotQueried() = coVerify(exactly = 0) {
        repository.getTransferTrains(any(), any(), any(), any(), "2027-01-01", any())
    }

    private suspend fun execute() =
        useCase.execute(TransferDirection.TRA_TO_THSR, "0990", "1000", "1050", now)

    @Test
    fun `取第一個第一段與它的第一個第二段，不查隔天`() = runBlocking {
        today() returns listOf(
            TransferTrain(first, listOf(TransferConnection(second, 23), TransferConnection(laterSecond, 38))),
            TransferTrain(laterFirst, listOf(TransferConnection(second, 13))),
        )

        assertEquals(TransferJourney(first, second, 23, "2026-12-31"), execute())
        verifyTomorrowNotQueried()
    }

    @Test
    fun `第一個第一段接不上時跳到下一個接得上的`() = runBlocking {
        today() returns listOf(
            TransferTrain(first, emptyList()),
            TransferTrain(laterFirst, listOf(TransferConnection(laterSecond, 28))),
        )

        assertEquals(TransferJourney(laterFirst, laterSecond, 28, "2026-12-31"), execute())
    }

    @Test
    fun `有第一段但都接不上第二段是沒有接得上的班次，不查隔天`() = runBlocking {
        today() returns listOf(TransferTrain(first, emptyList()), TransferTrain(laterFirst, emptyList()))

        assertEquals(TransferNotFound.NO_CONNECTION, execute())
        verifyTomorrowNotQueried()
    }

    @Test
    fun `今天沒有第一段時查隔天且不帶時間，營運日是隔天`() = runBlocking {
        today() returns emptyList()
        tomorrow() returns listOf(TransferTrain(first, listOf(TransferConnection(second, 23))))

        assertEquals(TransferJourney(first, second, 23, "2027-01-01"), execute())
    }

    @Test
    fun `隔天有第一段但都接不上也是沒有接得上的班次`() = runBlocking {
        today() returns emptyList()
        tomorrow() returns listOf(TransferTrain(first, emptyList()))

        assertEquals(TransferNotFound.NO_CONNECTION, execute())
    }

    @Test
    fun `今天與隔天都沒有第一段，或隔天查詢失敗，是暫無班次資料`() = runBlocking {
        today() returns emptyList()

        tomorrow() returns emptyList()
        assertEquals(TransferNotFound.NO_TRAINS, execute())

        tomorrow() throws DateUnavailableException("2027-01-01")
        assertEquals(TransferNotFound.NO_TRAINS, execute())
    }

    @Test
    fun `今天查詢失敗時把錯誤丟出來，不查隔天`() = runBlocking {
        today() throws DateUnavailableException("2026-12-31")

        assertTrue(runCatching { execute() }.exceptionOrNull() is DateUnavailableException)
        verifyTomorrowNotQueried()
    }

    @Test
    fun `全程是第二段到站減第一段出發，跨午夜時加一天`() {
        assertEquals(110, TransferJourney(first, second, 23, "2026-12-31").totalMinutes)

        val afterMidnight = second.copy(arr = "00:09")
        assertEquals(129, TransferJourney(first, afterMidnight, 23, "2026-12-31").totalMinutes)
    }
}
