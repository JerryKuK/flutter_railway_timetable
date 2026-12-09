import Foundation

protocol TrainScheduleRepository {
    /// `after` 為 nil 時從當天最早的班次開始；最多回傳 `limit` 班。
    func getTrains(from: String, to: String, system: RailwaySystem, date: String, after: String?, limit: Int) async throws -> [TrainSchedule]
}
