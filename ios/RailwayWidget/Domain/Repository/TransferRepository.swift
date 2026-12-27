import Foundation

protocol TransferRepository {
    /// 可以轉乘的車站，順序照後端。
    func getTransferStations() async throws -> [TransferStation]

    /// `via` 是轉乘站在第一段那一側的代碼；`after` 為 nil 時從當天最早的班次開始。
    func getTransferTrains(
        direction: TransferDirection, from: String, via: String, to: String, date: String, after: String?
    ) async throws -> [TransferTrain]
}
