import AppIntents
import WidgetKit

// Show inline station picker within the HSR widget (no app launch)
struct HSRShowPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "選擇車站（高鐵）"
    @Parameter(title: "Mode") var mode: String  // "from" or "to"

    init() { self.mode = "from" }
    init(mode: StationPickerMode) { self.mode = mode.rawValue }

    func perform() async throws -> some IntentResult {
        if let mode = StationPickerMode(rawValue: mode) {
            RailwayWidgetActions(system: .hsr).openPicker(mode)
        }
        WidgetCenter.shared.reloadTimelines(ofKind: "HSRWidget")
        return .result()
    }
}

// Select a HSR station chip — stationId is passed directly, no lookup needed
struct HSRSelectStationIntent: AppIntent {
    static var title: LocalizedStringResource = "設定車站（高鐵）"
    @Parameter(title: "Station Name") var stationName: String
    @Parameter(title: "Station ID") var stationId: String

    init() { self.stationName = ""; self.stationId = "" }
    init(stationName: String, stationId: String) {
        self.stationName = stationName
        self.stationId = stationId
    }

    func perform() async throws -> some IntentResult {
        RailwayWidgetActions(system: .hsr).selectStation(RouteStation(id: stationId, name: stationName))
        WidgetCenter.shared.reloadTimelines(ofKind: "HSRWidget")
        return .result()
    }
}

// Close HSR picker without changing station
struct HSRDismissPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "關閉選站（高鐵）"

    func perform() async throws -> some IntentResult {
        RailwayWidgetActions(system: .hsr).closePicker()
        WidgetCenter.shared.reloadTimelines(ofKind: "HSRWidget")
        return .result()
    }
}
