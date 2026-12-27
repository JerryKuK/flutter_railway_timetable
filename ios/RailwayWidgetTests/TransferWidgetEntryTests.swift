import Testing
import Foundation

@Suite("轉乘小工具的顯示判斷：已存的狀態決定顯示哪個畫面")
struct TransferWidgetEntryTests {

    private let songshan = TransferSideStation(stationId: "0990", name: "松山")
    private let chiayi = TransferSideStation(stationId: "1050", name: "嘉義")

    private let taipei = TransferStation(
        tra: TransferSideStation(stationId: "1000", name: "臺北"),
        thsr: TransferSideStation(stationId: "1000", name: "台北")
    )
    private let hsinchu = TransferStation(
        tra: TransferSideStation(stationId: "1194", name: "六家"),
        thsr: TransferSideStation(stationId: "1030", name: "新竹")
    )

    private func entry(
        _ route: TransferRoute, pickerMode: TransferPickerMode? = nil, pickerStations: [PickerStation] = [],
        transferStations: [TransferStation] = [], transferStationsError: TransferStationsError? = nil,
        searchResult: TransferSearchResult? = nil, searchError: String? = nil, lastUpdate: String? = nil,
        isInRouteSetup: Bool = false
    ) -> TransferWidgetEntry {
        TransferWidgetEntry(
            date: Date(), route: route, pickerMode: pickerMode, pickerStations: pickerStations,
            transferStations: transferStations, transferStationsError: transferStationsError,
            searchResult: searchResult, searchError: searchError, lastUpdate: lastUpdate,
            isInRouteSetup: isInRouteSetup
        )
    }

    // MARK: - 班次畫面

    private var completeRoute: TransferRoute { TransferRoute(departure: songshan, transferStation: hsinchu, arrival: chiayi) }

    private func journey(trainType: String = "區間", totalMinutes: Int = 130) -> TransferSearchResult {
        .journey(TransferJourney(
            firstLeg: TrainSchedule(departureTime: "08:15", arrivalTime: "08:52", trainType: trainType, trainNumber: "#171", fare: 0),
            secondLeg: TrainSchedule(departureTime: "09:04", arrivalTime: "10:24", trainType: "", trainNumber: "#0813", fare: 0),
            transferMinutes: 12,
            totalMinutes: totalMinutes,
            serviceDate: "2026-04-27"
        ))
    }

    private func timetable(_ entry: TransferWidgetEntry) throws -> TransferTimetable {
        guard case .timetable(let timetable) = entry.screen else { throw CancellationError() }
        return timetable
    }

