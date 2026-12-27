package com.example.flutter_railway_timetable.widget.domain.repository

import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation

interface ITransferRepository {
    // 順序照後端。
    suspend fun getTransferStations(): List<TransferStation>
}
