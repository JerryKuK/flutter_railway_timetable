package com.example.flutter_railway_timetable.widget.data.repository

import com.example.flutter_railway_timetable.widget.data.network.BackendApiClient
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.repository.ITrainScheduleRepository

class TrainScheduleRepositoryImpl(
    private val apiClient: BackendApiClient
) : ITrainScheduleRepository {

    override suspend fun getSchedules(
        fromId: String,
        toId: String,
        date: String,
        system: String,
        after: String?,
        limit: Int,
    ): List<WidgetSchedule> =
        apiClient.fetchSchedules(system, fromId, toId, date, after, perPage = limit)
}
