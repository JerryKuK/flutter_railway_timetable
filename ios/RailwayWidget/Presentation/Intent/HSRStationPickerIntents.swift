import AppIntents
import WidgetKit

// 在高鐵小工具裡直接開選站畫面，不開啟 App
struct HSRShowPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "選擇車站（高鐵）"
    @Parameter(title: "Mode") var mode: String  // "from" 或 "to"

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

// 點選一個高鐵車站膠囊：車站代碼直接帶進來，不必再查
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

// 關閉高鐵的選站畫面，不換車站
struct HSRDismissPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "關閉選站（高鐵）"

    func perform() async throws -> some IntentResult {
        RailwayWidgetActions(system: .hsr).closePicker()
        WidgetCenter.shared.reloadTimelines(ofKind: "HSRWidget")
        return .result()
    }
}
