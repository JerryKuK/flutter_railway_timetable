import Testing
import Foundation

@Suite("轉乘小工具的操作：操作結束後存下的狀態")
struct TransferWidgetActionsTests {

    // 每個測試用獨立的 suite，互不影響。
    private let suite = "test.\(UUID().uuidString)"
    private var store: TransferWidgetDataSource { TransferWidgetDataSource(suiteName: suite) }
    private var baseUrlStore: ApiBaseUrlStore { ApiBaseUrlStore(suiteName: suite) }
    private var actions: TransferWidgetActions { actions { _ in throw URLError(.notConnectedToInternet) } }

    private func actions(transport: @escaping BackendAPIClient.Transport) -> TransferWidgetActions {
        TransferWidgetActions(store: store, baseUrlStore: baseUrlStore, transport: transport)
    }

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

    // MARK: - 開轉乘站選單

    private let taipei = TransferStation(
        tra: TransferSideStation(stationId: "1000", name: "臺北"),
        thsr: TransferSideStation(stationId: "1000", name: "台北")
    )
    private let hsinchu = TransferStation(
        tra: TransferSideStation(stationId: "1194", name: "六家"),
        thsr: TransferSideStation(stationId: "1030", name: "新竹")
    )

    private static let taipeiJSON = #"{"tra":{"station_id":"1000","name_zh":"臺北"},"thsr":{"station_id":"1000","name_zh":"台北"}}"#
    private static let hsinchuJSON = #"{"tra":{"station_id":"1194","name_zh":"六家"},"thsr":{"station_id":"1030","name_zh":"新竹"}}"#

