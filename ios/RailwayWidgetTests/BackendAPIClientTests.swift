import Testing
import Foundation

/// 假的網路層：記下送出的請求，回傳預先準備的狀態碼與內容。
final class FakeTransport: @unchecked Sendable {
    private(set) var requests: [URLRequest] = []
    private let status: Int
    private let body: String

    init(status: Int = 200, body: String = #"{"total":0,"trains":[]}"#) {
        self.status = status
        self.body = body
    }

    func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        requests.append(request)
        let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
        return (Data(body.utf8), response)
    }

    var lastQuery: [String: String] {
        let items = URLComponents(url: requests.last!.url!, resolvingAgainstBaseURL: false)?.queryItems ?? []
        return Dictionary(uniqueKeysWithValues: items.map { ($0.name, $0.value ?? "") })
    }
}

@Suite("BackendAPIClient — 向後端查班次")
struct BackendAPIClientTests {

    private func client(_ fake: FakeTransport) -> BackendAPIClient {
        BackendAPIClient(baseURL: "https://localhost:8443", transport: fake.send)
    }

    @Test("台鐵：打 /api/v1/tra/timetable，帶 from、to、date、after、per_page")
    func tra_sendsPathAndParams() async throws {
        let fake = FakeTransport()
        _ = try await client(fake).fetchSchedules(
            system: .tr, from: "1000", to: "4400", date: "2026-12-09", after: "08:30", perPage: 2
        )

        let url = try #require(fake.requests.last?.url)
        #expect(url.scheme == "https")
        #expect(url.host == "localhost")
        #expect(url.port == 8443)
        #expect(url.path == "/api/v1/tra/timetable")
        #expect(fake.lastQuery == ["from": "1000", "to": "4400", "date": "2026-12-09", "after": "08:30", "per_page": "2"])
    }

    @Test("高鐵：打 /api/v1/thsr/timetable；after 為 nil 時不帶 after")
    func hsr_sendsPathWithoutAfter() async throws {
        let fake = FakeTransport()
        _ = try await client(fake).fetchSchedules(
            system: .hsr, from: "1000", to: "1070", date: "2026-12-10", after: nil, perPage: 1
        )

        #expect(fake.requests.last?.url?.path == "/api/v1/thsr/timetable")
        #expect(fake.lastQuery == ["from": "1000", "to": "1070", "date": "2026-12-10", "per_page": "1"])
    }

    @Test("200 且 trains 是空的：回傳空清單，不丟錯")
    func emptyTrains_returnsEmpty() async throws {
        let fake = FakeTransport(body: #"{"total":0,"page":1,"per_page":2,"trains":[]}"#)
        let result = try await client(fake).fetchSchedules(
            system: .tr, from: "1000", to: "4400", date: "2026-12-09", after: "23:50", perPage: 2
        )
        #expect(result.isEmpty)
    }

    @Test("404：丟出 dateUnavailable")
    func notFound_throwsDateUnavailable() async throws {
        let fake = FakeTransport(status: 404, body: #"{"error":"timetable not found"}"#)
        await #expect(throws: BackendAPIError.dateUnavailable) {
            try await client(fake).fetchSchedules(
                system: .tr, from: "1000", to: "4400", date: "2027-01-30", after: nil, perPage: 2
            )
        }
    }

    @Test("其他非 2xx：丟出 httpError 帶狀態碼")
    func non2xx_throwsHttpError() async throws {
        for status in [429, 500, 503] {
            let fake = FakeTransport(status: status, body: #"{"error":"boom"}"#)
            await #expect(throws: BackendAPIError.httpError(status)) {
                try await client(fake).fetchSchedules(
                    system: .hsr, from: "1000", to: "1070", date: "2026-12-09", after: nil, perPage: 2
                )
            }
        }
    }
}

@Suite("BackendAPIClient — 解析後端的班次 JSON")
struct BackendDecodeTests {

    private func fetch(_ system: RailwaySystem, body: String) async throws -> [TrainSchedule] {
        let fake = FakeTransport(body: body)
        return try await BackendAPIClient(baseURL: "https://localhost:8443", transport: fake.send)
            .fetchSchedules(system: system, from: "1000", to: "4400", date: "2026-12-09", after: nil, perPage: 2)
    }

    @Test("台鐵：時間取台北時區 HH:mm、車種用後端的 train_type_name_zh、車次加 #")
    func tra_mapsFields() async throws {
        // 後端真實形狀：多出用不到的欄位，也含 fares 為 null 的班次
        let body = """
        {
          "service_date": "2026-12-09",
          "total": 41,
          "page": 1,
          "per_page": 2,
          "trains": [
            {
              "train_no": "123",
              "train_type_code": "1",
              "train_type_name_zh": "自強(3000)",
              "departure_time": "2026-12-09T08:30:00+08:00",
              "arrival_time": "2026-12-09T12:05:00+08:00",
              "fares": { "adult": 843, "child": 422 }
            },
            {
              "train_no": "1",
              "train_type_name_zh": "區間",
              "departure_time": "2026-12-09T23:50:00+08:00",
              "arrival_time": "2026-12-10T00:40:00+08:00",
              "fares": null
            }
          ]
        }
        """
        let result = try await fetch(.tr, body: body)
        #expect(result == [
            TrainSchedule(departureTime: "08:30", arrivalTime: "12:05", trainType: "自強(3000)", trainNumber: "#123", fare: 0),
            TrainSchedule(departureTime: "23:50", arrivalTime: "00:40", trainType: "區間", trainNumber: "#1", fare: 0),
        ])
    }

    @Test("時間以台北時區顯示，不受回應的時區位移影響")
    func times_areConvertedToTaipei() async throws {
        let body = """
        {"total":1,"trains":[{"train_no":"9","train_type_name_zh":"區間",
          "departure_time":"2026-12-09T00:30:00Z","arrival_time":"2026-12-09T01:15:00Z"}]}
        """
        let result = try await fetch(.tr, body: body)
        #expect(result.first?.departureTime == "08:30")
        #expect(result.first?.arrivalTime == "09:15")
    }

    @Test("高鐵：沒有車種名稱，沿用預設字樣「標準」")
    func hsr_usesDefaultTrainType() async throws {
        let body = """
        {
          "service_date": "2026-12-09",
          "total": 1,
          "trains": [
            {
              "train_no": "617",
              "departure_time": "2026-12-09T09:06:00+08:00",
              "arrival_time": "2026-12-09T11:09:00+08:00",
              "fares": { "standard": 1490, "unreserved": null }
            }
          ]
        }
        """
        let result = try await fetch(.hsr, body: body)
        #expect(result == [
            TrainSchedule(departureTime: "09:06", arrivalTime: "11:09", trainType: "標準", trainNumber: "#617", fare: 0),
        ])
    }
}
