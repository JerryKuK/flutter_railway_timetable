package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSideStation

class TransferSelectStationAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        if (applyStationSelection(context, parameters)) redrawAndRefreshTransferJourney(context, glanceId)
    }

    companion object {
        // 選站畫面已關（例如連點兩下）或正在選別的站時什麼都不做，回 false。
        fun applyStationSelection(context: Context, parameters: ActionParameters): Boolean {
            val station = TransferSideStation(
                id = parameters[ActionKeys.stationId] ?: return false,
                name = parameters[ActionKeys.stationName] ?: return false,
            )
            val isFrom = parameters[ActionKeys.isFrom] ?: return false
            val picker = if (isFrom) TransferPicker.FROM else TransferPicker.TO
            if (TransferWidgetPrefs.load(context).picker != picker) return false

            TransferWidgetPrefs.update(context) {
                it.withRoute(if (isFrom) it.route.copy(from = station) else it.route.copy(to = station))
            }
            return true
        }
    }
}
