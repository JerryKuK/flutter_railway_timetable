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
        transferStations: [TransferStation] = [], transferStationsError: TransferStationsError? = nil
    ) -> TransferWidgetEntry {
        TransferWidgetEntry(
            date: Date(), route: route, pickerMode: pickerMode, pickerStations: pickerStations,
            transferStations: transferStations, transferStationsError: transferStationsError
        )
    }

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
        let route = TransferRoute(transfer: selected)

        #expect(entry(route, pickerMode: .transfer, transferStations: [taipei, hsinchu]).screen == .transferPicker(.options([
            TransferStationOption(station: taipei, label: "臺北 : 台北", isSelected: false),
            TransferStationOption(station: hsinchu, label: "六家 : 新竹", isSelected: true),
        ])))
        #expect(entry(route.reversed, pickerMode: .transfer, transferStations: [hsinchu]).screen == .transferPicker(.options([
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

        guard case .transferPicker(.options(let options)) =
            entry(TransferRoute(), pickerMode: .transfer, transferStations: pairs).screen
        else { throw CancellationError() }

        #expect(options.map(\.station) == Array(pairs.prefix(8)))
    }

    @Test("沒有轉乘站可以選時顯示原因，載入失敗才能重試；沒有後端網址時就算存過清單也顯示請先開啟 App")
    func transferPicker_messages() {
        let route = TransferRoute()
        #expect(entry(route, pickerMode: .transfer).screen
            == .transferPicker(.message("載入中…", canRetry: false)))
        #expect(entry(route, pickerMode: .transfer, transferStationsError: .loadFailed).screen
            == .transferPicker(.message("轉乘站載入失敗", canRetry: true)))
        #expect(entry(route, pickerMode: .transfer, transferStations: [taipei], transferStationsError: .noBaseUrl).screen
            == .transferPicker(.message("請先開啟 App", canRetry: false)))
    }

    @Test("選出發站與到達站的清單拿掉轉乘站在那一側的車站")
    func selectableStations_excludeTransferSide() {
        let route = TransferRoute(transfer: hsinchu)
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
