import Foundation

/// 轉乘小工具的狀態，key 前綴 `transfer_widget_`，與台鐵、高鐵的 key 互不重疊（ADR-0005）。
struct TransferWidgetDataSource {
    private static let routeKey = "transfer_widget_route"
    private static let pickerModeKey = "transfer_widget_picker_mode"
    private static let transferStationsKey = "transfer_widget_transfer_stations"
    private static let transferStationsErrorKey = "transfer_widget_transfer_stations_error"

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
}
