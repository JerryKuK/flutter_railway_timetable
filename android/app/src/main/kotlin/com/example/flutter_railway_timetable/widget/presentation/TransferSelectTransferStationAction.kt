package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSideStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation

class TransferSelectTransferStationAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        applySelection(context, parameters)
        redrawAndRefreshTransferJourney(context, glanceId)
    }

    companion object {
        fun applySelection(context: Context, parameters: ActionParameters) {
            val pair = TransferStation(
                tra = TransferSideStation(
                    id = parameters[ActionKeys.traStationId] ?: return,
                    name = parameters[ActionKeys.traStationName] ?: return,
                ),
                thsr = TransferSideStation(
                    id = parameters[ActionKeys.thsrStationId] ?: return,
                    name = parameters[ActionKeys.thsrStationName] ?: return,
                ),
            )

            val state = TransferWidgetPrefs.load(context)
            TransferWidgetPrefs.save(context, state.withRoute(state.route.withTransferStation(pair)))
        }
    }
}
