import Testing
import Foundation

@Suite("轉乘小工具的操作：操作結束後存下的狀態")
struct TransferWidgetActionsTests {

    // 每個測試用獨立的 suite，互不影響。
    private let suite = "test.\(UUID().uuidString)"
    private var store: TransferWidgetDataSource { TransferWidgetDataSource(suiteName: suite) }
    private var baseUrlStore: ApiBaseUrlStore { ApiBaseUrlStore(suiteName: suite) }
    private var actions: TransferWidgetActions { actions { _ in throw URLError(.notConnectedToInternet) } }

    // 2026-12-09 08:02 台北時間
    private let now = ISO8601DateFormatter().date(from: "2026-12-09T08:02:00+08:00")!

    private func actions(transport: @escaping BackendAPIClient.Transport) -> TransferWidgetActions {
        TransferWidgetActions(store: store, baseUrlStore: baseUrlStore, transport: transport, now: { now })
    }

    private let songshan = TransferSideStation(stationId: "0990", name: "松山")
    private let chiayi = TransferSideStation(stationId: "1050", name: "嘉義")

    @Test("選出發站：寫入出發站並關閉選站畫面")
    func selectDeparture() async {
        actions.openPicker(.departure)
        #expect(store.loadPickerMode() == .departure)

        await actions.selectEndStation(songshan)

        #expect(store.loadRoute().departure == songshan)
        #expect(store.loadRoute().arrival == nil)
        #expect(store.loadPickerMode() == nil)
    }

