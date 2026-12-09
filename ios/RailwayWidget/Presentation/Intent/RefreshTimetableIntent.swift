import AppIntents
import WidgetKit

struct RefreshTimetableIntent: AppIntent {
    static var title: LocalizedStringResource = "查詢時刻表（台鐵）"
    static var description = IntentDescription("重新查詢最新台鐵列車班次")

    func perform() async throws -> some IntentResult {
        let ds = AppGroupDataSource(system: .tr)
        let route = ds.loadRoute() ?? RailwayWidgetEntry.trPlaceholderRoute

        do {
            let repo = try TrainScheduleRepositoryImpl.make()
            let schedules = try await GetNextTrainsUseCase(repository: repo).execute(
                from: route.fromId, to: route.toId, system: route.system
            )
            ds.saveRefreshResult(route: route, schedules: schedules, lastUpdate: TaipeiClock.nowTime())
        } catch {
            ds.recordFetchError(error)
        }

        WidgetCenter.shared.reloadTimelines(ofKind: "RailwayWidget")
        return .result()
    }
}

