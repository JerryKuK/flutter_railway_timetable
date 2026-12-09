package com.example.flutter_railway_timetable.widget.domain.repository

import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule

interface ITrainScheduleRepository {
    // system: "TR" or "HSR"。after 是 HH:mm（台北時間），null 表示從當天最早的班次起。
    // 後端沒有這天的時刻表時丟出 DateUnavailableException。
    suspend fun getSchedules(
        fromId: String,
        toId: String,
        date: String,
        system: String,
        after: String?,
        limit: Int,
    ): List<WidgetSchedule>
}
