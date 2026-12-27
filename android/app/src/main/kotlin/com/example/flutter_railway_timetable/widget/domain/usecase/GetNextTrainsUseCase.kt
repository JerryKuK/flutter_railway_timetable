package com.example.flutter_railway_timetable.widget.domain.usecase

import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.repository.ITrainScheduleRepository
import com.example.flutter_railway_timetable.widget.util.TaipeiClock
import java.util.Date

// 篩選與排序交給後端：今天只取現在之後的班次，不足再用隔天最早的補足。
class GetNextTrainsUseCase(private val repository: ITrainScheduleRepository) {

    // 今天的日期、after 與隔天的日期都由同一個 [now] 推出，跨午夜時不會一個是今天、一個是明天。
    // 補查隔天之前先把只有今天的結果交給 [onResultWithoutTomorrow]：補查被中止（超過時間上限）時，呼叫端還有它可以用。
    suspend fun execute(
        fromId: String,
        toId: String,
        system: String,
        now: Date = Date(),
        onResultWithoutTomorrow: (List<WidgetSchedule>) -> Unit = {},
    ): List<WidgetSchedule> {
        val today = repository.getSchedules(
            fromId, toId, TaipeiClock.todayDate(now), system,
            after = TaipeiClock.nowTime(now),
            limit = MAX_RESULTS,
        ).take(MAX_RESULTS)

        if (today.size >= MAX_RESULTS) return today
        onResultWithoutTomorrow(today)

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
