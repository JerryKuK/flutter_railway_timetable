import AppIntents
import WidgetKit

// Show inline station picker within the widget (no app launch)
struct ShowPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "選擇車站（台鐵）"
    @Parameter(title: "Mode") var mode: String  // "from" or "to"

    init() { self.mode = "from" }
    init(mode: StationPickerMode) { self.mode = mode.rawValue }

    func perform() async throws -> some IntentResult {
        if let mode = StationPickerMode(rawValue: mode) {
            RailwayWidgetActions(system: .tr).openPicker(mode)
        }
        WidgetCenter.shared.reloadTimelines(ofKind: "RailwayWidget")
        return .result()
    }
}

// Select a station chip — stationId is passed directly, no lookup needed
struct SelectStationIntent: AppIntent {
    static var title: LocalizedStringResource = "設定車站（台鐵）"
    @Parameter(title: "Station Name") var stationName: String
    @Parameter(title: "Station ID") var stationId: String

    init() { self.stationName = ""; self.stationId = "" }
    init(stationName: String, stationId: String) {
        self.stationName = stationName
        self.stationId = stationId
    }

    func perform() async throws -> some IntentResult {
        RailwayWidgetActions(system: .tr).selectStation(RouteStation(id: stationId, name: stationName))
        WidgetCenter.shared.reloadTimelines(ofKind: "RailwayWidget")
        return .result()
    }
}

// Close picker without changing station
struct DismissPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "關閉選站（台鐵）"

    func perform() async throws -> some IntentResult {
        RailwayWidgetActions(system: .tr).closePicker()
        WidgetCenter.shared.reloadTimelines(ofKind: "RailwayWidget")
        return .result()
    }
}
