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

    static func nowTime(_ date: Date = Date()) -> String {
        timeFormatter.string(from: date)
    }

    /// 班次的出發／到達時刻，以台北時間的 HH:mm 顯示。
    static func trainTime(_ date: Date) -> String {
        timeFormatter.string(from: date)
    }

    static func todayDate(_ date: Date = Date()) -> String {
        dateFormatter.string(from: date)
    }
}
