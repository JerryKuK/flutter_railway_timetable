package com.example.flutter_railway_timetable.widget.presentation

import com.example.flutter_railway_timetable.widget.domain.entity.PickerStation
import com.example.flutter_railway_timetable.widget.domain.entity.RailwaySystem
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferJourney
import com.example.flutter_railway_timetable.widget.domain.entity.TransferNotFound
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSideStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStationsError
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import org.junit.Assert.assertEquals
import org.junit.Test

class TransferWidgetDisplayTest {

    private val songshan = TransferSideStation("0990", "松山")
    private val chiayi = TransferSideStation("1050", "嘉義")

    @Test
    fun `路線不完整時是未設定畫面`() {
        assertEquals(TransferScreen.Unset, transferScreen(TransferWidgetState()))
        assertEquals(
            TransferScreen.Unset,
            transferScreen(TransferWidgetState(TransferRoute(from = songshan, to = chiayi))),
        )
    }

    @Test
    fun `選站畫面開著時，出發站選第一段的鐵路系統、到達站選第二段的，並標出目前選的站`() {
        val traToThsr = TransferRoute(TransferDirection.TRA_TO_THSR, from = songshan, to = chiayi)

        assertEquals(
            TransferScreen.EndStationPicker(isFrom = true, system = RailwaySystem.TR, selectedId = "0990"),
            transferScreen(TransferWidgetState(traToThsr, TransferPicker.FROM)),
        )
        assertEquals(
            TransferScreen.EndStationPicker(isFrom = false, system = RailwaySystem.HSR, selectedId = "1050"),
            transferScreen(TransferWidgetState(traToThsr, TransferPicker.TO)),
        )
    }

    @Test
    fun `高鐵轉乘台鐵時出發站選高鐵、到達站選台鐵，還沒選就不標`() {
        val thsrToTra = TransferRoute(TransferDirection.THSR_TO_TRA)

        assertEquals(
            TransferScreen.EndStationPicker(isFrom = true, system = RailwaySystem.HSR, selectedId = null),
            transferScreen(TransferWidgetState(thsrToTra, TransferPicker.FROM)),
        )
        assertEquals(
            TransferScreen.EndStationPicker(isFrom = false, system = RailwaySystem.TR, selectedId = null),
            transferScreen(TransferWidgetState(thsrToTra, TransferPicker.TO)),
        )
    }

    private val taipei = TransferStation(TransferSideStation("1000", "臺北"), TransferSideStation("1000", "台北"))
    private val hsinchu = TransferStation(TransferSideStation("1194", "六家"), TransferSideStation("1030", "新竹"))

    private fun transferStationPicker(state: TransferWidgetState) =
        transferScreen(state.copy(picker = TransferPicker.TRANSFER_STATION)) as TransferScreen.TransferStationPicker

    @Test
    fun `選轉乘站的膠囊照存下的順序，第一段的站名在前，標出目前選的那一對`() {
        val state = TransferWidgetState(
            route = TransferRoute(transferStation = hsinchu),
            transferStations = listOf(taipei, hsinchu),
        )

        assertEquals(
            TransferScreen.TransferStationPicker(
                options = listOf(
                    TransferStationOption(taipei, "臺北 : 台北", isSelected = false),
                    TransferStationOption(hsinchu, "六家 : 新竹", isSelected = true),
                ),
                message = null,
                canRetry = false,
            ),
            transferStationPicker(state),
        )
        assertEquals(
            listOf("台北 : 臺北", "新竹 : 六家"),
            transferStationPicker(state.copy(route = state.route.reversed())).options.map { it.label },
        )
    }

    @Test
    fun `轉乘站最多列 8 對`() {
        val pairs = (1..9).map { TransferStation(TransferSideStation("t$it", "台$it"), TransferSideStation("h$it", "高$it")) }

        val options = transferStationPicker(TransferWidgetState(transferStations = pairs)).options

        assertEquals(pairs.take(8), options.map { it.station })
    }