    @Test("選到達站：寫入到達站並關閉選站畫面，出發站不變")
    func selectArrival() async {
        store.saveRoute(TransferRoute(departure: songshan))
        actions.openPicker(.arrival)

        await actions.selectEndStation(chiayi)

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
    func selectAfterClosed() async {
        actions.openPicker(.departure)
        actions.closePicker()

        await actions.selectEndStation(songshan)

        #expect(store.loadRoute() == TransferRoute())
    }

    @Test("反向：轉乘方向切換、出發站與到達站互換、轉乘站不變")
    func reverse() async {
        let wuri = TransferStation(
            tra: TransferSideStation(stationId: "3340", name: "新烏日"),
            thsr: TransferSideStation(stationId: "1040", name: "台中")
        )
        store.saveRoute(TransferRoute(direction: .traToThsr, departure: songshan, transferStation: wuri, arrival: chiayi))

        await actions.reverse()

        #expect(store.loadRoute() == TransferRoute(
            direction: .thsrToTra, departure: chiayi, transferStation: wuri, arrival: songshan
        ))
    }

    @Test("未設定時也能反向，再按一次回到台鐵轉乘高鐵")
    func reverseWhenUnset() async {
        #expect(store.loadRoute() == TransferRoute(direction: .traToThsr, departure: nil, transferStation: nil, arrival: nil))

        await actions.reverse()
        #expect(store.loadRoute() == TransferRoute(direction: .thsrToTra, departure: nil, transferStation: nil, arrival: nil))

        await actions.reverse()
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

        actions.openPicker(.transferStation)

        #expect(store.loadPickerMode() == .transferStation)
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
        actions.openPicker(.transferStation)
        let fake = stationsResponse(Self.taipeiJSON)

        await actions(transport: { request in
            self.actions.closePicker()
            await self.actions.reverse()
            return try await fake.send(request)
        }).loadTransferStations()

        #expect(store.loadPickerMode() == nil)
        #expect(store.loadRoute() == TransferRoute(direction: .thsrToTra))
        #expect(store.loadTransferStations() == [taipei])
    }

    @Test("連續取兩次清單，第一次晚回來：丟掉它的清單")
    func loadTransferStations_onlyLatestRequestWrites() async {
        baseUrlStore.save("https://localhost:8443")
        let first = stationsResponse(Self.taipeiJSON)
        let second = stationsResponse(Self.hsinchuJSON, Self.taipeiJSON)

        await actions(transport: { request in
            await self.actions(transport: second.send).loadTransferStations()
            return try await first.send(request)
        }).loadTransferStations()

        #expect(store.loadTransferStations() == [hsinchu, taipei])
    }

    // MARK: - 選轉乘站

    /// 在選轉乘站的畫面選一對，回傳存下的路線。
    private func select(_ station: TransferStation, on route: TransferRoute) async -> TransferRoute {
        store.saveRoute(route)
        actions.openPicker(.transferStation)
        await actions.selectTransferStation(station)
        return store.loadRoute()
    }

    @Test("選轉乘站：寫入兩側的代碼與站名並關閉選站畫面，出發站與到達站不變")
    func selectTransfer() async {
        let result = await select(hsinchu, on: TransferRoute(departure: songshan, transferStation: taipei, arrival: chiayi))

        #expect(result == TransferRoute(departure: songshan, transferStation: hsinchu, arrival: chiayi))
        #expect(store.loadPickerMode() == nil)
    }

    @Test("新的轉乘站在第一段那一側等於出發站：清空出發站")
    func selectTransfer_conflictsWithDeparture() async {
        let traTaipei = TransferSideStation(stationId: "1000", name: "臺北")

        let result = await select(taipei, on: TransferRoute(departure: traTaipei, arrival: chiayi))

        #expect(result == TransferRoute(departure: nil, transferStation: taipei, arrival: chiayi))
    }

    @Test("新的轉乘站在第二段那一側等於到達站：清空到達站")
    func selectTransfer_conflictsWithArrival() async {
        let thsrHsinchu = TransferSideStation(stationId: "1030", name: "新竹")

        let result = await select(hsinchu, on: TransferRoute(departure: songshan, arrival: thsrHsinchu))

        #expect(result == TransferRoute(departure: songshan, transferStation: hsinchu, arrival: nil))
    }

    @Test("高鐵轉乘台鐵：出發站跟高鐵那一側比、到達站跟台鐵那一側比")
    func selectTransfer_reversedDirection() async {
        let route = TransferRoute(
            direction: .thsrToTra,
            departure: TransferSideStation(stationId: "1030", name: "新竹"),
            arrival: TransferSideStation(stationId: "1194", name: "六家")
        )

        #expect(await select(hsinchu, on: route) == TransferRoute(direction: .thsrToTra, transferStation: hsinchu))
    }

    @Test("台鐵與高鐵代碼相同但不同側：不清空")
    func selectTransfer_sameIdOnOtherSide() async {
        // 台鐵臺北與高鐵台北都是 1000；這一對只有高鐵那一側是 1000，與台鐵的出發站無關。
        // 高鐵桃園與台鐵板橋都是 1020。
        let pair = TransferStation(
            tra: TransferSideStation(stationId: "1020", name: "板橋"),
            thsr: TransferSideStation(stationId: "1000", name: "台北")
        )
        let traTaipei = TransferSideStation(stationId: "1000", name: "臺北")
        let thsrTaoyuan = TransferSideStation(stationId: "1020", name: "桃園")

        let result = await select(pair, on: TransferRoute(departure: traTaipei, arrival: thsrTaoyuan))

        #expect(result == TransferRoute(departure: traTaipei, transferStation: pair, arrival: thsrTaoyuan))
    }

    @Test("選轉乘站的畫面關閉後才到的選擇：不改任何站")
    func selectTransfer_afterClosed() async {
        actions.openPicker(.transferStation)
        actions.closePicker()

        await actions.selectTransferStation(taipei)

        #expect(store.loadRoute() == TransferRoute())
    }

    // MARK: - 取班次

    private static let trainsJSON = """
    {"trains":[{
      "train_no":"171","train_type_name_zh":"自強(3000)(EMU3000 型電車)",
      "departure_time":"2026-12-09T08:15:00+08:00","arrival_time":"2026-12-09T08:52:00+08:00",
      "second_legs":[{
        "train_no":"0813","departure_time":"2026-12-09T09:04:00+08:00","arrival_time":"2026-12-09T10:40:00+08:00",
        "transfer_minutes":12,"total_minutes":145
      }]
    }]}
    """
    private let found = TransferSearchResult.journey(TransferJourney(
        firstLeg: TrainSchedule(
            departureTime: "08:15", arrivalTime: "08:52", trainType: "自強(3000)(EMU3000 型電車)", trainNumber: "#171"
        ),
        secondLeg: TrainSchedule(departureTime: "09:04", arrivalTime: "10:40", trainType: "", trainNumber: "#0813"),
        transferMinutes: 12,
        totalMinutes: 145,
        serviceDate: "2026-12-09"
    ))
    private let old = TransferSearchResult.journey(TransferJourney(
        firstLeg: TrainSchedule(departureTime: "06:00", arrivalTime: "06:30", trainType: "區間", trainNumber: "#1"),
        secondLeg: TrainSchedule(departureTime: "06:40", arrivalTime: "08:00", trainType: "", trainNumber: "#2"),
        transferMinutes: 10,
        totalMinutes: 120,
        serviceDate: "2026-12-09"
    ))
    private var completeRoute: TransferRoute { TransferRoute(departure: songshan, transferStation: hsinchu, arrival: chiayi) }

    @Test("三站選齊：先存路線、清掉舊的結果，再取班次寫入行程與更新時間")
    func completingRoute_fetchesJourney() async {
        baseUrlStore.save("https://localhost:8443")
        store.saveRoute(TransferRoute(departure: songshan, transferStation: hsinchu))
        store.saveSearchResult(old, lastUpdate: "07:00")
        store.saveSearchError(WidgetErrorCode.dateUnavailable)
        let fake = FakeTransport(body: Self.trainsJSON)
        actions.openPicker(.arrival)

        await actions(transport: { request in
            #expect(store.loadRoute() == completeRoute)
            #expect(store.loadPickerMode() == nil)
            #expect(store.loadSearchResult() == nil)
            #expect(store.loadSearchError() == nil)
            #expect(store.loadLastUpdate() == "07:00")
            return try await fake.send(request)
        }).selectEndStation(chiayi)

        #expect(fake.requests.map { $0.url?.path } == ["/api/v1/transfers/tra-to-thsr/timetable"])
        #expect(fake.lastQuery == ["from": "0990", "via": "1194", "to": "1050", "date": "2026-12-09", "after": "08:02"])
        #expect(store.loadSearchResult() == found)
        #expect(store.loadLastUpdate() == "08:02")
    }

    @Test("選了轉乘站後三站都有：取班次；清空了出發站就不取")
    func selectingTransfer_fetchesWhenComplete() async {
        baseUrlStore.save("https://localhost:8443")
        let fake = FakeTransport(body: Self.trainsJSON)

        store.saveRoute(TransferRoute(departure: TransferSideStation(stationId: "1000", name: "臺北"), arrival: chiayi))
        actions.openPicker(.transferStation)
        await actions(transport: fake.send).selectTransferStation(taipei)
        #expect(fake.requests.isEmpty)

        store.saveRoute(TransferRoute(departure: songshan, arrival: chiayi))
        actions.openPicker(.transferStation)
        await actions(transport: fake.send).selectTransferStation(taipei)
        #expect(fake.requests.count == 1)
        #expect(store.loadSearchResult() == found)
    }

    @Test("還沒選齊：選站、反向、更新都不發請求")
    func incompleteRoute_noRequest() async {
        baseUrlStore.save("https://localhost:8443")
        let fake = FakeTransport(body: Self.trainsJSON)
        let actions = actions(transport: fake.send)

        actions.openPicker(.departure)
        await actions.selectEndStation(songshan)
        await actions.reverse()
        await actions.refresh()

        #expect(fake.requests.isEmpty)
        #expect(store.loadSearchResult() == nil)
        #expect(store.loadSearchError() == nil)
    }

    @Test("反向後取另一個端點的班次，via 是第一段那一側的代碼")
    func reverse_fetchesOtherDirection() async {
        baseUrlStore.save("https://localhost:8443")
        store.saveRoute(completeRoute)
        store.saveSearchResult(old, lastUpdate: "07:00")
        let fake = FakeTransport(body: #"{"trains":[{"train_no":"1","departure_time":"2026-12-09T08:15:00+08:00","arrival_time":"2026-12-09T08:52:00+08:00","second_legs":[]}]}"#)

        await actions(transport: fake.send).reverse()

        #expect(fake.requests.map { $0.url?.path } == ["/api/v1/transfers/thsr-to-tra/timetable"])
        #expect(fake.lastQuery["from"] == "1050")
        #expect(fake.lastQuery["via"] == "1030")
        #expect(fake.lastQuery["to"] == "0990")
        #expect(store.loadSearchResult() == .notFound(.noConnection))
        #expect(store.loadLastUpdate() == "08:02")
    }

    @Test("更新成功：換成新的行程與更新時間，清掉錯誤；等連線時舊行程還在")
    func refresh_success() async {
        baseUrlStore.save("https://localhost:8443")
        store.saveRoute(completeRoute)
        store.saveSearchResult(old, lastUpdate: "07:00")
        store.saveSearchError(WidgetErrorCode.dateUnavailable)
        let fake = FakeTransport(body: Self.trainsJSON)

        await actions(transport: { request in
            #expect(store.loadSearchResult() == old)
            return try await fake.send(request)
        }).refresh()

        #expect(store.loadSearchResult() == found)
        #expect(store.loadSearchError() == nil)
        #expect(store.loadLastUpdate() == "08:02")
    }

    @Test("尚未提供與查詢失敗：記下錯誤碼，更新時間與存著的行程不變", arguments: [
        (404, "ERR_DATE_UNAVAILABLE"), (500, "ERR_HTTP_500"),
    ])
    func refresh_failure(status: Int, code: String) async {
        baseUrlStore.save("https://localhost:8443")
        store.saveRoute(completeRoute)
        store.saveSearchResult(old, lastUpdate: "07:00")

        await actions(transport: FakeTransport(status: status).send).refresh()

        #expect(store.loadSearchError() == code)
        #expect(store.loadSearchResult() == old)
        #expect(store.loadLastUpdate() == "07:00")
    }

    @Test("沒有後端網址：記下錯誤碼且不發請求，更新時間不變")
    func refresh_noBaseUrl() async {
        store.saveRoute(completeRoute)
        store.saveSearchResult(old, lastUpdate: "07:00")
        let fake = FakeTransport(body: Self.trainsJSON)

        await actions(transport: fake.send).refresh()

        #expect(store.loadSearchError() == "ERR_NO_BASE_URL")
        #expect(store.loadLastUpdate() == "07:00")
        #expect(fake.requests.isEmpty)
    }

    @Test("等連線時路線改了：丟掉這次的結果與錯誤", arguments: [200, 500])
    func refresh_routeChangedMeanwhile(status: Int) async {
        baseUrlStore.save("https://localhost:8443")
        store.saveRoute(completeRoute)
        let fake = FakeTransport(status: status, body: Self.trainsJSON)
        let newRoute = TransferRoute(departure: songshan, transferStation: taipei, arrival: chiayi)

        await actions(transport: { request in
            store.saveRoute(newRoute)
            return try await fake.send(request)
        }).refresh()

        #expect(store.loadRoute() == newRoute)
        #expect(store.loadSearchResult() == nil)
        #expect(store.loadSearchError() == nil)
        #expect(store.loadLastUpdate() == nil)
    }

    @Test("連點兩次更新，第一次晚回來：丟掉它的結果與錯誤", arguments: [200, 500])
    func refresh_onlyLatestRequestWrites(lateStatus: Int) async {
        baseUrlStore.save("https://localhost:8443")
        store.saveRoute(completeRoute)
        store.saveSearchResult(old, lastUpdate: "07:00")
        let first = FakeTransport(status: lateStatus, body: #"{"trains":[{"train_no":"1","departure_time":"2026-12-09T08:15:00+08:00","arrival_time":"2026-12-09T08:52:00+08:00","second_legs":[]}]}"#)
        let second = FakeTransport(body: Self.trainsJSON)

        await actions(transport: { request in
            await self.actions(transport: second.send).refresh()
            return try await first.send(request)
        }).refresh()

        #expect(second.requests.count == 1)
        #expect(store.loadSearchResult() == found)
        #expect(store.loadSearchError() == nil)
        #expect(store.loadLastUpdate() == "08:02")
    }

    @Test("第二次更新還在等時，第一次的失敗不寫入")
    func refresh_staleFailureWhileWaiting() async {
        baseUrlStore.save("https://localhost:8443")
        store.saveRoute(completeRoute)
        store.saveSearchResult(old, lastUpdate: "07:00")
        let secondStarted = AsyncStream.makeStream(of: Void.self)
        let secondMayFinish = AsyncStream.makeStream(of: Void.self)
        let fake = FakeTransport(body: Self.trainsJSON)
        var second: Task<Void, Never>?

        await actions(transport: { _ in
            second = Task {
                await self.actions(transport: { request in
                    secondStarted.continuation.finish()
                    for await _ in secondMayFinish.stream {}
                    return try await fake.send(request)
                }).refresh()
            }
            for await _ in secondStarted.stream {}
            throw URLError(.timedOut)
        }).refresh()
        #expect(store.loadSearchError() == nil)
        #expect(store.loadSearchResult() == old)

        secondMayFinish.continuation.finish()
        await second?.value
        #expect(store.loadSearchResult() == found)
        #expect(store.loadLastUpdate() == "08:02")
    }

    @Test("等連線時開了選站畫面：選站畫面不會被關掉")
    func refresh_keepsConcurrentPicker() async {
        baseUrlStore.save("https://localhost:8443")
        store.saveRoute(completeRoute)
        let fake = FakeTransport(body: Self.trainsJSON)

        await actions(transport: { request in
            self.actions.openPicker(.departure)
            return try await fake.send(request)
        }).refresh()

        #expect(store.loadPickerMode() == .departure)
        #expect(store.loadSearchResult() == found)
    }

    // MARK: - 路線設定

    @Test("按「設定」進入路線設定畫面：路線、行程、更新時間都不變")
    func openRouteSetup() {
        store.saveRoute(completeRoute)
        store.saveSearchResult(old, lastUpdate: "07:00")

        actions.openRouteSetup()

        #expect(store.loadIsInRouteSetup())
        #expect(store.loadRoute() == completeRoute)
        #expect(store.loadSearchResult() == old)
        #expect(store.loadLastUpdate() == "07:00")
    }

    @Test("在路線設定畫面選站、選轉乘站、反向都不發請求，也不離開；按「顯示班次」才離開並取一次")
    func routeSetup_fetchesOnlyOnShowTimetable() async {
        baseUrlStore.save("https://localhost:8443")
        store.saveRoute(completeRoute)
        store.saveSearchResult(old, lastUpdate: "07:00")
        let fake = FakeTransport(body: Self.trainsJSON)
        let actions = actions(transport: fake.send)
        let tainan = TransferSideStation(stationId: "1060", name: "台南")

        actions.openRouteSetup()
        actions.openPicker(.arrival)
        await actions.selectEndStation(tainan)
        actions.openPicker(.transferStation)
        await actions.selectTransferStation(taipei)
        await actions.reverse()

        #expect(fake.requests.isEmpty)
        #expect(store.loadIsInRouteSetup())
        #expect(store.loadRoute() == TransferRoute(
            direction: .thsrToTra, departure: tainan, transferStation: taipei, arrival: songshan
        ))
        #expect(store.loadSearchResult() == nil)

        await actions.showTimetable()

        #expect(!store.loadIsInRouteSetup())
        #expect(fake.requests.map { $0.url?.path } == ["/api/v1/transfers/thsr-to-tra/timetable"])
        #expect(store.loadSearchResult() != nil)
        #expect(store.loadLastUpdate() == "08:02")
    }

    @Test("路線沒變就按「顯示班次」：先離開，等連線時原本的行程還在")
    func showTimetable_keepsJourneyWhileLoading() async {
        baseUrlStore.save("https://localhost:8443")
        store.saveRoute(completeRoute)
        store.saveSearchResult(old, lastUpdate: "07:00")
        actions.openRouteSetup()
        let fake = FakeTransport(body: Self.trainsJSON)

        await actions(transport: { request in
            #expect(!store.loadIsInRouteSetup())
            #expect(store.loadSearchResult() == old)
            return try await fake.send(request)
        }).showTimetable()

        #expect(fake.requests.count == 1)
        #expect(store.loadSearchResult() == found)
    }

    @Test("在路線設定畫面選轉乘站清空了出發站：清掉路線設定的記號")
    func routeSetup_clearedWhenRouteBecomesIncomplete() async {
        store.saveRoute(TransferRoute(
            departure: TransferSideStation(stationId: "1000", name: "臺北"), transferStation: hsinchu, arrival: chiayi
        ))
        actions.openRouteSetup()
        actions.openPicker(.transferStation)

        await actions.selectTransferStation(taipei)

        #expect(store.loadRoute() == TransferRoute(transferStation: taipei, arrival: chiayi))
        #expect(!store.loadIsInRouteSetup())
    }

    @Test("所有操作只寫 transfer_widget_ 開頭的 key，台鐵與高鐵的 key 不變")
    func onlyWritesTransferKeys() async {
        let defaults = UserDefaults(suiteName: suite)!
        let tr = AppGroupDataSource(system: .tr, suiteName: suite)
        let hsr = AppGroupDataSource(system: .hsr, suiteName: suite)
        tr.saveRoute(RailwayWidgetEntry.trPlaceholderRoute)
        tr.savePickerMode(.from)
        hsr.saveRoute(RailwayWidgetEntry.hsrPlaceholderRoute)
        hsr.savePickerMode(.to)
        baseUrlStore.save("https://localhost:8443")
        let keysBefore = Set(defaults.persistentDomain(forName: suite)!.keys)

        actions.openPicker(.departure)
        await actions.selectEndStation(songshan)
        actions.openPicker(.arrival)
        actions.closePicker()
        actions.openPicker(.transferStation)
        await actions.loadTransferStations()
        await actions(transport: stationsResponse(Self.taipeiJSON).send).loadTransferStations()
        await actions.selectTransferStation(taipei)
        await actions.reverse()
        actions.openPicker(.departure)
        await actions.selectEndStation(chiayi)
        #expect(store.loadSearchError() != nil)
        await actions(transport: FakeTransport(body: Self.trainsJSON).send).refresh()
        #expect(store.loadSearchResult() != nil)
        actions.openRouteSetup()
        await actions.showTimetable()

        let added = Set(defaults.persistentDomain(forName: suite)!.keys).subtracting(keysBefore)
        #expect(!added.isEmpty)
        #expect(added.allSatisfy { $0.hasPrefix("transfer_widget_") })
        #expect(tr.loadRoute() == RailwayWidgetEntry.trPlaceholderRoute)
        #expect(tr.loadPickerMode() == .from)
        #expect(hsr.loadRoute() == RailwayWidgetEntry.hsrPlaceholderRoute)
        #expect(hsr.loadPickerMode() == .to)
    }

    @Test("舊版存下的行程每段多一個 fare 欄位，照樣讀得回來")
    func loadsJourneySavedWithFare() {
        let saved = """
        {"journey":{"_0":{"firstLeg":{"departureTime":"08:15","arrivalTime":"08:52","trainType":"區間","trainNumber":"#171","fare":0},\
        "secondLeg":{"departureTime":"09:04","arrivalTime":"10:24","trainType":"","trainNumber":"#0813","fare":0},\
        "transferMinutes":12,"totalMinutes":129,"serviceDate":"2026-12-09"}}}
        """
        UserDefaults(suiteName: suite)!.set(Data(saved.utf8), forKey: "transfer_widget_search_result")

        #expect(store.loadSearchResult() == .journey(TransferJourney(
            firstLeg: TrainSchedule(departureTime: "08:15", arrivalTime: "08:52", trainType: "區間", trainNumber: "#171"),
            secondLeg: TrainSchedule(departureTime: "09:04", arrivalTime: "10:24", trainType: "", trainNumber: "#0813"),
            transferMinutes: 12, totalMinutes: 129, serviceDate: "2026-12-09"
        )))
    }
}
