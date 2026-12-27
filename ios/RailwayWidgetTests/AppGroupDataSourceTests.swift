import Testing
import Foundation

@Suite("台鐵／高鐵小工具的儲存層：狀態存在哪些 key、什麼格式")
struct AppGroupDataSourceTests {

    // 每個測試用獨立的 suite，互不影響。
    private func freshSuite() -> String { "test.\(UUID().uuidString)" }

    private let sampleTRRoute = WidgetRoute(
        system: .tr, fromId: "1000", fromName: "臺北", toId: "4400", toName: "高雄"
    )
    private let sampleHSRRoute = WidgetRoute(
        system: .hsr, fromId: "1000", fromName: "臺北", toId: "1070", toName: "左營"
    )

    @Test("舊版照原本格式存的五個 key，讀成一個狀態")
    func load_readsStoredKeys() throws {
        let suite = freshSuite()
        let d = try #require(UserDefaults(suiteName: suite))
        d.set(#"{"system":"TR","fromId":"1000","fromName":"臺北","toId":"4400","toName":"高雄"}"#, forKey: "tr_widget_route")
        d.set("to", forKey: "tr_widget_picker_mode")
        d.set(
            try JSONSerialization.data(withJSONObject: [["dep": "08:00", "arr": "12:00", "type": "自強", "num": "#171"]]),
            forKey: "tr_widget_schedules"
        )
        d.set("ERR_HTTP_500", forKey: "tr_widget_last_error")
        d.set("07:30", forKey: "tr_widget_last_update")

        #expect(AppGroupDataSource(system: .tr, suiteName: suite).load() == RailwayWidgetState(
            route: sampleTRRoute, pickerMode: .to,
            schedules: [TrainSchedule(departureTime: "08:00", arrivalTime: "12:00", trainType: "自強", trainNumber: "#171")],
            lastError: "ERR_HTTP_500", lastUpdate: "07:30"
        ))
    }

    @Test("什麼都沒存過：讀到空的狀態")
    func load_nothingStored() {
        #expect(AppGroupDataSource(system: .hsr, suiteName: freshSuite()).load() == RailwayWidgetState())
    }

    @Test("改狀態：五個 key 的名稱與格式不變，另一個鐵路系統的資料不受影響")
    func update_writesSameKeysAndFormats() throws {
        let suite = freshSuite()
        AppGroupDataSource(system: .tr, suiteName: suite).update { $0.lastUpdate = "06:00" }

        AppGroupDataSource(system: .hsr, suiteName: suite).update { state in
            state.route = sampleHSRRoute
            state.pickerMode = .from
            state.schedules = [TrainSchedule(departureTime: "09:06", arrivalTime: "11:09", trainType: "", trainNumber: "#617")]
            state.lastError = "ERR_TEST"
            state.lastUpdate = "08:42"
        }

        let d = try #require(UserDefaults(suiteName: suite))
        let route = try #require(d.string(forKey: "hsr_widget_route")?.data(using: .utf8))
        #expect(try JSONSerialization.jsonObject(with: route) as? [String: String] == [
            "system": "HSR", "fromId": "1000", "fromName": "臺北", "toId": "1070", "toName": "左營",
        ])
        #expect(d.string(forKey: "hsr_widget_picker_mode") == "from")
        let schedules = try #require(d.data(forKey: "hsr_widget_schedules"))
        #expect(try JSONSerialization.jsonObject(with: schedules) as? [[String: String]] == [
            ["dep": "09:06", "arr": "11:09", "type": "", "num": "#617"],
        ])
        #expect(d.string(forKey: "hsr_widget_last_error") == "ERR_TEST")
        #expect(d.string(forKey: "hsr_widget_last_update") == "08:42")
        #expect(AppGroupDataSource(system: .tr, suiteName: suite).load() == RailwayWidgetState(lastUpdate: "06:00"))
    }

    @Test("只寫有改到的 key：開選站畫面不會重寫路線、班次、錯誤與更新時間")
    func update_writesOnlyChangedKeys() throws {
        let suite = freshSuite()
        let ds = AppGroupDataSource(system: .tr, suiteName: suite)

        ds.update { $0.pickerMode = .from }

        let d = try #require(UserDefaults(suiteName: suite))
        #expect(d.string(forKey: "tr_widget_picker_mode") == "from")
        for key in ["tr_widget_route", "tr_widget_schedules", "tr_widget_last_error", "tr_widget_last_update"] {
            #expect(d.object(forKey: key) == nil, "\(key) 沒有改到，不該被寫")
        }
    }

    @Test("把錯誤改回沒有值：key 被拿掉；選站模式關著時存 none")
    func update_clearedValues() throws {
        let suite = freshSuite()
        let ds = AppGroupDataSource(system: .tr, suiteName: suite)
        ds.update { $0.lastError = "ERR_TEST"; $0.pickerMode = .to }

        ds.update { $0.lastError = nil; $0.pickerMode = nil }

        let d = try #require(UserDefaults(suiteName: suite))
        #expect(d.object(forKey: "tr_widget_last_error") == nil)
        #expect(d.string(forKey: "tr_widget_picker_mode") == "none")
        #expect(d.object(forKey: "tr_widget_route") == nil, "沒選過車站時不寫路線")
    }

    @Test("台鐵與高鐵存在同一個 suite：各讀各的，沒有前綴的舊 key 不會被寫到")
    func trAndHSR_doNotCollide() throws {
        let suite = freshSuite()
        let tr = AppGroupDataSource(system: .tr, suiteName: suite)
        let hsr = AppGroupDataSource(system: .hsr, suiteName: suite)

        tr.update { $0.route = sampleTRRoute; $0.lastUpdate = "08:00" }
        hsr.update { $0.route = sampleHSRRoute; $0.lastUpdate = "17:30" }

        #expect(tr.load() == RailwayWidgetState(route: sampleTRRoute, lastUpdate: "08:00"))
        #expect(hsr.load() == RailwayWidgetState(route: sampleHSRRoute, lastUpdate: "17:30"))
        let d = try #require(UserDefaults(suiteName: suite))
        for key in ["widget_route", "widget_picker_mode", "widget_schedules", "widget_last_error", "widget_last_update"] {
            #expect(d.object(forKey: key) == nil)
        }
    }

    // MARK: - 選站模式

    @Test("選站模式存進去的字串不變：from、to")
    func pickerMode_storedStrings() {
        let suite = freshSuite()
        let ds = AppGroupDataSource(system: .tr, suiteName: suite)
        let d = UserDefaults(suiteName: suite)

        ds.update { $0.pickerMode = .from }
        #expect(d?.string(forKey: "tr_widget_picker_mode") == "from")
        #expect(ds.load().pickerMode == .from)

        ds.update { $0.pickerMode = .to }
        #expect(d?.string(forKey: "tr_widget_picker_mode") == "to")
        #expect(ds.load().pickerMode == .to)
    }

    @Test("存的是 none 或認不得的字串：選站畫面是關著的")
    func pickerMode_unknownIsClosed() {
        let suite = freshSuite()
        let ds = AppGroupDataSource(system: .hsr, suiteName: suite)

        for stored in ["none", "sideways"] {
            UserDefaults(suiteName: suite)?.set(stored, forKey: "hsr_widget_picker_mode")
            #expect(ds.load().pickerMode == nil)
        }
    }
}
