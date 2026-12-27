package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs

// 路線設定畫面的「顯示班次」：離開後取一次班次。
class TransferShowTimetableAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        applyShowTimetable(context)
        redrawAndRefreshTransferJourney(context, glanceId)
    }

    companion object {
        fun applyShowTimetable(context: Context) {
            TransferWidgetPrefs.save(context, TransferWidgetPrefs.load(context).copy(isInRouteSetup = false))
        }
    }
}
