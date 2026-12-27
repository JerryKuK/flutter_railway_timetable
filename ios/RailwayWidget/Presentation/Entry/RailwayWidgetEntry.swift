import WidgetKit
import Foundation

/// 班次畫面的內容。
struct RailwayTimetable: Equatable {
    /// 路線下面那一塊。
    enum Content: Equatable {
        /// 接下來的班次，最多兩班。
        case trains([TrainSchedule])
        case error(String)
        case hint(String)
    }

    let fromName: String
    let toName: String
    let dateLabel: String
    let content: Content
    let updateLabel: String?  // nil = 從沒成功取到過班次，不顯示
}

extension RailwaySystem {
    /// 選站畫面排得下的車站數：兩排，台鐵每排 5 個、高鐵每排 6 個。
    var pickerStationCount: Int {
        switch self {
        case .tr: return 10
        case .hsr: return 12
        }
    }
}

/// 選站畫面上的一個膠囊。
struct RailwayStationOption: Equatable {
    let station: PickerStation
    let isSelected: Bool
}

/// 選站畫面的內容。
struct RailwayStationPicker: Equatable {
    let title: String
    let options: [RailwayStationOption]
    /// 頁尾的另一站：「到達」或「出發」，後面接站名。
    let otherLabel: String
    let otherName: String
}

struct RailwayWidgetEntry: TimelineEntry {
    private static let maxTrains = 2

    /// 小工具同一時間只顯示其中一個畫面。
    enum Screen: Equatable {
        case picker(RailwayStationPicker)
        case timetable(RailwayTimetable)
    }

    let date: Date
    let system: RailwaySystem
    let state: RailwayWidgetState
    let pickerStations: [PickerStation]  // 選站畫面依序列出的車站，來自 SQLite

    /// 還沒選過車站時是預設路線。
    private var route: WidgetRoute { state.route ?? Self.placeholderRoute(for: system) }

    var screen: Screen {
        if let pickerMode = state.pickerMode { return .picker(picker(for: pickerMode)) }
        return .timetable(timetable)
    }

    private func picker(for mode: StationPickerMode) -> RailwayStationPicker {
        let isDeparture = mode == .from
        let selectedName = isDeparture ? route.fromName : route.toName
        return RailwayStationPicker(
            title: isDeparture ? "選擇出發站" : "選擇到達站",
            options: pickerStations.prefix(system.pickerStationCount).map {
                RailwayStationOption(station: $0, isSelected: $0.name == selectedName)
            },
            otherLabel: isDeparture ? "到達" : "出發",
            otherName: isDeparture ? route.toName : route.fromName
        )
    }

    private var timetable: RailwayTimetable {
        let content: RailwayTimetable.Content
        if !state.schedules.isEmpty {
            content = .trains(Array(state.schedules.prefix(Self.maxTrains)))
        } else if let lastError = state.lastError {
            content = .error(WidgetErrorCode.message(for: lastError))
        } else {
            content = .hint("點右上角查詢取得班次")
        }
        return RailwayTimetable(
            fromName: route.fromName, toName: route.toName, dateLabel: TaipeiClock.monthDayWeekday(date), content: content,
            updateLabel: state.lastUpdate.map { "更新於 \($0)" }
        )
    }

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
            date: Date(), system: .tr, state: RailwayWidgetState(),
            pickerStations: PickerStationDefaults.stations(for: "TR")
        )
    }

    static var hsrPlaceholder: RailwayWidgetEntry {
        RailwayWidgetEntry(
            date: Date(), system: .hsr, state: RailwayWidgetState(),
            pickerStations: PickerStationDefaults.stations(for: "HSR")
        )
    }
}
