import SwiftUI
import WidgetKit
import AppIntents

// MARK: - 轉乘小工具的色票
/// 台鐵藍與高鐵橘沿用 RailwayPalette；文字用設計稿的深色版本，深色模式改用較亮的同色系。
private struct TransferPalette {
    let name: String
    let accent: Color
    /// 白字的底色，深淺色模式都用深色版本。
    let fill: Color
    let text: Color
    /// 標籤與按鈕的淺底。
    let tint: Color

    static func of(_ system: RailwaySystem) -> TransferPalette {
        let base = RailwayPalette.of(system)
        switch system {
        case .tr:
            return TransferPalette(
                name: base.name, accent: base.accent, fill: Color(hex: "#245E9C"),
                text: .dynamic(light: "#245E9C", dark: "#8CC2F0"),
                tint: .dynamic(light: "#E3EEF9", dark: "#1D3650")
            )
        case .hsr:
            return TransferPalette(
                name: base.name, accent: base.accent, fill: Color(hex: "#A8530F"),
                text: .dynamic(light: "#A8530F", dark: "#F5B57A"),
                tint: .dynamic(light: "#FBEEDF", dark: "#4A2D14")
            )
        }
    }
}

private extension Color {
    static func dynamic(light: String, dark: String) -> Color {
        Color(UIColor { UIColor(Color(hex: $0.userInterfaceStyle == .dark ? dark : light)) })
    }
}

// MARK: - 主畫面
/// 操作後要等連線才會換掉的內容都加 invalidatableContent：從點下去到新畫面出來，系統會把它們變淡。
/// 標題與按鈕不加，看得出小工具還在。
/// 不要加在按鈕、整列外層，或自己帶 contentShape 的文字上：會讓按鈕失效，點下去變成打開 App（模擬器實測）。
struct TransferWidgetView: View {
    let entry: TransferWidgetEntry

    private var first: TransferPalette { .of(entry.route.direction.first) }
    private var second: TransferPalette { .of(entry.route.direction.second) }

    var body: some View {
        switch entry.screen {
        case .picker(let mode):                pickerView(mode: mode)
        case .transferStationPicker(let menu): transferStationPickerView(menu)
        case .unset:                           routeView(isComplete: false)
        case .routeSetup:                      routeView(isComplete: true)
        case .timetable(let timetable):        timetableView(timetable)
        }
    }

