import GRDB

// MARK: - GRDB 的紀錄型別（只在 Data 層用，不外露給 Domain）
private struct PickerStationRecord: Codable, FetchableRecord, TableRecord {
    var id: Int64?
    var name: String
    var stationId: String
    var system: String
    var sortOrder: Int

    static let databaseTableName = "widget_stations"

    enum CodingKeys: String, CodingKey {
        case id; case name
        case stationId = "station_id"
        case system
        case sortOrder = "sort_order"
    }
}

// MARK: - Repository（唯讀；寫入由 Flutter App 用 Drift 負責）
struct PickerStationRepositoryImpl: IPickerStationRepository {
    private let db: WidgetStationDatabase

    init(db: WidgetStationDatabase) { self.db = db }

    func getStations(system: String) throws -> [PickerStation] {
        try db.pool.read { conn in
            try PickerStationRecord
                .filter(Column("system") == system)
                .order(Column("sort_order").asc)
                .fetchAll(conn)
                .map { PickerStation(name: $0.name, stationId: $0.stationId, system: $0.system, sortOrder: $0.sortOrder) }
        }
    }
}
