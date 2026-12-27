package com.example.flutter_railway_timetable.widget.domain.repository

import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferTrain

interface ITransferRepository {
    // 順序照後端。
    suspend fun getTransferStations(): List<TransferStation>

    // 某個營運日的第一頁。viaId 是轉乘站在第一段那一側的代碼；after 是 null 時從當天最早的開始。
    suspend fun getTransferTrains(
        direction: TransferDirection,
        fromId: String,
        viaId: String,
        toId: String,
        date: String,
        after: String?,
    ): List<TransferTrain>
}
