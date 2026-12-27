import Foundation

/// 台鐵或高鐵桌面小工具的狀態，key 前綴依鐵路系統（ADR-0005）。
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
    private var queryRequestKey: String { "\(system.prefix)_widget_query_request" }

    /// 沒存過或認不得的選站模式都算選站畫面關著。
    func load() -> RailwayWidgetState {
        RailwayWidgetState(
            route: loadRoute(),
            pickerMode: defaults?.string(forKey: pickerModeKey).flatMap(StationPickerMode.init(rawValue:)),
            schedules: loadSchedules(),
            lastError: defaults?.string(forKey: lastErrorKey),
            lastUpdate: defaults?.string(forKey: lastUpdateKey)
        )
    }

    /// 讀出目前的狀態、改完，把有變的部分寫回去。
    /// 只寫有變的 key：同時進行的另一個操作剛寫下的其他部分不會被蓋掉。
    func update(_ change: (inout RailwayWidgetState) -> Void) {
        let before = load()
        var state = before
        change(&state)
        if state.route != before.route {
            defaults?.set(state.route.flatMap(Self.encode), forKey: routeKey)
        }
        if state.pickerMode != before.pickerMode {
            // 關著時存 "none"，跟舊版存的字串一致。
            defaults?.set(state.pickerMode?.rawValue ?? "none", forKey: pickerModeKey)
        }
        if state.schedules != before.schedules {
            let schedules = state.schedules.map {
                ["dep": $0.departureTime, "arr": $0.arrivalTime, "type": $0.trainType, "num": $0.trainNumber]
            }
            defaults?.set(try? JSONSerialization.data(withJSONObject: schedules), forKey: schedulesKey)
        }
        if state.lastError != before.lastError {
            defaults?.set(state.lastError, forKey: lastErrorKey)
        }
        if state.lastUpdate != before.lastUpdate {
            defaults?.set(state.lastUpdate, forKey: lastUpdateKey)
        }
    }

    /// 記下這是最後一次發出的查詢，回傳它的識別碼。
    func beginQuery() -> String {
        let id = UUID().uuidString
        defaults?.set(id, forKey: queryRequestKey)
        return id
    }

    func isLatestQuery(_ id: String) -> Bool {
        defaults?.string(forKey: queryRequestKey) == id
    }

    private static func encode(_ route: WidgetRoute) -> String? {
        (try? JSONEncoder().encode(route)).flatMap { String(data: $0, encoding: .utf8) }
    }

    private func loadRoute() -> WidgetRoute? {
        guard
            let json = defaults?.string(forKey: routeKey),
            let data = json.data(using: .utf8)
        else { return nil }
        return try? JSONDecoder().decode(WidgetRoute.self, from: data)
    }

    private func loadSchedules() -> [TrainSchedule] {
        guard
            let data = defaults?.data(forKey: schedulesKey),
            let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: String]]
        else { return [] }
        return arr.compactMap { d in
            guard let dep = d["dep"], let arr = d["arr"],
                  let type_ = d["type"], let num = d["num"] else { return nil }
            return TrainSchedule(departureTime: dep, arrivalTime: arr, trainType: type_, trainNumber: num)
        }
    }
}
