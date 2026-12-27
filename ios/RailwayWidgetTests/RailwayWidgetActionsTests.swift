import Testing
import Foundation

@Suite("台鐵／高鐵小工具的操作：操作結束後存下的狀態")
struct RailwayWidgetActionsTests {

    // 每個測試用獨立的 suite，互不影響。
    private let suite = "test.\(UUID().uuidString)"
    private func store(_ system: RailwaySystem) -> AppGroupDataSource {
        AppGroupDataSource(system: system, suiteName: suite)
    }

    // 2026-12-09 08:02 台北時間
    private let now = ISO8601DateFormatter().date(from: "2026-12-09T08:02:00+08:00")!

    private func actions(
        _ system: RailwaySystem,
        transport: @escaping BackendAPIClient.Transport = { _ in throw URLError(.notConnectedToInternet) }
    ) -> RailwayWidgetActions {
        RailwayWidgetActions(system: system, suiteName: suite, transport: transport, now: { now })
    }

    private let taipeiToKaohsiung = WidgetRoute(
        system: .tr, fromId: "1000", fromName: "臺北", toId: "4400", toName: "高雄"
    )
    private let oldTrain = TrainSchedule(
        departureTime: "06:00", arrivalTime: "10:00", trainType: "自強", trainNumber: "#101"
    )

    // MARK: - 選站

    @Test("開選站畫面：記下正在選的是出發站還是到達站")
    func openPicker() {
        actions(.tr).openPicker(.from)
        #expect(store(.tr).load().pickerMode == .from)

        actions(.tr).openPicker(.to)
        #expect(store(.tr).load().pickerMode == .to)
    }

    @Test("關選站畫面：路線與班次都不變")
    func closePicker() {
        store(.tr).update { $0.route = taipeiToKaohsiung }
        store(.tr).update { $0.schedules = [oldTrain] }
        actions(.tr).openPicker(.from)

        actions(.tr).closePicker()

        #expect(store(.tr).load().pickerMode == nil)
        #expect(store(.tr).load().route == taipeiToKaohsiung)
        #expect(store(.tr).load().schedules == [oldTrain])
    }

