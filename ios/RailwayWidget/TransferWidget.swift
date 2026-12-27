import WidgetKit
import SwiftUI

struct TransferTimelineProvider: TimelineProvider {
    private let dataSource = TransferWidgetDataSource()
    private let widgetDb: WidgetStationDatabase? = WidgetStationDatabase.make()

    func placeholder(in context: Context) -> TransferWidgetEntry { .placeholder }

    func getSnapshot(in context: Context, completion: @escaping (TransferWidgetEntry) -> Void) {
        completion(.placeholder)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TransferWidgetEntry>) -> Void) {
        let route = dataSource.loadRoute()
        let pickerMode = dataSource.loadPickerMode()
        let entry = TransferWidgetEntry(
            date: Date(), route: route, pickerMode: pickerMode,
            pickerStations: pickerMode.flatMap(route.system(for:)).map(stations(for:)) ?? [],
            transferStations: dataSource.loadTransferStations(),
            transferStationsError: dataSource.loadTransferStationsError(),
            searchResult: dataSource.loadSearchResult(),
            searchError: dataSource.loadSearchError(),
            lastUpdate: dataSource.loadLastUpdate(),
            isInRouteSetup: dataSource.loadIsInRouteSetup()
        )
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func stations(for system: RailwaySystem) -> [PickerStation] {
        guard let widgetDb else { return PickerStationDefaults.stations(for: system.rawValue) }
        return GetPickerStationsUseCase(repository: PickerStationRepositoryImpl(db: widgetDb))
            .execute(system: system.rawValue)
    }
}

struct TransferMediumWidget: Widget {
    nonisolated static let kind = "TransferWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: Self.kind, provider: TransferTimelineProvider()) { entry in
            TransferWidgetView(entry: entry)
                .containerBackground(.background, for: .widget)
        }
        .configurationDisplayName("轉乘時刻表")
        .description("顯示台鐵與高鐵轉乘的下一趟行程")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

#Preview(as: .systemMedium) {
    TransferMediumWidget()
} timeline: {
    TransferWidgetEntry.placeholder
}
