import Foundation

extension AppGroupDataSource {
    /// Maps a fetch error to a stable string code and persists it as `lastError`,
    /// while clearing schedules so the widget shows the error state.
    func recordFetchError(_ error: Error) {
        let message: String
        if let api = error as? BackendAPIError {
            message = api.code
        } else {
            message = "ERR: \(error.localizedDescription)"
        }
        saveRefreshError(message)
    }
}
