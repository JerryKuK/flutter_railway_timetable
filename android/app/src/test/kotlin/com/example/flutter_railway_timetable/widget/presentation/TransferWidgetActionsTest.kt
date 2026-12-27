package com.example.flutter_railway_timetable.widget.presentation

import android.content.Context
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.TransferWidgetPrefs
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsHSR
import com.example.flutter_railway_timetable.widget.data.prefs.WidgetPrefsTR
import com.example.flutter_railway_timetable.widget.domain.entity.DateUnavailableException
import com.example.flutter_railway_timetable.widget.domain.entity.StationPickerMode
import com.example.flutter_railway_timetable.widget.domain.entity.TransferConnection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferJourney
import com.example.flutter_railway_timetable.widget.domain.entity.TransferNotFound
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSideStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStationsError
import com.example.flutter_railway_timetable.widget.domain.entity.TransferTrain
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import com.example.flutter_railway_timetable.widget.domain.repository.ITransferRepository
import com.example.flutter_railway_timetable.widget.testutil.InMemorySharedPreferences
import com.example.flutter_railway_timetable.widget.testutil.contextWith
import io.mockk.coEvery
import io.mockk.coVerify
import io.mockk.mockk
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Job
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import kotlin.time.Duration.Companion.seconds

// 轉乘小工具的每個操作：做完之後存下什麼、要不要取班次、什麼時候重畫。
class TransferWidgetActionsTest {

    private val context = contextWith()
    private val transferRepository = mockk<ITransferRepository>()

