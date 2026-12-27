package com.example.flutter_railway_timetable.widget.data.network

import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.TransferConnection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferTrain
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSideStation
import com.example.flutter_railway_timetable.widget.util.TaipeiClock
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import java.text.SimpleDateFormat
import java.util.Locale

// 回傳順序以後端為準。
class BackendApiClient(baseUrl: String) {

    private val service: BackendApiService = Retrofit.Builder()
        .baseUrl(baseUrl.trimEnd('/') + "/")
        .addConverterFactory(GsonConverterFactory.create())
        .build()
        .create(BackendApiService::class.java)

    suspend fun fetchSchedules(
        system: String,
        fromId: String,
        toId: String,
        date: String,
        after: String?,
        perPage: Int,
    ): List<WidgetSchedule> {
        val railway = if (system == "HSR") "thsr" else "tra"
        val response = service.getTimetable(railway, fromId, toId, date, after, perPage)
        if (response.code() == 404) throw DateUnavailableException(date)
        if (!response.isSuccessful) error("backend HTTP ${response.code()}")
        val trains = response.body()?.trains.orEmpty()
        return trains.mapNotNull { train ->
            toSchedule(system, train.trainNo, train.trainTypeNameZh, train.departureTime, train.arrivalTime)
        }
    }

    suspend fun fetchTransferTrains(
        direction: TransferDirection,
        fromId: String,
        viaId: String,
        toId: String,
        date: String,
        after: String?,
    ): List<TransferTrain> {
        val path = when (direction) {
            TransferDirection.TRA_TO_THSR -> "tra-to-thsr"
            TransferDirection.THSR_TO_TRA -> "thsr-to-tra"
        }
        val response = service.getTransferTimetable(path, fromId, viaId, toId, date, after)
        if (response.code() == 404) throw DateUnavailableException(date)
        if (!response.isSuccessful) error("backend HTTP ${response.code()}")
        return response.body()?.trains.orEmpty().mapNotNull { train ->
            TransferTrain(
                firstLeg = toSchedule(
                    direction.firstSystem.name,
                    train.trainNo, train.trainTypeNameZh, train.departureTime, train.arrivalTime,
                ) ?: return@mapNotNull null,
                connections = train.secondLegs.orEmpty().mapNotNull { leg ->
                    TransferConnection(
                        secondLeg = toSchedule(
                            direction.secondSystem.name,
                            leg.trainNo, leg.trainTypeNameZh, leg.departureTime, leg.arrivalTime,
                        ) ?: return@mapNotNull null,
                        transferMinutes = leg.transferMinutes ?: return@mapNotNull null,
                    )
                },
            )
        }
    }

    suspend fun fetchTransferStations(): List<TransferStation> {
        val response = service.getTransferStations()
        if (!response.isSuccessful) error("backend HTTP ${response.code()}")
        return response.body()?.transferStations.orEmpty().mapNotNull { pair ->
            TransferStation(
                tra = pair.tra?.toTransferSideStation() ?: return@mapNotNull null,
                thsr = pair.thsr?.toTransferSideStation() ?: return@mapNotNull null,
            )
        }
    }

    // 缺出發或到達時間的班次無法顯示，回 null。
    private fun toSchedule(
        system: String,
        trainNo: String?,
        typeName: String?,
        departureTime: String?,
        arrivalTime: String?,
    ): WidgetSchedule? = WidgetSchedule(
        dep = departureTime?.let(::toTaipeiHourMinute) ?: return null,
        arr = arrivalTime?.let(::toTaipeiHourMinute) ?: return null,
        // 高鐵的班次沒有車種名稱，沿用小工具的預設字樣。
        type = if (system == "HSR") HSR_DEFAULT_TYPE else typeName.orEmpty(),
        num = "#${trainNo.orEmpty()}",
    )

    private fun BackendStation.toTransferSideStation(): TransferSideStation? {
        return TransferSideStation(id = stationId ?: return null, name = nameZh ?: return null)
    }

    private companion object {
        const val HSR_DEFAULT_TYPE = "標準"

        // 後端給 RFC 3339（例如 2026-05-09T08:30:00+08:00）。minSdk 24 沒有 java.time（要 API 26），
        // 所以把時區的冒號拿掉後用 SimpleDateFormat 的 RFC 822 Z 解析。
        fun toTaipeiHourMinute(rfc3339: String): String? {
            val normalized = rfc3339
                .replace(Regex("Z$"), "+0000")
                .replace(Regex("([+-]\\d{2}):(\\d{2})$"), "$1$2")
            val parsed = try {
                SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ssZ", Locale.US).parse(normalized)
            } catch (_: Exception) {
                null
            } ?: return null
            return TaipeiClock.trainTime(parsed)
        }
    }
}
