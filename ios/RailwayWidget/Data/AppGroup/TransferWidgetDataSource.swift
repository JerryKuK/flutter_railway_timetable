import Foundation

/// 轉乘小工具的狀態，key 前綴 `transfer_widget_`，與台鐵、高鐵的 key 互不重疊（ADR-0005）。
struct TransferWidgetDataSource {
    private static let routeKey = "transfer_widget_route"
    private static let pickerModeKey = "transfer_widget_picker_mode"
    private static let inRouteSetupKey = "transfer_widget_in_route_setup"
    private static let transferStationsKey = "transfer_widget_transfer_stations"
    private static let transferStationsErrorKey = "transfer_widget_transfer_stations_error"
    private static let searchResultKey = "transfer_widget_search_result"
    private static let searchErrorKey = "transfer_widget_last_error"
    private static let lastUpdateKey = "transfer_widget_last_update"
    private static let searchRequestKey = "transfer_widget_search_request"
    private static let transferStationsRequestKey = "transfer_widget_transfer_stations_request"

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

    /// 按了「設定」還沒按「顯示班次」；這段期間不取班次。
    func loadIsInRouteSetup() -> Bool {
        defaults?.bool(forKey: Self.inRouteSetupKey) ?? false
    }

    func saveIsInRouteSetup(_ isInRouteSetup: Bool) {
        defaults?.set(isInRouteSetup, forKey: Self.inRouteSetupKey)
    }

    /// 上次取到的轉乘站清單；沒取到過是空的。
    func loadTransferStations() -> [TransferStation] {
        guard let data = defaults?.data(forKey: Self.transferStationsKey) else { return [] }
        return (try? JSONDecoder().decode([TransferStation].self, from: data)) ?? []
    }

    func saveTransferStations(_ stations: [TransferStation]) {
        guard let data = try? JSONEncoder().encode(stations) else { return }
        defaults?.set(data, forKey: Self.transferStationsKey)
    }

    func loadTransferStationsError() -> TransferStationsError? {
        defaults?.string(forKey: Self.transferStationsErrorKey).flatMap(TransferStationsError.init(rawValue:))
    }

    func saveTransferStationsError(_ error: TransferStationsError?) {
        defaults?.set(error?.rawValue, forKey: Self.transferStationsErrorKey)
    }

    /// 記下這是最後一次發出的取清單，回傳它的識別碼。
    func beginTransferStationsRequest() -> String { begin(Self.transferStationsRequestKey) }

    func isLatestTransferStationsRequest(_ id: String) -> Bool {
        defaults?.string(forKey: Self.transferStationsRequestKey) == id
    }

    private func begin(_ key: String) -> String {
        let id = UUID().uuidString
        defaults?.set(id, forKey: key)
        return id
    }

    // MARK: - 班次

    /// 記下這是最後一次發出的取班次，回傳它的識別碼。
    func beginSearchRequest() -> String { begin(Self.searchRequestKey) }

    func isLatestSearchRequest(_ id: String) -> Bool {
        defaults?.string(forKey: Self.searchRequestKey) == id
    }

    /// 目前路線上次取到的行程或查不到的種類；nil 是還沒取到。
    func loadSearchResult() -> TransferSearchResult? {
        guard let data = defaults?.data(forKey: Self.searchResultKey) else { return nil }
        return try? JSONDecoder().decode(TransferSearchResult.self, from: data)
    }

    /// 取班次成功：寫入結果與更新時間，清掉錯誤。
    func saveSearchResult(_ result: TransferSearchResult, lastUpdate: String) {
        guard let data = try? JSONEncoder().encode(result) else { return }
        defaults?.set(data, forKey: Self.searchResultKey)
        defaults?.set(lastUpdate, forKey: Self.lastUpdateKey)
        defaults?.removeObject(forKey: Self.searchErrorKey)
    }

    /// `WidgetErrorCode` 的錯誤碼；nil 是上次沒有失敗。
    func loadSearchError() -> String? {
        defaults?.string(forKey: Self.searchErrorKey)
    }

    /// 取班次失敗：只寫錯誤碼，存著的行程與更新時間不變。
    func saveSearchError(_ code: String) {
        defaults?.set(code, forKey: Self.searchErrorKey)
    }

    /// 上次成功取到班次的時間，HH:mm（ADR-0006）；nil 是從沒成功過。
    func loadLastUpdate() -> String? {
        defaults?.string(forKey: Self.lastUpdateKey)
    }

    /// 換路線：清掉屬於舊路線的結果與錯誤，更新時間保留；路線不完整就離開路線設定。
    func changeRoute(to route: TransferRoute) {
        saveRoute(route)
        defaults?.removeObject(forKey: Self.searchResultKey)
        defaults?.removeObject(forKey: Self.searchErrorKey)
        if !route.isComplete { saveIsInRouteSetup(false) }
    }
}
