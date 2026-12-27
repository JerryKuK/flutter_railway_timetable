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

    /// 換車站：存下新路線並清空舊路線的班次（ADR-0004）；錯誤與最後更新時間不動。
    func changeRoute(to route: WidgetRoute) {
        saveRoute(route)
        saveSchedules([])
    }

    // MARK: - Picker Mode
    /// nil 是選站畫面關著；沒存過或認不得的字串也算關著。
    func loadPickerMode() -> StationPickerMode? {
        defaults?.string(forKey: pickerModeKey).flatMap(StationPickerMode.init(rawValue:))
    }

    /// 關著時存 "none"，跟舊版存的字串一致。
    func savePickerMode(_ mode: StationPickerMode?) {
        defaults?.set(mode?.rawValue ?? "none", forKey: pickerModeKey)
    }

    // MARK: - Last Error (nil = no error)
    func saveLastError(_ msg: String?) {
        if let msg { defaults?.set(msg, forKey: lastErrorKey) }
        else { defaults?.removeObject(forKey: lastErrorKey) }
    }

    func loadLastError() -> String? {
        defaults?.string(forKey: lastErrorKey)
    }

    // MARK: - Schedules (written by RailwayWidgetActions, read by timeline provider)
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
    // 路線不在這裡寫：等連線時旅客可能已經換了車站。
    func saveRefreshResult(schedules: [TrainSchedule], lastUpdate: String) {
        saveSchedules(schedules)
        saveLastUpdate(lastUpdate)
        saveLastError(nil)
    }

    func saveRefreshError(_ message: String) {
        saveSchedules([])
        saveLastError(message)
    }
}
