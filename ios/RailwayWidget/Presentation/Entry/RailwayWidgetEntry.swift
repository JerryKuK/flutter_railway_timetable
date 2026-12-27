import WidgetKit
import Foundation

struct RailwayWidgetEntry: TimelineEntry {
    let date: Date
    let route: WidgetRoute
    let schedules: [TrainSchedule]
    let pickerMode: StationPickerMode?   // nil = 選站畫面關著
    let lastError: String?   // nil = no error
    let pickerStations: [PickerStation]  // ordered station list for the picker, sourced from SQLite
    let lastUpdate: String?  // nil = never refreshed; otherwise "HH:mm" Asia/Taipei of the last successful API fetch

    /// 錯誤狀態要顯示的字樣。
    var errorMessage: String? { lastError.map(WidgetErrorCode.message(for:)) }

    static let trPlaceholderRoute = WidgetRoute(
        system: .tr, fromId: "1000", fromName: "臺北", toId: "4400", toName: "高雄"
    )

    static let hsrPlaceholderRoute = WidgetRoute(
        system: .hsr, fromId: "1000", fromName: "臺北", toId: "1070", toName: "左營"
    )

    /// 還沒選過車站時用的預設路線。
    static func placeholderRoute(for system: RailwaySystem) -> WidgetRoute {
        switch system {
        case .tr: return trPlaceholderRoute
        case .hsr: return hsrPlaceholderRoute
        }
    }

    static var trPlaceholder: RailwayWidgetEntry {
        RailwayWidgetEntry(
            date: Date(),
            route: trPlaceholderRoute,
            schedules: [],
            pickerMode: nil,
            lastError: nil,
            pickerStations: PickerStationDefaults.stations(for: "TR"),
            lastUpdate: nil
        )
    }

    static var hsrPlaceholder: RailwayWidgetEntry {
        RailwayWidgetEntry(
            date: Date(),
            route: hsrPlaceholderRoute,
            schedules: [],
            pickerMode: nil,
            lastError: nil,
            pickerStations: PickerStationDefaults.stations(for: "HSR"),
            lastUpdate: nil
        )
    }
}
