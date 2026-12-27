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

struct WidgetRoute: Codable, Equatable {
    let system: RailwaySystem
    let fromId: String
    let fromName: String
    let toId: String
    let toName: String
}
