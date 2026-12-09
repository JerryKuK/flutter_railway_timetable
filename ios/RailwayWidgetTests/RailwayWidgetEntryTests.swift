import Testing
import Foundation

@Suite("RailwayWidgetEntry — placeholder factories")
struct RailwayWidgetEntryTests {

    // MARK: - Task 3.1 — hsrPlaceholderRoute defaults to 臺北 → 左營

    @Test("hsrPlaceholderRoute uses traditional '臺北' and '左營' for HSR system")
    func hsrPlaceholderRoute_isTaipeiToZuoying() {
        let route = RailwayWidgetEntry.hsrPlaceholderRoute
        #expect(route.system == .hsr)
        #expect(route.fromName == "臺北", "Expected traditional '臺' character, not '台'")
        #expect(route.toName == "左營")
    }

    @Test("trPlaceholderRoute uses 臺北 → 高雄 for TR system")
    func trPlaceholderRoute_isTaipeiToKaohsiung() {
        let route = RailwayWidgetEntry.trPlaceholderRoute
        #expect(route.system == .tr)
        #expect(route.fromName == "臺北")
        #expect(route.toName == "高雄")
    }

    @Test("hsrPlaceholder entry carries HSR system and empty schedules")
    func hsrPlaceholder_isHSRWithNoSchedules() {
        let entry = RailwayWidgetEntry.hsrPlaceholder
        #expect(entry.route.system == .hsr)
        #expect(entry.schedules.isEmpty)
        #expect(entry.pickerMode == "none")
        #expect(entry.lastError == nil)
    }

    // MARK: - 錯誤碼對應的顯示字樣

    private func entry(lastError: String?) -> RailwayWidgetEntry {
        let p = RailwayWidgetEntry.trPlaceholder
        return RailwayWidgetEntry(
            date: p.date, route: p.route, schedules: [], pickerMode: "none",
            lastError: lastError, pickerStations: [], lastUpdate: nil
        )
    }

    @Test("ERR_NO_BASE_URL 顯示「請先開啟 App」")
    func noBaseUrl_message() {
        #expect(entry(lastError: "ERR_NO_BASE_URL").errorMessage == "請先開啟 App")
    }

    @Test("ERR_DATE_UNAVAILABLE 顯示「這天的時刻表尚未提供」")
    func dateUnavailable_message() {
        #expect(entry(lastError: "ERR_DATE_UNAVAILABLE").errorMessage == "這天的時刻表尚未提供")
    }

    @Test("其他錯誤碼顯示「查詢失敗，請稍後再試」，與 Android 一致")
    func otherError_showsGenericFailure() {
        for code in ["ERR_HTTP_503", "ERR_HTTP_429", "ERR: The Internet connection appears to be offline."] {
            #expect(entry(lastError: code).errorMessage == "查詢失敗，請稍後再試")
        }
    }

    @Test("沒有錯誤時 errorMessage 是 nil")
    func noError_nil() {
        #expect(entry(lastError: nil).errorMessage == nil)
    }
}
