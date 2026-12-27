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
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.data.repository.WidgetStationRepositoryImpl
import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.PickerStationDefaults
import com.example.flutter_railway_timetable.widget.domain.usecase.GetPickerStationsUseCase

// 高鐵小工具的配色，與 iOS 的 RailwayPalette.of(.hsr) 相同。
private val hsrPalette = Palette(
    accent = Color(0xFFC86820),
    accentSoft = Color(0xFFFBEEDF),
    displayName = "高鐵",
    iconRes = R.drawable.widget_icon_hsr,
)

class HSRRailwayGlanceWidget : GlanceAppWidget() {

    override val stateDefinition = PreferencesGlanceStateDefinition

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val state = currentState<Preferences>()
            // 高鐵的選站清單固定是由北到南 12 站，Flutter 不會改動 STATIONS_VERSION_KEY。
            // 操作會改動 VERSION_KEY 讓畫面重畫；這裡拿不會變的 STATIONS_VERSION_KEY 當 key，
            // produceState 就不會跟著重跑。效果等同用 `Unit` 當 key，寫出來是為了與台鐵小工具的寫法一致。
            val stationsVersion = state[STATIONS_VERSION_KEY] ?: 0L

            val widgetState = WidgetPrefsHSR.load(context)

            val stations: List<PickerStation> by produceState(
                initialValue = PickerStationDefaults.stations("HSR"),
                stationsVersion,
            ) {
                value = GetPickerStationsUseCase(WidgetStationRepositoryImpl(context))
                    .execute("HSR")
            }

            when (val screen = railwayScreen(widgetState, "HSR", stations)) {
                is RailwayScreen.Picker -> PickerContent(
                    picker = screen,
                    palette = hsrPalette,
                    // 4 欄 × 3 列 = 12 站。一列 6 個會超出 4×2 小工具的寬度（最後一個膠囊被切掉）；
                    // 4 欄時每個膠囊約 60dp，12 個都放得下。
                    chunkSize = 4,
                    selectStationAction = { station, isFrom ->
                        actionRunCallback<HSRSelectStationAction>(
                            actionParametersOf(
                                ActionKeys.stationName to station.name,
                                ActionKeys.stationId to station.stationId,
                                ActionKeys.isFrom to isFrom
                            )
                        )
                    },
                    dismissAction = actionRunCallback<HSRDismissPickerAction>(),
                )
                is RailwayScreen.Timetable -> WidgetContent(
                    timetable = screen,
                    palette = hsrPalette,
                    showFromPickerAction = actionRunCallback<HSRShowPickerAction>(
                        actionParametersOf(ActionKeys.mode to "from")
                    ),
                    showToPickerAction = actionRunCallback<HSRShowPickerAction>(
                        actionParametersOf(ActionKeys.mode to "to")
                    ),
                    refreshAction = actionRunCallback<HSRRefreshWidgetAction>(),
                )
            }
        }
    }

    companion object {
        val VERSION_KEY = longPreferencesKey("hsr_widget_version")
        val STATIONS_VERSION_KEY = longPreferencesKey("hsr_widget_stations_version")
    }
}
