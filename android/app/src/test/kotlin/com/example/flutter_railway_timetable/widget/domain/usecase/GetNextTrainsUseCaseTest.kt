package com.example.flutter_railway_timetable.widget.domain.usecase

import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.repository.ITrainScheduleRepository
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.mockk
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.fail
import org.junit.Test
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

class GetNextTrainsUseCaseTest {

    private val repository = mockk<ITrainScheduleRepository>()
    private val useCase = GetNextTrainsUseCase(repository)

    private fun atTaipei(yyyyMMddHHmm: String) =
        SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.US)
            .apply { timeZone = TimeZone.getTimeZone("Asia/Taipei") }
            .parse(yyyyMMddHHmm)!!

    private fun train(dep: String, num: String) = WidgetSchedule(dep, "23:59", "自強", num)

    @Test
    fun `查今天時帶現在的台北時間與 3 班，滿 3 班就不查隔天`() = runBlocking {
        val today = listOf(train("10:00", "#1"), train("10:30", "#2"), train("11:00", "#3"))
        coEvery { repository.getSchedules("1000", "4400", "2026-05-08", "TR", "09:41", 3) } returns today

        val result = useCase.execute("1000", "4400", "2026-05-08", "TR", atTaipei("2026-05-08 09:41"))

        assertEquals(today, result)
        coVerify(exactly = 0) { repository.getSchedules(any(), any(), "2026-05-09", any(), any(), any()) }
    }

    @Test
    fun `今天不足 3 班時查隔天，不帶 after，數量是還缺的班數`() = runBlocking {
        coEvery { repository.getSchedules(any(), any(), "2026-05-08", "HSR", "22:00", 3) } returns
            listOf(train("23:30", "#100"))
        coEvery { repository.getSchedules(any(), any(), "2026-05-09", "HSR", null, 2) } returns
            listOf(train("06:00", "#200"), train("06:30", "#201"))

        val result = useCase.execute("1000", "1070", "2026-05-08", "HSR", atTaipei("2026-05-08 22:00"))

        assertEquals(listOf("#100", "#200", "#201"), result.map { it.num })
    }

    @Test
    fun `今天沒有班次時隔天查 3 班`() = runBlocking {
        coEvery { repository.getSchedules(any(), any(), "2026-05-08", any(), any(), any()) } returns emptyList()
        coEvery { repository.getSchedules(any(), any(), "2026-05-09", "TR", null, 3) } returns
            listOf(train("05:00", "#200"))

        val result = useCase.execute("1000", "4400", "2026-05-08", "TR", atTaipei("2026-05-08 23:59"))

        assertEquals(listOf("#200"), result.map { it.num })
    }

    @Test
    fun `隔天查詢失敗就忽略，只回今天的`() = runBlocking {
        coEvery { repository.getSchedules(any(), any(), "2026-05-08", any(), any(), any()) } returns
            listOf(train("23:30", "#100"))
        coEvery { repository.getSchedules(any(), any(), "2026-05-09", any(), any(), any()) } throws
            RuntimeException("network")

        val result = useCase.execute("1000", "4400", "2026-05-08", "TR", atTaipei("2026-05-08 22:00"))

        assertEquals(listOf("#100"), result.map { it.num })
    }

    @Test
    fun `隔天尚未提供也忽略，今天與隔天都沒有就回空清單`() = runBlocking {
        coEvery { repository.getSchedules(any(), any(), "2026-05-08", any(), any(), any()) } returns emptyList()
        coEvery { repository.getSchedules(any(), any(), "2026-05-09", any(), any(), any()) } throws
            DateUnavailableException("2026-05-09")

        val result = useCase.execute("1000", "4400", "2026-05-08", "TR", atTaipei("2026-05-08 12:00"))

        assertEquals(emptyList<WidgetSchedule>(), result)
    }

    @Test
    fun `今天尚未提供時往外丟`() = runBlocking {
        coEvery { repository.getSchedules(any(), any(), "2026-05-08", any(), any(), any()) } throws
            DateUnavailableException("2026-05-08")

        try {
            useCase.execute("1000", "4400", "2026-05-08", "TR", atTaipei("2026-05-08 12:00"))
            fail("expected DateUnavailableException")
        } catch (_: DateUnavailableException) {
        }
    }
}
