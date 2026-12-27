package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import com.example.flutter_railway_timetable.widget.data.network.BackendApiClient
import com.example.flutter_railway_timetable.widget.data.network.fetchFromBackend
import com.example.flutter_railway_timetable.widget.data.prefs.TransferRequestKind
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.data.repository.TransferRepositoryImpl
import com.example.flutter_railway_timetable.widget.domain.entity.BackendFailure
import com.example.flutter_railway_timetable.widget.domain.entity.BackendResult
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSideStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStationsError
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState
import com.example.flutter_railway_timetable.widget.domain.repository.ITransferRepository
import com.example.flutter_railway_timetable.widget.domain.usecase.FindNextTransferJourneyUseCase
import com.example.flutter_railway_timetable.widget.util.TaipeiClock
import kotlinx.coroutines.withTimeout
import java.util.Date

// 一次向後端取資料最多等多久。Glance 執行操作用的是系統給廣播接收器的時間（前景廣播 10 到 20 秒），
// 自己沒有上限；超過會被系統中止，錯誤來不及寫下，畫面就停在「載入中…」。前後各重畫一次，留 2 秒。
// 取班次最多連兩次（今天、隔天），共用這個上限。
private const val REQUEST_TIMEOUT_MS = 8_000L

private fun transferRepository(baseUrl: String): ITransferRepository =
    TransferRepositoryImpl(BackendApiClient(baseUrl))

// 入口類別用的：重畫交給 Glance。
internal fun transferWidgetActions(context: Context, glanceId: GlanceId) =
    TransferWidgetActions(context, redraw = { redrawTransferWidget(context, glanceId) })

// 轉乘小工具各個操作的主體：狀態怎麼變、要不要取班次（ADR-0008）、什麼時候重畫。
// 入口類別只把參數翻成這裡的操作；redraw 正式用 Glance，測試用記錄器。
internal class TransferWidgetActions(
    private val context: Context,
    private val redraw: suspend () -> Unit,
    private val createRepository: (baseUrl: String) -> ITransferRepository = ::transferRepository,
    private val now: () -> Date = ::Date,
) {
    // 點出發站、轉乘站或到達站那一列。
    suspend fun openPicker(picker: TransferPicker) {
        // 轉乘站清單每次開啟都重取，上次的失敗不留到這次。
        update { it.copy(picker = picker, transferStationsError = null) }
        redraw()
        // 先用上次存的清單打開選單，再取新的，等連線時畫面才不會沒反應。
        if (picker == TransferPicker.TRANSFER_STATION) {
            loadTransferStations()
            redraw()
        }
    }

    suspend fun closePicker() {
        update { it.copy(picker = null) }
        redraw()
    }

    // 選站畫面已關（例如連點兩下）或正在選別的站時什麼都不做。
    suspend fun selectEndStation(station: TransferSideStation, isFrom: Boolean) = changeRoute { state ->
        val picker = if (isFrom) TransferPicker.FROM else TransferPicker.TO
        when {
            state.picker != picker -> null
            isFrom -> state.route.copy(from = station)
            else -> state.route.copy(to = station)
        }
    }

    // 選轉乘站的畫面已關或正在選別的站時什麼都不做。
    suspend fun selectTransferStation(pair: TransferStation) = changeRoute { state ->
        state.route.withTransferStation(pair).takeIf { state.picker == TransferPicker.TRANSFER_STATION }
    }

    suspend fun reverse() = changeRoute { it.route.reversed() }

    // 班次畫面的「設定」。
    suspend fun openRouteSetup() {
        update { it.copy(isInRouteSetup = true) }
        redraw()
    }

    // 路線設定畫面的「顯示班次」：離開後取一次班次。
    suspend fun showTimetable() {
        update { it.copy(isInRouteSetup = false) }
        redrawThenRefresh()
    }

    // 點「更新於」：取的期間保留畫面上的行程。
    suspend fun refresh() {
        refreshJourney()
        redraw()
    }

    private fun update(change: (TransferWidgetState) -> TransferWidgetState) =
        TransferWidgetPrefs.update(context, change)

    // newRoute 回 null 表示這個操作不該生效：什麼都不存、不重畫、不取班次。
    private suspend fun changeRoute(newRoute: (TransferWidgetState) -> TransferRoute?) {
        var changed = false
        update { state ->
            val route = newRoute(state) ?: return@update state
            changed = true
            state.withRoute(route)
        }
        if (changed) redrawThenRefresh()
    }

    // 先畫出新的路線或畫面，再取班次、再畫一次。
    private suspend fun redrawThenRefresh() {
        redraw()
        refreshJourney()
        redraw()
    }

    // 路線不完整或還在路線設定畫面就不取；失敗只寫錯誤，不動上次的更新時間。
    private suspend fun refreshJourney() {
        val saved = TransferWidgetPrefs.load(context)
        if (saved.isInRouteSetup) return
        val route = saved.route
        val from = route.from ?: return
        val transferStation = route.transferStation ?: return
        val to = route.to ?: return

        val request = TransferWidgetPrefs.beginRequest(context, TransferRequestKind.JOURNEY)

        // 等連線時旅客可能又做了別的操作：路線改了或又取了一次就丟掉這次的結果，否則也只改班次的部分。
        fun saveIfCurrent(change: (TransferWidgetState) -> TransferWidgetState) =
            TransferWidgetPrefs.updateIfLatest(context, request) {
                if (it.route == route) change(it) else it
            }

        val time = now()
        // 超過時間上限算在「其他失敗」。
        val result = fetchFromBackend(context, createRepository) { repository ->
            withTimeout(REQUEST_TIMEOUT_MS) {
                FindNextTransferJourneyUseCase(repository).execute(
                    direction = route.direction,
                    fromId = from.id,
                    viaId = transferStation.on(route.direction.firstSystem).id,
                    toId = to.id,
                    now = time,
                )
            }
        }
        saveIfCurrent {
            when (result) {
                is BackendResult.Success ->
                    it.copy(result = result.value, error = null, updatedAt = TaipeiClock.nowTime(time))
                is BackendResult.Failure -> it.copy(error = WidgetErrorText.code(result.reason))
            }
        }
    }

    // 取到就換掉上次存的清單；失敗、超過時間上限或拿到空的清單時沿用上次存的，沒有存過才算載入失敗。
    private suspend fun loadTransferStations() {
        val request = TransferWidgetPrefs.beginRequest(context, TransferRequestKind.TRANSFER_STATIONS)

        // 等連線時旅客可能又做了別的操作，所以取完才讀狀態，只改清單的部分；又取了一次就丟掉這次的。
        fun saveIfLatest(change: (TransferWidgetState) -> TransferWidgetState) =
            TransferWidgetPrefs.updateIfLatest(context, request, change)

        val result = fetchFromBackend(context, createRepository) { repository ->
            withTimeout(REQUEST_TIMEOUT_MS) { repository.getTransferStations() }
        }
        val fetched = when (result) {
            is BackendResult.Success -> result.value
            is BackendResult.Failure -> when (result.reason) {
                BackendFailure.NO_BASE_URL -> {
                    saveIfLatest { it.copy(transferStationsError = TransferStationsError.NO_BASE_URL) }
                    return
                }
                BackendFailure.DATE_UNAVAILABLE, BackendFailure.QUERY_FAILED -> emptyList()
            }
        }
        // 後端回空清單也當成失敗。
        saveIfLatest { state ->
            val stations = fetched.ifEmpty { state.transferStations }
            state.copy(
                transferStations = stations,
                transferStationsError = if (stations.isEmpty()) TransferStationsError.LOAD_FAILED else null,
            )
        }
    }
}
