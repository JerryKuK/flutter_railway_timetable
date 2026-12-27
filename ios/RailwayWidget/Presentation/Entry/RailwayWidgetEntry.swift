import WidgetKit
import Foundation

struct RailwayWidgetEntry: TimelineEntry {
    let date: Date
    let route: WidgetRoute
    let schedules: [TrainSchedule]
    let pickerMode: String   // "none" | "from" | "to"
    let lastError: String?   // nil = no error
    let pickerStations: [PickerStation]  // ordered station list for the picker, sourced from SQLite
    let lastUpdate: String?  // nil = never refreshed; otherwise "HH:mm" Asia/Taipei of the last successful API fetch

    /// 錯誤狀態要顯示的字樣：認得的錯誤碼換成說明，其餘一律是查詢失敗。
    var errorMessage: String? {
        switch lastError {
        case nil:                             return nil
        case WidgetErrorCode.noBaseUrl:       return "請先開啟 App"
        case WidgetErrorCode.dateUnavailable: return "這天的時刻表尚未提供"
        default:                              return "查詢失敗，請稍後再試"
        }
    }

    static let trPlaceholderRoute = WidgetRoute(
        system: .tr, fromId: "1000", fromName: "臺北", toId: "4400", toName: "高雄"
    )

    static let hsrPlaceholderRoute = WidgetRoute(
        system: .hsr, fromId: "1000", fromName: "臺北", toId: "1070", toName: "左營"
    )

    static var trPlaceholder: RailwayWidgetEntry {
        RailwayWidgetEntry(
            date: Date(),
            route: trPlaceholderRoute,
            schedules: [],
            pickerMode: "none",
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
            pickerMode: "none",
            lastError: nil,
            pickerStations: PickerStationDefaults.stations(for: "HSR"),
            lastUpdate: nil
        )
    }
}

// MARK: - 轉乘

/// 轉乘小工具各個操作的主體；AppIntent 只負責呼叫這裡並要求重畫。
struct TransferWidgetActions {
    let store: TransferWidgetDataSource

    func openPicker(_ mode: TransferPickerMode) {
        store.savePickerMode(mode)
    }

    func closePicker() {
        store.savePickerMode(nil)
    }

    /// 選站畫面已經關閉時（例如連點兩下）不做任何事。
    func selectEndStation(_ station: TransferSideStation) {
        guard let mode = store.loadPickerMode() else { return }
        var route = store.loadRoute()
        switch mode {
        case .departure: route.departure = station
        case .arrival: route.arrival = station
        }
        store.saveRoute(route)
        store.savePickerMode(nil)
    }

    func reverse() {
        store.saveRoute(store.loadRoute().reversed)
    }
}

struct TransferWidgetEntry: TimelineEntry {
    /// 小工具同一時間只顯示其中一個畫面。
    enum Screen: Equatable {
        case picker(TransferPickerMode)
        case unset
    }

    let date: Date
    let route: TransferRoute
    let pickerMode: TransferPickerMode?  // nil = 選站畫面沒有開著
    let pickerStations: [PickerStation]

    var screen: Screen {
        if let pickerMode { return .picker(pickerMode) }
        return .unset
    }

    static var placeholder: TransferWidgetEntry {
        TransferWidgetEntry(date: Date(), route: TransferRoute(), pickerMode: nil, pickerStations: [])
    }
}
