package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSideStation

class TransferSelectStationAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        applyStationSelection(context, parameters)
        redrawAndRefreshTransferJourney(context, glanceId)
    }

    companion object {
        fun applyStationSelection(context: Context, parameters: ActionParameters) {
            val station = TransferSideStation(
                id = parameters[ActionKeys.stationId] ?: return,
                name = parameters[ActionKeys.stationName] ?: return,
            )
            val isFrom = parameters[ActionKeys.isFrom] ?: return

            TransferWidgetPrefs.update(context) {
                it.withRoute(if (isFrom) it.route.copy(from = station) else it.route.copy(to = station))
            }
        }
    }
}
