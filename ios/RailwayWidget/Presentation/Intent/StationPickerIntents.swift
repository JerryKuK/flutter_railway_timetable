import AppIntents
import WidgetKit

// 在小工具裡直接開選站畫面，不開啟 App
struct ShowPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "選擇車站（台鐵）"
    @Parameter(title: "Mode") var mode: String  // "from" 或 "to"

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

// 點選一個車站膠囊：車站代碼直接帶進來，不必再查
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

// 關閉選站畫面，不換車站
struct DismissPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "關閉選站（台鐵）"

    func perform() async throws -> some IntentResult {
        RailwayWidgetActions(system: .tr).closePicker()
        WidgetCenter.shared.reloadTimelines(ofKind: "RailwayWidget")
        return .result()
    }
}
