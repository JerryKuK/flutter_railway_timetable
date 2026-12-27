import Foundation

struct AppGroupDataSource {
    private let suiteName: String
    private let system: RailwaySystem

    init(system: RailwaySystem, suiteName: String = AppGroup.id) {
        self.system = system
        self.suiteName = suiteName
    }

    private var defaults: UserDefaults? { UserDefaults(suiteName: suiteName) }

    private var routeKey: String { "\(system.prefix)_widget_route" }
    private var pickerModeKey: String { "\(system.prefix)_widget_picker_mode" }
    private var schedulesKey: String { "\(system.prefix)_widget_schedules" }
    private var lastErrorKey: String { "\(system.prefix)_widget_last_error" }
    private var lastUpdateKey: String { "\(system.prefix)_widget_last_update" }

    // MARK: - Route
    func loadRoute() -> WidgetRoute? {
        guard
            let json = defaults?.string(forKey: routeKey),
            let data = json.data(using: .utf8)
        else { return nil }
        return try? JSONDecoder().decode(WidgetRoute.self, from: data)
    }

    func saveRoute(_ route: WidgetRoute) {
        guard let data = try? JSONEncoder().encode(route) else { return }
        defaults?.set(String(data: data, encoding: .utf8), forKey: routeKey)
    }

    // MARK: - Picker Mode
    func loadPickerMode() -> String {
        defaults?.string(forKey: pickerModeKey) ?? "none"
    }

    func savePickerMode(_ mode: String) {
        defaults?.set(mode, forKey: pickerModeKey)
    }

    // MARK: - Last Error (nil = no error)
    func saveLastError(_ msg: String?) {
        if let msg { defaults?.set(msg, forKey: lastErrorKey) }
        else { defaults?.removeObject(forKey: lastErrorKey) }
    }

    func loadLastError() -> String? {
        defaults?.string(forKey: lastErrorKey)
    }

    // MARK: - Schedules (written by RefreshTimetableIntent, read by timeline provider)
    func saveSchedules(_ schedules: [TrainSchedule]) {
        let entries = schedules.map {
            ["dep": $0.departureTime, "arr": $0.arrivalTime, "type": $0.trainType, "num": $0.trainNumber]
        }
        defaults?.set(try? JSONSerialization.data(withJSONObject: entries), forKey: schedulesKey)
    }

    func loadSchedules() -> [TrainSchedule] {
        guard
            let data = defaults?.data(forKey: schedulesKey),
            let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: String]]
        else { return [] }
        return arr.compactMap { d in
            guard let dep = d["dep"], let arr = d["arr"],
                  let type_ = d["type"], let num = d["num"] else { return nil }
            return TrainSchedule(departureTime: dep, arrivalTime: arr, trainType: type_, trainNumber: num, fare: 0)
        }
    }

    // MARK: - Last Update (nil = never refreshed)
    // Independent from TimelineEntry.date so picker / failure paths don't mutate the displayed time.
    func saveLastUpdate(_ time: String) {
        defaults?.set(time, forKey: lastUpdateKey)
    }

    func loadLastUpdate() -> String? {
        defaults?.string(forKey: lastUpdateKey)
    }

    // MARK: - Refresh result batches
    // lastUpdate is written only on success; saveRefreshError omits it so the footer time
    // only changes after a real fetch.
    func saveRefreshResult(route: WidgetRoute, schedules: [TrainSchedule], lastUpdate: String) {
        saveRoute(route)
        saveSchedules(schedules)
        saveLastUpdate(lastUpdate)
        saveLastError(nil)
    }

    func saveRefreshError(_ message: String) {
        saveSchedules([])
        saveLastError(message)
    }
}

/// 轉乘小工具的狀態，key 前綴 `transfer_widget_`，與台鐵、高鐵的 key 互不重疊（ADR-0005）。
struct TransferWidgetDataSource {
    private static let routeKey = "transfer_widget_route"
    private static let pickerModeKey = "transfer_widget_picker_mode"

    private let suiteName: String

    init(suiteName: String = AppGroup.id) {
        self.suiteName = suiteName
    }

    private var defaults: UserDefaults? { UserDefaults(suiteName: suiteName) }

    /// 沒存過時是一開始的路線：台鐵轉乘高鐵，三站都還沒選。
    func loadRoute() -> TransferRoute {
        guard
            let data = defaults?.data(forKey: Self.routeKey),
            let route = try? JSONDecoder().decode(TransferRoute.self, from: data)
        else { return TransferRoute() }
        return route
    }

    func saveRoute(_ route: TransferRoute) {
        guard let data = try? JSONEncoder().encode(route) else { return }
        defaults?.set(data, forKey: Self.routeKey)
    }

    /// nil 表示選站畫面沒有開著。
    func loadPickerMode() -> TransferPickerMode? {
        defaults?.string(forKey: Self.pickerModeKey).flatMap(TransferPickerMode.init(rawValue:))
    }

    func savePickerMode(_ mode: TransferPickerMode?) {
        defaults?.set(mode?.rawValue, forKey: Self.pickerModeKey)
    }
}
