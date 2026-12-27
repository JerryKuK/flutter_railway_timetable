import Foundation

/// 台鐵／高鐵小工具各個操作的主體，以鐵路系統建立；AppIntent 只負責呼叫這裡並要求重畫。
struct RailwayWidgetActions {
    let system: RailwaySystem
    var suiteName = AppGroup.id
    var transport: BackendAPIClient.Transport = BackendAPIClient.urlSession
    var now: () -> Date = { Date() }

    private var store: AppGroupDataSource { AppGroupDataSource(system: system, suiteName: suiteName) }

    func openPicker(_ mode: StationPickerMode) {
        store.savePickerMode(mode)
    }

    func closePicker() {
        store.savePickerMode(nil)
    }

    /// 還沒選過車站時用預設路線。
    private var currentRoute: WidgetRoute {
        store.loadRoute() ?? RailwayWidgetEntry.placeholderRoute(for: system)
    }

    /// 選站畫面已經關著時（例如連點兩下）不做任何事。
    func selectStation(id: String, name: String) {
        guard let mode = store.loadPickerMode() else { return }
        let current = currentRoute
        let updated: WidgetRoute
        switch mode {
        case .from:
            updated = WidgetRoute(system: system, fromId: id, fromName: name, toId: current.toId, toName: current.toName)
        case .to:
            updated = WidgetRoute(system: system, fromId: current.fromId, fromName: current.fromName, toId: id, toName: name)
        }
        store.changeRoute(to: updated)
        store.savePickerMode(nil)
    }

    private var baseUrlStore: ApiBaseUrlStore { ApiBaseUrlStore(suiteName: suiteName) }

    /// 取目前路線接下來的班次；成功只寫班次與更新時間，路線不動。
    /// 等連線時路線改了，就丟掉這次的結果與錯誤。
    func refresh() async {
        let route = currentRoute
        do {
            let repository = try TrainScheduleRepositoryImpl.make(store: baseUrlStore, transport: transport)
            let schedules = try await GetNextTrainsUseCase(repository: repository).execute(
                from: route.fromId, to: route.toId, system: system, now: now()
            )
            guard currentRoute == route else { return }
            store.saveRefreshResult(schedules: schedules, lastUpdate: TaipeiClock.nowTime(now()))
        } catch {
            guard currentRoute == route else { return }
            store.saveRefreshError(WidgetErrorCode.of(error))
        }
    }
}
