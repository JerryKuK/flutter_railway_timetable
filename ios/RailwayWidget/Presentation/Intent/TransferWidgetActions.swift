import Foundation

/// 轉乘小工具各個操作的主體；AppIntent 只負責呼叫這裡並要求重畫。
struct TransferWidgetActions {
    var store = TransferWidgetDataSource()
    var baseUrlStore = ApiBaseUrlStore()
    var transport: BackendAPIClient.Transport = { try await URLSession.shared.data(for: $0) }

    /// 開轉乘站選單（重試也是）時先清掉上次的失敗記號，等連線時才不會還顯示著失敗。
    func openPicker(_ mode: TransferPickerMode) {
        store.savePickerMode(mode)
        if mode == .transfer { store.saveTransferStationsError(nil) }
    }

    /// 取轉乘站清單並存起來；失敗或拿到空的清單時沿用上次存的。只寫清單與失敗原因，等連線期間的其他操作不受影響。
    func loadTransferStations() async {
        do {
            let stations = try await TransferRepositoryImpl.make(store: baseUrlStore, transport: transport)
                .getTransferStations()
            if !stations.isEmpty { store.saveTransferStations(stations) }
        } catch is MissingBaseURLError {
            store.saveTransferStationsError(.noBaseUrl)
            return
        } catch {
            // 沿用上次存的。
        }
        store.saveTransferStationsError(store.loadTransferStations().isEmpty ? .loadFailed : nil)
    }

    func closePicker() {
        store.savePickerMode(nil)
    }

    /// 選站畫面已經關閉時（例如連點兩下）不做任何事。
    func selectEndStation(_ station: TransferSideStation) {
        guard let mode = store.loadPickerMode() else { return }
        var route = store.loadRoute()
        switch mode {
        case .departure: route.departure = station
        case .arrival: route.arrival = station
        case .transfer: return
        }
        store.saveRoute(route)
        store.savePickerMode(nil)
    }

    /// 選轉乘站的畫面已經關閉時不做任何事。
    func selectTransferStation(_ station: TransferStation) {
        guard store.loadPickerMode() == .transfer else { return }
        store.saveRoute(store.loadRoute().withTransfer(station))
        store.savePickerMode(nil)
    }

    func reverse() {
        store.saveRoute(store.loadRoute().reversed)
    }
}
