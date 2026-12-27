struct GetPickerStationsUseCase {
    private let repository: IPickerStationRepository

    init(repository: IPickerStationRepository) {
        self.repository = repository
    }

    /// 回傳 `system` 排好順序的選站清單。
    /// 預設的車站由 Flutter App 第一次啟動時寫進資料庫（Dart／Drift）。
    /// 資料庫讀不到或是空的，就用寫在程式裡的預設清單；不足 10 站時用它補到 10 站。
    func execute(system: String) -> [PickerStation] {
        do {
            let dbStations = try repository.getStations(system: system)
            guard !dbStations.isEmpty else {
                return PickerStationDefaults.stations(for: system)
            }
            if dbStations.count < 10 {
                let existingNames = Set(dbStations.map { $0.name })
                let extras = PickerStationDefaults.stations(for: system)
                    .filter { !existingNames.contains($0.name) }
                return Array((dbStations + extras).prefix(10))
            }
            return dbStations
        } catch {
            return PickerStationDefaults.stations(for: system)
        }
    }
}
