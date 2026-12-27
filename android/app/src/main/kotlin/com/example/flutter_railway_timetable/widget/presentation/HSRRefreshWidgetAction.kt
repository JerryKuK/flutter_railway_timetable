package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import androidx.glance.appwidget.state.updateAppWidgetState
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.repository.ITrainScheduleRepository
import java.util.Date

class HSRRefreshWidgetAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        val route = resolveRoute(context)
        executeWith(context, route, ::backendRepository)

        updateAppWidgetState(context, glanceId) { prefs ->
            prefs[HSRRailwayGlanceWidget.VERSION_KEY] = System.currentTimeMillis()
        }
        HSRRailwayGlanceWidget().update(context, glanceId)
    }

    companion object {
        // Do NOT fall back to the first two picker stations as TR does —
        // HSR picker is fixed N→S order, so first-two would always be
        // 南港 → 臺北 instead of the canonical 臺北 → 左營 default.
        suspend fun resolveRoute(context: Context): WidgetRoute {
            return WidgetPrefsHSR.load(context).route
                ?: WidgetRoute.defaultFor("HSR")
        }

        suspend fun executeWith(
            context: Context,
            route: WidgetRoute,
            createRepository: (baseUrl: String) -> ITrainScheduleRepository,
            now: Date = Date(),
        ) = refreshSchedules(context, WidgetPrefsHSR, route, "HSR", createRepository, now)
    }
}