    // MARK: - 未設定、路線設定
    /// 三站一覽；三站選齊了才有「顯示班次」。
    private func routeView(isComplete: Bool) -> some View {
        VStack(spacing: 0) {
            routeHeader(caption: isComplete ? "路線設定" : "尚未設定")
                .padding(.bottom, 4)

            stationRow(.departure, tag: first.name, pal: first, name: "出發站", value: entry.route.departure?.name)
            divider
            stationRow(.transferStation, tag: "轉乘", pal: second, name: "轉乘站", value: entry.route.transferStation?.label(entry.route.direction))
            divider
            stationRow(.arrival, tag: second.name, pal: second, name: "到達站", value: entry.route.arrival?.name)

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                Text(isComplete ? "點選車站可更換" : "選好三站後才會顯示班次")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                if isComplete { showTimetableButton }
            }
        }
        .padding(14)
    }

    private func stationRow(
        _ mode: TransferPickerMode, tag: String, pal: TransferPalette, name: String, value: String?
    ) -> some View {
        Button(intent: TransferShowPickerIntent(mode: mode)) {
            stationRowLabel(tag: tag, pal: pal, name: name, value: value)
        }
        .buttonStyle(.plain)
    }

    private func stationRowLabel(tag: String, pal: TransferPalette, name: String, value: String?) -> some View {
        HStack(spacing: 8) {
            systemTag(tag, pal: pal)
            Text(name)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Text(value ?? "選擇\(name)")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(value == nil ? pal.text : .primary)
                .underline(value == nil, pattern: .dash, color: pal.text)
                .invalidatableContent()
            Image(systemName: "chevron.right")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .frame(maxHeight: 26)
        .contentShape(Rectangle())
    }

    // MARK: - 班次
    private func timetableView(_ timetable: TransferTimetable) -> some View {
        VStack(spacing: 0) {
            routeHeader(caption: timetable.dateLabel, showsSetup: true)
                .padding(.bottom, 6)

            legRow(timetable.firstLeg, pal: first, picks: .departure)
            HStack(spacing: 8) {
                stationLink(
                    "經 \(timetable.transferLabel)", pal: second, mode: .transferStation,
                    accessibilityLabel: "更換轉乘站，目前 \(timetable.transferLabel)"
                )
                if let waitLabel = timetable.waitLabel {
                    Text(waitLabel)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(second.text)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(second.tint, in: Capsule())
                        .invalidatableContent()
                }
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity, maxHeight: 22, alignment: .leading)
            .padding(.leading, 46)
            legRow(timetable.secondLeg, pal: second, picks: .arrival)

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                Button(intent: TransferRefreshIntent()) {
                    Text(timetable.updateLabel)
                        .contentShape(Rectangle().inset(by: -8))
                }
                .buttonStyle(.plain)
                .accessibilityHint("取最新的一趟")
                Spacer(minLength: 0)
                if let totalLabel = timetable.totalLabel {
                    Text("全程 \(Text(totalLabel).fontWeight(.bold).foregroundStyle(Color.primary))")
                        .invalidatableContent()
                }
            }
            .font(.system(size: 10))
            .foregroundStyle(.secondary)
        }
        .padding(14)
    }

    /// 一段車程；`picks` 是這一段可以點來更換的車站：第一段的起站是出發站，第二段的迄站是到達站。
    private func legRow(_ leg: TransferLegRow, pal: TransferPalette, picks: TransferPickerMode) -> some View {
        HStack(spacing: 8) {
            systemTag(pal.name, pal: pal)
            if case .train(let departure, _, _, _) = leg.content {
                Text(departure)
                    .font(.system(size: 16, weight: .bold))
                    .monospacedDigit()
                    .fixedSize()
                    .invalidatableContent()
            }
            HStack(spacing: 3) {
                if picks == .departure {
                    stationLink(leg.from, pal: pal, mode: picks, accessibilityLabel: "更換出發站，目前 \(leg.from)")
                } else {
                    Text(leg.from)
                }
                Text("→")
                if picks == .arrival {
                    stationLink(leg.to, pal: pal, mode: picks, accessibilityLabel: "更換到達站，目前 \(leg.to)")
                } else {
                    Text(leg.to)
                }
            }
            .font(.system(size: 11, weight: .medium))
            .fixedSize()
            legDetail(leg.content)
                .invalidatableContent()
                .frame(maxWidth: .infinity, alignment: .leading)
            if case .train(_, _, _, let arrival) = leg.content {
                Text("到 \(arrival)")
                    .font(.system(size: 12, weight: .semibold))
                    .fixedSize()
                    .invalidatableContent()
            }
        }
        .lineLimit(1)
        .frame(maxHeight: 26)
    }

    /// 車種與車次那一格；空間不夠時只截斷車種。
    @ViewBuilder
    private func legDetail(_ content: TransferLegRow.Content) -> some View {
        switch content {
        case .train(_, let type, let number, _):
            HStack(spacing: 3) {
                Text(type)
                Text(number).fixedSize()
            }
            .font(.system(size: 10))
            .foregroundStyle(.secondary)
        case .message(let text):
            Text(text).font(.system(size: 11))
        case .empty:
            Color.clear.frame(height: 0)
        }
    }

    /// 可以點來更換的車站，用虛線底線標出。
    private func stationLink(
        _ text: String, pal: TransferPalette, mode: TransferPickerMode, accessibilityLabel: String
    ) -> some View {
        Button(intent: TransferShowPickerIntent(mode: mode)) {
            Text(text)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(pal.text)
                .underline(pattern: .dash, color: pal.text)
                .contentShape(Rectangle().inset(by: -4))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }

    // MARK: - 選出發站、到達站
    private func pickerView(mode: TransferPickerMode) -> some View {
        let isDeparture = mode == .departure
        let system = isDeparture ? entry.route.direction.first : entry.route.direction.second
        let pal = TransferPalette.of(system)
        let layout = PickerLayout.of(system)
        let selected = isDeparture ? entry.route.departure : entry.route.arrival

        return VStack(spacing: 0) {
            pickerHeader(title: "選擇\(isDeparture ? "出發" : "到達")站", subtitle: "\(pal.name) · 點選下方車站")

            let columns = Array(
                repeating: GridItem(.flexible(), spacing: layout.chipSpacing),
                count: layout.columnCount
            )
            LazyVGrid(columns: columns, spacing: 5) {
                ForEach(entry.selectableStations.prefix(layout.chipCount), id: \.stationId) { station in
                    stationChip(station, isSelected: station.stationId == selected?.stationId, pal: pal)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(10)
    }

    private func stationChip(_ station: PickerStation, isSelected: Bool, pal: TransferPalette) -> some View {
        Button(intent: TransferSelectStationIntent(stationName: station.name, stationId: station.stationId)) {
            chipLabel(station.name, isSelected: isSelected, pal: pal)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: - 選轉乘站
    private func transferStationPickerView(_ menu: TransferStationMenu) -> some View {
        VStack(spacing: 0) {
            pickerHeader(title: "選擇轉乘站", subtitle: "僅列出可轉乘車站")

            switch menu {
            case .options(let options):
                // 一對站名比單一站名長，每列只放 3 個。
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 3), spacing: 5) {
                    ForEach(options, id: \.label) { transferStationChip($0) }
                }
                Spacer(minLength: 0)
            case .message(let text, let canRetry):
                VStack(spacing: 8) {
                    Text(text)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .invalidatableContent()
                    if canRetry { retryButton }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(10)
    }

    private func transferStationChip(_ option: TransferStationOption) -> some View {
        Button(intent: TransferSelectTransferStationIntent(station: option.station)) {
            chipLabel((option.isSelected ? "✓ " : "") + option.label, isSelected: option.isSelected, pal: first)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.label)
        .accessibilityAddTraits(option.isSelected ? .isSelected : [])
    }

    /// 重試就是再開一次選單。
    private var retryButton: some View {
        Button(intent: TransferShowPickerIntent(mode: .transferStation)) {
            Text("重試")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(first.text)
                .padding(.horizontal, 14)
                .frame(height: 24)
                .background(first.tint, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - 選站畫面共用
    private func pickerHeader(title: String, subtitle: String) -> some View {
        HStack(spacing: 8) {
            badge
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 12, weight: .bold))
                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            dismissButton
        }
        .padding(.bottom, 6)
    }

    private func chipLabel(_ text: String, isSelected: Bool, pal: TransferPalette) -> some View {
        Text(text)
            .font(.system(size: 10.5, weight: isSelected ? .semibold : .regular))
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .lineLimit(1)
            .invalidatableContent()
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .background(isSelected ? pal.fill : Color(.systemGray6), in: Capsule())
    }

    private var dismissButton: some View {
        Button(intent: TransferDismissPickerIntent()) {
            Image(systemName: "xmark")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 24, height: 24)
                .background(Color(.systemGray5), in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("關閉")
    }

    // MARK: - 共用元件
    private func routeHeader(caption: String?, showsSetup: Bool = false) -> some View {
        HStack(spacing: 6) {
            badge
            Text("\(first.name)轉乘\(second.name)")
                .font(.system(size: 13, weight: .bold))
            if let caption {
                Text(caption)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .layoutPriority(-1)  // 空間不夠時先截斷這一段。
                    .invalidatableContent(showsSetup)  // 班次畫面的日期會跟著行程換。
            }
            Spacer(minLength: 6)
            if showsSetup { setupButton }
            reverseButton
        }
        .lineLimit(1)
    }

    private func systemTag(_ text: String, pal: TransferPalette) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(pal.text)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(pal.tint, in: RoundedRectangle(cornerRadius: 8))
            .fixedSize()
    }

    /// 雙色圓形圖示：前半是第一段的鐵路系統，後半是第二段。
    private var badge: some View {
        Image(systemName: "arrow.left.arrow.right")
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 22, height: 22)
            .background(
                LinearGradient(
                    stops: [
                        .init(color: first.accent, location: 0.5),
                        .init(color: second.accent, location: 0.5),
                    ],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ),
                in: Circle()
            )
            .accessibilityHidden(true)
    }

    private var setupButton: some View {
        Button(intent: TransferOpenRouteSetupIntent()) {
            Text("設定")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(first.text)
                .padding(.horizontal, 10)
                .frame(height: 24)
                .background(first.tint, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("回到路線設定")
    }

    private var showTimetableButton: some View {
        Button(intent: TransferShowTimetableIntent()) {
            Text("顯示班次")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .frame(height: 22)
                .background(first.fill, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private var reverseButton: some View {
        Button(intent: TransferReverseIntent()) {
            Label("反向", systemImage: "arrow.left.arrow.right")
                .labelStyle(.titleAndIcon)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(first.text)
                .padding(.horizontal, 10)
                .frame(height: 24)
                .background(first.tint, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("反向，改為\(second.name)轉乘\(first.name)")
    }

    private var divider: some View {
        Rectangle()
            .fill(Color(.systemGray6))
            .frame(height: 1)
    }
}
