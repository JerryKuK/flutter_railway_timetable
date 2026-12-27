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

    @Test("請求最多等 8 秒沒有回應")
    func waitsAtMostEightSeconds() async throws {
        let fake = FakeTransport()
        _ = try await client(fake).fetchSchedules(
            system: .tr, from: "1000", to: "4400", date: "2026-12-09", after: nil, perPage: 1
        )

        #expect(fake.requests.last?.timeoutInterval == 8)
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

@Suite("BackendAPIClient — 向後端查轉乘站清單")
struct BackendTransferStationsTests {

    private func client(_ fake: FakeTransport) -> BackendAPIClient {
        BackendAPIClient(baseURL: "https://localhost:8443", transport: fake.send)
    }

    @Test("打 /api/v1/transfers/stations，不帶參數；轉成成對的車站，順序照後端")
    func mapsPairsInOrder() async throws {
        let fake = FakeTransport(body: """
        {
          "transfer_stations": [
            {
              "tra": { "station_id": "1194", "name_zh": "六家", "name_en": "Liujia" },
              "thsr": { "station_id": "1030", "name_zh": "新竹", "name_en": "Hsinchu" }
            },
            {
              "tra": { "station_id": "1000", "name_zh": "臺北" },
              "thsr": { "station_id": "1000", "name_zh": "台北" }
            }
          ]
        }
        """)

        let result = try await client(fake).fetchTransferStations()

        #expect(fake.requests.map { $0.url?.absoluteString } == ["https://localhost:8443/api/v1/transfers/stations"])
        #expect(result == [
            TransferStation(
                tra: TransferSideStation(stationId: "1194", name: "六家"),
                thsr: TransferSideStation(stationId: "1030", name: "新竹")
            ),
            TransferStation(
                tra: TransferSideStation(stationId: "1000", name: "臺北"),
                thsr: TransferSideStation(stationId: "1000", name: "台北")
            ),
        ])
    }

    @Test("請求最多等 8 秒沒有回應")
    func waitsAtMostEightSeconds() async throws {
        let fake = FakeTransport(body: #"{"transfer_stations":[]}"#)
        _ = try await client(fake).fetchTransferStations()

        #expect(fake.requests.last?.timeoutInterval == 8)
    }

    @Test("非 2xx：丟出 httpError 帶狀態碼")
    func non2xx_throwsHttpError() async throws {
        let fake = FakeTransport(status: 503, body: #"{"error":"boom"}"#)
        await #expect(throws: BackendAPIError.httpError(503)) {
            try await client(fake).fetchTransferStations()
        }
    }
}

@Suite("BackendAPIClient — 向後端查轉乘班次")
struct BackendTransferTrainsTests {

    private func client(_ fake: FakeTransport) -> BackendAPIClient {
        BackendAPIClient(baseURL: "https://localhost:8443", transport: fake.send)
    }

