package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs

class TransferDismissPickerAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        applyDismiss(context)
        redrawTransferWidget(context, glanceId)
    }

    companion object {
        fun applyDismiss(context: Context) {
            TransferWidgetPrefs.save(context, TransferWidgetPrefs.load(context).copy(picker = null))
        }
    }
}
