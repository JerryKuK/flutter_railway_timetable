import WidgetKit
import Foundation

struct TransferWidgetEntry: TimelineEntry {
    /// 小工具同一時間只顯示其中一個畫面。
    enum Screen: Equatable {
        case picker(TransferPickerMode)
        case unset
    }

    let date: Date
    let route: TransferRoute
    let pickerMode: TransferPickerMode?  // nil = 選站畫面沒有開著
    let pickerStations: [PickerStation]

    var screen: Screen {
        if let pickerMode { return .picker(pickerMode) }
        return .unset
    }

    static var placeholder: TransferWidgetEntry {
        TransferWidgetEntry(date: Date(), route: TransferRoute(), pickerMode: nil, pickerStations: [])
    }
}