    @Test("台鐵轉乘高鐵：送出路徑與參數，轉成第一段與接得上的第二段，第二段可以是空的")
    func traToThsr() async throws {
        // 後端真實形狀：多出用不到的欄位；第二段沒有車種名稱
        let fake = FakeTransport(body: """
        {
          "service_date": "2026-12-27",
          "total": 65,
          "transfer_station": { "tra_station_id": "1194", "thsr_station_id": "1030" },
          "trains": [
            {
              "train_no": "1227",
              "train_type_name_zh": "區間",
              "departure_time": "2026-12-27T17:03:00+08:00",
              "arrival_time": "2026-12-27T17:10:00+08:00",
              "fares": { "adult": 22 },
              "second_legs": []
            },
            {
              "train_no": "223",
              "train_type_name_zh": "自強(3000)(EMU3000 型電車)",
              "departure_time": "2026-12-27T17:08:00+08:00",
              "arrival_time": "2026-12-27T17:15:00+08:00",
              "second_legs": [
                {
                  "train_no": "0667",
                  "departure_time": "2026-12-27T17:21:00+08:00",
                  "arrival_time": "2026-12-27T18:48:00+08:00",
                  "transfer_minutes": 6,
                  "total_minutes": 100
                },
                {
                  "train_no": "0669",
                  "departure_time": "2026-12-27T17:46:00+08:00",
                  "arrival_time": "2026-12-27T19:13:00+08:00",
                  "transfer_minutes": 31,
                  "total_minutes": 125
                }
              ]
            }
          ]
        }
        """)

        let result = try await client(fake).fetchTransferTrains(
            direction: .traToThsr, from: "0990", via: "1194", to: "1050", date: "2026-12-27", after: "17:00"
        )

        #expect(fake.requests.map { $0.url?.path } == ["/api/v1/transfers/tra-to-thsr/timetable"])
        #expect(fake.lastQuery == ["from": "0990", "via": "1194", "to": "1050", "date": "2026-12-27", "after": "17:00"])
        #expect(result == [
            TransferTrain(
                firstLeg: TrainSchedule(departureTime: "17:03", arrivalTime: "17:10", trainType: "區間", trainNumber: "#1227"),
                connections: []
            ),
            TransferTrain(
                firstLeg: TrainSchedule(
                    departureTime: "17:08", arrivalTime: "17:15",
                    trainType: "自強(3000)(EMU3000 型電車)", trainNumber: "#223"
                ),
                connections: [
                    TransferConnection(
                        secondLeg: TrainSchedule(departureTime: "17:21", arrivalTime: "18:48", trainType: "", trainNumber: "#0667"),
                        transferMinutes: 6,
                        totalMinutes: 100
                    ),
                    TransferConnection(
                        secondLeg: TrainSchedule(departureTime: "17:46", arrivalTime: "19:13", trainType: "", trainNumber: "#0669"),
                        transferMinutes: 31,
                        totalMinutes: 125
                    ),
                ]
            ),
        ])
    }

    @Test("高鐵轉乘台鐵：打另一個端點，第一段沒有車種、第二段用台鐵車種；沒有 after 就不帶")
    func thsrToTra() async throws {
        let fake = FakeTransport(body: """
        {"trains":[{
          "train_no":"0854","departure_time":"2026-12-27T20:00:00+08:00","arrival_time":"2026-12-27T21:39:00+08:00",
          "second_legs":[{
            "train_no":"1268","train_type_name_zh":"區間",
            "departure_time":"2026-12-27T21:40:00+08:00","arrival_time":"2026-12-27T21:46:00+08:00","transfer_minutes":1,"total_minutes":106
          }]
        }]}
        """)

        let result = try await client(fake).fetchTransferTrains(
            direction: .thsrToTra, from: "1050", via: "1000", to: "0990", date: "2026-12-28", after: nil
        )

        #expect(fake.requests.map { $0.url?.path } == ["/api/v1/transfers/thsr-to-tra/timetable"])
        #expect(fake.lastQuery == ["from": "1050", "via": "1000", "to": "0990", "date": "2026-12-28"])
        #expect(result == [
            TransferTrain(
                firstLeg: TrainSchedule(departureTime: "20:00", arrivalTime: "21:39", trainType: "", trainNumber: "#0854"),
                connections: [TransferConnection(
                    secondLeg: TrainSchedule(departureTime: "21:40", arrivalTime: "21:46", trainType: "區間", trainNumber: "#1268"),
                    transferMinutes: 1,
                    totalMinutes: 106
                )]
            ),
        ])
    }

    @Test("請求最多等 8 秒沒有回應")
    func waitsAtMostEightSeconds() async throws {
        let fake = FakeTransport()
        _ = try await client(fake).fetchTransferTrains(
            direction: .traToThsr, from: "0900", via: "1000", to: "1070", date: "2026-12-09", after: nil
        )

        #expect(fake.requests.last?.timeoutInterval == 8)
    }

    @Test("第二段缺全程分鐘數：整次查詢失敗，不自己算")
    func missingTotalMinutes_throws() async throws {
        let fake = FakeTransport(body: """
        {"trains":[{
          "train_no":"0854","departure_time":"2026-12-27T20:00:00+08:00","arrival_time":"2026-12-27T21:39:00+08:00",
          "second_legs":[{
            "train_no":"1268","train_type_name_zh":"區間",
            "departure_time":"2026-12-27T21:40:00+08:00","arrival_time":"2026-12-27T21:46:00+08:00","transfer_minutes":1
          }]
        }]}
        """)

        await #expect(throws: DecodingError.self) {
            try await client(fake).fetchTransferTrains(
                direction: .thsrToTra, from: "1050", via: "1000", to: "0990", date: "2026-12-27", after: nil
            )
        }
    }

    @Test("404 是尚未提供，其他非 2xx 是 httpError")
    func failures() async throws {
        for (status, error) in [(404, BackendAPIError.dateUnavailable), (500, .httpError(500))] {
            let fake = FakeTransport(status: status, body: #"{"error":"boom"}"#)
            await #expect(throws: error) {
                try await client(fake).fetchTransferTrains(
                    direction: .traToThsr, from: "0990", via: "1000", to: "1050", date: "2027-06-30", after: nil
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
            TrainSchedule(departureTime: "08:30", arrivalTime: "12:05", trainType: "自強(3000)", trainNumber: "#123"),
            TrainSchedule(departureTime: "23:50", arrivalTime: "00:40", trainType: "區間", trainNumber: "#1"),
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

    @Test("高鐵：後端沒有車種名稱，車種留空")
    func hsr_hasNoTrainType() async throws {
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
            TrainSchedule(departureTime: "09:06", arrivalTime: "11:09", trainType: "", trainNumber: "#617"),
        ])
    }
}