    @Test
    fun `轉乘站清單沒有東西可以選時顯示原因，載入失敗才能重試`() {
        assertEquals(
            TransferScreen.TransferStationPicker(emptyList(), "轉乘站載入失敗", canRetry = true),
            transferStationPicker(TransferWidgetState(transferStationsError = TransferStationsError.LOAD_FAILED)),
        )
        assertEquals(
            TransferScreen.TransferStationPicker(emptyList(), "請先開啟 App", canRetry = false),
            transferStationPicker(TransferWidgetState(transferStationsError = TransferStationsError.NO_BASE_URL)),
        )
        assertEquals(
            TransferScreen.TransferStationPicker(emptyList(), "載入中…", canRetry = false),
            transferStationPicker(TransferWidgetState()),
        )
    }

    @Test
    fun `選出發站與到達站的清單拿掉轉乘站在那一側的車站`() {
        val route = TransferRoute(TransferDirection.TRA_TO_THSR, transferStation = hsinchu)
        val traStations = listOf(
            PickerStation("臺北", "1000", "TR", 0),
            PickerStation("浮洲", "1030", "TR", 1),
            PickerStation("六家", "1194", "TR", 2),
        )
        val thsrStations = listOf(
            PickerStation("台北", "1000", "HSR", 0),
            PickerStation("新竹", "1030", "HSR", 1),
        )

        // 台鐵浮洲與高鐵新竹代碼都是 1030，只有同一側的才拿掉。
        assertEquals(listOf("臺北", "浮洲"), selectableStations(route, RailwaySystem.TR, traStations).map { it.name })
        assertEquals(listOf("台北"), selectableStations(route, RailwaySystem.HSR, thsrStations).map { it.name })
        assertEquals(traStations, selectableStations(TransferRoute(), RailwaySystem.TR, traStations))
    }

    @Test
    fun `標題寫明轉乘方向`() {
        assertEquals("台鐵轉乘高鐵", transferTitle(TransferDirection.TRA_TO_THSR))
        assertEquals("高鐵轉乘台鐵", transferTitle(TransferDirection.THSR_TO_TRA))
    }

    // 班次畫面與路線設定畫面

    @Test
    fun `依序判斷：選站畫面、未設定、路線設定、班次`() {
        val inSetup = TransferWidgetState(route, isInRouteSetup = true)

        assertEquals(
            TransferScreen.EndStationPicker(isFrom = true, system = RailwaySystem.TR, selectedId = "0990"),
            transferScreen(inSetup.copy(picker = TransferPicker.FROM)),
        )
        assertEquals(TransferScreen.Unset, transferScreen(inSetup.copy(route = route.copy(to = null))))
        assertEquals(TransferScreen.RouteSetup, transferScreen(inSetup))
        assertEquals(TransferScreen.RouteSetup, transferScreen(inSetup.copy(result = journey)))
        assertEquals("載入中…", timetable(inSetup.copy(isInRouteSetup = false)).firstLeg.train)
    }

    private val route = TransferRoute(from = songshan, transferStation = hsinchu, to = chiayi)
    private val journey = TransferJourney(
        firstLeg = WidgetSchedule("16:45", "16:52", "自強(3000)(EMU3000 型電車)", "#421"),
        secondLeg = WidgetSchedule("17:11", "18:54", "", "#0845"),
        transferMinutes = 19,
        totalMinutes = 130,
        serviceDate = "2026-04-27",
    )

    private fun timetable(state: TransferWidgetState) = transferScreen(state) as TransferScreen.Timetable

    @Test
    fun `三站選齊後是班次畫面，兩段各一列，中間是轉乘站與轉乘幾分`() {
        assertEquals(
            TransferScreen.Timetable(
                dateLabel = "4/27 週一",
                firstLeg = TransferLegRow(RailwaySystem.TR, "松山", "六家", "16:45", "自強(3000) #421", "16:52"),
                transferLabel = "六家 : 新竹",
                waitLabel = "轉乘 19 分",
                secondLeg = TransferLegRow(RailwaySystem.HSR, "新竹", "嘉義", "17:11", "#0845", "18:54"),
                updatedLabel = "更新於 08:02",
                totalLabel = "2h 10m",
            ),
            transferScreen(TransferWidgetState(route, result = journey, updatedAt = "08:02")),
        )
    }

