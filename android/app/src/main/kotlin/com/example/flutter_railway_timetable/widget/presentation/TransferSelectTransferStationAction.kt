package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSideStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation

class TransferSelectTransferStationAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        if (applySelection(context, parameters)) redrawAndRefreshTransferJourney(context, glanceId)
    }

    companion object {
        // 選轉乘站的畫面已關（例如連點兩下）或正在選別的站時什麼都不做，回 false。
        fun applySelection(context: Context, parameters: ActionParameters): Boolean {
            val pair = TransferStation(
                tra = TransferSideStation(
                    id = parameters[ActionKeys.traStationId] ?: return false,
                    name = parameters[ActionKeys.traStationName] ?: return false,
                ),
                thsr = TransferSideStation(
                    id = parameters[ActionKeys.thsrStationId] ?: return false,
                    name = parameters[ActionKeys.thsrStationName] ?: return false,
                ),
            )

            if (TransferWidgetPrefs.load(context).picker != TransferPicker.TRANSFER_STATION) return false
            TransferWidgetPrefs.update(context) { it.withRoute(it.route.withTransferStation(pair)) }
            return true
        }
    }
}
