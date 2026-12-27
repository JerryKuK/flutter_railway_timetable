import WidgetKit
import Foundation

/// 選轉乘站畫面上的一個膠囊。
struct TransferStationOption: Equatable {
    let station: TransferStation
    let label: String
    let isSelected: Bool
}

/// 選轉乘站畫面的內容：有清單時是膠囊，沒有時是一句說明。
enum TransferStationMenu: Equatable {
    case options([TransferStationOption])
    case message(String, canRetry: Bool)
}

extension TransferStation {
    /// 「第一段站名 : 第二段站名」。
    func label(_ direction: TransferDirection) -> String {
        "\(side(direction.first).name) : \(side(direction.second).name)"
    }
}

struct TransferWidgetEntry: TimelineEntry {
    private static let maxTransferStations = 8

    /// 小工具同一時間只顯示其中一個畫面。
    enum Screen: Equatable {
        case picker(TransferPickerMode)
        case transferPicker(TransferStationMenu)
        case unset
    }

    let date: Date
    let route: TransferRoute
    let pickerMode: TransferPickerMode?  // nil = 選站畫面沒有開著
    let pickerStations: [PickerStation]
    let transferStations: [TransferStation]
    let transferStationsError: TransferStationsError?  // nil = 清單沒有問題，或還沒取過

    var screen: Screen {
        guard let pickerMode else { return .unset }
        return pickerMode == .transfer ? .transferPicker(transferStationMenu) : .picker(pickerMode)
    }

    /// 選出發站、到達站時可以選的車站：拿掉目前轉乘站在那一側的車站。
    var selectableStations: [PickerStation] {
        guard let system = pickerMode.flatMap(route.system(for:)), let transfer = route.transfer else {
            return pickerStations
        }
        return pickerStations.filter { $0.stationId != transfer.side(system).stationId }
    }

    private var transferStationMenu: TransferStationMenu {
        switch transferStationsError {
        case .noBaseUrl:  return .message("請先開啟 App", canRetry: false)
        case .loadFailed: return .message("轉乘站載入失敗", canRetry: true)
        case nil where transferStations.isEmpty: return .message("載入中…", canRetry: false)
        case nil:
            return .options(transferStations.prefix(Self.maxTransferStations).map {
                TransferStationOption(
                    station: $0, label: $0.label(route.direction),
                    // 站名可能改寫，用兩側的代碼認。
                    isSelected: $0.tra.stationId == route.transfer?.tra.stationId
                        && $0.thsr.stationId == route.transfer?.thsr.stationId
                )
            })
        }
    }

    static var placeholder: TransferWidgetEntry {
        TransferWidgetEntry(
            date: Date(), route: TransferRoute(), pickerMode: nil, pickerStations: [],
            transferStations: [], transferStationsError: nil
        )
    }
}
