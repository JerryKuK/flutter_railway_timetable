import Foundation

/// 小工具還沒拿到後端網址（安裝後還沒開過 App）。
struct MissingBaseURLError: Error {}

struct TrainScheduleRepositoryImpl: TrainScheduleRepository {
    private let apiClient: BackendAPIClient

    /// 後端網址從 App Group 讀；還沒開過 App（沒有或是空字串）時丟出 `MissingBaseURLError`，不發出任何請求。
    static func make(
        store: ApiBaseUrlStore = ApiBaseUrlStore(),
        transport: @escaping BackendAPIClient.Transport = BackendAPIClient.urlSession
    ) throws -> TrainScheduleRepositoryImpl {
        guard let baseURL = store.load(), !baseURL.isEmpty else { throw MissingBaseURLError() }
        return TrainScheduleRepositoryImpl(apiClient: BackendAPIClient(baseURL: baseURL, transport: transport))
    }

    init(apiClient: BackendAPIClient) {
        self.apiClient = apiClient
    }

    func getTrains(from: String, to: String, system: RailwaySystem, date: String, after: String?, limit: Int) async throws -> [TrainSchedule] {
        try await apiClient.fetchSchedules(system: system, from: from, to: to, date: date, after: after, perPage: limit)
    }
}
