import Foundation

/// 第一段的一班車，與到轉乘站後接得上的第二段；可能一班都沒有。
struct TransferTrain: Equatable {
    let firstLeg: TrainSchedule
    let connections: [TransferConnection]
}

struct TransferConnection: Equatable {
    let secondLeg: TrainSchedule
    /// 後端算好的轉乘分鐘數。
    let transferMinutes: Int
    /// 後端算好的全程分鐘數。
    let totalMinutes: Int
}

/// 小工具要顯示的一趟行程。
struct TransferJourney: Codable, Equatable {
    let firstLeg: TrainSchedule
    let secondLeg: TrainSchedule
    let transferMinutes: Int
    let totalMinutes: Int
    /// 營運日：查詢的那一天，yyyy-MM-dd。
    let serviceDate: String
}

/// 查詢成功但沒有行程可以顯示的原因。
enum TransferNotFound: String, Codable {
    /// 有第一段，但都沒有接得上的第二段。
    case noConnection
    /// 今天與隔天都沒有第一段。
    case noTrains
}

/// 取班次成功的結果。
enum TransferSearchResult: Codable, Equatable {
    case journey(TransferJourney)
    case notFound(TransferNotFound)
}
