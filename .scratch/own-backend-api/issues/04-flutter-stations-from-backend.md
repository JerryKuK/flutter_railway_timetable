# 04: [Flutter] 車站清單改向後端取

Status: ready-for-agent

**What to build:** 選站畫面的台鐵與高鐵車站都來自後端。台鐵車站帶著縣市，旅客照樣能先選縣市再挑車站。細節見 `../spec.md` 的「後端的 API 契約」。

台鐵車站的縣市欄位來自後端專案 `.scratch/tra-station-city/` 的 01；那張完成前，後端不會回這個欄位。

**Blocked by:** 01；後端專案的 `tra-station-city/issues/01`

- [ ] 台鐵與高鐵的車站清單都打後端的車站端點，後端網址來自 01，請求不帶 TDX 的 token
- [ ] 台鐵車站的代碼、中文站名、縣市分別來自 `station_id`、`name_zh`、`city`
- [ ] 選站畫面的縣市篩選行為與現在相同；`city` 是空字串的車站只出現在「全部」
- [ ] 高鐵車站的代碼與中文站名來自後端；站名把「台」換成「臺」的處理保留；高鐵車站仍然沒有縣市
- [ ] 車站清單仍只快取在記憶體，App 一次執行期間每個鐵路系統只取一次
- [ ] 車站清單載入失敗時顯示錯誤與重試，行為與現在相同
- [ ] 兩支 TDX 車站端點的呼叫，以及因此變成孤兒的 DTO 移除
- [ ] `HomeBloc` 的測試涵蓋：台鐵車站帶縣市、車站載入失敗
- [ ] 兩個 repository 的車站測試 mock Retrofit 介面；回應解析的測試用後端真實形狀的 JSON
- [ ] 產生檔重新產生並一起 commit
- [ ] `flutter analyze --no-fatal-infos && flutter test` 通過
