import Testing
import Foundation

@Suite("轉乘小工具的顯示判斷：已存的狀態決定顯示哪個畫面")
struct TransferWidgetEntryTests {

    private let songshan = TransferSideStation(stationId: "0990", name: "松山")
    private let chiayi = TransferSideStation(stationId: "1050", name: "嘉義")

    private func entry(_ route: TransferRoute, pickerMode: TransferPickerMode? = nil) -> TransferWidgetEntry {
        TransferWidgetEntry(date: Date(), route: route, pickerMode: pickerMode, pickerStations: [])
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
