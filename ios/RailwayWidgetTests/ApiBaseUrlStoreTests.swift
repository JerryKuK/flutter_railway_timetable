import Testing
import Foundation

@Suite("ApiBaseUrlStore — App 寫入、桌面小工具讀取的後端網址")
struct ApiBaseUrlStoreTests {

    // 每個測試用獨立的 suite，避免互相污染。
    private func freshSuite() -> String { "test.\(UUID().uuidString)" }

    @Test("save 寫入不帶 tr_/hsr_ 前綴的 key 'api_base_url'")
    func save_writesUnprefixedKey() throws {
        let suite = freshSuite()
        ApiBaseUrlStore(suiteName: suite).save("https://localhost:8443")

        let d = UserDefaults(suiteName: suite)
        #expect(d?.string(forKey: "api_base_url") == "https://localhost:8443")
        #expect(d?.string(forKey: "tr_api_base_url") == nil)
        #expect(d?.string(forKey: "hsr_api_base_url") == nil)
    }

    @Test("load 讀回 save 寫入的值")
    func save_load_roundTrip() throws {
        let suite = freshSuite()
        let store = ApiBaseUrlStore(suiteName: suite)
        store.save("https://localhost:8443")
        #expect(store.load() == "https://localhost:8443")
    }

    @Test("從未寫入時 load 回傳 nil")
    func load_defaultNil() throws {
        #expect(ApiBaseUrlStore(suiteName: freshSuite()).load() == nil)
    }

    @Test("預設 suite 是小工具的 App Group")
    func defaultSuite_isAppGroup() throws {
        #expect(ApiBaseUrlStore.appGroupID == "group.com.jerry.railwaytimetable.widget")
    }
}
