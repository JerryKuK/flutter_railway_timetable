import Testing
import Foundation

@Suite("TrainScheduleRepositoryImpl.make — 後端網址從 App Group 讀")
struct TrainScheduleRepositoryMakeTests {

    // 每個測試用獨立的 suite，避免互相污染。
    private func freshStore() -> ApiBaseUrlStore { ApiBaseUrlStore(suiteName: "test.\(UUID().uuidString)") }

    @Test("沒有後端網址（還沒開過 App）：丟出錯誤碼 ERR_NO_BASE_URL")
    func missingBaseUrl_throwsNoBaseUrl() throws {
        #expect(throws: MissingBaseURLError.self) { try TrainScheduleRepositoryImpl.make(store: freshStore()) }
        #expect(WidgetErrorCode.of(MissingBaseURLError()) == "ERR_NO_BASE_URL")
    }

    @Test("後端網址是空字串：同樣丟出 MissingBaseURLError")
    func emptyBaseUrl_throwsNoBaseUrl() throws {
        let store = freshStore()
        store.save("")
        #expect(throws: MissingBaseURLError.self) { try TrainScheduleRepositoryImpl.make(store: store) }
    }

    @Test("有後端網址：建立成功")
    func baseUrlPresent_makesRepository() throws {
        let store = freshStore()
        store.save("https://localhost:8443")
        _ = try TrainScheduleRepositoryImpl.make(store: store)
    }

    @Test("404 的錯誤碼是 ERR_DATE_UNAVAILABLE")
    func dateUnavailable_code() {
        #expect(WidgetErrorCode.of(BackendAPIError.dateUnavailable) == "ERR_DATE_UNAVAILABLE")
    }

    @Test("斷線、逾時這類失敗的錯誤碼固定是 ERR_QUERY_FAILED，不帶系統的說明文字")
    func otherFailure_code() {
        #expect(WidgetErrorCode.of(URLError(.timedOut)) == "ERR_QUERY_FAILED")
        #expect(WidgetErrorCode.of(URLError(.notConnectedToInternet)) == "ERR_QUERY_FAILED")
    }

    @Test("非 2xx 的錯誤碼帶狀態碼")
    func httpError_code() {
        #expect(WidgetErrorCode.of(BackendAPIError.httpError(503)) == "ERR_HTTP_503")
    }
}
