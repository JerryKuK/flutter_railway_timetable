import Testing
import Foundation

@Suite("FindNextTransferJourneyUseCase — 現在之後第一趟接得上第二段的行程")
struct FindNextTransferJourneyUseCaseTests {

    // 2026-12-09 22:40 台北時間
    private let now = ISO8601DateFormatter().date(from: "2026-12-09T22:40:00+08:00")!

    private static let empty = #"{"trains":[]}"#

    /// 第一段 22:50 → 23:20；`second` 是接得上的第二段車次，每班都是 23:30 → 00:15、轉乘 10 分。
    private static func train(_ no: String, second: [String] = []) -> String {
        let legs = second.map {
            #"{"train_no":"\#($0)","departure_time":"2026-12-09T23:30:00+08:00","arrival_time":"2026-12-10T00:15:00+08:00","transfer_minutes":10}"#
        }
        return #"{"train_no":"\#(no)","train_type_name_zh":"區間","departure_time":"2026-12-09T22:50:00+08:00","arrival_time":"2026-12-09T23:20:00+08:00","second_legs":[\#(legs.joined(separator: ","))]}"#
    }

    private static func body(_ trains: String...) -> String {
        #"{"trains":[\#(trains.joined(separator: ","))]}"#
    }

    private func run(_ fake: DateRoutingTransport) async throws -> TransferSearchResult {
        let repository = TransferRepositoryImpl(
            apiClient: BackendAPIClient(baseURL: "https://localhost:8443", transport: fake.send)
        )
        return try await FindNextTransferJourneyUseCase(repository: repository)
            .execute(direction: .traToThsr, from: "0990", via: "1000", to: "1050", now: now)
    }

    private func journey(first: String, second: String, serviceDate: String) -> TransferSearchResult {
        .journey(TransferJourney(
            firstLeg: TrainSchedule(departureTime: "22:50", arrivalTime: "23:20", trainType: "區間", trainNumber: first, fare: 0),
            secondLeg: TrainSchedule(departureTime: "23:30", arrivalTime: "00:15", trainType: "標準", trainNumber: second, fare: 0),
            transferMinutes: 10,
            serviceDate: serviceDate
        ))
    }

    @Test("第一個第一段有第二段：取它與它的第一個第二段；只用今天與現在的時間查一次")
    func firstHasConnection() async throws {
        let fake = DateRoutingTransport(["2026-12-09": (200, Self.body(Self.train("1", second: ["11", "12"]), Self.train("2", second: ["13"])))])

        #expect(try await run(fake) == journey(first: "#1", second: "#11", serviceDate: "2026-12-09"))
        #expect(fake.queries == [["from": "0990", "via": "1000", "to": "1050", "date": "2026-12-09", "after": "22:40"]])
    }

    @Test("第一個第一段沒有第二段：跳到下一個有的")
    func skipsToNextWithConnection() async throws {
        let fake = DateRoutingTransport(["2026-12-09": (200, Self.body(Self.train("1"), Self.train("2", second: ["13"])))])

        #expect(try await run(fake) == journey(first: "#2", second: "#13", serviceDate: "2026-12-09"))
    }

    @Test("有第一段但都沒有第二段：沒有接得上的班次，不查隔天")
    func noConnection() async throws {
        let fake = DateRoutingTransport(["2026-12-09": (200, Self.body(Self.train("1"), Self.train("2")))])

        #expect(try await run(fake) == .notFound(.noConnection))
        #expect(fake.queries.count == 1)
    }

    @Test("今天沒有第一段：查隔天且不帶時間，營運日是隔天")
    func todayEmpty_usesTomorrow() async throws {
        let fake = DateRoutingTransport([
            "2026-12-09": (200, Self.empty),
            "2026-12-10": (200, Self.body(Self.train("1"), Self.train("2", second: ["13"]))),
        ])

        #expect(try await run(fake) == journey(first: "#2", second: "#13", serviceDate: "2026-12-10"))
        #expect(fake.queries.last == ["from": "0990", "via": "1000", "to": "1050", "date": "2026-12-10"])
    }

    @Test("今天沒有第一段、隔天有但都接不上：沒有接得上的班次")
    func tomorrowNoConnection() async throws {
        let fake = DateRoutingTransport(["2026-12-09": (200, Self.empty), "2026-12-10": (200, Self.body(Self.train("1")))])

        #expect(try await run(fake) == .notFound(.noConnection))
    }

    @Test("今天與隔天都空，或隔天查詢失敗：暫無班次", arguments: [(200, Self.empty), (404, "{}"), (500, "{}")])
    func noTrains(tomorrow: (Int, String)) async throws {
        let fake = DateRoutingTransport(["2026-12-09": (200, Self.empty), "2026-12-10": tomorrow])

        #expect(try await run(fake) == .notFound(.noTrains))
    }

    @Test("今天查詢失敗：把錯誤丟出來，不查隔天")
    func todayFails_throws() async throws {
        for (status, error) in [(404, BackendAPIError.dateUnavailable), (500, .httpError(500))] {
            let fake = DateRoutingTransport(["2026-12-09": (status, "{}")])
            await #expect(throws: error) { try await run(fake) }
            #expect(fake.queries.count == 1)
        }
    }

    @Test("全程時間：第二段到站減第一段出發，跨過午夜時加一天", arguments: [
        ("08:15", "10:24", 129), ("23:10", "00:55", 105),
    ])
    func totalMinutes(departure: String, arrival: String, expected: Int) {
        let journey = TransferJourney(
            firstLeg: TrainSchedule(departureTime: departure, arrivalTime: "23:30", trainType: "區間", trainNumber: "#1", fare: 0),
            secondLeg: TrainSchedule(departureTime: "23:40", arrivalTime: arrival, trainType: "標準", trainNumber: "#2", fare: 0),
            transferMinutes: 10,
            serviceDate: "2026-12-09"
        )
        #expect(journey.totalMinutes == expected)
    }
}
