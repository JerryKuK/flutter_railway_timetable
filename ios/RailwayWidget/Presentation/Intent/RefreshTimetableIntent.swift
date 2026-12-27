import AppIntents
import WidgetKit

struct RefreshTimetableIntent: AppIntent {
    static var title: LocalizedStringResource = "查詢時刻表（台鐵）"
    static var description = IntentDescription("重新查詢最新台鐵列車班次")

    func perform() async throws -> some IntentResult {
        await RailwayWidgetActions(system: .tr).refresh()
        WidgetCenter.shared.reloadTimelines(ofKind: "RailwayWidget")
        return .result()
    }
}

