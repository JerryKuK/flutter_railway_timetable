/// 轉乘小工具各個操作的主體；AppIntent 只負責呼叫這裡並要求重畫。
struct TransferWidgetActions {
    let store: TransferWidgetDataSource

    func openPicker(_ mode: TransferPickerMode) {
        store.savePickerMode(mode)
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
        }
        store.saveRoute(route)
        store.savePickerMode(nil)
    }

    func reverse() {
        store.saveRoute(store.loadRoute().reversed)
    }
}
