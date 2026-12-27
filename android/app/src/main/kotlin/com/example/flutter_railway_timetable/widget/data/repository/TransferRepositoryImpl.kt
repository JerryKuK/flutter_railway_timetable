package com.example.flutter_railway_timetable.widget.data.repository

import com.example.flutter_railway_timetable.widget.data.network.BackendApiClient
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferTrain
import com.example.flutter_railway_timetable.widget.domain.repository.ITransferRepository

class TransferRepositoryImpl(
    private val apiClient: BackendApiClient
) : ITransferRepository {

    override suspend fun getTransferStations(): List<TransferStation> =
        apiClient.fetchTransferStations()

    override suspend fun getTransferTrains(
        direction: TransferDirection,
        fromId: String,
        viaId: String,
        toId: String,
        date: String,
        after: String?,
    ): List<TransferTrain> = apiClient.fetchTransferTrains(direction, fromId, viaId, toId, date, after)
}
