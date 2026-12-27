package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs

// 班次畫面的「設定」。
class TransferShowRouteSetupAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        applyShowRouteSetup(context)
        redrawTransferWidget(context, glanceId)
    }

    companion object {
        fun applyShowRouteSetup(context: Context) {
            TransferWidgetPrefs.save(context, TransferWidgetPrefs.load(context).copy(isInRouteSetup = true))
        }
    }
}
