import Foundation

/// 轉乘小工具各個操作的主體；AppIntent 只負責呼叫這裡並要求重畫。
struct TransferWidgetActions {
    var store = TransferWidgetDataSource()
    var baseUrlStore = ApiBaseUrlStore()
    var transport: BackendAPIClient.Transport = { try await URLSession.shared.data(for: $0) }
    var now: () -> Date = { Date() }

    /// 開轉乘站選單（重試也是）時先清掉上次的失敗記號，這次的結果才不會跟上次的混在一起。
    func openPicker(_ mode: TransferPickerMode) {
        store.savePickerMode(mode)
        if mode == .transferStation { store.saveTransferStationsError(nil) }
    }

    /// 取轉乘站清單並存起來；失敗或拿到空的清單時沿用上次存的。只寫清單與失敗原因，等連線期間的其他操作不受影響。
    /// 只有最後一次發出的可以寫入，晚回來的舊清單才不會蓋掉新的。
    func loadTransferStations() async {
        let request = store.beginTransferStationsRequest()
        var fetched: [TransferStation] = []
        do {
            fetched = try await TransferRepositoryImpl.make(store: baseUrlStore, transport: transport)
                .getTransferStations()
        } catch is MissingBaseURLError {
            store.saveTransferStationsError(.noBaseUrl)
            return
        } catch {
            // 沿用上次存的。
        }
        guard store.isLatestTransferStationsRequest(request) else { return }
        if !fetched.isEmpty { store.saveTransferStations(fetched) }
        store.saveTransferStationsError(store.loadTransferStations().isEmpty ? .loadFailed : nil)
    }

    func closePicker() {
        store.savePickerMode(nil)
    }

    /// 選站畫面已經關閉時（例如連點兩下）不做任何事。
    func selectEndStation(_ station: TransferSideStation) async {
        guard let mode = store.loadPickerMode() else { return }
        var route = store.loadRoute()
        switch mode {
        case .departure: route.departure = station
        case .arrival: route.arrival = station
        case .transferStation: return
        }
        store.savePickerMode(nil)
        await changeRoute(to: route)
    }

    /// 選轉乘站的畫面已經關閉時不做任何事。
    func selectTransferStation(_ station: TransferStation) async {
        guard store.loadPickerMode() == .transferStation else { return }
        store.savePickerMode(nil)
        await changeRoute(to: store.loadRoute().withTransferStation(station))
    }

    func reverse() async {
        await changeRoute(to: store.loadRoute().reversed)
    }

    /// 班次畫面的「設定」：進入路線設定畫面。
    func openRouteSetup() {
        store.saveIsInRouteSetup(true)
    }

    /// 路線設定畫面的「顯示班次」：離開後取一次班次。
    func showTimetable() async {
        store.saveIsInRouteSetup(false)
        await refresh()
    }

    /// 取目前路線的下一趟行程；路線不完整或還在路線設定畫面就不取。
    /// 等連線時路線改了，或又取了一次，就丟掉這次的結果與錯誤。
    func refresh() async {
        guard !store.loadIsInRouteSetup() else { return }
        let route = store.loadRoute()
        guard let departure = route.departure, let transferStation = route.transferStation, let arrival = route.arrival else { return }
        let request = store.beginSearchRequest()
        func isCurrent() -> Bool { store.isLatestSearchRequest(request) && store.loadRoute() == route }
        do {
            let repository = try TransferRepositoryImpl.make(store: baseUrlStore, transport: transport)
            let result = try await FindNextTransferJourneyUseCase(repository: repository).execute(
                direction: route.direction, from: departure.stationId,
                via: transferStation.side(route.direction.first).stationId, to: arrival.stationId, now: now()
            )
            guard isCurrent() else { return }
            store.saveSearchResult(result, lastUpdate: TaipeiClock.nowTime(now()))
        } catch {
            guard isCurrent() else { return }
            store.saveSearchError(WidgetErrorCode.of(error))
        }
    }

    /// 先存新路線並清掉舊的結果再取班次；畫面等整個操作結束才會換成新路線。
    private func changeRoute(to route: TransferRoute) async {
        store.changeRoute(to: route)
        await refresh()
    }
}