    @Test("選出發站：換掉出發站、到達站不變，清空舊路線的班次與錯誤並關閉選站畫面；更新時間不動")
    func selectDeparture() {
        store(.tr).update { $0.route = taipeiToKaohsiung }
        store(.tr).update { $0.schedules = [oldTrain] }
        store(.tr).update { $0.lastUpdate = "07:00" }
        store(.tr).update { $0.lastError = "ERR_TEST" }
        actions(.tr).openPicker(.from)

        actions(.tr).selectStation(RouteStation(id: "3300", name: "臺中"))

        #expect(store(.tr).load().route == WidgetRoute(
            system: .tr, fromId: "3300", fromName: "臺中", toId: "4400", toName: "高雄"
        ))
        #expect(store(.tr).load().schedules.isEmpty)
        #expect(store(.tr).load().pickerMode == nil)
        #expect(store(.tr).load().lastUpdate == "07:00")
        #expect(store(.tr).load().lastError == nil)
    }

    @Test("高鐵還沒存過路線時選到達站：從預設路線換掉到達站，台鐵的資料不受影響")
    func selectArrival_fromDefaultRoute() {
        store(.tr).update { $0.route = taipeiToKaohsiung }
        actions(.tr).openPicker(.from)
        actions(.hsr).openPicker(.to)

        actions(.hsr).selectStation(RouteStation(id: "1040", name: "臺中"))

        #expect(store(.hsr).load().route == WidgetRoute(
            system: .hsr, fromId: "1000", fromName: "臺北", toId: "1040", toName: "臺中"
        ))
        #expect(store(.hsr).load().pickerMode == nil)
        #expect(store(.tr).load().route == taipeiToKaohsiung)
        #expect(store(.tr).load().pickerMode == .from)
    }

    @Test("選站畫面已經關著才到的選站：什麼都不做")
    func selectAfterClosed() {
        store(.tr).update { $0.route = taipeiToKaohsiung }
        store(.tr).update { $0.schedules = [oldTrain] }
        store(.tr).update { $0.lastError = "ERR_TEST" }
        actions(.tr).openPicker(.from)
        actions(.tr).closePicker()
        let before = store(.tr).load()

        actions(.tr).selectStation(RouteStation(id: "3300", name: "臺中"))

        #expect(store(.tr).load() == before)
    }

    // MARK: - 查詢

    private var baseUrlStore: ApiBaseUrlStore { ApiBaseUrlStore(suiteName: suite) }

    private static let trainsJSON = """
    {"total":2,"trains":[
      {"train_no":"171","train_type_name_zh":"自強",
       "departure_time":"2026-12-09T08:15:00+08:00","arrival_time":"2026-12-09T12:10:00+08:00"},
      {"train_no":"173","train_type_name_zh":"莒光",
       "departure_time":"2026-12-09T08:40:00+08:00","arrival_time":"2026-12-09T13:20:00+08:00"}
    ]}
    """
    private let found = [
        TrainSchedule(departureTime: "08:15", arrivalTime: "12:10", trainType: "自強", trainNumber: "#171"),
        TrainSchedule(departureTime: "08:40", arrivalTime: "13:20", trainType: "莒光", trainNumber: "#173"),
    ]

    @Test("還沒存過路線就查詢：用預設路線查，存下班次與更新時間、清掉錯誤，路線不被寫入", arguments: [
        (RailwaySystem.tr, "/api/v1/tra/timetable", "4400"),
        (RailwaySystem.hsr, "/api/v1/thsr/timetable", "1070"),
    ])
    func refresh_defaultRoute(system: RailwaySystem, path: String, defaultArrivalId: String) async {
        baseUrlStore.save("https://localhost:8443")
        store(system).update { $0.lastError = "ERR_TEST" }
        let fake = FakeTransport(body: Self.trainsJSON)

        await actions(system, transport: fake.send).refresh()

        #expect(fake.requests.map { $0.url?.path } == [path])
        #expect(fake.lastQuery == [
            "from": "1000", "to": defaultArrivalId, "date": "2026-12-09", "after": "08:02", "per_page": "2",
        ])
        #expect(store(system).load().schedules == found)
        #expect(store(system).load().lastUpdate == "08:02")
        #expect(store(system).load().lastError == nil)
        #expect(store(system).load().route == nil)
    }

    @Test("高鐵存過路線時查詢：用存的路線打高鐵的端點，台鐵的資料不受影響")
    func refresh_hsrStoredRoute() async {
        baseUrlStore.save("https://localhost:8443")
        let route = WidgetRoute(system: .hsr, fromId: "0990", fromName: "南港", toId: "1040", toName: "臺中")
        store(.hsr).update { $0.route = route }
        let fake = FakeTransport(body: Self.trainsJSON)

        await actions(.hsr, transport: fake.send).refresh()

        #expect(fake.requests.map { $0.url?.path } == ["/api/v1/thsr/timetable"])
        #expect(fake.lastQuery == ["from": "0990", "to": "1040", "date": "2026-12-09", "after": "08:02", "per_page": "2"])
        #expect(store(.hsr).load().schedules == found)
        #expect(store(.hsr).load().lastUpdate == "08:02")
        #expect(store(.hsr).load().route == route)
        #expect(store(.tr).load().schedules.isEmpty)
        #expect(store(.tr).load().lastUpdate == nil)
    }

    @Test("尚未提供與查詢失敗：記下錯誤碼、清空班次，更新時間不變", arguments: [
        (404, "ERR_DATE_UNAVAILABLE"), (500, "ERR_HTTP_500"),
    ])
    func refresh_failure(status: Int, code: String) async {
        baseUrlStore.save("https://localhost:8443")
        store(.tr).update { $0.schedules = [oldTrain] }
        store(.tr).update { $0.lastUpdate = "07:00" }

        await actions(.tr, transport: FakeTransport(status: status, body: "{}").send).refresh()

        #expect(store(.tr).load().lastError == code)
        #expect(store(.tr).load().schedules.isEmpty)
        #expect(store(.tr).load().lastUpdate == "07:00")
    }

    @Test("後端一直沒有回應（網路層逾時）：清空班次、畫面是查詢失敗，更新時間不變")
    func refresh_timedOut() async throws {
        baseUrlStore.save("https://localhost:8443")
        store(.tr).update { $0.schedules = [oldTrain] }
        store(.tr).update { $0.lastUpdate = "07:00" }

        await actions(.tr, transport: { _ in throw URLError(.timedOut) }).refresh()

        let state = store(.tr).load()
        #expect(state.lastError == "ERR_QUERY_FAILED")
        #expect(WidgetErrorCode.message(for: try #require(state.lastError)) == "查詢失敗，請稍後再試")
        #expect(state.schedules.isEmpty)
        #expect(state.lastUpdate == "07:00")
    }

    @Test("沒有後端網址：記下錯誤碼且不發請求")
    func refresh_noBaseUrl() async {
        let fake = FakeTransport(body: Self.trainsJSON)

        await actions(.hsr, transport: fake.send).refresh()

        #expect(fake.requests.isEmpty)
        #expect(store(.hsr).load().lastError == "ERR_NO_BASE_URL")
    }

    @Test("等連線時換了車站：丟掉這次的結果與錯誤，路線是新的", arguments: [200, 500])
    func refresh_routeChangedMeanwhile(status: Int) async {
        baseUrlStore.save("https://localhost:8443")
        store(.tr).update { $0.route = taipeiToKaohsiung }
        store(.tr).update { $0.lastUpdate = "07:00" }
        let fake = FakeTransport(status: status, body: Self.trainsJSON)
        let newRoute = WidgetRoute(system: .tr, fromId: "1000", fromName: "臺北", toId: "3300", toName: "臺中")

        await actions(.tr, transport: { request in
            store(.tr).update { $0.changeRoute(to: newRoute) }
            return try await fake.send(request)
        }).refresh()

        #expect(store(.tr).load().route == newRoute)
        #expect(store(.tr).load().schedules.isEmpty)
        #expect(store(.tr).load().lastError == nil)
        #expect(store(.tr).load().lastUpdate == "07:00")
    }

    private static let localTrainsJSON = """
    {"total":2,"trains":[
      {"train_no":"1","train_type_name_zh":"區間",
       "departure_time":"2026-12-09T08:05:00+08:00","arrival_time":"2026-12-09T12:00:00+08:00"},
      {"train_no":"2","train_type_name_zh":"區間",
       "departure_time":"2026-12-09T08:06:00+08:00","arrival_time":"2026-12-09T12:01:00+08:00"}
    ]}
    """

    @Test("同一條路線連按兩次查詢，先按的那次晚回來：丟掉它的結果與錯誤，更新時間是後按那次的", arguments: [200, 500])
    func refresh_onlyLatestQueryWrites(lateStatus: Int) async {
        baseUrlStore.save("https://localhost:8443")
        let first = FakeTransport(status: lateStatus, body: Self.localTrainsJSON)
        let second = FakeTransport(body: Self.trainsJSON)
        let threeMinutesLater = now.addingTimeInterval(180)

        await actions(.tr, transport: { request in
            await RailwayWidgetActions(
                system: .tr, suiteName: suite, transport: second.send, now: { threeMinutesLater }
            ).refresh()
            return try await first.send(request)
        }).refresh()

        #expect(first.requests.count == 1)
        #expect(store(.tr).load().schedules == found)
        #expect(store(.tr).load().lastError == nil)
        #expect(store(.tr).load().lastUpdate == "08:05")
    }

    @Test("後按的那次失敗，先按的那次晚回來而且成功：留下後按那次的查詢失敗")
    func refresh_latestFailureKept() async {
        baseUrlStore.save("https://localhost:8443")
        let first = FakeTransport(body: Self.localTrainsJSON)

        await actions(.tr, transport: { request in
            await self.actions(.tr, transport: { _ in throw URLError(.timedOut) }).refresh()
            return try await first.send(request)
        }).refresh()

        #expect(store(.tr).load().schedules.isEmpty)
        #expect(store(.tr).load().lastError == "ERR_QUERY_FAILED")
    }

    @Test("後按的那次還在等時，先按的那次先回來：不寫入，等後按的回來才寫")
    func refresh_staleFailureWhileWaiting() async {
        baseUrlStore.save("https://localhost:8443")
        store(.tr).update { $0.schedules = [oldTrain] }
        let secondStarted = AsyncStream.makeStream(of: Void.self)
        let secondMayFinish = AsyncStream.makeStream(of: Void.self)
        let fake = FakeTransport(body: Self.trainsJSON)
        var second: Task<Void, Never>?

        await actions(.tr, transport: { _ in
            second = Task {
                await self.actions(.tr, transport: { request in
                    secondStarted.continuation.finish()
                    for await _ in secondMayFinish.stream {}
                    return try await fake.send(request)
                }).refresh()
            }
            for await _ in secondStarted.stream {}
            throw URLError(.timedOut)
        }).refresh()
        #expect(store(.tr).load().lastError == nil)
        #expect(store(.tr).load().schedules == [oldTrain])

        secondMayFinish.continuation.finish()
        await second?.value
        #expect(store(.tr).load().schedules == found)
    }

    @Test("等台鐵查詢時查了高鐵：台鐵的結果照常寫入")
    func refresh_otherSystemQueriedMeanwhile() async {
        baseUrlStore.save("https://localhost:8443")
        let tr = FakeTransport(body: Self.localTrainsJSON)
        let hsr = FakeTransport(body: Self.trainsJSON)

        await actions(.tr, transport: { request in
            await self.actions(.hsr, transport: hsr.send).refresh()
            return try await tr.send(request)
        }).refresh()

        #expect(store(.tr).load().schedules.map(\.trainNumber) == ["#1", "#2"])
        #expect(store(.hsr).load().schedules == found)
    }
}
