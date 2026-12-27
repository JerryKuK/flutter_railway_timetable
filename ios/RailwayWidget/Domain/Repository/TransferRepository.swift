import Foundation

protocol TransferRepository {
    /// 可以轉乘的車站，順序照後端。
    func getTransferStations() async throws -> [TransferStation]
}
