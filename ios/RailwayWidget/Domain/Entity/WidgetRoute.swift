import Foundation

enum RailwaySystem: String, Codable {
    case tr = "TR"
    case hsr = "HSR"

    var prefix: String {
        switch self {
        case .tr: return "tr"
        case .hsr: return "hsr"
        }
    }
}

/// 選站畫面正在選的是出發站還是到達站；存進 App Group 的字串就是 rawValue。
enum StationPickerMode: String {
    case from
    case to
}

/// 路線上的一個車站：代碼與站名。
struct RouteStation: Equatable {
    let id: String
    let name: String
}

struct WidgetRoute: Codable, Equatable {
    let system: RailwaySystem
    let fromId: String
    let fromName: String
    let toId: String
    let toName: String

    /// 換掉出發站或到達站，另一站不變。
    func replacing(_ end: StationPickerMode, with station: RouteStation) -> WidgetRoute {
        switch end {
        case .from:
            return WidgetRoute(system: system, fromId: station.id, fromName: station.name, toId: toId, toName: toName)
        case .to:
            return WidgetRoute(system: system, fromId: fromId, fromName: fromName, toId: station.id, toName: station.name)
        }
    }
}

/// 台鐵或高鐵桌面小工具存下來的狀態。
struct RailwayWidgetState: Equatable {
    var route: WidgetRoute?  // nil = 還沒選過車站
    var pickerMode: StationPickerMode?  // nil = 選站畫面關著
    var schedules: [TrainSchedule] = []
    var lastError: String?  // WidgetErrorCode；nil = 上次沒有失敗
    var lastUpdate: String?  // 上次成功取到班次的 HH:mm；nil = 從沒成功過

    /// 換車站：清掉舊路線的班次（ADR-0004）與錯誤；更新時間不動。
    mutating func changeRoute(to route: WidgetRoute) {
        self.route = route
        schedules = []
        lastError = nil
    }
}
