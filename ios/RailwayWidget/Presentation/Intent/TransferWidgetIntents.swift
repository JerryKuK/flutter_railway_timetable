import AppIntents
import WidgetKit

// 轉乘小工具的 AppIntent：只接系統的呼叫與要求重畫，主體在 TransferWidgetActions。

/// 原位開啟選站畫面；選轉乘站時先用上次存的清單打開，再取新的。重試也是這個 intent。
struct TransferShowPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "選擇車站（轉乘）"
    @Parameter(title: "Mode") var mode: String  // TransferPickerMode 的 rawValue

    init() { self.mode = TransferPickerMode.departure.rawValue }
    init(mode: TransferPickerMode) { self.mode = mode.rawValue }

    func perform() async throws -> some IntentResult {
        guard let mode = TransferPickerMode(rawValue: mode) else { return .result() }
        let actions = TransferWidgetActions()
        actions.openPicker(mode)
        WidgetCenter.shared.reloadTimelines(ofKind: TransferMediumWidget.kind)

        if mode == .transfer {
            await actions.loadTransferStations()
            WidgetCenter.shared.reloadTimelines(ofKind: TransferMediumWidget.kind)
        }
        return .result()
    }
}

/// 選一個出發站或到達站。
struct TransferSelectStationIntent: AppIntent {
    static var title: LocalizedStringResource = "設定車站（轉乘）"
    @Parameter(title: "Station Name") var stationName: String
    @Parameter(title: "Station ID") var stationId: String

    init() { self.stationName = ""; self.stationId = "" }
    init(stationName: String, stationId: String) {
        self.stationName = stationName
        self.stationId = stationId
    }

    func perform() async throws -> some IntentResult {
        TransferWidgetActions()
            .selectEndStation(TransferSideStation(stationId: stationId, name: stationName))
        WidgetCenter.shared.reloadTimelines(ofKind: TransferMediumWidget.kind)
        return .result()
    }
}

/// 選一對轉乘站。
struct TransferSelectTransferStationIntent: AppIntent {
    static var title: LocalizedStringResource = "設定轉乘站（轉乘）"
    @Parameter(title: "TRA Station ID") var traId: String
    @Parameter(title: "TRA Station Name") var traName: String
    @Parameter(title: "THSR Station ID") var thsrId: String
    @Parameter(title: "THSR Station Name") var thsrName: String

    init() { self.traId = ""; self.traName = ""; self.thsrId = ""; self.thsrName = "" }
    init(station: TransferStation) {
        self.traId = station.tra.stationId
        self.traName = station.tra.name
        self.thsrId = station.thsr.stationId
        self.thsrName = station.thsr.name
    }

    func perform() async throws -> some IntentResult {
        TransferWidgetActions().selectTransferStation(TransferStation(
            tra: TransferSideStation(stationId: traId, name: traName),
            thsr: TransferSideStation(stationId: thsrId, name: thsrName)
        ))
        WidgetCenter.shared.reloadTimelines(ofKind: TransferMediumWidget.kind)
        return .result()
    }
}

/// 關閉選站畫面，不改任何站。
struct TransferDismissPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "關閉選站（轉乘）"

    func perform() async throws -> some IntentResult {
        TransferWidgetActions().closePicker()
        WidgetCenter.shared.reloadTimelines(ofKind: TransferMediumWidget.kind)
        return .result()
    }
}

/// 反向：切換轉乘方向。
struct TransferReverseIntent: AppIntent {
    static var title: LocalizedStringResource = "反向（轉乘）"

    func perform() async throws -> some IntentResult {
        TransferWidgetActions().reverse()
        WidgetCenter.shared.reloadTimelines(ofKind: TransferMediumWidget.kind)
        return .result()
    }
}