    private val now = SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.US)
        .apply { timeZone = TimeZone.getTimeZone("Asia/Taipei") }
        .parse("2026-12-27 09:41")!!

    // 每次要求重畫時記下當下存著的狀態，也就是畫面會畫出來的內容。
    private val drawn = mutableListOf<TransferWidgetState>()

    private fun actionsOn(
        context: Context,
        clock: () -> Date = { now },
        createRepository: (String) -> ITransferRepository = { transferRepository },
    ) = TransferWidgetActions(
        context = context,
        redraw = { drawn += TransferWidgetPrefs.load(context) },
        createRepository = createRepository,
        now = clock,
    )

    private val actions = actionsOn(context)

    // 不該用到後端的操作用這個：一建立後端用戶端就丟例外，會被記成失敗，整份狀態的斷言就過不了。
    private val offline = actionsOn(context) { error("不可建立後端用戶端") }

    private fun given(state: TransferWidgetState) {
        TransferWidgetPrefs.save(context, state)
        drawn.clear()
    }

    private fun saved() = TransferWidgetPrefs.load(context)

    private fun saveBaseUrl() = ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")

    private val songshan = TransferSideStation("0990", "松山")
    private val chiayi = TransferSideStation("1050", "嘉義")
    private val taoyuan = TransferSideStation("1020", "桃園")
    private val taipei = TransferStation(TransferSideStation("1000", "臺北"), TransferSideStation("1000", "台北"))
    private val hsinchu = TransferStation(TransferSideStation("1194", "六家"), TransferSideStation("1030", "新竹"))

    // 轉乘站兩側的代碼不同，才看得出 via 用的是哪一側。
    private val viaHsinchu = TransferRoute(from = songshan, transferStation = hsinchu, to = chiayi)

    private val firstLeg = WidgetSchedule("10:00", "10:08", "區間", "#1234")
    private val secondLeg = WidgetSchedule("10:21", "11:48", "", "#0815")
    private val trains = listOf(TransferTrain(firstLeg, listOf(TransferConnection(secondLeg, 13, 110))))
    private val journey = TransferJourney(firstLeg, secondLeg, 13, 110, "2026-12-27")
    private val oldJourney = journey.copy(transferMinutes = 99)

    private fun trainsOf(direction: TransferDirection, from: String, via: String, to: String) = coEvery {
        transferRepository.getTransferTrains(direction, from, via, to, "2026-12-27", "09:41")
    }

    private fun anyTrains() = coEvery {
        transferRepository.getTransferTrains(any(), any(), any(), any(), any(), any())
    }

    // 對應的選站畫面開著時選一站。
    private suspend fun selectEndStation(
        station: TransferSideStation,
        isFrom: Boolean,
        actions: TransferWidgetActions = this.actions,
        context: Context = this.context,
    ) {
        val picker = if (isFrom) TransferPicker.FROM else TransferPicker.TO
        TransferWidgetPrefs.update(context) { it.copy(picker = picker) }
        actions.selectEndStation(station, isFrom)
    }

    // 選轉乘站的畫面開著時選一對。
    private suspend fun selectTransferStation(
        pair: TransferStation,
        actions: TransferWidgetActions = this.actions,
        context: Context = this.context,
    ) {
        TransferWidgetPrefs.update(context) { it.copy(picker = TransferPicker.TRANSFER_STATION) }
        actions.selectTransferStation(pair)
    }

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
            saved(),
        )
    }

    // 選出發站、到達站

    @Test
    fun `選出發站後存下出發站並關閉選站畫面`() = runBlocking {
        given(TransferWidgetState(picker = TransferPicker.FROM))

        actions.selectEndStation(songshan, isFrom = true)

        assertEquals(TransferWidgetState(route = TransferRoute(from = songshan)), saved())
    }

    @Test
    fun `選出到達站後存下到達站並關閉選站畫面，出發站不變`() = runBlocking {
        given(TransferWidgetState(TransferRoute(from = songshan), TransferPicker.TO))

        actions.selectEndStation(chiayi, isFrom = false)

        assertEquals(TransferWidgetState(route = TransferRoute(from = songshan, to = chiayi)), saved())
    }

    @Test
    fun `選站畫面已關或正在選別的站時，選出發站或到達站什麼都不做，也不重畫`() = runBlocking {
        saveBaseUrl()
        listOf(
            null to true,
            null to false,
            TransferPicker.TO to true,
            TransferPicker.FROM to false,
            TransferPicker.TRANSFER_STATION to true,
        ).forEach { (picker, isFrom) ->
            val state = TransferWidgetState(viaHsinchu, picker, result = journey, updatedAt = "08:02")
            given(state)

            offline.selectEndStation(taoyuan, isFrom)

            assertEquals(state, saved())
            assertEquals(emptyList<TransferWidgetState>(), drawn)
        }
    }

    @Test
    fun `選轉乘站的畫面已關或正在選別的站時，選轉乘站什麼都不做，也不重畫`() = runBlocking {
        saveBaseUrl()
        listOf(null, TransferPicker.FROM, TransferPicker.TO).forEach { picker ->
            val state = TransferWidgetState(viaHsinchu, picker, result = journey, updatedAt = "08:02")
            given(state)

            offline.selectTransferStation(taipei)

            assertEquals(state, saved())
            assertEquals(emptyList<TransferWidgetState>(), drawn)
        }
    }

    // 開關選站畫面

    @Test
    fun `點出發站或到達站那一列就開啟對應的選站畫面並重畫一次，不改任何站`() = runBlocking {
        val route = TransferRoute(from = songshan, to = chiayi)

        listOf(TransferPicker.FROM, TransferPicker.TO).forEach { picker ->
            given(TransferWidgetState(route))

            offline.openPicker(picker)

            assertEquals(TransferWidgetState(route, picker), saved())
            assertEquals(listOf(TransferWidgetState(route, picker)), drawn)
        }
    }

    @Test
    fun `關閉選站畫面後重畫一次，不改任何站`() = runBlocking {
        val route = TransferRoute(from = songshan, to = chiayi)
        given(TransferWidgetState(route, TransferPicker.TO))

        offline.closePicker()

        assertEquals(TransferWidgetState(route), saved())
        assertEquals(listOf(TransferWidgetState(route)), drawn)
    }

    @Test
    fun `開關選站畫面不清掉行程`() = runBlocking {
        val state = TransferWidgetState(viaHsinchu, result = journey, updatedAt = "08:02")
        given(state)

        offline.openPicker(TransferPicker.TO)
        offline.closePicker()

        assertEquals(state, saved())
    }

    // 反向

    @Test
    fun `反向後轉乘方向切換、出發站與到達站互換、轉乘站不變`() = runBlocking {
        val xinwuri = TransferStation(
            tra = TransferSideStation("3340", "新烏日"),
            thsr = TransferSideStation("1040", "台中"),
        )
        given(TransferWidgetState(TransferRoute(TransferDirection.TRA_TO_THSR, songshan, xinwuri, chiayi)))

        actions.reverse()

        assertEquals(TransferRoute(TransferDirection.THSR_TO_TRA, chiayi, xinwuri, songshan), saved().route)
    }

    @Test
    fun `三站都還沒選時也能反向，再按一次就回到原本的轉乘方向`() = runBlocking {
        actions.reverse()
        assertEquals(TransferRoute(direction = TransferDirection.THSR_TO_TRA), saved().route)

        actions.reverse()
        assertEquals(TransferRoute(direction = TransferDirection.TRA_TO_THSR), saved().route)
    }

    // 開轉乘站選單

    private fun pickingTransferStation(
        stations: List<TransferStation> = emptyList(),
        error: TransferStationsError? = null,
    ) = TransferWidgetState(
        picker = TransferPicker.TRANSFER_STATION,
        transferStations = stations,
        transferStationsError = error,
    )

    @Test
    fun `開轉乘站選單：先用上次存的清單畫出選單，取到新的清單後存下並再畫一次`() = runBlocking {
        saveBaseUrl()
        given(TransferWidgetState(transferStations = listOf(taipei)))
        coEvery { transferRepository.getTransferStations() } returns listOf(hsinchu, taipei)

        actions.openPicker(TransferPicker.TRANSFER_STATION)

        assertEquals(pickingTransferStation(listOf(hsinchu, taipei)), saved())
        assertEquals(
            listOf(pickingTransferStation(listOf(taipei)), pickingTransferStation(listOf(hsinchu, taipei))),
            drawn,
        )
    }

    @Test
    fun `取清單失敗時保留上次存的，不算載入失敗`() = runBlocking {
        saveBaseUrl()
        given(TransferWidgetState(transferStations = listOf(taipei)))
        coEvery { transferRepository.getTransferStations() } throws RuntimeException("network down")

        actions.openPicker(TransferPicker.TRANSFER_STATION)

        assertEquals(pickingTransferStation(listOf(taipei)), saved())
    }

    @Test
    fun `後端回空清單當成失敗，有上次存的就沿用`() = runBlocking {
        saveBaseUrl()
        coEvery { transferRepository.getTransferStations() } returns emptyList()

        actions.openPicker(TransferPicker.TRANSFER_STATION)
        assertEquals(pickingTransferStation(error = TransferStationsError.LOAD_FAILED), saved())

        given(TransferWidgetState(transferStations = listOf(taipei)))
        actions.openPicker(TransferPicker.TRANSFER_STATION)
        assertEquals(pickingTransferStation(listOf(taipei)), saved())
    }

    @Test
    fun `開轉乘站選單或重試時先清掉上次的失敗，保留上次存的清單`() = runBlocking {
        saveBaseUrl()
        coEvery { transferRepository.getTransferStations() } throws RuntimeException("network down")
        TransferStationsError.entries.forEach { error ->
            given(TransferWidgetState(transferStations = listOf(taipei), transferStationsError = error))

            actions.openPicker(TransferPicker.TRANSFER_STATION)

            assertEquals(pickingTransferStation(listOf(taipei)), drawn.first())
        }
    }

    @Test
    fun `沒存過清單又失敗時記下載入失敗並重畫，重試成功後清掉`() = runBlocking {
        saveBaseUrl()
        coEvery { transferRepository.getTransferStations() } throws RuntimeException("network down")

        actions.openPicker(TransferPicker.TRANSFER_STATION)
        assertEquals(pickingTransferStation(error = TransferStationsError.LOAD_FAILED), saved())
        assertEquals(saved(), drawn.last())

        coEvery { transferRepository.getTransferStations() } returns listOf(taipei)
        actions.openPicker(TransferPicker.TRANSFER_STATION)
        assertEquals(pickingTransferStation(listOf(taipei)), saved())
    }

    @Test
    fun `開轉乘站選單、取清單時被取消：選單開著，清單與載入失敗都不寫`() = runBlocking {
        saveBaseUrl()
        coEvery { transferRepository.getTransferStations() } coAnswers { awaitCancellation() }

        val job = launch(start = CoroutineStart.UNDISPATCHED) { actions.openPicker(TransferPicker.TRANSFER_STATION) }
        job.cancelAndJoin()

        assertEquals(pickingTransferStation(), saved())
    }

    @Test
    fun `沒有後端網址時記下原因且不發請求`() = runBlocking {
        var created = false

        actionsOn(context) { created = true; transferRepository }.openPicker(TransferPicker.TRANSFER_STATION)

        assertEquals(pickingTransferStation(error = TransferStationsError.NO_BASE_URL), saved())
        assertFalse("沒有後端網址時不可建立後端用戶端", created)
    }

    @Test
    fun `等清單的期間旅客做的操作不會被蓋掉`() = runBlocking {
        saveBaseUrl()
        coEvery { transferRepository.getTransferStations() } coAnswers {
            actions.closePicker()
            actions.reverse()
            listOf(taipei)
        }

        actions.openPicker(TransferPicker.TRANSFER_STATION)

        assertEquals(
            TransferWidgetState(
                route = TransferRoute(TransferDirection.THSR_TO_TRA),
                transferStations = listOf(taipei),
            ),
            saved(),
        )
    }

    @Test
    fun `連續取兩次清單，第一次晚回來時丟掉它的清單`() = runBlocking {
        saveBaseUrl()
        var calls = 0
        coEvery { transferRepository.getTransferStations() } coAnswers {
            if (calls++ == 0) {
                actions.openPicker(TransferPicker.TRANSFER_STATION)
                listOf(taipei)
            } else {
                listOf(hsinchu, taipei)
            }
        }

        actions.openPicker(TransferPicker.TRANSFER_STATION)

        assertEquals(pickingTransferStation(listOf(hsinchu, taipei)), saved())
    }

    @Test
    fun `取清單超過時間上限當成失敗：有上次存的就沿用，沒有就記下載入失敗`() = runTest(timeout = 5.seconds) {
        saveBaseUrl()
        coEvery { transferRepository.getTransferStations() } coAnswers { awaitCancellation() }

        actions.openPicker(TransferPicker.TRANSFER_STATION)
        assertEquals(pickingTransferStation(error = TransferStationsError.LOAD_FAILED), saved())
        assertEquals(saved(), drawn.last())

        given(TransferWidgetState(transferStations = listOf(taipei)))
        actions.openPicker(TransferPicker.TRANSFER_STATION)
        assertEquals(pickingTransferStation(listOf(taipei)), saved())
    }

    // 選轉乘站

    @Test
    fun `選轉乘站後存下兩側的代碼與站名並關閉選站畫面，其他不變`() = runBlocking {
        val route = TransferRoute(from = songshan, to = chiayi)
        val state = TransferWidgetState(route = route, transferStations = listOf(taipei, hsinchu))
        given(state)

        selectTransferStation(hsinchu)

        assertEquals(state.copy(route = route.copy(transferStation = hsinchu)), drawn.first())
    }

    @Test
    fun `新的轉乘站在第一段那一側等於出發站時清空出發站`() = runBlocking {
        val traTaipei = TransferSideStation("1000", "臺北")
        given(TransferWidgetState(TransferRoute(from = traTaipei, to = chiayi)))

        selectTransferStation(taipei)

        assertEquals(TransferRoute(from = null, transferStation = taipei, to = chiayi), saved().route)
    }

    @Test
    fun `新的轉乘站在第二段那一側等於到達站時清空到達站`() = runBlocking {
        val thsrHsinchu = TransferSideStation("1030", "新竹")
        given(TransferWidgetState(TransferRoute(from = songshan, to = thsrHsinchu)))

        selectTransferStation(hsinchu)

        assertEquals(TransferRoute(from = songshan, transferStation = hsinchu, to = null), saved().route)
    }

    @Test
    fun `高鐵轉乘台鐵時出發站跟高鐵那一側比、到達站跟台鐵那一側比`() = runBlocking {
        given(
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
            saved().route,
        )
    }

    @Test
    fun `台鐵與高鐵代碼相同但不同側時不清空`() = runBlocking {
        // 台鐵臺北與高鐵台北都是 1000；這一對只有高鐵那一側是 1000，與台鐵的出發站無關。
        val traTaipei = TransferSideStation("1000", "臺北")
        val pair = TransferStation(TransferSideStation("1020", "板橋"), TransferSideStation("1000", "台北"))
        // 高鐵桃園與台鐵板橋都是 1020。
        val thsrTaoyuan = TransferSideStation("1020", "桃園")
        given(TransferWidgetState(TransferRoute(from = traTaipei, to = thsrTaoyuan)))

        selectTransferStation(pair)

        assertEquals(TransferRoute(from = traTaipei, transferStation = pair, to = thsrTaoyuan), saved().route)
    }

    // 取班次

    @Test
    fun `選齊三站：先畫出新路線，取到班次後存下行程與更新時間並再畫一次`() = runBlocking {
        saveBaseUrl()
        given(TransferWidgetState(viaHsinchu.copy(to = null), TransferPicker.TO))
        trainsOf(TransferDirection.TRA_TO_THSR, "0990", "1194", "1050") returns trains

        actions.selectEndStation(chiayi, isFrom = false)

        val loaded = TransferWidgetState(viaHsinchu, result = journey, updatedAt = "09:41")
        assertEquals(loaded, saved())
        assertEquals(listOf(TransferWidgetState(viaHsinchu), loaded), drawn)
    }

    @Test
    fun `三站還沒選齊時不發請求，狀態不變`() = runBlocking {
        saveBaseUrl()
        listOf(
            viaHsinchu.copy(from = null),
            viaHsinchu.copy(transferStation = null),
            viaHsinchu.copy(to = null),
        ).forEach { route ->
            given(TransferWidgetState(route))

            offline.refresh()

            assertEquals(TransferWidgetState(route), saved())
        }
    }

    @Test
    fun `反向：先畫出清掉舊行程的新路線，再取新轉乘方向的班次，via 是高鐵那一側的代碼`() = runBlocking {
        saveBaseUrl()
        given(TransferWidgetState(viaHsinchu, result = oldJourney))
        trainsOf(TransferDirection.THSR_TO_TRA, "1050", "1030", "0990") returns trains

        actions.reverse()

        val loaded = TransferWidgetState(viaHsinchu.reversed(), result = journey, updatedAt = "09:41")
        assertEquals(loaded, saved())
        assertEquals(listOf(TransferWidgetState(viaHsinchu.reversed()), loaded), drawn)
    }

    @Test
    fun `會改路線的操作與點更新於各取一次班次；開關選站畫面、進路線設定都不取`() = runBlocking {
        saveBaseUrl()
        val tainan = TransferSideStation("1060", "台南")
        var fetches = 0
        anyTrains() coAnswers { fetches++; trains }
        mapOf<suspend () -> Unit, Int>(
            suspend { selectEndStation(tainan, isFrom = false) } to 1,
            suspend { selectTransferStation(taipei) } to 1,
            suspend { actions.reverse() } to 1,
            suspend { actions.refresh() } to 1,
            suspend { actions.openPicker(TransferPicker.FROM) } to 0,
            suspend { actions.closePicker() } to 0,
            suspend { actions.openRouteSetup() } to 0,
        ).forEach { (operation, expected) ->
            given(TransferWidgetState(viaHsinchu))
            fetches = 0

            operation()

            assertEquals(expected, fetches)
        }
    }

    @Test
    fun `改動路線的操作先清掉行程、查不到的種類與錯誤再重畫，更新時間保留`() = runBlocking {
        val changes = listOf<suspend () -> Unit>(
            { selectEndStation(songshan, isFrom = true) },
            { selectEndStation(chiayi, isFrom = false) },
            { selectTransferStation(taipei) },
            { actions.reverse() },
        )
        val before = TransferWidgetState(viaHsinchu, updatedAt = "08:02")
        listOf(
            before.copy(result = oldJourney),
            before.copy(result = TransferNotFound.NO_TRAINS),
            before.copy(error = WidgetErrorText.ERR_QUERY_FAILED),
        ).forEach { state ->
            changes.forEach { change ->
                given(state)

                change()

                val shown = drawn.first()
                assertEquals(TransferWidgetState(shown.route, updatedAt = "08:02"), shown)
            }
        }
    }

    @Test
    fun `點更新於：取完才重畫一次，換成新的行程與更新時間並清掉錯誤`() = runBlocking {
        saveBaseUrl()
        given(
            TransferWidgetState(
                viaHsinchu,
                result = oldJourney,
                error = WidgetErrorText.ERR_QUERY_FAILED,
                updatedAt = "08:02",
            ),
        )
        anyTrains() returns trains

        actions.refresh()

        val loaded = TransferWidgetState(viaHsinchu, result = journey, updatedAt = "09:41")
        assertEquals(loaded, saved())
        assertEquals(listOf(loaded), drawn)
    }

    @Test
    fun `更新時間記的是寫入結果的時間；查詢用的「現在之後」仍是發出查詢那一刻`() = runBlocking {
        saveBaseUrl()
        given(TransferWidgetState(viaHsinchu))
        var clock = now
        anyTrains() coAnswers {
            clock = Date(now.time + 60_000)
            trains
        }

        actionsOn(context, clock = { clock }).refresh()

        coVerify { transferRepository.getTransferTrains(any(), any(), any(), any(), "2026-12-27", "09:41") }
        assertEquals("09:42", saved().updatedAt)
    }

    @Test
    fun `兩種查不到都算成功，寫入更新時間並清掉錯誤`() = runBlocking {
        saveBaseUrl()
        mapOf(
            listOf(TransferTrain(firstLeg, emptyList())) to TransferNotFound.NO_CONNECTION,
            emptyList<TransferTrain>() to TransferNotFound.NO_TRAINS,
        ).forEach { (response, notFound) ->
            given(TransferWidgetState(viaHsinchu, error = WidgetErrorText.ERR_QUERY_FAILED, updatedAt = "08:02"))
            anyTrains() returns response

            actions.refresh()

            assertEquals(TransferWidgetState(viaHsinchu, result = notFound, updatedAt = "09:41"), saved())
        }
    }

    @Test
    fun `尚未提供與查詢失敗各存下錯誤碼並重畫，更新時間不變`() = runBlocking {
        saveBaseUrl()
        mapOf(
            DateUnavailableException("2026-12-27") to WidgetErrorText.ERR_DATE_UNAVAILABLE,
            RuntimeException("network down") to WidgetErrorText.ERR_QUERY_FAILED,
        ).forEach { (failure, code) ->
            val state = TransferWidgetState(viaHsinchu, updatedAt = "08:02")
            given(state)
            anyTrains() throws failure

            actions.refresh()

            assertEquals(state.copy(error = code), saved())
            assertEquals(listOf(state.copy(error = code)), drawn)
        }
    }

    @Test
    fun `取班次時沒有後端網址就存下錯誤碼，不發請求，更新時間不變`() = runBlocking {
        val state = TransferWidgetState(viaHsinchu, updatedAt = "08:02")
        given(state)
        var created = false

        actionsOn(context) { created = true; transferRepository }.refresh()

        assertEquals(state.copy(error = WidgetErrorText.ERR_NO_BASE_URL), saved())
        assertFalse("沒有後端網址時不可建立後端用戶端", created)
    }

    @Test
    fun `取班次超過時間上限當成查詢失敗並重畫，更新時間不變`() = runTest(timeout = 5.seconds) {
        saveBaseUrl()
        val state = TransferWidgetState(viaHsinchu, updatedAt = "08:02")
        given(state)
        anyTrains() coAnswers { awaitCancellation() }

        actions.refresh()

        assertEquals(state.copy(error = WidgetErrorText.ERR_QUERY_FAILED), saved())
        assertEquals(listOf(saved()), drawn)
    }

    @Test
    fun `時間上限是 8 秒：差一點到 8 秒回來的照常寫入，超過就算失敗`() = runTest(timeout = 5.seconds) {
        saveBaseUrl()
        val state = TransferWidgetState(viaHsinchu)
        given(state)
        anyTrains() coAnswers { delay(7_999); trains }

        actions.refresh()
        assertEquals(state.copy(result = journey, updatedAt = "09:41"), saved())

        given(state)
        anyTrains() coAnswers { delay(8_001); trains }

        actions.refresh()
        assertEquals(state.copy(error = WidgetErrorText.ERR_QUERY_FAILED), saved())
    }

    @Test
    fun `今天沒有車、查隔天時超過時間上限：顯示暫無班次資料，更新時間照常寫入`() = runTest(timeout = 5.seconds) {
        saveBaseUrl()
        val state = TransferWidgetState(viaHsinchu, error = WidgetErrorText.ERR_QUERY_FAILED, updatedAt = "08:02")
        given(state)
        coEvery {
            transferRepository.getTransferTrains(any(), any(), any(), any(), "2026-12-27", any())
        } returns emptyList()
        coEvery {
            transferRepository.getTransferTrains(any(), any(), any(), any(), "2026-12-28", any())
        } coAnswers { awaitCancellation() }

        actions.refresh()

        assertEquals(TransferWidgetState(viaHsinchu, result = TransferNotFound.NO_TRAINS, updatedAt = "09:41"), saved())
    }

    @Test
    fun `今天沒有車、查隔天時被取消：什麼都不寫`() = runBlocking {
        saveBaseUrl()
        val state = TransferWidgetState(viaHsinchu, result = oldJourney, updatedAt = "08:02")
        given(state)
        coEvery {
            transferRepository.getTransferTrains(any(), any(), any(), any(), "2026-12-27", any())
        } returns emptyList()
        coEvery {
            transferRepository.getTransferTrains(any(), any(), any(), any(), "2026-12-28", any())
        } coAnswers { awaitCancellation() }

        val job = launch(start = CoroutineStart.UNDISPATCHED) { actions.refresh() }
        job.cancelAndJoin()

        assertEquals(state, saved())
    }

    @Test
    fun `取班次時被取消：什麼都不寫，也不再重畫`() = runBlocking {
        saveBaseUrl()
        val state = TransferWidgetState(viaHsinchu, result = oldJourney, updatedAt = "08:02")
        given(state)
        anyTrains() coAnswers { awaitCancellation() }

        val job = launch(start = CoroutineStart.UNDISPATCHED) { actions.refresh() }
        job.cancelAndJoin()

        assertEquals(state, saved())
        assertEquals(emptyList<TransferWidgetState>(), drawn)
    }

    @Test
    fun `等班次的期間路線改了，丟掉這次的結果與錯誤`() = runBlocking {
        saveBaseUrl()
        // 這一對在台鐵那一側正好是出發站，選了它出發站會被清空，路線不完整就不會再取一次。
        val viaSongshan = TransferStation(songshan, TransferSideStation("1010", "南港"))
        listOf<() -> List<TransferTrain>>(
            { trains },
            { throw RuntimeException("network down") },
        ).forEach { response ->
            given(TransferWidgetState(viaHsinchu))
            anyTrains() coAnswers {
                selectTransferStation(viaSongshan)
                response()
            }

            actions.refresh()

            assertEquals(TransferWidgetState(TransferRoute(transferStation = viaSongshan, to = chiayi)), saved())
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
            given(TransferWidgetState(viaHsinchu, updatedAt = "08:02"))
            var calls = 0
            anyTrains() coAnswers {
                if (calls++ == 0) {
                    actions.refresh()
                    lateResponse()
                } else {
                    trains
                }
            }

            actions.refresh()

            assertEquals(TransferWidgetState(viaHsinchu, result = journey, updatedAt = "09:41"), saved())
        }
    }

    @Test
    fun `第二次取班次還在等時，第一次的失敗不寫入`() = runBlocking {
        saveBaseUrl()
        given(TransferWidgetState(viaHsinchu, result = oldJourney, updatedAt = "08:02"))
        val secondResponse = CompletableDeferred<List<TransferTrain>>()
        lateinit var second: Job
        var calls = 0
        anyTrains() coAnswers {
            if (calls++ == 0) {
                second = launch(start = CoroutineStart.UNDISPATCHED) { actions.refresh() }
                throw RuntimeException("timeout")
            }
            secondResponse.await()
        }

        actions.refresh()
        val waiting = saved()
        assertEquals(null, waiting.error)
        assertEquals(oldJourney, waiting.result)

        secondResponse.complete(trains)
        second.join()
        assertEquals(TransferWidgetState(viaHsinchu, result = journey, updatedAt = "09:41"), saved())
    }

    @Test
    fun `等班次的期間打開的選站畫面不會被關掉`() = runBlocking {
        saveBaseUrl()
        given(TransferWidgetState(viaHsinchu))
        anyTrains() coAnswers {
            actions.openPicker(TransferPicker.TO)
            trains
        }

        actions.refresh()

        assertEquals(
            TransferWidgetState(viaHsinchu, TransferPicker.TO, result = journey, updatedAt = "09:41"),
            saved(),
        )
    }

    // 路線設定

    @Test
    fun `按設定進入路線設定畫面並重畫一次，路線與行程不變`() = runBlocking {
        val state = TransferWidgetState(viaHsinchu, result = journey, updatedAt = "08:02")
        given(state)

        offline.openRouteSetup()

        assertEquals(state.copy(isInRouteSetup = true), saved())
        assertEquals(listOf(state.copy(isInRouteSetup = true)), drawn)
    }

    @Test
    fun `在路線設定畫面選站、選轉乘站、反向都不發請求，也不離開路線設定`() = runBlocking {
        saveBaseUrl()
        val tainan = TransferSideStation("1060", "台南")
        val xinwuri = TransferStation(TransferSideStation("3340", "新烏日"), TransferSideStation("1040", "台中"))
        listOf<Pair<suspend () -> Unit, TransferRoute>>(
            suspend { selectEndStation(tainan, isFrom = false, offline) } to viaHsinchu.copy(to = tainan),
            suspend { selectTransferStation(xinwuri, offline) } to viaHsinchu.copy(transferStation = xinwuri),
            suspend { offline.reverse() } to viaHsinchu.reversed(),
        ).forEach { (change, expected) ->
            given(TransferWidgetState(viaHsinchu, isInRouteSetup = true))

            change()

            assertEquals(TransferWidgetState(expected, isInRouteSetup = true), saved())
            assertEquals(saved(), drawn.last())
        }
    }

    @Test
    fun `按顯示班次：離開路線設定先重畫，再取一次班次`() = runBlocking {
        saveBaseUrl()
        given(TransferWidgetState(viaHsinchu, isInRouteSetup = true))
        anyTrains() returns trains

        actions.showTimetable()

        val loaded = TransferWidgetState(viaHsinchu, result = journey, updatedAt = "09:41")
        assertEquals(loaded, saved())
        assertEquals(listOf(TransferWidgetState(viaHsinchu), loaded), drawn)
        coVerify(exactly = 1) {
            transferRepository.getTransferTrains(any(), any(), any(), any(), any(), any())
        }
    }

    @Test
    fun `在路線設定畫面選轉乘站清空了出發站，就清掉路線設定的記號`() = runBlocking {
        val traTaipei = TransferSideStation("1000", "臺北")
        given(TransferWidgetState(viaHsinchu.copy(from = traTaipei), isInRouteSetup = true))

        selectTransferStation(taipei)

        assertEquals(TransferWidgetState(TransferRoute(transferStation = taipei, to = chiayi)), saved())
    }

    @Test
    fun `所有操作只寫 transfer_widget_ 開頭的 key，台鐵與高鐵的狀態不變`() = runBlocking {
        val prefs = InMemorySharedPreferences()
        val context = contextWith(prefs)
        val actions = actionsOn(context)
        WidgetPrefsTR.update(context) { it.copy(route = WidgetRoute.defaultFor("TR"), picker = StationPickerMode.FROM) }
        WidgetPrefsHSR.update(context) { it.copy(route = WidgetRoute.defaultFor("HSR"), picker = StationPickerMode.TO) }
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")
        val before = prefs.all.toMap()
        coEvery { transferRepository.getTransferStations() } returns listOf(taipei)
        anyTrains() returns trains

        actions.openPicker(TransferPicker.FROM)
        actions.selectEndStation(songshan, isFrom = true)
        actions.openPicker(TransferPicker.TO)
        actions.selectEndStation(chiayi, isFrom = false)
        actions.openPicker(TransferPicker.TRANSFER_STATION)
        actions.selectTransferStation(taipei)
        actions.reverse()
        actions.openPicker(TransferPicker.TO)
        actions.closePicker()
        actions.refresh()
        assertEquals("09:41", TransferWidgetPrefs.load(context).updatedAt)
        actions.openRouteSetup()
        actions.showTimetable()

        val (transfer, others) = prefs.all.toMap().entries.partition { it.key.startsWith("transfer_widget_") }
        assertEquals(before, others.associate { it.toPair() })
        assertTrue(
            "兩個請求編號的 key 名稱不變",
            transfer.map { it.key }.containsAll(
                listOf("transfer_widget_journey_request", "transfer_widget_transfer_stations_request"),
            ),
        )
    }
}
