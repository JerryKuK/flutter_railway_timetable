package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker

class TransferShowPickerAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        val picker = TransferPicker.valueOf(parameters[ActionKeys.mode] ?: return)
        transferWidgetActions(context, glanceId).openPicker(picker)
    }
}
