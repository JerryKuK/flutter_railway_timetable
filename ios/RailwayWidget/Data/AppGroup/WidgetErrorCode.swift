import Foundation

/// 寫進 App Group `*_widget_last_error` 的錯誤碼；寫入端與顯示端共用。
enum WidgetErrorCode {
    static let noBaseUrl = "ERR_NO_BASE_URL"
    static let dateUnavailable = "ERR_DATE_UNAVAILABLE"
    static let queryFailed = "ERR_QUERY_FAILED"

    /// 把查詢失敗轉成錯誤碼；沒有對應的錯誤一律顯示成查詢失敗。
    static func of(_ error: Error) -> String {
        switch error {
        case is MissingBaseURLError:                return noBaseUrl
        case BackendAPIError.dateUnavailable:       return dateUnavailable
        case BackendAPIError.httpError(let status): return "ERR_HTTP_\(status)"
        default:                                    return queryFailed
        }
    }
}
