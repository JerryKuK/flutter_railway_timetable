package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.network.BackendApiClient
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.data.repository.TransferRepositoryImpl
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStationsError
import com.example.flutter_railway_timetable.widget.domain.repository.ITransferRepository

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
            loadTransferStations(context) { TransferRepositoryImpl(BackendApiClient(it)) }
            redrawTransferWidget(context, glanceId)
        }
    }

    companion object {
        fun applyShowPicker(context: Context, parameters: ActionParameters) {
            val picker = TransferPicker.valueOf(parameters[ActionKeys.mode] ?: return)
            TransferWidgetPrefs.save(context, TransferWidgetPrefs.load(context).copy(picker = picker))
        }

        suspend fun loadTransferStations(
            context: Context,
            createRepository: (baseUrl: String) -> ITransferRepository,
        ) {
            val baseUrl = ApiBaseUrlPrefs.load(context)
            if (baseUrl.isNullOrBlank()) {
                val state = TransferWidgetPrefs.load(context)
                TransferWidgetPrefs.save(
                    context,
                    state.copy(transferStationsError = TransferStationsError.NO_BASE_URL),
                )
                return
            }
            val fetched = try {
                createRepository(baseUrl).getTransferStations()
            } catch (_: Exception) {
                null
            }
            // 等連線時旅客可能又做了別的操作，所以取完才讀狀態，只改清單的部分。
            val state = TransferWidgetPrefs.load(context)
            val stations = fetched ?: state.transferStations
            TransferWidgetPrefs.save(
                context,
                state.copy(
                    transferStations = stations,
                    transferStationsError =
                        if (stations.isEmpty()) TransferStationsError.LOAD_FAILED else null,
                ),
            )
        }
    }
}
