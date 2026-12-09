package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.GlanceId
import androidx.glance.action.ActionParameters
import androidx.glance.appwidget.action.ActionCallback
import androidx.glance.appwidget.state.updateAppWidgetState
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsTR
import com.example.flutter_railway_timetable.widget.data.repository.WidgetStationRepositoryImpl
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.usecase.GetNextTrainsUseCase
import com.example.flutter_railway_timetable.widget.domain.usecase.GetPickerStationsUseCase

class RefreshWidgetAction : ActionCallback {

    override suspend fun onAction(
        context: Context,
        glanceId: GlanceId,
        parameters: ActionParameters
    ) {
        val route = resolveRoute(context)
        executeWith(context, route, ::backendUseCase)

        updateAppWidgetState(context, glanceId) { prefs ->
            prefs[RailwayGlanceWidget.VERSION_KEY] = System.currentTimeMillis()
        }
        RailwayGlanceWidget().update(context, glanceId)
    }

    companion object {
        // Saved route wins; otherwise derive from/to from picker stations (first two
        // entries — same fallback iOS uses), falling back to platform defaults.
        suspend fun resolveRoute(context: Context): WidgetRoute {
            WidgetPrefsTR.loadRoute(context)?.let { return it }
            val system = "TR"
            val stations = GetPickerStationsUseCase(WidgetStationRepositoryImpl(context)).execute(system)
            val first = stations.getOrNull(0)
            val second = stations.getOrNull(1)
            if (first != null && second != null) {
                return WidgetRoute(first.name, first.stationId, second.name, second.stationId, system)
            }
            return WidgetRoute.defaultFor(system)
        }

        suspend fun executeWith(
            context: Context,
            route: WidgetRoute,
            createUseCase: (baseUrl: String) -> GetNextTrainsUseCase,
        ) = refreshSchedules(context, WidgetPrefsTR, route, route.system, createUseCase)
    }
}
