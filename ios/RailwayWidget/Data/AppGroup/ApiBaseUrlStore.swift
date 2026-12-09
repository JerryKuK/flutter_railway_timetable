import Foundation

/// 後端網址：App（Runner）啟動時寫入，台鐵與高鐵小工具共用讀取。
/// 不屬於各小工具的狀態，所以 key 不加 tr_/hsr_ 前綴。
/// 這個檔同時編進 Runner，App 端與小工具端共用同一個 key。
struct ApiBaseUrlStore {
    static let appGroupID = "group.com.jerry.railwaytimetable.widget"
    private static let key = "api_base_url"

    private let suiteName: String

    init(suiteName: String = Self.appGroupID) {
        self.suiteName = suiteName
    }

    private var defaults: UserDefaults? { UserDefaults(suiteName: suiteName) }

    func save(_ url: String) {
        defaults?.set(url, forKey: Self.key)
    }

    func load() -> String? {
        defaults?.string(forKey: Self.key)
    }
}
