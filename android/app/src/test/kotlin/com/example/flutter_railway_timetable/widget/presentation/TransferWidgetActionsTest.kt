package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.action.actionParametersOf
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsTR
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStationsError
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetStation
import com.example.flutter_railway_timetable.widget.domain.repository.ITransferRepository
import com.example.flutter_railway_timetable.widget.testutil.InMemorySharedPreferences
import com.example.flutter_railway_timetable.widget.testutil.contextWith
import io.mockk.coEvery
import io.mockk.mockk
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class TransferWidgetActionsTest {

    private val context = contextWith()

    private val songshan = WidgetStation("0990", "松山")
    private val chiayi = WidgetStation("1050", "嘉義")

    private fun selectParams(station: WidgetStation, isFrom: Boolean) = actionParametersOf(
        ActionKeys.stationId to station.id,
        ActionKeys.stationName to station.name,
        ActionKeys.isFrom to isFrom,
    )

    @Test
    fun `一開始是台鐵轉乘高鐵、三站都還沒選、沒有開選站畫面`() {
        assertEquals(
            TransferWidgetState(
                route = TransferRoute(
                    direction = TransferDirection.TRA_TO_THSR,
                    from = null,
                    transferStation = null,
                    to = null,
                ),
                picker = null,
            ),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `選出發站後存下出發站並關閉選站畫面`() {
        TransferWidgetPrefs.save(context, TransferWidgetState(picker = TransferPicker.FROM))

        TransferSelectStationAction.applyStationSelection(context, selectParams(songshan, isFrom = true))

        assertEquals(
            TransferWidgetState(route = TransferRoute(from = songshan)),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `選出到達站後存下到達站並關閉選站畫面，出發站不變`() {
        TransferWidgetPrefs.save(
            context,
            TransferWidgetState(TransferRoute(from = songshan), TransferPicker.TO),
        )

        TransferSelectStationAction.applyStationSelection(context, selectParams(chiayi, isFrom = false))

        assertEquals(
            TransferWidgetState(route = TransferRoute(from = songshan, to = chiayi)),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `點出發站或到達站那一列就開啟對應的選站畫面，不改任何站`() {
        val route = TransferRoute(from = songshan, to = chiayi)
        TransferWidgetPrefs.save(context, TransferWidgetState(route))

        TransferPicker.entries.forEach { picker ->
            TransferShowPickerAction.applyShowPicker(
                context,
                actionParametersOf(ActionKeys.mode to picker.name),
            )

            assertEquals(TransferWidgetState(route, picker), TransferWidgetPrefs.load(context))
        }
    }

    @Test
    fun `關閉選站畫面不改任何站`() {
        val route = TransferRoute(from = songshan, to = chiayi)
        TransferWidgetPrefs.save(context, TransferWidgetState(route, TransferPicker.TO))

        TransferDismissPickerAction.applyDismiss(context)

        assertEquals(TransferWidgetState(route), TransferWidgetPrefs.load(context))
    }

    @Test
    fun `反向後轉乘方向切換、出發站與到達站互換、轉乘站不變`() {
        val xinwuri = TransferStation(
            tra = WidgetStation("3340", "新烏日"),
            thsr = WidgetStation("1040", "台中"),
        )
        TransferWidgetPrefs.save(
            context,
            TransferWidgetState(TransferRoute(TransferDirection.TRA_TO_THSR, songshan, xinwuri, chiayi)),
        )

        TransferReverseAction.applyReverse(context)

        assertEquals(
            TransferWidgetState(TransferRoute(TransferDirection.THSR_TO_TRA, chiayi, xinwuri, songshan)),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `三站都還沒選時也能反向，再按一次就回到原本的轉乘方向`() {
        TransferReverseAction.applyReverse(context)
        assertEquals(
            TransferRoute(direction = TransferDirection.THSR_TO_TRA),
            TransferWidgetPrefs.load(context).route,
        )

        TransferReverseAction.applyReverse(context)
        assertEquals(
            TransferRoute(direction = TransferDirection.TRA_TO_THSR),
            TransferWidgetPrefs.load(context).route,
        )
    }

    // 開轉乘站選單

    private val taipei = TransferStation(WidgetStation("1000", "臺北"), WidgetStation("1000", "台北"))
    private val hsinchu = TransferStation(WidgetStation("1194", "六家"), WidgetStation("1030", "新竹"))
    private val transferRepository = mockk<ITransferRepository>()

    private fun saveBaseUrl() = ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")

    @Test
    fun `取到轉乘站清單就存下，取代上次存的`() = runBlocking {
        saveBaseUrl()
        TransferWidgetPrefs.save(context, TransferWidgetState(transferStations = listOf(taipei)))
        coEvery { transferRepository.getTransferStations() } returns listOf(hsinchu, taipei)

        TransferShowPickerAction.loadTransferStations(context) { transferRepository }

        assertEquals(
            TransferWidgetState(transferStations = listOf(hsinchu, taipei)),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `取清單失敗時保留上次存的，不算載入失敗`() = runBlocking {
        saveBaseUrl()
        TransferWidgetPrefs.save(context, TransferWidgetState(transferStations = listOf(taipei)))
        coEvery { transferRepository.getTransferStations() } throws RuntimeException("network down")

        TransferShowPickerAction.loadTransferStations(context) { transferRepository }

        assertEquals(
            TransferWidgetState(transferStations = listOf(taipei)),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `沒存過清單又失敗時記下載入失敗，重試成功後清掉`() = runBlocking {
        saveBaseUrl()
        coEvery { transferRepository.getTransferStations() } throws RuntimeException("network down")

        TransferShowPickerAction.loadTransferStations(context) { transferRepository }
        assertEquals(
            TransferWidgetState(transferStationsError = TransferStationsError.LOAD_FAILED),
            TransferWidgetPrefs.load(context),
        )

        coEvery { transferRepository.getTransferStations() } returns listOf(taipei)
        TransferShowPickerAction.loadTransferStations(context) { transferRepository }
        assertEquals(
            TransferWidgetState(transferStations = listOf(taipei)),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `沒有後端網址時記下原因且不發請求`() = runBlocking {
        var created = false

        TransferShowPickerAction.loadTransferStations(context) { created = true; transferRepository }

        assertEquals(
            TransferWidgetState(transferStationsError = TransferStationsError.NO_BASE_URL),
            TransferWidgetPrefs.load(context),
        )
        assertFalse("沒有後端網址時不可建立後端用戶端", created)
    }

    @Test
    fun `等清單的期間旅客做的操作不會被蓋掉`() = runBlocking {
        saveBaseUrl()
        TransferWidgetPrefs.save(context, TransferWidgetState(picker = TransferPicker.TRANSFER_STATION))
        coEvery { transferRepository.getTransferStations() } coAnswers {
            TransferDismissPickerAction.applyDismiss(context)
            TransferReverseAction.applyReverse(context)
            listOf(taipei)
        }

        TransferShowPickerAction.loadTransferStations(context) { transferRepository }

        assertEquals(
            TransferWidgetState(
                route = TransferRoute(TransferDirection.THSR_TO_TRA),
                transferStations = listOf(taipei),
            ),
            TransferWidgetPrefs.load(context),
        )
    }

    // 選轉乘站

    private fun selectTransferStation(pair: TransferStation, context: Context = this.context) =
        TransferSelectTransferStationAction.applySelection(
            context,
            actionParametersOf(
                ActionKeys.traStationId to pair.tra.id,
                ActionKeys.traStationName to pair.tra.name,
                ActionKeys.thsrStationId to pair.thsr.id,
                ActionKeys.thsrStationName to pair.thsr.name,
            ),
        )

    @Test
    fun `選轉乘站後存下兩側的代碼與站名並關閉選站畫面，其他不變`() {
        val route = TransferRoute(from = songshan, to = chiayi)
        val state = TransferWidgetState(
            route = route,
            picker = TransferPicker.TRANSFER_STATION,
            transferStations = listOf(taipei, hsinchu),
        )
        TransferWidgetPrefs.save(context, state)

        selectTransferStation(hsinchu)

        assertEquals(
            state.copy(route = route.copy(transferStation = hsinchu), picker = null),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `新的轉乘站在第一段那一側等於出發站時清空出發站`() {
        val traTaipei = WidgetStation("1000", "臺北")
        TransferWidgetPrefs.save(context, TransferWidgetState(TransferRoute(from = traTaipei, to = chiayi)))

        selectTransferStation(taipei)

        assertEquals(
            TransferRoute(from = null, transferStation = taipei, to = chiayi),
            TransferWidgetPrefs.load(context).route,
        )
    }

    @Test
    fun `新的轉乘站在第二段那一側等於到達站時清空到達站`() {
        val thsrHsinchu = WidgetStation("1030", "新竹")
        TransferWidgetPrefs.save(context, TransferWidgetState(TransferRoute(from = songshan, to = thsrHsinchu)))

        selectTransferStation(hsinchu)

        assertEquals(
            TransferRoute(from = songshan, transferStation = hsinchu, to = null),
            TransferWidgetPrefs.load(context).route,
        )
    }

    @Test
    fun `高鐵轉乘台鐵時出發站跟高鐵那一側比、到達站跟台鐵那一側比`() {
        TransferWidgetPrefs.save(
            context,
            TransferWidgetState(
                TransferRoute(
                    TransferDirection.THSR_TO_TRA,
                    from = WidgetStation("1030", "新竹"),
                    to = WidgetStation("1194", "六家"),
                )
            ),
        )

        selectTransferStation(hsinchu)

        assertEquals(
            TransferRoute(TransferDirection.THSR_TO_TRA, from = null, transferStation = hsinchu, to = null),
            TransferWidgetPrefs.load(context).route,
        )
    }

    @Test
    fun `台鐵與高鐵代碼相同但不同側時不清空`() {
        // 台鐵臺北與高鐵台北都是 1000；這一對只有高鐵那一側是 1000，與台鐵的出發站無關。
        val traTaipei = WidgetStation("1000", "臺北")
        val pair = TransferStation(WidgetStation("1020", "板橋"), WidgetStation("1000", "台北"))
        // 高鐵桃園與台鐵板橋都是 1020。
        val thsrTaoyuan = WidgetStation("1020", "桃園")
        TransferWidgetPrefs.save(context, TransferWidgetState(TransferRoute(from = traTaipei, to = thsrTaoyuan)))

        selectTransferStation(pair)

        assertEquals(
            TransferRoute(from = traTaipei, transferStation = pair, to = thsrTaoyuan),
            TransferWidgetPrefs.load(context).route,
        )
    }

    @Test
    fun `所有操作只寫 transfer_widget_ 開頭的 key，台鐵與高鐵的狀態不變`() = runBlocking {
        val prefs = InMemorySharedPreferences()
        val context = contextWith(prefs)
        WidgetPrefsTR.saveRoute(context, WidgetRoute.defaultFor("TR"))
        WidgetPrefsTR.savePickerMode(context, "from")
        WidgetPrefsHSR.saveRoute(context, WidgetRoute.defaultFor("HSR"))
        WidgetPrefsHSR.savePickerMode(context, "to")
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")
        val before = prefs.all.toMap()

        TransferShowPickerAction.applyShowPicker(
            context,
            actionParametersOf(ActionKeys.mode to TransferPicker.FROM.name),
        )
        TransferSelectStationAction.applyStationSelection(context, selectParams(songshan, isFrom = true))
        TransferSelectStationAction.applyStationSelection(context, selectParams(chiayi, isFrom = false))
        coEvery { transferRepository.getTransferStations() } returns listOf(taipei)
        TransferShowPickerAction.loadTransferStations(context) { transferRepository }
        selectTransferStation(taipei, context)
        TransferReverseAction.applyReverse(context)
        TransferDismissPickerAction.applyDismiss(context)

        val (transfer, others) = prefs.all.toMap().entries.partition { it.key.startsWith("transfer_widget_") }
        assertEquals(before, others.associate { it.toPair() })
        assertTrue(transfer.isNotEmpty())
    }
}
