import Foundation

/// 寫進 App Group `*_widget_last_error` 的錯誤碼；寫入端與顯示端共用。
enum WidgetErrorCode {
    static let noBaseUrl = "ERR_NO_BASE_URL"
    static let dateUnavailable = "ERR_DATE_UNAVAILABLE"

    /// 錯誤碼要顯示的字樣：認得的換成說明，其餘一律是查詢失敗。
    static func message(for code: String) -> String {
        switch code {
        case noBaseUrl:       return "請先開啟 App"
        case dateUnavailable: return "這天的時刻表尚未提供"
        default:              return "查詢失敗，請稍後再試"
        }
    }

    /// 把查詢失敗轉成錯誤碼；沒有對應的錯誤一律顯示成查詢失敗。
    static func of(_ error: Error) -> String {
        switch error {
        case is MissingBaseURLError:                return noBaseUrl
        case BackendAPIError.dateUnavailable:       return dateUnavailable
        case BackendAPIError.httpError(let status): return "ERR_HTTP_\(status)"
        default:                                    return "ERR: \(error.localizedDescription)"
        }
    }
}
