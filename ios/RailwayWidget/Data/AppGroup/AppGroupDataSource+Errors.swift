import Foundation

extension AppGroupDataSource {
    /// Maps a fetch error to a stable string code and persists it as `lastError`,
    /// while clearing schedules so the widget shows the error state.
    func recordFetchError(_ error: Error) {
        saveRefreshError(WidgetErrorCode.of(error))
    }
}
