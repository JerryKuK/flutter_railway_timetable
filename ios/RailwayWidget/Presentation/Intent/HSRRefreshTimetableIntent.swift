import AppIntents
import WidgetKit

struct HSRRefreshTimetableIntent: AppIntent {
    static var title: LocalizedStringResource = "查詢時刻表（高鐵）"
    static var description = IntentDescription("重新查詢最新台灣高鐵列車班次")

    func perform() async throws -> some IntentResult {
        await RailwayWidgetActions(system: .hsr).refresh()
        WidgetCenter.shared.reloadTimelines(ofKind: "HSRWidget")
        return .result()
    }
}
