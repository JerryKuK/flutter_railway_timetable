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

/// 班次畫面上的一段車程。
struct TransferLegRow: Equatable {
    enum Content: Equatable {
        case train(departure: String, type: String, number: String, arrival: String)
        /// 沒有班次時放在車種與車次那一格的說明。
        case message(String)
        case empty
    }

    let system: RailwaySystem
    let from: String
    let to: String
    let content: Content
}

/// 班次畫面的內容；沒有行程時日期、轉乘分鐘數、全程是 nil，不顯示。
struct TransferTimetable: Equatable {
    let dateLabel: String?
    let firstLeg: TransferLegRow
    let transferLabel: String
    let waitLabel: String?
    let secondLeg: TransferLegRow
    let updateLabel: String
    let totalLabel: String?
}

extension TransferStation {
    /// 「第一段站名 : 第二段站名」。
    func label(_ direction: TransferDirection) -> String {
        "\(side(direction.first).name) : \(side(direction.second).name)"
    }
}

extension TransferRoute {
    /// 選站畫面要列哪個鐵路系統的車站；選轉乘站時兩個都有，所以是 nil。
    func system(for mode: TransferPickerMode) -> RailwaySystem? {
        switch mode {
        case .departure:       return direction.first
        case .arrival:         return direction.second
        case .transferStation: return nil
        }
    }
}

struct TransferWidgetEntry: TimelineEntry {
    private static let maxTransferStations = 8

    /// 小工具同一時間只顯示其中一個畫面。
    enum Screen: Equatable {
        case picker(TransferPickerMode)
        case transferStationPicker(TransferStationMenu)
        case unset
        case routeSetup
        case timetable(TransferTimetable)
    }

    let date: Date
    let route: TransferRoute
    let pickerMode: TransferPickerMode?  // nil = 選站畫面沒有開著
    let pickerStations: [PickerStation]
    let transferStations: [TransferStation]
    let transferStationsError: TransferStationsError?  // nil = 清單沒有問題，或還沒取過
    let searchResult: TransferSearchResult?  // nil = 目前的路線還沒取到班次
    let searchError: String?  // WidgetErrorCode；nil = 上次沒有失敗
    let lastUpdate: String?  // 上次成功取到班次的 HH:mm；nil = 從沒成功過
    let isInRouteSetup: Bool  // 按了「設定」還沒按「顯示班次」

    var screen: Screen {
        if let pickerMode {
            return pickerMode == .transferStation ? .transferStationPicker(transferStationMenu) : .picker(pickerMode)
        }
        guard let timetable else { return .unset }
        return isInRouteSetup ? .routeSetup : .timetable(timetable)
    }

    /// 選出發站、到達站時可以選的車站：拿掉目前轉乘站在那一側的車站。
    var selectableStations: [PickerStation] {
        guard let system = pickerMode.flatMap(route.system(for:)), let transferStation = route.transferStation else {
            return pickerStations
        }
        return pickerStations.filter { $0.stationId != transferStation.side(system).stationId }
    }

    /// 路線不完整時是 nil。
    private var timetable: TransferTimetable? {
        guard let departure = route.departure, let transferStation = route.transferStation, let arrival = route.arrival else { return nil }
        let (first, second) = (route.direction.first, route.direction.second)

        var journey: TransferJourney?
        var firstContent = TransferLegRow.Content.empty
        var secondContent = TransferLegRow.Content.empty
        // 更新失敗時存著的還是上次的行程，要讓給錯誤文案。
        if let searchError {
            firstContent = .message(WidgetErrorCode.message(for: searchError))
        } else {
            switch searchResult {
            case .journey(let found):
                journey = found
                firstContent = Self.content(found.firstLeg, system: first)
                secondContent = Self.content(found.secondLeg, system: second)
            case .notFound(.noConnection): firstContent = .message("3 小時內沒有接得上的班次")
            case .notFound(.noTrains):     firstContent = .message("暫無班次資料")
            case nil:
                firstContent = .message("載入中…")
                secondContent = .message("載入中…")
            }
        }

        return TransferTimetable(
            dateLabel: journey.flatMap { TaipeiClock.monthDayWeekday($0.serviceDate) },
            firstLeg: TransferLegRow(system: first, from: departure.name, to: transferStation.side(first).name, content: firstContent),
            transferLabel: transferStation.label(route.direction),
            waitLabel: journey.map { "轉乘 \($0.transferMinutes) 分" },
            secondLeg: TransferLegRow(system: second, from: transferStation.side(second).name, to: arrival.name, content: secondContent),
            updateLabel: lastUpdate.map { "更新於 \($0)" } ?? "點此更新",
            totalLabel: journey.map { String(format: "%dh %02dm", $0.totalMinutes / 60, $0.totalMinutes % 60) }
        )
    }

    private static func content(_ train: TrainSchedule, system: RailwaySystem) -> TransferLegRow.Content {
        // 台鐵車種名稱最後一組括號是車型說明，留著會把車次擠掉。
        let type = system == .tr
            ? train.trainType.replacingOccurrences(of: #"\([^()]*\)$"#, with: "", options: .regularExpression)
            : train.trainType
        return .train(departure: train.departureTime, type: type, number: train.trainNumber, arrival: train.arrivalTime)
    }

    private var transferStationMenu: TransferStationMenu {
        switch transferStationsError {
        case .noBaseUrl:  return .message(WidgetErrorCode.message(for: WidgetErrorCode.noBaseUrl), canRetry: false)
        case .loadFailed: return .message("轉乘站載入失敗", canRetry: true)
        case nil where transferStations.isEmpty: return .message("載入中…", canRetry: false)
        case nil:
            return .options(transferStations.prefix(Self.maxTransferStations).map {
                TransferStationOption(
                    station: $0, label: $0.label(route.direction),
                    // 站名可能改寫，用兩側的代碼認。
                    isSelected: $0.tra.stationId == route.transferStation?.tra.stationId
                        && $0.thsr.stationId == route.transferStation?.thsr.stationId
                )
            })
        }
    }

    static var placeholder: TransferWidgetEntry {
        TransferWidgetEntry(
            date: Date(), route: TransferRoute(), pickerMode: nil, pickerStations: [],
            transferStations: [], transferStationsError: nil,
            searchResult: nil, searchError: nil, lastUpdate: nil,
            isInRouteSetup: false
        )
    }
}
