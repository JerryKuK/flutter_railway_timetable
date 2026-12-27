struct GetPickerStationsUseCase {
    private let repository: IPickerStationRepository

    init(repository: IPickerStationRepository) {
        self.repository = repository
    }

    /// 回傳 `system` 排好順序的選站清單。
    /// 預設的車站由 Flutter App 第一次啟動時寫進資料庫（Dart／Drift）。
    /// 資料庫讀不到或是空的，就用寫在程式裡的預設清單；
    /// 不足預設清單的站數（台鐵 10、高鐵 12）時用它補滿。
    func execute(system: String) -> [PickerStation] {
        let defaults = PickerStationDefaults.stations(for: system)
        do {
            let dbStations = try repository.getStations(system: system)
            guard !dbStations.isEmpty else { return defaults }
            if dbStations.count < defaults.count {
                let existingNames = Set(dbStations.map { $0.name })
                let extras = defaults.filter { !existingNames.contains($0.name) }
                return Array((dbStations + extras).prefix(defaults.count))
            }
            return dbStations
        } catch {
            return defaults
        }
    }
}
