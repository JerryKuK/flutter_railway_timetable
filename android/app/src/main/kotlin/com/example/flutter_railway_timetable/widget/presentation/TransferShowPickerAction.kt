package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStationsError
import com.example.flutter_railway_timetable.widget.domain.repository.ITransferRepository
import java.util.UUID

class TransferShowPickerAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        applyShowPicker(context, parameters)
        redrawTransferWidget(context, glanceId)

        // 先用上次存的清單打開選單，再取新的，等連線時畫面才不會沒反應。
        if (parameters[ActionKeys.mode] == TransferPicker.TRANSFER_STATION.name) {
            loadTransferStations(context, ::transferRepository)
            redrawTransferWidget(context, glanceId)
        }
    }

    companion object {
        fun applyShowPicker(context: Context, parameters: ActionParameters) {
            val picker = TransferPicker.valueOf(parameters[ActionKeys.mode] ?: return)
            // 轉乘站清單每次開啟都重取，上次的失敗不留到這次。
            TransferWidgetPrefs.update(context) { it.copy(picker = picker, transferStationsError = null) }
        }

        suspend fun loadTransferStations(
            context: Context,
            createRepository: (baseUrl: String) -> ITransferRepository,
        ) {
            val baseUrl = ApiBaseUrlPrefs.load(context)
            if (baseUrl.isNullOrBlank()) {
                TransferWidgetPrefs.update(context) {
                    it.copy(
                        transferStationsError = TransferStationsError.NO_BASE_URL,
                        transferStationsRequestId = null,
                    )
                }
                return
            }
            val requestId = UUID.randomUUID().toString()
            TransferWidgetPrefs.update(context) { it.copy(transferStationsRequestId = requestId) }
            // 後端回空清單也當成失敗。
            val fetched = try {
                createRepository(baseUrl).getTransferStations().ifEmpty { null }
            } catch (_: Exception) {
                null
            }
            // 等連線時旅客可能又做了別的操作，所以取完才讀狀態，只改清單的部分；又取了一次就丟掉這次的。
            TransferWidgetPrefs.update(context) { state ->
                if (state.transferStationsRequestId != requestId) return@update state
                val stations = fetched ?: state.transferStations
                state.copy(
                    transferStations = stations,
                    transferStationsError =
                        if (stations.isEmpty()) TransferStationsError.LOAD_FAILED else null,
                    transferStationsRequestId = null,
                )
            }
        }
    }
}