    @Test("路線完整 → 班次畫面，顯示存著的行程")
    func completeRoute_timetable() throws {
        #expect(entry(completeRoute, searchResult: journey(), lastUpdate: "08:02").screen == .timetable(TransferTimetable(
            dateLabel: "4/27 週一",
            firstLeg: TransferLegRow(
                system: .tr, from: "松山", to: "六家",
                content: .train(departure: "08:15", type: "區間", number: "#171", arrival: "08:52")
            ),
            transferLabel: "六家 : 新竹",
            waitLabel: "轉乘 12 分",
            secondLeg: TransferLegRow(
                system: .hsr, from: "新竹", to: "嘉義",
                content: .train(departure: "09:04", type: "", number: "#0813", arrival: "10:24")
            ),
            updateLabel: "更新於 08:02",
            totalLabel: "2h 10m"
        )))
    }

    @Test("選站畫面開著時優先於班次畫面")
    func pickerOpen_beforeTimetable() {
        #expect(entry(completeRoute, pickerMode: .departure, searchResult: journey()).screen == .picker(.departure))
    }

    @Test("高鐵轉乘台鐵：第一段是高鐵，兩側的站名跟著換")
    func reversedRoute_timetable() throws {
        let timetable = try timetable(entry(completeRoute.reversed))
        #expect(timetable.firstLeg == TransferLegRow(system: .hsr, from: "嘉義", to: "新竹", content: .message("載入中…")))
        #expect(timetable.transferLabel == "新竹 : 六家")
        #expect(timetable.secondLeg == TransferLegRow(system: .tr, from: "六家", to: "松山", content: .message("載入中…")))
    }

    @Test("還沒有結果：兩段都顯示載入中，沒有日期與全程；從沒成功過時顯示點此更新")
    func loading() throws {
        let first = try timetable(entry(completeRoute))
        #expect(first.firstLeg.content == .message("載入中…"))
        #expect(first.secondLeg.content == .message("載入中…"))
        #expect(first.dateLabel == nil)
        #expect(first.waitLabel == nil)
        #expect(first.totalLabel == nil)
        #expect(first.updateLabel == "點此更新")

        #expect(try timetable(entry(completeRoute, lastUpdate: "08:02")).updateLabel == "更新於 08:02")
    }

    @Test("查不到與失敗的文案放在第一段那一列，第二段只留站名", arguments: [
        (.notFound(.noConnection), nil, "3 小時內沒有接得上的班次"),
        (.notFound(.noTrains), nil, "暫無班次資料"),
        (nil, "ERR_DATE_UNAVAILABLE", "這天的時刻表尚未提供"),
        (nil, "ERR_HTTP_500", "查詢失敗，請稍後再試"),
        (nil, "ERR_NO_BASE_URL", "請先開啟 App"),
    ] as [(TransferSearchResult?, String?, String)])
    func messages(result: TransferSearchResult?, error: String?, message: String) throws {
        let timetable = try timetable(entry(completeRoute, searchResult: result, searchError: error, lastUpdate: "08:02"))
        #expect(timetable.firstLeg == TransferLegRow(system: .tr, from: "松山", to: "六家", content: .message(message)))
        #expect(timetable.secondLeg == TransferLegRow(system: .hsr, from: "新竹", to: "嘉義", content: .empty))
        #expect(timetable.dateLabel == nil)
        #expect(timetable.waitLabel == nil)
        #expect(timetable.totalLabel == nil)
        #expect(timetable.updateLabel == "更新於 08:02")
    }

    @Test("更新失敗時存著舊行程：只顯示錯誤文案")
    func errorBeforeJourney() throws {
        let timetable = try timetable(entry(completeRoute, searchResult: journey(), searchError: "ERR_HTTP_500"))
        #expect(timetable.firstLeg.content == .message("查詢失敗，請稍後再試"))
        #expect(timetable.secondLeg.content == .empty)
        #expect(timetable.dateLabel == nil)
        #expect(timetable.totalLabel == nil)
    }

    @Test("台鐵車種名稱去掉最後一組括號", arguments: [
        ("自強(3000)(EMU3000 型電車)", "自強(3000)"), ("普悠瑪(普悠瑪)", "普悠瑪"),
        ("自強(推拉式自強號且無自行車車廂)", "自強"), ("區間", "區間"),
    ])
    func trainType(name: String, expected: String) throws {
        let row = try timetable(entry(completeRoute, searchResult: journey(trainType: name))).firstLeg
        #expect(row.content == .train(departure: "08:15", type: expected, number: "#171", arrival: "08:52"))
    }

    @Test("全程不到一小時照樣寫出 0h")
    func totalUnderOneHour() throws {
        #expect(try timetable(entry(completeRoute, searchResult: journey(totalMinutes: 45))).totalLabel == "0h 45m")
    }

    // MARK: - 四種畫面的判斷順序

    @Test("依序判斷：選站畫面、未設定、路線設定、班次")
    func screenOrder() throws {
        let incomplete = TransferRoute(departure: songshan, transferStation: hsinchu)

        #expect(entry(incomplete, pickerMode: .departure, isInRouteSetup: true).screen == .picker(.departure))
        #expect(entry(completeRoute, pickerMode: .arrival, isInRouteSetup: true).screen == .picker(.arrival))
        #expect(entry(incomplete, isInRouteSetup: true).screen == .unset)
        #expect(entry(completeRoute, isInRouteSetup: true).screen == .routeSetup)
        #expect(entry(completeRoute, searchResult: journey(), isInRouteSetup: true).screen == .routeSetup)
        #expect(try timetable(entry(completeRoute)).firstLeg.content == .message("載入中…"))
    }

    // MARK: - 未設定與選站

    @Test("路線不完整 → 未設定畫面")
    func incompleteRoute_unset() {
        #expect(entry(TransferRoute()).screen == .unset)
        #expect(entry(TransferRoute(departure: songshan, arrival: chiayi)).screen == .unset)
    }

    @Test("選站畫面開著 → 選站畫面，優先於未設定")
    func pickerOpen_picker() {
        #expect(entry(TransferRoute(), pickerMode: .departure).screen == .picker(.departure))
        #expect(entry(TransferRoute(departure: songshan), pickerMode: .arrival).screen == .picker(.arrival))
    }

    @Test("選轉乘站：膠囊照存下的順序，第一段的站名在前，用兩側的代碼標出目前選的那一對")
    func transferPicker_options() {
        // 存下的站名與清單的寫法不同，代碼相同就是同一對。
        let selected = TransferStation(
            tra: TransferSideStation(stationId: "1194", name: "舊站名"),
            thsr: TransferSideStation(stationId: "1030", name: "舊站名")
        )
        let route = TransferRoute(transferStation: selected)

        #expect(entry(route, pickerMode: .transferStation, transferStations: [taipei, hsinchu]).screen == .transferStationPicker(.options([
            TransferStationOption(station: taipei, label: "臺北 : 台北", isSelected: false),
            TransferStationOption(station: hsinchu, label: "六家 : 新竹", isSelected: true),
        ])))
        #expect(entry(route.reversed, pickerMode: .transferStation, transferStations: [hsinchu]).screen == .transferStationPicker(.options([
            TransferStationOption(station: hsinchu, label: "新竹 : 六家", isSelected: true),
        ])))
    }

    @Test("轉乘站最多列 8 對")
    func transferPicker_atMostEight() throws {
        let pairs = (1...9).map {
            TransferStation(
                tra: TransferSideStation(stationId: "t\($0)", name: "台\($0)"),
                thsr: TransferSideStation(stationId: "h\($0)", name: "高\($0)")
            )
        }

        guard case .transferStationPicker(.options(let options)) =
            entry(TransferRoute(), pickerMode: .transferStation, transferStations: pairs).screen
        else { throw CancellationError() }

        #expect(options.map(\.station) == Array(pairs.prefix(8)))
    }

    @Test("沒有轉乘站可以選時顯示原因，載入失敗才能重試；沒有後端網址時就算存過清單也顯示請先開啟 App")
    func transferPicker_messages() {
        let route = TransferRoute()
        #expect(entry(route, pickerMode: .transferStation).screen
            == .transferStationPicker(.message("載入中…", canRetry: false)))
        #expect(entry(route, pickerMode: .transferStation, transferStationsError: .loadFailed).screen
            == .transferStationPicker(.message("轉乘站載入失敗", canRetry: true)))
        #expect(entry(route, pickerMode: .transferStation, transferStations: [taipei], transferStationsError: .noBaseUrl).screen
            == .transferStationPicker(.message("請先開啟 App", canRetry: false)))
    }

    @Test("選出發站與到達站的清單拿掉轉乘站在那一側的車站")
    func selectableStations_excludeTransferSide() {
        let route = TransferRoute(transferStation: hsinchu)
        // 台鐵浮洲與高鐵新竹代碼都是 1030，只有同一側的才拿掉。
        let tra = [
            PickerStation(name: "臺北", stationId: "1000", system: "TR", sortOrder: 0),
            PickerStation(name: "浮洲", stationId: "1030", system: "TR", sortOrder: 1),
            PickerStation(name: "六家", stationId: "1194", system: "TR", sortOrder: 2),
        ]
        let thsr = [
            PickerStation(name: "台北", stationId: "1000", system: "HSR", sortOrder: 0),
            PickerStation(name: "新竹", stationId: "1030", system: "HSR", sortOrder: 1),
        ]

        #expect(entry(route, pickerMode: .departure, pickerStations: tra).selectableStations.map(\.name) == ["臺北", "浮洲"])
        #expect(entry(route, pickerMode: .arrival, pickerStations: thsr).selectableStations.map(\.name) == ["台北"])
        #expect(entry(TransferRoute(), pickerMode: .departure, pickerStations: tra).selectableStations == tra)
    }

    @Test("出發站從第一段的鐵路系統選、到達站從第二段的鐵路系統選")
    func pickerSystem_followsDirection() {
        let traFirst = TransferRoute(direction: .traToThsr)
        #expect(traFirst.system(for: .departure) == .tr)
        #expect(traFirst.system(for: .arrival) == .hsr)

        let thsrFirst = TransferRoute(direction: .thsrToTra)
        #expect(thsrFirst.system(for: .departure) == .hsr)
        #expect(thsrFirst.system(for: .arrival) == .tr)
    }
}
