import Testing
import Foundation

private struct FakePickerStationRepository: IPickerStationRepository {
    var stations: [PickerStation] = []
    var error: Error?

    func getStations(system: String) throws -> [PickerStation] {
        if let error { throw error }
        return stations
    }
}

@Suite("GetPickerStationsUseCase — 資料庫的車站在前，不足用預設清單補滿")
struct GetPickerStationsUseCaseTests {

    private func hsr(_ pairs: [(String, String)]) -> [PickerStation] {
        pairs.enumerated().map { i, pair in
            PickerStation(name: pair.0, stationId: pair.1, system: "HSR", sortOrder: i)
        }
    }

    private func names(_ repository: FakePickerStationRepository, system: String) -> [String] {
        GetPickerStationsUseCase(repository: repository).execute(system: system).map(\.name)
    }

    @Test("高鐵資料庫不足 12 站：用預設清單裡還沒出現的站依序補到 12 站")
    func hsr_toppedUpToTwelve() {
        let repository = FakePickerStationRepository(
            stations: hsr([("左營", "1070"), ("臺北", "1000"), ("臺中", "1040")])
        )

        #expect(names(repository, system: "HSR") == [
            "左營", "臺北", "臺中", "南港", "板橋", "桃園", "新竹", "苗栗", "彰化", "雲林", "嘉義", "臺南",
        ])
    }

    @Test("高鐵資料庫有 10 站：也補到 12 站")
    func hsr_tenRows_toppedUpToTwelve() {
        let ten = Array(PickerStationDefaults.stations(for: "HSR").prefix(10))

        #expect(names(FakePickerStationRepository(stations: ten), system: "HSR") == ten.map(\.name) + ["臺南", "左營"])
    }

    @Test("台鐵資料庫不足 10 站：補到 10 站，資料庫的排在前面")
    func tr_toppedUpToTen() {
        let repository = FakePickerStationRepository(stations: [
            PickerStation(name: "基隆", stationId: "0900", system: "TR", sortOrder: 0),
            PickerStation(name: "新竹", stationId: "1210", system: "TR", sortOrder: 1),
        ])

        #expect(names(repository, system: "TR") == [
            "基隆", "新竹", "臺北", "板橋", "桃園", "臺中", "臺南", "高雄", "花蓮", "臺東",
        ])
    }

    @Test("資料庫有預設清單沒有的站名：排在前面，補到預設清單的站數為止")
    func unknownName_keptInFront() {
        let repository = FakePickerStationRepository(stations: hsr([("測試站", "9999")]))

        #expect(names(repository, system: "HSR") == [
            "測試站", "南港", "臺北", "板橋", "桃園", "新竹", "苗栗", "臺中", "彰化", "雲林", "嘉義", "臺南",
        ])
    }

    @Test("資料庫是空的或讀不到：整份用預設清單")
    func emptyOrUnreadable_usesDefaults() {
        let defaults = PickerStationDefaults.stations(for: "HSR").map(\.name)

        #expect(names(FakePickerStationRepository(), system: "HSR") == defaults)
        #expect(names(FakePickerStationRepository(error: URLError(.cannotOpenFile)), system: "HSR") == defaults)
    }

    @Test("資料庫的站數已經夠：原樣回傳")
    func enoughRows_returnedAsIs() {
        let reordered = Array(PickerStationDefaults.stations(for: "HSR").reversed())

        #expect(GetPickerStationsUseCase(repository: FakePickerStationRepository(stations: reordered))
            .execute(system: "HSR") == reordered)
    }
}
