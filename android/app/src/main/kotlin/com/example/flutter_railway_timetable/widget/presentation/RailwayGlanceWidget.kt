package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.compose.runtime.getValue
import androidx.compose.runtime.produceState
import androidx.compose.ui.graphics.Color
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.longPreferencesKey
import androidx.glance.GlanceId
import androidx.glance.action.actionParametersOf
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.action.actionRunCallback
import androidx.glance.appwidget.provideContent
import androidx.glance.currentState
import androidx.glance.state.PreferencesGlanceStateDefinition
import com.example.flutter_railway_timetable.R
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsTR
import com.example.flutter_railway_timetable.widget.data.repository.WidgetStationRepositoryImpl
import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.PickerStationDefaults
import com.example.flutter_railway_timetable.widget.domain.usecase.GetPickerStationsUseCase

private val trPalette = Palette(
    accent = Color(0xFF2E72B8),
    accentSoft = Color(0xFFE3EEF9),
    displayName = "台鐵",
    iconRes = R.drawable.widget_icon_tr,
)

class RailwayGlanceWidget : GlanceAppWidget() {

    override val stateDefinition = PreferencesGlanceStateDefinition

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val state = currentState<Preferences>()
            // STATIONS_VERSION_KEY is only bumped by MainActivity.reloadWidget when
            // Flutter syncs Drift station data. Action callbacks bump VERSION_KEY
            // (which Glance observes for recompose) but NOT this key, so they
            // don't trigger an unnecessary Room re-query for stations.
            val stationsVersion = state[STATIONS_VERSION_KEY] ?: 0L

            val widgetState = WidgetPrefsTR.load(context)

            val stations: List<PickerStation> by produceState(
                initialValue = PickerStationDefaults.stations("TR"),
                stationsVersion,
            ) {
                value = GetPickerStationsUseCase(WidgetStationRepositoryImpl(context))
                    .execute("TR")
            }

            when (val screen = railwayScreen(widgetState, "TR", stations)) {
                is RailwayScreen.Picker -> PickerContent(
                    picker = screen,
                    palette = trPalette,
                    chunkSize = 5,
                    selectStationAction = { station, isFrom ->
                        actionRunCallback<SelectStationAction>(
                            actionParametersOf(
                                ActionKeys.stationName to station.name,
                                ActionKeys.stationId to station.stationId,
                                ActionKeys.isFrom to isFrom
                            )
                        )
                    },
                    dismissAction = actionRunCallback<DismissPickerAction>(),
                )
                is RailwayScreen.Timetable -> WidgetContent(
                    timetable = screen,
                    palette = trPalette,
                    showFromPickerAction = actionRunCallback<ShowPickerAction>(
                        actionParametersOf(ActionKeys.mode to "from")
                    ),
                    showToPickerAction = actionRunCallback<ShowPickerAction>(
                        actionParametersOf(ActionKeys.mode to "to")
                    ),
                    refreshAction = actionRunCallback<RefreshWidgetAction>(),
                )
            }
        }
    }

    companion object {
        val VERSION_KEY = longPreferencesKey("widget_version")
        val STATIONS_VERSION_KEY = longPreferencesKey("widget_stations_version")
    }
}
