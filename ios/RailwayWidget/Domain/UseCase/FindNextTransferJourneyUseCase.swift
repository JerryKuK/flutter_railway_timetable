import Foundation

/// 挑出現在之後第一趟接得上第二段的行程；今天已經沒有第一段時改看隔天最早的。
struct FindNextTransferJourneyUseCase {
    private let repository: TransferRepository

    init(repository: TransferRepository) {
        self.repository = repository
    }

    /// 今天的查詢失敗往外丟；隔天的失敗當成沒有車。
    func execute(
        direction: TransferDirection, from: String, via: String, to: String, now: Date
    ) async throws -> TransferSearchResult {
        let today = TaipeiClock.todayDate(now)
        let todayTrains = try await repository.getTransferTrains(
            direction: direction, from: from, via: via, to: to, date: today, after: TaipeiClock.nowTime(now)
        )
        if !todayTrains.isEmpty { return Self.pick(todayTrains, serviceDate: today) }

        let tomorrow = TaipeiClock.tomorrowDate(now)
        let tomorrowTrains = (try? await repository.getTransferTrains(
            direction: direction, from: from, via: via, to: to, date: tomorrow, after: nil
        )) ?? []
        return tomorrowTrains.isEmpty ? .notFound(.noTrains) : Self.pick(tomorrowTrains, serviceDate: tomorrow)
    }

    private static func pick(_ trains: [TransferTrain], serviceDate: String) -> TransferSearchResult {
        for train in trains {
            guard let connection = train.connections.first else { continue }
            return .journey(TransferJourney(
                firstLeg: train.firstLeg, secondLeg: connection.secondLeg,
                transferMinutes: connection.transferMinutes, totalMinutes: connection.totalMinutes,
                serviceDate: serviceDate
            ))
        }
        return .notFound(.noConnection)
    }
}
