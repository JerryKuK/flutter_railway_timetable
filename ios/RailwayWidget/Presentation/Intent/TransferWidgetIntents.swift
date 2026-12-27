import AppIntents
import WidgetKit

// 轉乘小工具的 AppIntent：只接系統的呼叫與要求重畫，主體在 TransferWidgetActions。
// 系統把 perform() 途中要求的重畫延後到它結束才做，所以只在最後重畫一次；
// 等連線時的回饋由 TransferWidgetView 的 invalidatableContent 處理。

private func redrawTransferWidget() {
    WidgetCenter.shared.reloadTimelines(ofKind: TransferMediumWidget.kind)
}

/// 原位開啟選站畫面；選轉乘站時取完清單才打開。重試也是這個 intent。
struct TransferShowPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "選擇車站（轉乘）"
    @Parameter(title: "Mode") var mode: String  // TransferPickerMode 的 rawValue

    init() { self.mode = TransferPickerMode.departure.rawValue }
    init(mode: TransferPickerMode) { self.mode = mode.rawValue }

    func perform() async throws -> some IntentResult {
        guard let mode = TransferPickerMode(rawValue: mode) else { return .result() }
        let actions = TransferWidgetActions()
        actions.openPicker(mode)
        if mode == .transferStation { await actions.loadTransferStations() }
        redrawTransferWidget()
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
        await TransferWidgetActions()
            .selectEndStation(TransferSideStation(stationId: stationId, name: stationName))
        redrawTransferWidget()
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
        await TransferWidgetActions().selectTransferStation(TransferStation(
            tra: TransferSideStation(stationId: traId, name: traName),
            thsr: TransferSideStation(stationId: thsrId, name: thsrName)
        ))
        redrawTransferWidget()
        return .result()
    }
}

/// 關閉選站畫面，不改任何站。
struct TransferDismissPickerIntent: AppIntent {
    static var title: LocalizedStringResource = "關閉選站（轉乘）"

    func perform() async throws -> some IntentResult {
        TransferWidgetActions().closePicker()
        redrawTransferWidget()
        return .result()
    }
}

/// 反向：切換轉乘方向。
struct TransferReverseIntent: AppIntent {
    static var title: LocalizedStringResource = "反向（轉乘）"

    func perform() async throws -> some IntentResult {
        await TransferWidgetActions().reverse()
        redrawTransferWidget()
        return .result()
    }
}

/// 班次畫面的「設定」：進入路線設定畫面。
struct TransferOpenRouteSetupIntent: AppIntent {
    static var title: LocalizedStringResource = "路線設定（轉乘）"

    func perform() async throws -> some IntentResult {
        TransferWidgetActions().openRouteSetup()
        redrawTransferWidget()
        return .result()
    }
}

/// 路線設定畫面的「顯示班次」：回到班次畫面並取一次。
struct TransferShowTimetableIntent: AppIntent {
    static var title: LocalizedStringResource = "顯示班次（轉乘）"

    func perform() async throws -> some IntentResult {
        await TransferWidgetActions().showTimetable()
        redrawTransferWidget()
        return .result()
    }
}

/// 點「更新於」：取目前路線最新的一趟。
struct TransferRefreshIntent: AppIntent {
    static var title: LocalizedStringResource = "更新班次（轉乘）"

    func perform() async throws -> some IntentResult {
        await TransferWidgetActions().refresh()
        redrawTransferWidget()
        return .result()
    }
}
