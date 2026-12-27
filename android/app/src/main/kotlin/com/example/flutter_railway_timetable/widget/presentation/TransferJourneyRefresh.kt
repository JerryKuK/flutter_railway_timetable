package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import com.example.flutter_railway_timetable.widget.data.network.BackendApiClient
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.data.repository.TransferRepositoryImpl
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState
import com.example.flutter_railway_timetable.widget.domain.repository.ITransferRepository
import com.example.flutter_railway_timetable.widget.domain.usecase.FindNextTransferJourneyUseCase
import com.example.flutter_railway_timetable.widget.util.TaipeiClock
import java.util.Date
import java.util.UUID

internal fun transferRepository(baseUrl: String): ITransferRepository =
    TransferRepositoryImpl(BackendApiClient(baseUrl))

// 改動路線的操作存好新路線之後：先畫出新路線，再取班次、再畫一次。
internal suspend fun redrawAndRefreshTransferJourney(context: Context, glanceId: GlanceId) {
    redrawTransferWidget(context, glanceId)
    refreshTransferJourney(context, ::transferRepository)
    redrawTransferWidget(context, glanceId)
}

// 路線不完整或還在路線設定畫面就不取；失敗只寫錯誤，不動上次的更新時間。
internal suspend fun refreshTransferJourney(
    context: Context,
    createRepository: (baseUrl: String) -> ITransferRepository,
    now: Date = Date(),
) {
    val saved = TransferWidgetPrefs.load(context)
    if (saved.isInRouteSetup) return
    val route = saved.route
    val from = route.from ?: return
    val transferStation = route.transferStation ?: return
    val to = route.to ?: return

    val requestId = UUID.randomUUID().toString()
    TransferWidgetPrefs.update(context) { it.copy(journeyRequestId = requestId) }

    // 等連線時旅客可能又做了別的操作：路線改了或又取了一次就丟掉這次的結果，否則也只改班次的部分。
    fun saveIfCurrent(change: (TransferWidgetState) -> TransferWidgetState) =
        TransferWidgetPrefs.update(context) {
            if (it.journeyRequestId == requestId && it.route == route) change(it).copy(journeyRequestId = null) else it
        }

    val baseUrl = ApiBaseUrlPrefs.load(context)
    if (baseUrl.isNullOrBlank()) {
        saveIfCurrent { it.copy(error = WidgetErrorText.ERR_NO_BASE_URL) }
        return
    }
    try {
        val result = FindNextTransferJourneyUseCase(createRepository(baseUrl)).execute(
            direction = route.direction,
            fromId = from.id,
            viaId = transferStation.on(route.direction.firstSystem).id,
            toId = to.id,
            now = now,
        )
        saveIfCurrent { it.copy(result = result, error = null, updatedAt = TaipeiClock.nowTime(now)) }
    } catch (_: DateUnavailableException) {
        saveIfCurrent { it.copy(error = WidgetErrorText.ERR_DATE_UNAVAILABLE) }
    } catch (_: Exception) {
        saveIfCurrent { it.copy(error = WidgetErrorText.ERR_QUERY_FAILED) }
    }
}
