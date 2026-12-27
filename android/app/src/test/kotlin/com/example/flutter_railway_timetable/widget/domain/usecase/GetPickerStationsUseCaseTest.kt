package com.example.flutter_railway_timetable.widget.domain.usecase

import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.PickerStationDefaults
import com.example.flutter_railway_timetable.widget.domain.repository.IWidgetStationRepository
import io.mockk.coEvery
import io.mockk.mockk
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class GetPickerStationsUseCaseTest {

    private val repository = mockk<IWidgetStationRepository>()
    private val useCase = GetPickerStationsUseCase(repository)

    @Test
    fun `資料庫的站數不少於預設清單時原樣回傳`() = runBlocking {
        val tenStations = (0 until 12).map {
            PickerStation("Station$it", "id$it", "TR", it)
        }
        coEvery { repository.getStations("TR") } returns tenStations

        val result = useCase.execute("TR")

        assertEquals(tenStations, result)
    }

    @Test
    fun `falls back fully to defaults when DB is empty`() = runBlocking {
        coEvery { repository.getStations("TR") } returns emptyList()

        val result = useCase.execute("TR")

        assertEquals(PickerStationDefaults.stations("TR"), result)
    }

    @Test
    fun `tops up to 10 stations when DB has fewer entries, skipping duplicates by name`() = runBlocking {
        val partial = listOf(
            PickerStation("臺北", "1000", "TR", 0),
            PickerStation("板橋", "1020", "TR", 1),
        )
        coEvery { repository.getStations("TR") } returns partial

        val result = useCase.execute("TR")

        assertEquals(10, result.size)
        // 資料庫裡的排在前面
        assertEquals("臺北", result[0].name)
        assertEquals("板橋", result[1].name)
        // 其餘用預設清單補，站名不重複
        assertEquals(10, result.map { it.name }.toSet().size)
    }

    @Test
    fun `高鐵資料庫不足 12 站時，用預設清單裡還沒出現的站依序補到 12 站`() = runBlocking {
        coEvery { repository.getStations("HSR") } returns listOf(
            PickerStation("左營", "1070", "HSR", 0),
            PickerStation("臺北", "1000", "HSR", 1),
            PickerStation("臺中", "1040", "HSR", 2),
        )

        val result = useCase.execute("HSR")

        assertEquals(
            listOf("左營", "臺北", "臺中", "南港", "板橋", "桃園", "新竹", "苗栗", "彰化", "雲林", "嘉義", "臺南"),
            result.map { it.name },
        )
    }

    @Test
    fun `高鐵資料庫有 10 站時也補到 12 站`() = runBlocking {
        val ten = PickerStationDefaults.stations("HSR").take(10)
        coEvery { repository.getStations("HSR") } returns ten

        val result = useCase.execute("HSR")

        assertEquals(ten.map { it.name } + listOf("臺南", "左營"), result.map { it.name })
    }

    @Test
    fun `高鐵資料庫剛好 12 站時原樣回傳`() = runBlocking {
        val reordered = PickerStationDefaults.stations("HSR").reversed()
        coEvery { repository.getStations("HSR") } returns reordered

        assertEquals(reordered, useCase.execute("HSR"))
    }

    @Test
    fun `資料庫有預設清單沒有的站名：排在前面，補到預設清單的站數為止`() = runBlocking {
        coEvery { repository.getStations("HSR") } returns listOf(PickerStation("測試站", "9999", "HSR", 0))

        val result = useCase.execute("HSR")

        assertEquals(
            listOf("測試站", "南港", "臺北", "板橋", "桃園", "新竹", "苗栗", "臺中", "彰化", "雲林", "嘉義", "臺南"),
            result.map { it.name },
        )
    }

    @Test
    fun `falls back to defaults when repository throws`() = runBlocking {
        coEvery { repository.getStations("HSR") } throws RuntimeException("db unavailable")

        val result = useCase.execute("HSR")

        assertEquals(PickerStationDefaults.stations("HSR"), result)
        assertTrue(result.all { it.system == "HSR" })
    }

    @Test
    fun `system parameter selects correct defaults set`() = runBlocking {
        coEvery { repository.getStations("HSR") } returns emptyList()

        val result = useCase.execute("HSR")

        assertTrue(result.all { it.system == "HSR" })
        // 南港、左營只有高鐵有，台鐵的預設清單裡不會出現
        assertTrue(result.any { it.name == "南港" })
    }
}