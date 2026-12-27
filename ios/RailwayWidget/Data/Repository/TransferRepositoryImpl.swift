import Foundation

struct TransferRepositoryImpl: TransferRepository {
    private let apiClient: BackendAPIClient

    /// 後端網址從 App Group 讀；還沒開過 App（沒有或是空字串）時丟出 `MissingBaseURLError`，不發出任何請求。
    static func make(store: ApiBaseUrlStore, transport: @escaping BackendAPIClient.Transport) throws -> TransferRepositoryImpl {
        guard let baseURL = store.load(), !baseURL.isEmpty else { throw MissingBaseURLError() }
        return TransferRepositoryImpl(apiClient: BackendAPIClient(baseURL: baseURL, transport: transport))
    }

    init(apiClient: BackendAPIClient) {
        self.apiClient = apiClient
    }

    func getTransferStations() async throws -> [TransferStation] {
        try await apiClient.fetchTransferStations()
    }

    func getTransferTrains(
        direction: TransferDirection, from: String, via: String, to: String, date: String, after: String?
    ) async throws -> [TransferTrain] {
        try await apiClient.fetchTransferTrains(direction: direction, from: from, via: via, to: to, date: date, after: after)
    }
}
