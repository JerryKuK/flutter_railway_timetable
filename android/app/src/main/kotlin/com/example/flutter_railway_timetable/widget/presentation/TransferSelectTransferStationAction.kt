package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetStation

class TransferSelectTransferStationAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        applySelection(context, parameters)
        redrawTransferWidget(context, glanceId)
    }

    companion object {
        fun applySelection(context: Context, parameters: ActionParameters) {
            val pair = TransferStation(
                tra = WidgetStation(
                    id = parameters[ActionKeys.traStationId] ?: return,
                    name = parameters[ActionKeys.traStationName] ?: return,
                ),
                thsr = WidgetStation(
                    id = parameters[ActionKeys.thsrStationId] ?: return,
                    name = parameters[ActionKeys.thsrStationName] ?: return,
                ),
            )

            val state = TransferWidgetPrefs.load(context)
            TransferWidgetPrefs.save(
                context,
                state.copy(route = state.route.withTransferStation(pair), picker = null),
            )
        }
    }
}
