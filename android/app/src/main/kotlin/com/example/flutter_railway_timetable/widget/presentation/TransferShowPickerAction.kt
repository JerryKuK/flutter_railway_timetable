package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker

class TransferShowPickerAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        applyShowPicker(context, parameters)
        redrawTransferWidget(context, glanceId)
    }

    companion object {
        fun applyShowPicker(context: Context, parameters: ActionParameters) {
            val picker = TransferPicker.valueOf(parameters[ActionKeys.mode] ?: return)
            TransferWidgetPrefs.save(context, TransferWidgetPrefs.load(context).copy(picker = picker))
        }
    }
}