    @Test
    fun `高鐵轉乘台鐵時第一段是高鐵，轉乘站的高鐵站名在前`() {
        val screen = timetable(
            TransferWidgetState(
                route.reversed(),
                result = journey.copy(firstLeg = journey.secondLeg, secondLeg = journey.firstLeg),
            )
        )

        assertEquals(TransferLegRow(RailwaySystem.HSR, "嘉義", "新竹", "17:11", "#0845", "18:54"), screen.firstLeg)
        assertEquals("新竹 : 六家", screen.transferLabel)
        assertEquals(TransferLegRow(RailwaySystem.TR, "六家", "松山", "16:45", "自強(3000) #421", "16:52"), screen.secondLeg)
    }

    @Test
    fun `台鐵車種名稱去掉最後一組括號`() {
        mapOf(
            "自強(3000)(EMU3000 型電車)" to "自強(3000) #1",
            "普悠瑪(普悠瑪)" to "普悠瑪 #1",
            "自強(推拉式自強號且無自行車車廂)" to "自強 #1",
            "區間" to "區間 #1",
            "" to "#1",
        ).forEach { (type, expected) ->
            val leg = WidgetSchedule("16:45", "16:52", type, "#1")

            assertEquals(
                expected,
                timetable(TransferWidgetState(route, result = journey.copy(firstLeg = leg))).firstLeg.train,
            )
        }
    }

    @Test
    fun `還沒有任何結果時兩段都顯示載入中，三個車站都還在`() {
        assertEquals(
            TransferScreen.Timetable(
                dateLabel = null,
                firstLeg = TransferLegRow(RailwaySystem.TR, "松山", "六家", null, "載入中…", null),
                transferLabel = "六家 : 新竹",
                waitLabel = null,
                secondLeg = TransferLegRow(RailwaySystem.HSR, "新竹", "嘉義", null, "載入中…", null),
                updatedLabel = "點此更新",
                totalLabel = null,
            ),
            transferScreen(TransferWidgetState(route)),
        )
        assertEquals("更新於 08:02", timetable(TransferWidgetState(route, updatedAt = "08:02")).updatedLabel)
    }

    @Test
    fun `錯誤與兩種查不到的文案放在第一段那一列，不顯示班次，三個車站都還在`() {
        val state = TransferWidgetState(route, updatedAt = "08:02")
        mapOf(
            // 更新失敗時存著上次的行程，畫面顯示錯誤。
            state.copy(result = journey, error = WidgetErrorText.ERR_NO_BASE_URL) to "請先開啟 App",
            state.copy(error = WidgetErrorText.ERR_DATE_UNAVAILABLE) to "這天的時刻表尚未提供",
            state.copy(error = WidgetErrorText.ERR_QUERY_FAILED) to "查詢失敗，請稍後再試",
            state.copy(result = TransferNotFound.NO_CONNECTION) to "3 小時內沒有接得上的班次",
            state.copy(result = TransferNotFound.NO_TRAINS) to "暫無班次資料",
        ).forEach { (failed, message) ->
            assertEquals(
                TransferScreen.Timetable(
                    dateLabel = null,
                    firstLeg = TransferLegRow(RailwaySystem.TR, "松山", "六家", null, null, null, message),
                    transferLabel = "六家 : 新竹",
                    waitLabel = null,
                    secondLeg = TransferLegRow(RailwaySystem.HSR, "新竹", "嘉義", null, null, null),
                    updatedLabel = "更新於 08:02",
                    totalLabel = null,
                ),
                transferScreen(failed),
            )
        }
    }
}
