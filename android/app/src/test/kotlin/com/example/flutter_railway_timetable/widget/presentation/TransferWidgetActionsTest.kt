package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import androidx.glance.action.actionParametersOf
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsTR
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.TransferConnection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferJourney
import com.example.flutter_railway_timetable.widget.domain.entity.TransferNotFound
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStationsError
import com.example.flutter_railway_timetable.widget.domain.entity.TransferTrain
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.StationPickerMode
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSideStation
import com.example.flutter_railway_timetable.widget.domain.repository.ITransferRepository
import com.example.flutter_railway_timetable.widget.testutil.InMemorySharedPreferences
import com.example.flutter_railway_timetable.widget.testutil.contextWith
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.mockk
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

class TransferWidgetActionsTest {

    private val context = contextWith()

    private val songshan = TransferSideStation("0990", "松山")
    private val chiayi = TransferSideStation("1050", "嘉義")
    private val taoyuan = TransferSideStation("1020", "桃園")

    private fun selectParams(station: TransferSideStation, isFrom: Boolean) = actionParametersOf(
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

    // 開啟對應的選站畫面再選一站。
    private fun selectEndStation(station: TransferSideStation, isFrom: Boolean, context: Context = this.context) {
        val picker = if (isFrom) TransferPicker.FROM else TransferPicker.TO
        TransferShowPickerAction.applyShowPicker(context, actionParametersOf(ActionKeys.mode to picker.name))
        TransferSelectStationAction.applyStationSelection(context, selectParams(station, isFrom))
    }

    @Test
    fun `選站畫面已關或正在選別的站時，選出發站或到達站什麼都不做`() {
        listOf(
            null to true,
            null to false,
            TransferPicker.TO to true,
            TransferPicker.FROM to false,
            TransferPicker.TRANSFER_STATION to true,
        ).forEach { (picker, isFrom) ->
            val state = TransferWidgetState(TransferRoute(from = chiayi, to = songshan), picker)
            TransferWidgetPrefs.save(context, state)

            assertFalse(
                "回 true 會再取一次班次",
                TransferSelectStationAction.applyStationSelection(context, selectParams(taoyuan, isFrom)),
            )
            assertEquals(state, TransferWidgetPrefs.load(context))
        }
    }

    @Test
    fun `選轉乘站的畫面已關或正在選別的站時，選轉乘站什麼都不做`() {
        listOf(null, TransferPicker.FROM, TransferPicker.TO).forEach { picker ->
            val state = TransferWidgetState(viaHsinchu, picker, result = journey, updatedAt = "08:02")
            TransferWidgetPrefs.save(context, state)

            assertFalse("回 true 會再取一次班次", applyTransferStation(taipei))
            assertEquals(state, TransferWidgetPrefs.load(context))
        }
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
            tra = TransferSideStation("3340", "新烏日"),
            thsr = TransferSideStation("1040", "台中"),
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

    private val taipei = TransferStation(TransferSideStation("1000", "臺北"), TransferSideStation("1000", "台北"))
    private val hsinchu = TransferStation(TransferSideStation("1194", "六家"), TransferSideStation("1030", "新竹"))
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
    fun `後端回空清單當成失敗，有上次存的就沿用`() = runBlocking {
        saveBaseUrl()
        coEvery { transferRepository.getTransferStations() } returns emptyList()

        TransferShowPickerAction.loadTransferStations(context) { transferRepository }
        assertEquals(
            TransferWidgetState(transferStationsError = TransferStationsError.LOAD_FAILED),
            TransferWidgetPrefs.load(context),
        )

        TransferWidgetPrefs.save(context, TransferWidgetState(transferStations = listOf(taipei)))
        TransferShowPickerAction.loadTransferStations(context) { transferRepository }
        assertEquals(
            TransferWidgetState(transferStations = listOf(taipei)),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `開轉乘站選單或重試時先清掉上次的失敗，保留上次存的清單`() {
        TransferStationsError.entries.forEach { error ->
            TransferWidgetPrefs.save(
                context,
                TransferWidgetState(transferStations = listOf(taipei), transferStationsError = error),
            )

            TransferShowPickerAction.applyShowPicker(
                context,
                actionParametersOf(ActionKeys.mode to TransferPicker.TRANSFER_STATION.name),
            )

            assertEquals(
                TransferWidgetState(picker = TransferPicker.TRANSFER_STATION, transferStations = listOf(taipei)),
                TransferWidgetPrefs.load(context),
            )
        }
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

    @Test
    fun `連續取兩次清單，第一次晚回來時丟掉它的清單`() = runBlocking {
        saveBaseUrl()
        var calls = 0
        coEvery { transferRepository.getTransferStations() } coAnswers {
            if (calls++ == 0) {
                TransferShowPickerAction.loadTransferStations(context) { transferRepository }
                listOf(taipei)
            } else {
                listOf(hsinchu, taipei)
            }
        }

        TransferShowPickerAction.loadTransferStations(context) { transferRepository }

        assertEquals(
            TransferWidgetState(transferStations = listOf(hsinchu, taipei)),
            TransferWidgetPrefs.load(context),
        )
    }

    // 選轉乘站

    // 開啟選轉乘站的畫面再選一對。
    private fun selectTransferStation(pair: TransferStation, context: Context = this.context) {
        TransferShowPickerAction.applyShowPicker(
            context,
            actionParametersOf(ActionKeys.mode to TransferPicker.TRANSFER_STATION.name),
        )
        applyTransferStation(pair, context)
    }

    private fun applyTransferStation(pair: TransferStation, context: Context = this.context) =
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
        val traTaipei = TransferSideStation("1000", "臺北")
        TransferWidgetPrefs.save(context, TransferWidgetState(TransferRoute(from = traTaipei, to = chiayi)))

        selectTransferStation(taipei)

        assertEquals(
            TransferRoute(from = null, transferStation = taipei, to = chiayi),
            TransferWidgetPrefs.load(context).route,
        )
    }

    @Test
    fun `新的轉乘站在第二段那一側等於到達站時清空到達站`() {
        val thsrHsinchu = TransferSideStation("1030", "新竹")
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
                    from = TransferSideStation("1030", "新竹"),
                    to = TransferSideStation("1194", "六家"),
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
        val traTaipei = TransferSideStation("1000", "臺北")
        val pair = TransferStation(TransferSideStation("1020", "板橋"), TransferSideStation("1000", "台北"))
        // 高鐵桃園與台鐵板橋都是 1020。
        val thsrTaoyuan = TransferSideStation("1020", "桃園")
        TransferWidgetPrefs.save(context, TransferWidgetState(TransferRoute(from = traTaipei, to = thsrTaoyuan)))

        selectTransferStation(pair)

        assertEquals(
            TransferRoute(from = traTaipei, transferStation = pair, to = thsrTaoyuan),
            TransferWidgetPrefs.load(context).route,
        )
    }

    // 取班次

    private val now = SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.US)
        .apply { timeZone = TimeZone.getTimeZone("Asia/Taipei") }
        .parse("2026-12-27 09:41")!!

    private val firstLeg = WidgetSchedule("10:00", "10:08", "區間", "#1234")
    private val secondLeg = WidgetSchedule("10:21", "11:48", "", "#0815")
    private val trains = listOf(TransferTrain(firstLeg, listOf(TransferConnection(secondLeg, 13, 110))))
    private val journey = TransferJourney(firstLeg, secondLeg, 13, 110, "2026-12-27")
    private val oldJourney = journey.copy(transferMinutes = 99)

    // 轉乘站兩側的代碼不同，才看得出 via 用的是哪一側。
    private val viaHsinchu = TransferRoute(from = songshan, transferStation = hsinchu, to = chiayi)

    private fun trainsOf(direction: TransferDirection, from: String, via: String, to: String) = coEvery {
        transferRepository.getTransferTrains(direction, from, via, to, "2026-12-27", "09:41")
    }

    private fun anyTrains() = coEvery {
        transferRepository.getTransferTrains(any(), any(), any(), any(), any(), any())
    }

    private suspend fun refresh() = refreshTransferJourney(context, { transferRepository }, now)

    @Test
    fun `選齊三站後取班次，存下行程與更新時間`() = runBlocking {
        saveBaseUrl()
        TransferWidgetPrefs.save(
            context,
            TransferWidgetState(viaHsinchu.copy(to = null), TransferPicker.TO),
        )
        trainsOf(TransferDirection.TRA_TO_THSR, "0990", "1194", "1050") returns trains

        TransferSelectStationAction.applyStationSelection(context, selectParams(chiayi, isFrom = false))
        refresh()

        assertEquals(
            TransferWidgetState(viaHsinchu, result = journey, updatedAt = "09:41"),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `三站還沒選齊時不發請求，狀態不變`() = runBlocking {
        saveBaseUrl()
        listOf(
            viaHsinchu.copy(from = null),
            viaHsinchu.copy(transferStation = null),
            viaHsinchu.copy(to = null),
        ).forEach { route ->
            TransferWidgetPrefs.save(context, TransferWidgetState(route))

            refreshTransferJourney(context, { error("不可建立後端用戶端") }, now)

            assertEquals(TransferWidgetState(route), TransferWidgetPrefs.load(context))
        }
    }

    @Test
    fun `反向後取新轉乘方向的班次，via 是高鐵那一側的代碼`() = runBlocking {
        saveBaseUrl()
        TransferWidgetPrefs.save(context, TransferWidgetState(viaHsinchu, result = oldJourney))
        trainsOf(TransferDirection.THSR_TO_TRA, "1050", "1030", "0990") returns trains

        TransferReverseAction.applyReverse(context)
        refresh()

        assertEquals(
            TransferWidgetState(viaHsinchu.reversed(), result = journey, updatedAt = "09:41"),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `改動路線的操作先清掉行程、查不到的種類與錯誤，更新時間保留`() {
        val changes = listOf<() -> Unit>(
            { selectEndStation(songshan, isFrom = true) },
            { selectEndStation(chiayi, isFrom = false) },
            { selectTransferStation(taipei) },
            { TransferReverseAction.applyReverse(context) },
        )
        val before = TransferWidgetState(viaHsinchu, updatedAt = "08:02")
        listOf(
            before.copy(result = oldJourney),
            before.copy(result = TransferNotFound.NO_TRAINS),
            before.copy(error = WidgetErrorText.ERR_QUERY_FAILED),
        ).forEach { state ->
            changes.forEach { change ->
                TransferWidgetPrefs.save(context, state)

                change()

                val after = TransferWidgetPrefs.load(context)
                assertEquals(TransferWidgetState(after.route, updatedAt = "08:02"), after)
            }
        }
    }

    @Test
    fun `開關選站畫面不清掉行程`() {
        val state = TransferWidgetState(viaHsinchu, result = journey, updatedAt = "08:02")
        TransferWidgetPrefs.save(context, state)

        TransferShowPickerAction.applyShowPicker(context, actionParametersOf(ActionKeys.mode to TransferPicker.TO.name))
        TransferDismissPickerAction.applyDismiss(context)

        assertEquals(state, TransferWidgetPrefs.load(context))
    }

    @Test
    fun `更新成功時換成新的行程與更新時間並清掉錯誤`() = runBlocking {
        saveBaseUrl()
        TransferWidgetPrefs.save(
            context,
            TransferWidgetState(
                viaHsinchu,
                result = oldJourney,
                error = WidgetErrorText.ERR_QUERY_FAILED,
                updatedAt = "08:02",
            ),
        )
        anyTrains() returns trains

        refresh()

        assertEquals(
            TransferWidgetState(viaHsinchu, result = journey, updatedAt = "09:41"),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `兩種查不到都算成功，寫入更新時間並清掉錯誤`() = runBlocking {
        saveBaseUrl()
        mapOf(
            listOf(TransferTrain(firstLeg, emptyList())) to TransferNotFound.NO_CONNECTION,
            emptyList<TransferTrain>() to TransferNotFound.NO_TRAINS,
        ).forEach { (response, notFound) ->
            TransferWidgetPrefs.save(
                context,
                TransferWidgetState(viaHsinchu, error = WidgetErrorText.ERR_QUERY_FAILED, updatedAt = "08:02"),
            )
            anyTrains() returns response

            refresh()

            assertEquals(
                TransferWidgetState(viaHsinchu, result = notFound, updatedAt = "09:41"),
                TransferWidgetPrefs.load(context),
            )
        }
    }

    @Test
    fun `尚未提供與查詢失敗各存下錯誤碼，更新時間不變`() = runBlocking {
        saveBaseUrl()
        mapOf(
            DateUnavailableException("2026-12-27") to WidgetErrorText.ERR_DATE_UNAVAILABLE,
            RuntimeException("network down") to WidgetErrorText.ERR_QUERY_FAILED,
        ).forEach { (failure, code) ->
            val state = TransferWidgetState(viaHsinchu, updatedAt = "08:02")
            TransferWidgetPrefs.save(context, state)
            anyTrains() throws failure

            refresh()

            assertEquals(state.copy(error = code), TransferWidgetPrefs.load(context))
        }
    }

    @Test
    fun `取班次時沒有後端網址就存下錯誤碼，不發請求，更新時間不變`() = runBlocking {
        val state = TransferWidgetState(viaHsinchu, updatedAt = "08:02")
        TransferWidgetPrefs.save(context, state)
        var created = false

        refreshTransferJourney(context, { created = true; transferRepository }, now)

        assertEquals(state.copy(error = WidgetErrorText.ERR_NO_BASE_URL), TransferWidgetPrefs.load(context))
        assertFalse("沒有後端網址時不可建立後端用戶端", created)
    }

    @Test
    fun `等班次的期間路線改了，丟掉這次的結果與錯誤`() = runBlocking {
        saveBaseUrl()
        listOf<() -> List<TransferTrain>>(
            { trains },
            { throw RuntimeException("network down") },
        ).forEach { response ->
            TransferWidgetPrefs.save(context, TransferWidgetState(viaHsinchu))
            anyTrains() coAnswers {
                TransferReverseAction.applyReverse(context)
                response()
            }

            refresh()

            assertEquals(TransferWidgetState(viaHsinchu.reversed()), TransferWidgetPrefs.load(context))
        }
    }

    @Test
    fun `連續取兩次班次，第一次晚回來時丟掉它的結果與錯誤`() = runBlocking {
        saveBaseUrl()
        val staleTrains = listOf(TransferTrain(firstLeg, listOf(TransferConnection(secondLeg, 99, 110))))
        listOf<() -> List<TransferTrain>>(
            { staleTrains },
            { throw RuntimeException("timeout") },
        ).forEach { lateResponse ->
            TransferWidgetPrefs.save(context, TransferWidgetState(viaHsinchu, updatedAt = "08:02"))
            var calls = 0
            anyTrains() coAnswers {
                if (calls++ == 0) {
                    refresh()
                    lateResponse()
                } else {
                    trains
                }
            }

            refresh()

            assertEquals(
                TransferWidgetState(viaHsinchu, result = journey, updatedAt = "09:41"),
                TransferWidgetPrefs.load(context),
            )
        }
    }

    @Test
    fun `第二次取班次還在等時，第一次的失敗不寫入`() = runBlocking {
        saveBaseUrl()
        TransferWidgetPrefs.save(context, TransferWidgetState(viaHsinchu, result = oldJourney, updatedAt = "08:02"))
        val secondResponse = CompletableDeferred<List<TransferTrain>>()
        lateinit var second: Job
        var calls = 0
        anyTrains() coAnswers {
            if (calls++ == 0) {
                second = launch(start = CoroutineStart.UNDISPATCHED) { refresh() }
                throw RuntimeException("timeout")
            }
            secondResponse.await()
        }

        refresh()
        val waiting = TransferWidgetPrefs.load(context)
        assertEquals(null, waiting.error)
        assertEquals(oldJourney, waiting.result)

        secondResponse.complete(trains)
        second.join()
        assertEquals(
            TransferWidgetState(viaHsinchu, result = journey, updatedAt = "09:41"),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `等班次的期間打開的選站畫面不會被關掉`() = runBlocking {
        saveBaseUrl()
        TransferWidgetPrefs.save(context, TransferWidgetState(viaHsinchu))
        anyTrains() coAnswers {
            TransferShowPickerAction.applyShowPicker(
                context,
                actionParametersOf(ActionKeys.mode to TransferPicker.TO.name),
            )
            trains
        }

        refresh()

        assertEquals(
            TransferWidgetState(viaHsinchu, TransferPicker.TO, result = journey, updatedAt = "09:41"),
            TransferWidgetPrefs.load(context),
        )
    }

    // 路線設定

    @Test
    fun `按設定進入路線設定畫面，路線與行程不變`() {
        val state = TransferWidgetState(viaHsinchu, result = journey, updatedAt = "08:02")
        TransferWidgetPrefs.save(context, state)

        TransferShowRouteSetupAction.applyShowRouteSetup(context)

        assertEquals(state.copy(isInRouteSetup = true), TransferWidgetPrefs.load(context))
    }

    @Test
    fun `在路線設定畫面選站、選轉乘站、反向都不發請求，也不離開路線設定`() = runBlocking {
        saveBaseUrl()
        val tainan = TransferSideStation("1060", "台南")
        val xinwuri = TransferStation(TransferSideStation("3340", "新烏日"), TransferSideStation("1040", "台中"))
        listOf<Pair<() -> Unit, TransferRoute>>(
            { selectEndStation(tainan, isFrom = false) } to
                viaHsinchu.copy(to = tainan),
            { selectTransferStation(xinwuri) } to viaHsinchu.copy(transferStation = xinwuri),
            { TransferReverseAction.applyReverse(context) } to viaHsinchu.reversed(),
        ).forEach { (change, expected) ->
            TransferWidgetPrefs.save(context, TransferWidgetState(viaHsinchu, isInRouteSetup = true))

            change()
            refreshTransferJourney(context, { error("不可建立後端用戶端") }, now)

            assertEquals(
                TransferWidgetState(expected, isInRouteSetup = true),
                TransferWidgetPrefs.load(context),
            )
        }
    }

    @Test
    fun `按顯示班次後離開路線設定並取一次班次`() = runBlocking {
        saveBaseUrl()
        TransferWidgetPrefs.save(context, TransferWidgetState(viaHsinchu, isInRouteSetup = true))
        anyTrains() returns trains

        TransferShowTimetableAction.applyShowTimetable(context)
        refresh()

        assertEquals(
            TransferWidgetState(viaHsinchu, result = journey, updatedAt = "09:41"),
            TransferWidgetPrefs.load(context),
        )
        coVerify(exactly = 1) {
            transferRepository.getTransferTrains(any(), any(), any(), any(), any(), any())
        }
    }

    @Test
    fun `在路線設定畫面選轉乘站清空了出發站，就清掉路線設定的記號`() {
        val traTaipei = TransferSideStation("1000", "臺北")
        TransferWidgetPrefs.save(
            context,
            TransferWidgetState(viaHsinchu.copy(from = traTaipei), isInRouteSetup = true),
        )

        selectTransferStation(taipei)

        assertEquals(
            TransferWidgetState(TransferRoute(transferStation = taipei, to = chiayi)),
            TransferWidgetPrefs.load(context),
        )
    }

    @Test
    fun `所有操作只寫 transfer_widget_ 開頭的 key，台鐵與高鐵的狀態不變`() = runBlocking {
        val prefs = InMemorySharedPreferences()
        val context = contextWith(prefs)
        WidgetPrefsTR.update(context) { it.copy(route = WidgetRoute.defaultFor("TR"), picker = StationPickerMode.FROM) }
        WidgetPrefsHSR.update(context) { it.copy(route = WidgetRoute.defaultFor("HSR"), picker = StationPickerMode.TO) }
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")
        val before = prefs.all.toMap()

        TransferShowPickerAction.applyShowPicker(
            context,
            actionParametersOf(ActionKeys.mode to TransferPicker.FROM.name),
        )
        selectEndStation(songshan, isFrom = true, context)
        selectEndStation(chiayi, isFrom = false, context)
        coEvery { transferRepository.getTransferStations() } returns listOf(taipei)
        TransferShowPickerAction.loadTransferStations(context) { transferRepository }
        selectTransferStation(taipei, context)
        TransferReverseAction.applyReverse(context)
        TransferDismissPickerAction.applyDismiss(context)
        coEvery { transferRepository.getTransferTrains(any(), any(), any(), any(), any(), any()) } returns trains
        selectEndStation(songshan, isFrom = false, context)
        selectEndStation(chiayi, isFrom = true, context)
        refreshTransferJourney(context, { transferRepository }, now)
        assertEquals("09:41", TransferWidgetPrefs.load(context).updatedAt)
        TransferShowRouteSetupAction.applyShowRouteSetup(context)
        TransferShowTimetableAction.applyShowTimetable(context)

        val (transfer, others) = prefs.all.toMap().entries.partition { it.key.startsWith("transfer_widget_") }
        assertEquals(before, others.associate { it.toPair() })
        assertTrue(transfer.isNotEmpty())
    }
}
