import AppIntents
import WidgetKit

struct HSRRefreshTimetableIntent: AppIntent {
    static var title: LocalizedStringResource = "查詢時刻表（高鐵）"
    static var description = IntentDescription("重新查詢最新台灣高鐵列車班次")

    func perform() async throws -> some IntentResult {
        let ds = AppGroupDataSource(system: .hsr)
        let route = ds.loadRoute() ?? RailwayWidgetEntry.hsrPlaceholderRoute

        do {
            let repo = try TrainScheduleRepositoryImpl.make()
            let schedules = try await GetNextTrainsUseCase(repository: repo).execute(
                from: route.fromId, to: route.toId, system: .hsr
            )
            ds.saveRefreshResult(route: route, schedules: schedules, lastUpdate: TaipeiClock.nowTime())
        } catch {
            ds.recordFetchError(error)
        }

        WidgetCenter.shared.reloadTimelines(ofKind: "HSRWidget")
        return .result()
    }
}
