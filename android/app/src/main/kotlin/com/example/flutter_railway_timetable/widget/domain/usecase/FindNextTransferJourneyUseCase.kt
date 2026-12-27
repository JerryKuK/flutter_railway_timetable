package com.example.flutter_railway_timetable.widget.domain.usecase

import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferJourney
import com.example.flutter_railway_timetable.widget.domain.entity.TransferNotFound
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSearchResult
import com.example.flutter_railway_timetable.widget.domain.entity.TransferTrain
import com.example.flutter_railway_timetable.widget.domain.repository.ITransferRepository
import com.example.flutter_railway_timetable.widget.util.TaipeiClock
import java.util.Date

// 挑出現在之後第一趟接得上第二段的行程；今天已經沒有第一段時改看隔天最早的。
class FindNextTransferJourneyUseCase(private val repository: ITransferRepository) {

    // 今天的查詢失敗往外丟；隔天的失敗當成沒有車。
    // 查隔天之前先把「今天沒有車」交給 [onResultWithoutTomorrow]：查隔天被中止（超過時間上限）時，呼叫端就用它。
    suspend fun execute(
        direction: TransferDirection,
        fromId: String,
        viaId: String,
        toId: String,
        now: Date,
        onResultWithoutTomorrow: (TransferSearchResult) -> Unit = {},
    ): TransferSearchResult {
        val today = TaipeiClock.todayDate(now)
        val todayTrains = repository.getTransferTrains(
            direction, fromId, viaId, toId, today, after = TaipeiClock.nowTime(now)
        )
        if (todayTrains.isNotEmpty()) return pick(todayTrains, today)
        onResultWithoutTomorrow(TransferNotFound.NO_TRAINS)

        val tomorrow = TaipeiClock.tomorrowDate(now)
        val tomorrowTrains = try {
            repository.getTransferTrains(direction, fromId, viaId, toId, tomorrow, after = null)
        } catch (_: Exception) {
            emptyList()
        }
        return if (tomorrowTrains.isEmpty()) TransferNotFound.NO_TRAINS else pick(tomorrowTrains, tomorrow)
    }

    private fun pick(trains: List<TransferTrain>, serviceDate: String): TransferSearchResult {
        val train = trains.firstOrNull { it.connections.isNotEmpty() }
            ?: return TransferNotFound.NO_CONNECTION
        val connection = train.connections.first()
        return TransferJourney(
            firstLeg = train.firstLeg,
            secondLeg = connection.secondLeg,
            transferMinutes = connection.transferMinutes,
            totalMinutes = connection.totalMinutes,
            serviceDate = serviceDate,
        )
    }
}
