import Testing
import Foundation

/// 依查詢的日期回傳不同回應的假網路層。
final class DateRoutingTransport: @unchecked Sendable {
    private(set) var queries: [[String: String]] = []
    private let responses: [String: (Int, String)]

    init(_ responses: [String: (Int, String)]) {
        self.responses = responses
    }

    func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        let items = URLComponents(url: request.url!, resolvingAgainstBaseURL: false)?.queryItems ?? []
        let query = Dictionary(uniqueKeysWithValues: items.map { ($0.name, $0.value ?? "") })
        queries.append(query)
        let (status, body) = responses[query["date"] ?? ""] ?? (500, #"{"error":"unexpected"}"#)
        let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
        return (Data(body.utf8), response)
    }
}

@Suite("GetNextTrainsUseCase — 現在之後的 2 班，不足用隔天補")
struct GetNextTrainsUseCaseTests {

    // 2026-12-09 22:40 台北時間
    private let now = ISO8601DateFormatter().date(from: "2026-12-09T22:40:00+08:00")!

    private func trains(_ items: [(String, String, String)]) -> String {
        let json = items.map { no, dep, arr in
            #"{"train_no":"\#(no)","train_type_name_zh":"區間","departure_time":"\#(dep)","arrival_time":"\#(arr)"}"#
        }
        return #"{"total":\#(items.count),"trains":[\#(json.joined(separator: ","))]}"#
    }

    private let empty = #"{"total":0,"trains":[]}"#

    private func run(_ fake: DateRoutingTransport) async throws -> [TrainSchedule] {
        let repo = TrainScheduleRepositoryImpl(
            apiClient: BackendAPIClient(baseURL: "https://localhost:8443", transport: fake.send)
        )
        return try await GetNextTrainsUseCase(repository: repo)
            .execute(from: "1000", to: "4400", system: .tr, now: now)
    }

    @Test("今天有 2 班：只查今天，date 是今天、after 是現在、per_page 是 2")
    func todayEnough_queriesTodayOnly() async throws {
        let fake = DateRoutingTransport([
            "2026-12-09": (200, trains([
                ("1", "2026-12-09T22:45:00+08:00", "2026-12-09T23:30:00+08:00"),
                ("2", "2026-12-09T23:10:00+08:00", "2026-12-10T00:05:00+08:00"),
            ])),
        ])
        let result = try await run(fake)

        #expect(result.map(\.trainNumber) == ["#1", "#2"])
        #expect(fake.queries == [["from": "1000", "to": "4400", "date": "2026-12-09", "after": "22:40", "per_page": "2"]])
    }

    @Test("今天只剩 1 班：查隔天，不帶 after、per_page 是 1，接在今天後面")
    func todayShort_fillsFromTomorrow() async throws {
        let fake = DateRoutingTransport([
            "2026-12-09": (200, trains([("1", "2026-12-09T23:10:00+08:00", "2026-12-10T00:05:00+08:00")])),
            "2026-12-10": (200, trains([("3", "2026-12-10T05:20:00+08:00", "2026-12-10T06:00:00+08:00")])),
        ])
        let result = try await run(fake)

        #expect(result.map(\.trainNumber) == ["#1", "#3"])
        #expect(fake.queries.last == ["from": "1000", "to": "4400", "date": "2026-12-10", "per_page": "1"])
    }

    @Test("隔天查詢失敗：忽略，只回傳今天的")
    func tomorrowFails_returnsTodayOnly() async throws {
        let fake = DateRoutingTransport([
            "2026-12-09": (200, trains([("1", "2026-12-09T23:10:00+08:00", "2026-12-10T00:05:00+08:00")])),
            "2026-12-10": (404, #"{"error":"not found"}"#),
        ])
        #expect(try await run(fake).map(\.trainNumber) == ["#1"])
    }

    @Test("今天與隔天都沒有班次：回傳空清單（無班次），不丟錯")
    func bothEmpty_returnsEmpty() async throws {
        let fake = DateRoutingTransport(["2026-12-09": (200, empty), "2026-12-10": (200, empty)])
        #expect(try await run(fake).isEmpty)
    }

    @Test("今天收到 404：丟出 dateUnavailable")
    func today404_throwsDateUnavailable() async throws {
        let fake = DateRoutingTransport(["2026-12-09": (404, #"{"error":"not found"}"#)])
        await #expect(throws: BackendAPIError.dateUnavailable) { try await run(fake) }
    }
}
