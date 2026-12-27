import Foundation

/// 轉乘方向：先搭哪個鐵路系統、再搭哪個。
enum TransferDirection: String, Codable {
    case traToThsr = "TRA_TO_THSR"
    case thsrToTra = "THSR_TO_TRA"

    /// 第一段的鐵路系統。
    var first: RailwaySystem { self == .traToThsr ? .tr : .hsr }
    /// 第二段的鐵路系統。
    var second: RailwaySystem { self == .traToThsr ? .hsr : .tr }

    var reversed: TransferDirection { self == .traToThsr ? .thsrToTra : .traToThsr }
}

/// 轉乘路線上某個鐵路系統的一個車站。兩個鐵路系統的代碼會撞號，屬於哪一側由所在的欄位決定。
struct TransferSideStation: Codable, Equatable {
    let stationId: String
    let name: String
}

/// 轉乘站：可以互相轉乘的一對車站，台鐵一個、高鐵一個。
struct TransferStation: Codable, Equatable {
    let tra: TransferSideStation
    let thsr: TransferSideStation

    /// 這一對在某個鐵路系統那一側的車站。
    func side(_ system: RailwaySystem) -> TransferSideStation {
        system == .tr ? tra : thsr
    }
}

/// 轉乘小工具的路線；車站是 nil 表示還沒選。
struct TransferRoute: Codable, Equatable {
    var direction: TransferDirection = .traToThsr
    var departure: TransferSideStation?
    var transfer: TransferStation?
    var arrival: TransferSideStation?

    /// 三站都選了。
    var isComplete: Bool { departure != nil && transfer != nil && arrival != nil }

    /// 選站畫面要列哪個鐵路系統的車站；選轉乘站時兩個都有，所以是 nil。
    func system(for mode: TransferPickerMode) -> RailwaySystem? {
        switch mode {
        case .departure: return direction.first
        case .arrival:   return direction.second
        case .transfer:  return nil
        }
    }

    /// 換轉乘站：出發站或到達站正好是新的那一對在同一側的車站時，清成還沒選。
    func withTransfer(_ station: TransferStation) -> TransferRoute {
        var route = self
        route.transfer = station
        if departure?.stationId == station.side(direction.first).stationId { route.departure = nil }
        if arrival?.stationId == station.side(direction.second).stationId { route.arrival = nil }
        return route
    }

    /// 反向：轉乘方向切換、出發站與到達站互換、轉乘站不變。
    var reversed: TransferRoute {
        TransferRoute(direction: direction.reversed, departure: arrival, transfer: transfer, arrival: departure)
    }
}

/// 選站畫面正在選哪一站。
enum TransferPickerMode: String {
    case departure
    case arrival
    case transfer
}

/// 轉乘站清單沒有東西可以選的原因。
enum TransferStationsError: String {
    case noBaseUrl
    case loadFailed
}
