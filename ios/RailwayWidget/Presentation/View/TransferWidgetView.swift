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
struct TransferWidgetView: View {
    let entry: TransferWidgetEntry

    private var first: TransferPalette { .of(entry.route.direction.first) }
    private var second: TransferPalette { .of(entry.route.direction.second) }

    var body: some View {
        switch entry.screen {
        case .picker(let mode): pickerView(mode: mode)
        case .unset:            unsetView
        }
    }

    // MARK: - 未設定
    private var unsetView: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                badge
                Text("\(first.name)轉乘\(second.name)")
                    .font(.system(size: 13, weight: .bold))
                Text("尚未設定")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 6)
                reverseButton
            }
            .lineLimit(1)
            .padding(.bottom, 4)

            endStationRow(.departure, name: "出發站", station: entry.route.departure)
            divider
            // 選轉乘站還沒有反應，所以不是按鈕。
            stationRow(tag: "轉乘", pal: second, name: "轉乘站", value: transferName)
            divider
            endStationRow(.arrival, name: "到達站", station: entry.route.arrival)

            Spacer(minLength: 0)

            Text("選好三站後才會顯示班次")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
    }

    /// 「第一段站名 : 第二段站名」；還沒選時是 nil。
    private var transferName: String? {
        entry.route.transfer.map {
            "\($0.side(entry.route.direction.first).name) : \($0.side(entry.route.direction.second).name)"
        }
    }

    private func endStationRow(_ mode: TransferPickerMode, name: String, station: TransferSideStation?) -> some View {
        let pal = TransferPalette.of(entry.route.system(for: mode))
        return Button(intent: TransferShowPickerIntent(mode: mode)) {
            stationRow(tag: pal.name, pal: pal, name: name, value: station?.name)
        }
        .buttonStyle(.plain)
    }

    private func stationRow(tag: String, pal: TransferPalette, name: String, value: String?) -> some View {
        HStack(spacing: 8) {
            Text(tag)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(pal.text)
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background(pal.tint, in: RoundedRectangle(cornerRadius: 8))
            Text(name)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Text(value ?? "選擇\(name)")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(value == nil ? pal.text : .primary)
                .underline(value == nil, pattern: .dash, color: pal.text)
            Image(systemName: "chevron.right")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .frame(maxHeight: 26)
        .contentShape(Rectangle())
    }

    // MARK: - 選出發站、到達站
    private func pickerView(mode: TransferPickerMode) -> some View {
        let system = entry.route.system(for: mode)
        let pal = TransferPalette.of(system)
        let layout = PickerLayout.of(system)
        let isDeparture = mode == .departure
        let selected = isDeparture ? entry.route.departure : entry.route.arrival

        return VStack(spacing: 0) {
            HStack(spacing: 8) {
                badge
                VStack(alignment: .leading, spacing: 1) {
                    Text("選擇\(isDeparture ? "出發" : "到達")站")
                        .font(.system(size: 12, weight: .bold))
                    Text("\(pal.name) · 點選下方車站")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                dismissButton
            }
            .padding(.bottom, 6)

            let columns = Array(
                repeating: GridItem(.flexible(), spacing: layout.chipSpacing),
                count: layout.columnCount
            )
            LazyVGrid(columns: columns, spacing: 5) {
                ForEach(entry.pickerStations.prefix(layout.chipCount), id: \.stationId) { station in
                    stationChip(station, isSelected: station.stationId == selected?.stationId, pal: pal)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(10)
    }

    private func stationChip(_ station: PickerStation, isSelected: Bool, pal: TransferPalette) -> some View {
        Button(intent: TransferSelectStationIntent(stationName: station.name, stationId: station.stationId)) {
            Text(station.name)
                .font(.system(size: 10.5, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 4)
                .background(isSelected ? pal.fill : Color(.systemGray6), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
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
