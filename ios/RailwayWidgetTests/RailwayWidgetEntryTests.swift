import Testing
import Foundation

@Suite("台鐵／高鐵小工具的顯示判斷：已存的狀態決定顯示什麼")
struct RailwayWidgetEntryTests {

    // MARK: - Task 3.1 — hsrPlaceholderRoute defaults to 臺北 → 左營

    @Test("hsrPlaceholderRoute uses traditional '臺北' and '左營' for HSR system")
    func hsrPlaceholderRoute_isTaipeiToZuoying() {
        let route = RailwayWidgetEntry.hsrPlaceholderRoute
        #expect(route.system == .hsr)
        #expect(route.fromName == "臺北", "Expected traditional '臺' character, not '台'")
        #expect(route.toName == "左營")
    }

    @Test("trPlaceholderRoute uses 臺北 → 高雄 for TR system")
    func trPlaceholderRoute_isTaipeiToKaohsiung() {
        let route = RailwayWidgetEntry.trPlaceholderRoute
        #expect(route.system == .tr)
        #expect(route.fromName == "臺北")
        #expect(route.toName == "高雄")
    }

    @Test("hsrPlaceholder 是高鐵、什麼都還沒存的狀態")
    func hsrPlaceholder_isHSRWithEmptyState() {
        let entry = RailwayWidgetEntry.hsrPlaceholder
        #expect(entry.system == .hsr)
        #expect(entry.state == RailwayWidgetState())
    }

    // MARK: - 班次畫面

    private let taipeiToTaichung = WidgetRoute(
        system: .tr, fromId: "1000", fromName: "臺北", toId: "3300", toName: "臺中"
    )

    private func train(_ departure: String) -> TrainSchedule {
        TrainSchedule(departureTime: departure, arrivalTime: "12:00", trainType: "自強", trainNumber: "#171")
    }

    private func entry(
        _ system: RailwaySystem = .tr, _ state: RailwayWidgetState = RailwayWidgetState(),
        pickerStations: [PickerStation] = [], date: Date = Date()
    ) -> RailwayWidgetEntry {
        RailwayWidgetEntry(date: date, system: system, state: state, pickerStations: pickerStations)
    }

    private func timetable(_ entry: RailwayWidgetEntry) throws -> RailwayTimetable {
        guard case .timetable(let timetable) = entry.screen else { throw CancellationError() }
        return timetable
    }

    @Test("還沒選過車站：顯示預設路線", arguments: [(RailwaySystem.tr, "高雄"), (RailwaySystem.hsr, "左營")])
    func timetable_defaultRoute(system: RailwaySystem, arrival: String) throws {
        let shown = try timetable(entry(system))
        #expect(shown.fromName == "臺北")
        #expect(shown.toName == arrival)
    }

    @Test("還沒查過：顯示存著的路線與按查詢的提示，不顯示更新時間")
    func timetable_neverRefreshed() throws {
        let shown = try timetable(entry(.tr, RailwayWidgetState(route: taipeiToTaichung)))
        #expect(shown.fromName == "臺北")
        #expect(shown.toName == "臺中")
        #expect(shown.content == .hint("點右上角查詢取得班次"))
        #expect(shown.updateLabel == nil)
    }

    @Test("查詢失敗：顯示錯誤碼對應的字樣，與 Android 一致", arguments: [
        ("ERR_NO_BASE_URL", "請先開啟 App"),
        ("ERR_DATE_UNAVAILABLE", "這天的時刻表尚未提供"),
        ("ERR_HTTP_503", "查詢失敗，請稍後再試"),
        ("ERR: The Internet connection appears to be offline.", "查詢失敗，請稍後再試"),
    ])
    func timetable_error(code: String, message: String) throws {
        let shown = try timetable(entry(.hsr, RailwayWidgetState(lastError: code)))
        #expect(shown.content == .error(message))
    }

    @Test("有班次：顯示最前面兩班，就算同時存著錯誤")
    func timetable_trains() throws {
        let state = RailwayWidgetState(
            schedules: [train("08:15"), train("08:40"), train("09:05")], lastError: "ERR_HTTP_503"
        )
        #expect(try timetable(entry(.tr, state)).content == .trains([train("08:15"), train("08:40")]))
    }

    @Test("日期：台北時區的月／日與星期，與裝置時區無關")
    func timetable_dateLabel() throws {
        // 2026-12-08 16:30 UTC 是台北的 12/9（三）00:30
        let date = ISO8601DateFormatter().date(from: "2026-12-08T16:30:00Z")!
        #expect(try timetable(entry(date: date)).dateLabel == "12/9 週三")
    }

    @Test("存著更新時間：顯示「更新於 HH:mm」")
    func timetable_updateLabel() throws {
        #expect(try timetable(entry(.tr, RailwayWidgetState(lastUpdate: "08:02"))).updateLabel == "更新於 08:02")
    }

    // MARK: - 選站畫面

    private func picker(_ entry: RailwayWidgetEntry) throws -> RailwayStationPicker {
        guard case .picker(let picker) = entry.screen else { throw CancellationError() }
        return picker
    }

    private func stations(_ names: [String]) -> [PickerStation] {
        names.enumerated().map { PickerStation(name: $1, stationId: "id-\($0)", system: "TR", sortOrder: $0) }
    }

    @Test("選出發站：站名與出發站相同的標成選中，頁尾顯示到達站")
    func picker_departure() throws {
        let list = stations(["臺北", "板橋", "臺中"])
        let state = RailwayWidgetState(route: taipeiToTaichung, pickerMode: .from)

        let shown = try picker(entry(.tr, state, pickerStations: list))

        #expect(shown.title == "選擇出發站")
        #expect(shown.options == [
            RailwayStationOption(station: list[0], isSelected: true),
            RailwayStationOption(station: list[1], isSelected: false),
            RailwayStationOption(station: list[2], isSelected: false),
        ])
        #expect(shown.otherLabel == "到達")
        #expect(shown.otherName == "臺中")
    }

    @Test("選到達站：站名與到達站相同的標成選中，頁尾顯示出發站")
    func picker_arrival() throws {
        let list = stations(["臺北", "板橋", "臺中"])
        let state = RailwayWidgetState(route: taipeiToTaichung, pickerMode: .to)

        let shown = try picker(entry(.tr, state, pickerStations: list))

        #expect(shown.title == "選擇到達站")
        #expect(shown.options.map(\.isSelected) == [false, false, true])
        #expect(shown.otherLabel == "出發")
        #expect(shown.otherName == "臺北")
    }

    @Test("只列車站清單最前面的幾個：台鐵 10 個、高鐵 12 個", arguments: [(RailwaySystem.tr, 10), (RailwaySystem.hsr, 12)])
    func picker_optionLimit(system: RailwaySystem, limit: Int) throws {
        let list = stations((1...15).map { "站\($0)" })

        let shown = try picker(entry(system, RailwayWidgetState(pickerMode: .to), pickerStations: list))

        #expect(shown.options.map(\.station) == Array(list.prefix(limit)))
    }

    @Test("還沒選過車站就開選站畫面：以預設路線標選中與另一站")
    func picker_defaultRoute() throws {
        let list = stations(["臺北", "臺中", "左營"])

        let shown = try picker(entry(.hsr, RailwayWidgetState(pickerMode: .to), pickerStations: list))

        #expect(shown.options.map(\.isSelected) == [false, false, true])
        #expect(shown.otherName == "臺北")
    }
}
