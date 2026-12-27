package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs

class TransferReverseAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        applyReverse(context)
        redrawAndRefreshTransferJourney(context, glanceId)
    }

    companion object {
        fun applyReverse(context: Context) {
            val state = TransferWidgetPrefs.load(context)
            TransferWidgetPrefs.save(context, state.withRoute(state.route.reversed()))
        }
    }
}
