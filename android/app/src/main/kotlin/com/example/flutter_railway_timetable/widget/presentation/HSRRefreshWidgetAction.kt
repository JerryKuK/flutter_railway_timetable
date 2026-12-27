package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import androidx.glance.appwidget.state.updateAppWidgetState
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.domain.repository.ITrainScheduleRepository
import java.util.Date

class HSRRefreshWidgetAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        executeWith(context, ::backendRepository)

        updateAppWidgetState(context, glanceId) { prefs ->
            prefs[HSRRailwayGlanceWidget.VERSION_KEY] = System.currentTimeMillis()
        }
        HSRRailwayGlanceWidget().update(context, glanceId)
    }

    companion object {
        suspend fun executeWith(
            context: Context,
            createRepository: (baseUrl: String) -> ITrainScheduleRepository,
            now: () -> Date = ::Date,
        ) = refreshSchedules(context, WidgetPrefsHSR, "HSR", createRepository, now)
    }
}
