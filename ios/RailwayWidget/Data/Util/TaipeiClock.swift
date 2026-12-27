import Foundation

enum TaipeiClock {
    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = TimeZone(identifier: "Asia/Taipei")
        f.dateFormat = "HH:mm"
        return f
    }()

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = TimeZone(identifier: "Asia/Taipei")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private static let monthDayWeekdayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_Hant_TW")
        f.calendar = Calendar(identifier: .gregorian)
        f.timeZone = TimeZone(identifier: "Asia/Taipei")
        f.dateFormat = "M/d EEE"
        return f
    }()

    static func nowTime(_ date: Date) -> String {
        timeFormatter.string(from: date)
    }

    /// 班次的出發／到達時刻，以台北時間的 HH:mm 顯示。
    static func trainTime(_ date: Date) -> String {
        timeFormatter.string(from: date)
    }

    static func todayDate(_ date: Date = Date()) -> String {
        dateFormatter.string(from: date)
    }

    /// 台北時區的月／日與星期，例如 "4/27 週一"。
    static func monthDayWeekday(_ date: Date) -> String {
        monthDayWeekdayFormatter.string(from: date)
    }

    /// "2026-04-27" → "4/27 週一"。
    static func monthDayWeekday(_ date: String) -> String? {
        dateFormatter.date(from: date).map(monthDayWeekdayFormatter.string(from:))
    }

    /// 台北沒有日光節約時間，隔天就是 24 小時後。
    static func tomorrowDate(_ date: Date = Date()) -> String {
        todayDate(date.addingTimeInterval(24 * 60 * 60))
    }
}
