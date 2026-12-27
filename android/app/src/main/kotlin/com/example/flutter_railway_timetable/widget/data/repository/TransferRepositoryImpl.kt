package com.example.flutter_railway_timetable.widget.data.repository

import com.example.flutter_railway_timetable.widget.data.network.BackendApiClient
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.repository.ITransferRepository

class TransferRepositoryImpl(
    private val apiClient: BackendApiClient
) : ITransferRepository {

    override suspend fun getTransferStations(): List<TransferStation> =
        apiClient.fetchTransferStations()
}
