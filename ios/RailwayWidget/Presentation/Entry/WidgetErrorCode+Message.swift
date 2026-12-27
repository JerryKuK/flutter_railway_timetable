import Foundation

extension WidgetErrorCode {
    /// 錯誤碼要顯示的字樣：認得的換成說明，其餘一律是查詢失敗。
    static func message(for code: String) -> String {
        switch code {
        case noBaseUrl:       return "請先開啟 App"
        case dateUnavailable: return "這天的時刻表尚未提供"
        default:              return "查詢失敗，請稍後再試"
        }
    }
}
