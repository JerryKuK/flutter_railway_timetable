import Testing
import Foundation

@Suite("轉乘小工具的操作：操作結束後存下的狀態")
struct TransferWidgetActionsTests {

    // 每個測試用獨立的 suite，互不影響。
    private let suite = "test.\(UUID().uuidString)"
    private var store: TransferWidgetDataSource { TransferWidgetDataSource(suiteName: suite) }
    private var actions: TransferWidgetActions { TransferWidgetActions(store: store) }

    private let songshan = TransferSideStation(stationId: "0990", name: "松山")
    private let chiayi = TransferSideStation(stationId: "1050", name: "嘉義")

    @Test("選出發站：寫入出發站並關閉選站畫面")
    func selectDeparture() {
        actions.openPicker(.departure)
        #expect(store.loadPickerMode() == .departure)

        actions.selectEndStation(songshan)

        #expect(store.loadRoute().departure == songshan)
        #expect(store.loadRoute().arrival == nil)
        #expect(store.loadPickerMode() == nil)
    }

    @Test("選到達站：寫入到達站並關閉選站畫面，出發站不變")
    func selectArrival() {
        store.saveRoute(TransferRoute(departure: songshan))
        actions.openPicker(.arrival)

        actions.selectEndStation(chiayi)

        #expect(store.loadRoute() == TransferRoute(direction: .traToThsr, departure: songshan, arrival: chiayi))
        #expect(store.loadPickerMode() == nil)
    }

    @Test("關閉選站畫面：不改任何站")
    func closePicker() {
        let route = TransferRoute(departure: songshan, arrival: chiayi)
        store.saveRoute(route)
        actions.openPicker(.departure)

        actions.closePicker()

        #expect(store.loadPickerMode() == nil)
        #expect(store.loadRoute() == route)
    }

    @Test("選站畫面關閉後才到的選站：不改任何站")
    func selectAfterClosed() {
        actions.openPicker(.departure)
        actions.closePicker()

        actions.selectEndStation(songshan)

        #expect(store.loadRoute() == TransferRoute())
    }

    @Test("反向：轉乘方向切換、出發站與到達站互換、轉乘站不變")
    func reverse() {
        let wuri = TransferStation(
            tra: TransferSideStation(stationId: "3340", name: "新烏日"),
            thsr: TransferSideStation(stationId: "1040", name: "台中")
        )
        store.saveRoute(TransferRoute(direction: .traToThsr, departure: songshan, transfer: wuri, arrival: chiayi))

        actions.reverse()

        #expect(store.loadRoute() == TransferRoute(
            direction: .thsrToTra, departure: chiayi, transfer: wuri, arrival: songshan
        ))
    }

    @Test("未設定時也能反向，再按一次回到台鐵轉乘高鐵")
    func reverseWhenUnset() {
        #expect(store.loadRoute() == TransferRoute(direction: .traToThsr, departure: nil, transfer: nil, arrival: nil))

        actions.reverse()
        #expect(store.loadRoute() == TransferRoute(direction: .thsrToTra, departure: nil, transfer: nil, arrival: nil))

        actions.reverse()
        #expect(store.loadRoute().direction == .traToThsr)
    }

    @Test("所有操作只寫 transfer_widget_ 開頭的 key，台鐵與高鐵的 key 不變")
    func onlyWritesTransferKeys() {
        let defaults = UserDefaults(suiteName: suite)!
        let tr = AppGroupDataSource(system: .tr, suiteName: suite)
        let hsr = AppGroupDataSource(system: .hsr, suiteName: suite)
        tr.saveRoute(RailwayWidgetEntry.trPlaceholderRoute)
        tr.savePickerMode("from")
        hsr.saveRoute(RailwayWidgetEntry.hsrPlaceholderRoute)
        hsr.savePickerMode("to")
        let keysBefore = Set(defaults.persistentDomain(forName: suite)!.keys)

        actions.openPicker(.departure)
        actions.selectEndStation(songshan)
        actions.openPicker(.arrival)
        actions.closePicker()
        actions.reverse()
        actions.openPicker(.arrival)

        let added = Set(defaults.persistentDomain(forName: suite)!.keys).subtracting(keysBefore)
        #expect(!added.isEmpty)
        #expect(added.allSatisfy { $0.hasPrefix("transfer_widget_") })
        #expect(tr.loadRoute() == RailwayWidgetEntry.trPlaceholderRoute)
        #expect(tr.loadPickerMode() == "from")
        #expect(hsr.loadRoute() == RailwayWidgetEntry.hsrPlaceholderRoute)
        #expect(hsr.loadPickerMode() == "to")
    }
}
