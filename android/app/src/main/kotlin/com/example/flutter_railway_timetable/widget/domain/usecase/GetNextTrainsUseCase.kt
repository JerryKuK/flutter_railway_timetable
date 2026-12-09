package com.example.flutter_railway_timetable.widget.domain.usecase

import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.repository.ITrainScheduleRepository
import com.example.flutter_railway_timetable.widget.util.TaipeiClock
import java.util.Date

// 篩選與排序交給後端：今天只取現在之後的班次，不足再用隔天最早的補足。
class GetNextTrainsUseCase(private val repository: ITrainScheduleRepository) {

    suspend fun execute(
        fromId: String,
        toId: String,
        date: String,
        system: String,
        now: Date = Date(),
    ): List<WidgetSchedule> {
        val today = repository.getSchedules(
            fromId, toId, date, system,
            after = TaipeiClock.nowTime(now),
            limit = MAX_RESULTS,
        ).take(MAX_RESULTS)

        if (today.size >= MAX_RESULTS) return today

        val tomorrow = try {
            repository.getSchedules(
                fromId, toId, TaipeiClock.tomorrowDate(now), system,
                after = null,
                limit = MAX_RESULTS - today.size,
            )
        } catch (_: Exception) {
            emptyList()
        }

        return (today + tomorrow).take(MAX_RESULTS)
    }

    private companion object {
        const val MAX_RESULTS = 3
    }
}
