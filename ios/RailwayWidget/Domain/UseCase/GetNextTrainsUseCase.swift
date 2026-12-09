import Foundation

struct GetNextTrainsUseCase {
    private static let count = 2

    private let repository: TrainScheduleRepository

    init(repository: TrainScheduleRepository) {
        self.repository = repository
    }

    /// 今天現在之後的 2 班；不足時用隔天最早的班次補足，隔天查詢失敗就只回傳今天的。
    func execute(from: String, to: String, system: RailwaySystem, now: Date = Date()) async throws -> [TrainSchedule] {
        var result = try await repository.getTrains(
            from: from, to: to, system: system,
            date: TaipeiClock.todayDate(now), after: TaipeiClock.nowTime(now), limit: Self.count
        )

        if result.count < Self.count {
            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = TimeZone(identifier: "Asia/Taipei")!
            if let tomorrow = cal.date(byAdding: .day, value: 1, to: now),
               let tomorrowTrains = try? await repository.getTrains(
                   from: from, to: to, system: system,
                   date: TaipeiClock.todayDate(tomorrow), after: nil, limit: Self.count - result.count
               ) {
                result += tomorrowTrains
            }
        }

        return Array(result.prefix(Self.count))
    }
}
