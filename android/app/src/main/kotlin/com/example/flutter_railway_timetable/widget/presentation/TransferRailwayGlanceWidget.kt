package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.produceState
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.longPreferencesKey
import androidx.glance.GlanceId
import androidx.glance.action.actionParametersOf
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.action.actionRunCallback
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.state.updateAppWidgetState
import androidx.glance.currentState
import androidx.glance.state.PreferencesGlanceStateDefinition
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.data.repository.WidgetStationRepositoryImpl
import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.PickerStationDefaults
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.usecase.GetPickerStationsUseCase

class TransferRailwayGlanceWidget : GlanceAppWidget() {

    override val stateDefinition = PreferencesGlanceStateDefinition

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val glanceState = currentState<Preferences>()
            // 讀 VERSION_KEY 讓操作後的 redrawTransferWidget 觸發重新組合。
            glanceState[VERSION_KEY]
            // App 更新共用車站資料庫後由 MainActivity 的 reloadWidget 改動，開著的選站畫面才會重讀。
            val stationsVersion = glanceState[STATIONS_VERSION_KEY] ?: 0L
            val state = TransferWidgetPrefs.load(context)

            when (val screen = transferScreen(state)) {
                is TransferScreen.EndStationPicker -> TransferEndStationPickerContent(
                    direction = state.route.direction,
                    picker = screen,
                    stations = selectableStations(
                        state.route,
                        screen.system,
                        pickerStations(context, screen.system.name, stationsVersion)
                    ),
                    selectStationAction = { station ->
                        actionRunCallback<TransferSelectStationAction>(
                            actionParametersOf(
                                ActionKeys.stationName to station.name,
                                ActionKeys.stationId to station.stationId,
                                ActionKeys.isFrom to screen.isFrom
                            )
                        )
                    },
                    dismissAction = actionRunCallback<TransferDismissPickerAction>(),
                )

                is TransferScreen.TransferStationPicker -> TransferStationPickerContent(
                    direction = state.route.direction,
                    picker = screen,
                    selectAction = { pair ->
                        actionRunCallback<TransferSelectTransferStationAction>(
                            actionParametersOf(
                                ActionKeys.traStationId to pair.tra.id,
                                ActionKeys.traStationName to pair.tra.name,
                                ActionKeys.thsrStationId to pair.thsr.id,
                                ActionKeys.thsrStationName to pair.thsr.name
                            )
                        )
                    },
                    // 重試就是再開一次選單。
                    retryAction = showPickerAction(TransferPicker.TRANSFER_STATION),
                    dismissAction = actionRunCallback<TransferDismissPickerAction>(),
                )

                TransferScreen.Unset, TransferScreen.RouteSetup -> TransferRouteContent(
                    route = state.route,
                    reverseAction = actionRunCallback<TransferReverseAction>(),
                    pickFromAction = showPickerAction(TransferPicker.FROM),
                    pickTransferStationAction = showPickerAction(TransferPicker.TRANSFER_STATION),
                    pickToAction = showPickerAction(TransferPicker.TO),
                    showTimetableAction = if (screen == TransferScreen.RouteSetup) {
                        actionRunCallback<TransferShowTimetableAction>()
                    } else {
                        null
                    },
                )

                is TransferScreen.Timetable -> TransferTimetableContent(
                    direction = state.route.direction,
                    timetable = screen,
                    setupAction = actionRunCallback<TransferShowRouteSetupAction>(),
                    reverseAction = actionRunCallback<TransferReverseAction>(),
                    pickFromAction = showPickerAction(TransferPicker.FROM),
                    pickTransferStationAction = showPickerAction(TransferPicker.TRANSFER_STATION),
                    pickToAction = showPickerAction(TransferPicker.TO),
                    refreshAction = actionRunCallback<TransferRefreshAction>(),
                )
            }
        }
    }

    companion object {
        val VERSION_KEY = longPreferencesKey("transfer_widget_version")
        val STATIONS_VERSION_KEY = longPreferencesKey("transfer_widget_stations_version")
    }
}

private fun showPickerAction(picker: TransferPicker) =
    actionRunCallback<TransferShowPickerAction>(
        actionParametersOf(ActionKeys.mode to picker.name)
    )

// 選站畫面每次開啟、以及 stationsVersion 改變時，都重讀共用車站資料庫。
// key(system) 讓換鐵路系統時不會殘留另一個系統的車站。
@Composable
private fun pickerStations(
    context: Context,
    system: String,
    stationsVersion: Long,
): List<PickerStation> = key(system) {
    val stations by produceState(PickerStationDefaults.stations(system), stationsVersion) {
        value = GetPickerStationsUseCase(WidgetStationRepositoryImpl(context)).execute(system)
    }
    stations
}

// 改變 VERSION_KEY 讓 Glance 重新組合畫面，重讀 TransferWidgetPrefs。
internal suspend fun redrawTransferWidget(context: Context, glanceId: GlanceId) {
    updateAppWidgetState(context, glanceId) { prefs ->
        prefs[TransferRailwayGlanceWidget.VERSION_KEY] = System.currentTimeMillis()
    }
    TransferRailwayGlanceWidget().update(context, glanceId)
}
