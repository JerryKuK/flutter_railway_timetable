package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback

// 點「更新於」：取的期間保留畫面上的行程。
class TransferRefreshAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        refreshTransferJourney(context, ::transferRepository)
        redrawTransferWidget(context, glanceId)
    }
}
