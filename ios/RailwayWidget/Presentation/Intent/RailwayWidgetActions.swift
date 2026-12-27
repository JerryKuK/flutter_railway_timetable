import Foundation

/// 台鐵／高鐵小工具各個操作的主體，以鐵路系統建立；AppIntent 只負責呼叫這裡並要求重畫。
struct RailwayWidgetActions {
    let system: RailwaySystem
    var suiteName = AppGroup.id
    var transport: BackendAPIClient.Transport = BackendAPIClient.urlSession
    var now: () -> Date = { Date() }

    private var store: AppGroupDataSource { AppGroupDataSource(system: system, suiteName: suiteName) }

    func openPicker(_ mode: StationPickerMode) {
        store.update { $0.pickerMode = mode }
    }

    func closePicker() {
        store.update { $0.pickerMode = nil }
    }

    /// 還沒選過車站時用預設路線。
    private func route(in state: RailwayWidgetState) -> WidgetRoute {
        state.route ?? RailwayWidgetEntry.placeholderRoute(for: system)
    }

    /// 選站畫面已經關著時（例如連點兩下）不做任何事。
    func selectStation(_ station: RouteStation) {
        store.update { state in
            guard let mode = state.pickerMode else { return }
            state.changeRoute(to: route(in: state).replacing(mode, with: station))
            state.pickerMode = nil
        }
    }

    private var baseUrlStore: ApiBaseUrlStore { ApiBaseUrlStore(suiteName: suiteName) }

    /// 取目前路線接下來的班次；成功只寫班次與更新時間，路線不動。
    /// 等連線時路線改了、或又按了一次查詢，就丟掉這次的結果與錯誤。
    func refresh() async {
        let query = store.beginQuery()
        let route = route(in: store.load())
        let outcome = await nextTrains(on: route)
        store.update { state in
            guard store.isLatestQuery(query), self.route(in: state) == route else { return }
            switch outcome {
            case .success(let schedules):
                state.schedules = schedules
                state.lastUpdate = TaipeiClock.nowTime(now())
                state.lastError = nil
            case .failure(let error):
                state.schedules = []
                state.lastError = WidgetErrorCode.of(error)
            }
        }
    }

    private func nextTrains(on route: WidgetRoute) async -> Result<[TrainSchedule], Error> {
        do {
            let repository = try TrainScheduleRepositoryImpl.make(store: baseUrlStore, transport: transport)
            return .success(try await GetNextTrainsUseCase(repository: repository).execute(
                from: route.fromId, to: route.toId, system: system, now: now()
            ))
        } catch {
            return .failure(error)
        }
    }
}
