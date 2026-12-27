import GRDB
import Foundation

final class WidgetStationDatabase {
    let pool: DatabasePool

    // 開啟 Flutter App（Dart／Drift）寫的共用 SQLite。
    // 用 DatabasePool：小工具這邊以 WAL 讀取，不會跟主 App 一直開著的寫入連線衝突。
    static func make() -> WidgetStationDatabase? {
        guard let containerURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: AppGroup.id
        ) else { return nil }
        let dbPath = containerURL.appendingPathComponent("widget_stations.db").path
        var config = Configuration()
        config.maximumReaderCount = 1
        guard let pool = try? DatabasePool(path: dbPath, configuration: config) else { return nil }
        return WidgetStationDatabase(pool: pool)
    }

    private init(pool: DatabasePool) {
        self.pool = pool
    }
}