    private func stationsResponse(_ pairs: String...) -> FakeTransport {
        FakeTransport(body: #"{"transfer_stations":[\#(pairs.joined(separator: ","))]}"#)
    }

    @Test("取到轉乘站清單就存下，取代上次存的")
    func loadTransferStations_savesFetched() async {
        baseUrlStore.save("https://localhost:8443")
        await actions(transport: stationsResponse(Self.taipeiJSON).send).loadTransferStations()
        #expect(store.loadTransferStations() == [taipei])

        await actions(transport: stationsResponse(Self.hsinchuJSON, Self.taipeiJSON).send).loadTransferStations()

        #expect(store.loadTransferStations() == [hsinchu, taipei])
        #expect(store.loadTransferStationsError() == nil)
    }

    @Test("取清單失敗時保留上次存的，不算載入失敗")
    func loadTransferStations_failureKeepsStored() async {
        baseUrlStore.save("https://localhost:8443")
        await actions(transport: stationsResponse(Self.taipeiJSON).send).loadTransferStations()

        await actions(transport: FakeTransport(status: 500).send).loadTransferStations()

        #expect(store.loadTransferStations() == [taipei])
        #expect(store.loadTransferStationsError() == nil)
    }

    @Test("沒存過清單又失敗時記下載入失敗，重試成功後清掉")
    func loadTransferStations_failureThenRetry() async {
        baseUrlStore.save("https://localhost:8443")
        await actions(transport: FakeTransport(status: 500).send).loadTransferStations()
        #expect(store.loadTransferStations().isEmpty)
        #expect(store.loadTransferStationsError() == .loadFailed)

        await actions(transport: stationsResponse(Self.taipeiJSON).send).loadTransferStations()
        #expect(store.loadTransferStations() == [taipei])
        #expect(store.loadTransferStationsError() == nil)
    }

    @Test("後端回空的清單當成失敗：沒存過是載入失敗，存過就沿用上次的")
    func loadTransferStations_emptyIsFailure() async {
        baseUrlStore.save("https://localhost:8443")

        await actions(transport: stationsResponse().send).loadTransferStations()
        #expect(store.loadTransferStationsError() == .loadFailed)

        await actions(transport: stationsResponse(Self.taipeiJSON).send).loadTransferStations()
        await actions(transport: stationsResponse().send).loadTransferStations()
        #expect(store.loadTransferStations() == [taipei])
        #expect(store.loadTransferStationsError() == nil)
    }

    @Test("開轉乘站選單或重試：先清掉上次的失敗記號，存過的清單還在")
    func openTransferPicker_clearsError() {
        store.saveTransferStations([taipei])
        store.saveTransferStationsError(.noBaseUrl)

        actions.openPicker(.transfer)

        #expect(store.loadPickerMode() == .transfer)
        #expect(store.loadTransferStations() == [taipei])
        #expect(store.loadTransferStationsError() == nil)
    }

    @Test("沒有後端網址：記下原因且不發請求；之後取到就清掉")
    func loadTransferStations_noBaseUrl() async {
        let fake = stationsResponse(Self.taipeiJSON)

        await actions(transport: fake.send).loadTransferStations()
        #expect(store.loadTransferStationsError() == .noBaseUrl)
        #expect(fake.requests.isEmpty)

        baseUrlStore.save("https://localhost:8443")
        await actions(transport: fake.send).loadTransferStations()
        #expect(store.loadTransferStationsError() == nil)
    }

    @Test("等清單的期間旅客做的操作不會被蓋掉")
    func loadTransferStations_keepsConcurrentOperations() async {
        baseUrlStore.save("https://localhost:8443")
        actions.openPicker(.transfer)
        let fake = stationsResponse(Self.taipeiJSON)

        await actions(transport: { request in
            self.actions.closePicker()
            self.actions.reverse()
            return try await fake.send(request)
        }).loadTransferStations()

        #expect(store.loadPickerMode() == nil)
        #expect(store.loadRoute() == TransferRoute(direction: .thsrToTra))
        #expect(store.loadTransferStations() == [taipei])
    }

    // MARK: - 選轉乘站

    /// 在選轉乘站的畫面選一對，回傳存下的路線。
    private func select(_ station: TransferStation, on route: TransferRoute) -> TransferRoute {
        store.saveRoute(route)
        actions.openPicker(.transfer)
        actions.selectTransferStation(station)
        return store.loadRoute()
    }

    @Test("選轉乘站：寫入兩側的代碼與站名並關閉選站畫面，出發站與到達站不變")
    func selectTransfer() {
        let result = select(hsinchu, on: TransferRoute(departure: songshan, transfer: taipei, arrival: chiayi))

        #expect(result == TransferRoute(departure: songshan, transfer: hsinchu, arrival: chiayi))
        #expect(store.loadPickerMode() == nil)
    }

    @Test("新的轉乘站在第一段那一側等於出發站：清空出發站")
    func selectTransfer_conflictsWithDeparture() {
        let traTaipei = TransferSideStation(stationId: "1000", name: "臺北")

        let result = select(taipei, on: TransferRoute(departure: traTaipei, arrival: chiayi))

        #expect(result == TransferRoute(departure: nil, transfer: taipei, arrival: chiayi))
    }

    @Test("新的轉乘站在第二段那一側等於到達站：清空到達站")
    func selectTransfer_conflictsWithArrival() {
        let thsrHsinchu = TransferSideStation(stationId: "1030", name: "新竹")

        let result = select(hsinchu, on: TransferRoute(departure: songshan, arrival: thsrHsinchu))

        #expect(result == TransferRoute(departure: songshan, transfer: hsinchu, arrival: nil))
    }

    @Test("高鐵轉乘台鐵：出發站跟高鐵那一側比、到達站跟台鐵那一側比")
    func selectTransfer_reversedDirection() {
        let route = TransferRoute(
            direction: .thsrToTra,
            departure: TransferSideStation(stationId: "1030", name: "新竹"),
            arrival: TransferSideStation(stationId: "1194", name: "六家")
        )

        #expect(select(hsinchu, on: route) == TransferRoute(direction: .thsrToTra, transfer: hsinchu))
    }

    @Test("台鐵與高鐵代碼相同但不同側：不清空")
    func selectTransfer_sameIdOnOtherSide() {
        // 台鐵臺北與高鐵台北都是 1000；這一對只有高鐵那一側是 1000，與台鐵的出發站無關。
        // 高鐵桃園與台鐵板橋都是 1020。
        let pair = TransferStation(
            tra: TransferSideStation(stationId: "1020", name: "板橋"),
            thsr: TransferSideStation(stationId: "1000", name: "台北")
        )
        let traTaipei = TransferSideStation(stationId: "1000", name: "臺北")
        let thsrTaoyuan = TransferSideStation(stationId: "1020", name: "桃園")

        let result = select(pair, on: TransferRoute(departure: traTaipei, arrival: thsrTaoyuan))

        #expect(result == TransferRoute(departure: traTaipei, transfer: pair, arrival: thsrTaoyuan))
    }

    @Test("選轉乘站的畫面關閉後才到的選擇：不改任何站")
    func selectTransfer_afterClosed() {
        actions.openPicker(.transfer)
        actions.closePicker()

        actions.selectTransferStation(taipei)

        #expect(store.loadRoute() == TransferRoute())
    }

    @Test("所有操作只寫 transfer_widget_ 開頭的 key，台鐵與高鐵的 key 不變")
    func onlyWritesTransferKeys() async {
        let defaults = UserDefaults(suiteName: suite)!
        let tr = AppGroupDataSource(system: .tr, suiteName: suite)
        let hsr = AppGroupDataSource(system: .hsr, suiteName: suite)
        tr.saveRoute(RailwayWidgetEntry.trPlaceholderRoute)
        tr.savePickerMode("from")
        hsr.saveRoute(RailwayWidgetEntry.hsrPlaceholderRoute)
        hsr.savePickerMode("to")
        baseUrlStore.save("https://localhost:8443")
        let keysBefore = Set(defaults.persistentDomain(forName: suite)!.keys)

        actions.openPicker(.departure)
        actions.selectEndStation(songshan)
        actions.openPicker(.arrival)
        actions.closePicker()
        actions.openPicker(.transfer)
        await actions.loadTransferStations()
        await actions(transport: stationsResponse(Self.taipeiJSON).send).loadTransferStations()
        actions.selectTransferStation(taipei)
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
