import Foundation

enum BackendAPIError: Error, Equatable {
    case dateUnavailable
    case httpError(Int)
}

/// 向後端（go_railway_timetable）查班次的用戶端。
struct BackendAPIClient {
    /// 網路層：測試時傳入假的實作，預設是共用的 URLSession。
    typealias Transport = (URLRequest) async throws -> (Data, URLResponse)

    /// 正式的網路層：共用的 URLSession。
    static func urlSession(_ request: URLRequest) async throws -> (Data, URLResponse) {
        try await URLSession.shared.data(for: request)
    }

    /// 一個請求最多等多久沒有回應。系統預設是 60 秒，桌面小工具的操作等不了那麼久。
    /// 今天不夠再補查隔天時，兩個請求都等滿是 16 秒。Apple 文件寫 App Intent 預設約 30 秒
    /// 沒有回報進度就可能被系統取消（IntentCancellationReason.timeout），16 秒還在範圍內。
    private static let requestTimeout: TimeInterval = 8

    private let baseURL: String
    private let transport: Transport

    init(baseURL: String, transport: @escaping Transport = BackendAPIClient.urlSession) {
        self.baseURL = baseURL
        self.transport = transport
    }

    func fetchSchedules(
        system: RailwaySystem, from: String, to: String, date: String, after: String?, perPage: Int
    ) async throws -> [TrainSchedule] {
        let segment = system == .tr ? "tra" : "thsr"
        var query = [
            URLQueryItem(name: "from", value: from),
            URLQueryItem(name: "to", value: to),
            URLQueryItem(name: "date", value: date),
        ]
        if let after { query.append(URLQueryItem(name: "after", value: after)) }
        query.append(URLQueryItem(name: "per_page", value: String(perPage)))

        let data = try await get("/api/v1/\(segment)/timetable", query: query)
        let trains = try JSONDecoder().decode(TimetableResponse.self, from: data).trains
        return trains.compactMap(Self.schedule)
    }

    /// 轉乘班次：每班第一段帶著接得上的第二段。`via` 是轉乘站在第一段那一側的代碼。
    func fetchTransferTrains(
        direction: TransferDirection, from: String, via: String, to: String, date: String, after: String?
    ) async throws -> [TransferTrain] {
        let segment = direction == .traToThsr ? "tra-to-thsr" : "thsr-to-tra"
        var query = [
            URLQueryItem(name: "from", value: from),
            URLQueryItem(name: "via", value: via),
            URLQueryItem(name: "to", value: to),
            URLQueryItem(name: "date", value: date),
        ]
        if let after { query.append(URLQueryItem(name: "after", value: after)) }

        let data = try await get("/api/v1/transfers/\(segment)/timetable", query: query)
        return try JSONDecoder().decode(TransferTimetableResponse.self, from: data).trains.compactMap { first in
            guard let firstLeg = Self.schedule(first.train) else { return nil }
            return TransferTrain(firstLeg: firstLeg, connections: first.secondLegs.compactMap { second in
                Self.schedule(second.train).map {
                    TransferConnection(
                        secondLeg: $0, transferMinutes: second.transferMinutes, totalMinutes: second.totalMinutes
                    )
                }
            })
        }
    }

    /// 時間解析不了的班次回 nil。
    private static func schedule(_ train: Train) -> TrainSchedule? {
        guard let dep = rfc3339.date(from: train.departureTime),
              let arr = rfc3339.date(from: train.arrivalTime)
        else { return nil }
        return TrainSchedule(
            departureTime: TaipeiClock.trainTime(dep),
            arrivalTime: TaipeiClock.trainTime(arr),
            trainType: train.trainTypeNameZh ?? "",
            trainNumber: "#\(train.trainNo)"
        )
    }

    /// 可以轉乘的車站，順序照後端。
    func fetchTransferStations() async throws -> [TransferStation] {
        let data = try await get("/api/v1/transfers/stations")
        return try JSONDecoder().decode(TransferStationsResponse.self, from: data).transferStations.map {
            TransferStation(tra: $0.tra.sideStation, thsr: $0.thsr.sideStation)
        }
    }

    private func get(_ path: String, query: [URLQueryItem]? = nil) async throws -> Data {
        var components = URLComponents(string: baseURL + path)!
        components.queryItems = query

        var request = URLRequest(url: components.url!)
        request.timeoutInterval = Self.requestTimeout
        let (data, response) = try await transport(request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status == 404 { throw BackendAPIError.dateUnavailable }
        guard (200..<300).contains(status) else { throw BackendAPIError.httpError(status) }
        return data
    }

    private static let rfc3339 = ISO8601DateFormatter()

    // 只宣告用到的欄位：後端多給或少給其他欄位都不影響解碼。
    private struct TimetableResponse: Decodable {
        let trains: [Train]
    }

    private struct Train: Decodable {
        let trainNo: String
        let trainTypeNameZh: String?  // 高鐵沒有
        let departureTime: String
        let arrivalTime: String

        enum CodingKeys: String, CodingKey {
            case trainNo = "train_no"
            case trainTypeNameZh = "train_type_name_zh"
            case departureTime = "departure_time"
            case arrivalTime = "arrival_time"
        }
    }

    private struct TransferTimetableResponse: Decodable {
        let trains: [FirstLeg]

        /// 車次的欄位與 `Train` 相同，多一個接得上的第二段。
        struct FirstLeg: Decodable {
            let train: Train
            let secondLegs: [SecondLeg]

            enum CodingKeys: String, CodingKey {
                case secondLegs = "second_legs"
            }

            init(from decoder: Decoder) throws {
                train = try Train(from: decoder)
                secondLegs = try decoder.container(keyedBy: CodingKeys.self).decode([SecondLeg].self, forKey: .secondLegs)
            }
        }

        struct SecondLeg: Decodable {
            let train: Train
            let transferMinutes: Int
            let totalMinutes: Int

            enum CodingKeys: String, CodingKey {
                case transferMinutes = "transfer_minutes"
                case totalMinutes = "total_minutes"
            }

            init(from decoder: Decoder) throws {
                train = try Train(from: decoder)
                let container = try decoder.container(keyedBy: CodingKeys.self)
                transferMinutes = try container.decode(Int.self, forKey: .transferMinutes)
                totalMinutes = try container.decode(Int.self, forKey: .totalMinutes)
            }
        }
    }

    private struct TransferStationsResponse: Decodable {
        let transferStations: [Pair]

        enum CodingKeys: String, CodingKey {
            case transferStations = "transfer_stations"
        }

        struct Pair: Decodable {
            let tra: Station
            let thsr: Station
        }

        struct Station: Decodable {
            let stationId: String
            let nameZh: String

            enum CodingKeys: String, CodingKey {
                case stationId = "station_id"
                case nameZh = "name_zh"
            }

            var sideStation: TransferSideStation { TransferSideStation(stationId: stationId, name: nameZh) }
        }
    }
}
