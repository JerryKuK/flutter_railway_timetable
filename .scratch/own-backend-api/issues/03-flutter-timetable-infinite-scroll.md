# 03: [Flutter] 時刻表往下滑載入下一批

Status: done

**What to build:** 旅客把時刻表滑到底時，App 自動載入接下來的 20 個班次，直到整天載完為止。下一批載入失敗時，已經看到的班次留在畫面上，清單底部出現重試。細節見 `../spec.md` 的「Flutter App」。

**Blocked by:** 02

- [x] 安裝 `infinite_scroll_pagination`；`TimetableBloc` 持有它的分頁狀態，畫面用它的 sliver 清單接進現有的捲動結構，不使用它的 controller
- [x] `TimetableBloc` 多一個「載入下一頁」事件；滑到清單底部時觸發
- [x] 每頁筆數不傳給後端；已載入的筆數小於後端回的 `total` 時才有下一頁
- [x] 全部載完後，清單底部不再顯示載入中
- [x] 下一頁載入失敗時，已載入的班次保留，清單底部顯示套件內建的重試；按下後重新載入那一頁
- [x] 重新查詢（換出發站、到達站、日期或時間，或按重試）時，從第一頁重新開始，不殘留上一次的班次
- [x] 02 的畫面狀態（第一頁載入中、無班次、這天尚未提供、第一頁失敗）行為不變
- [x] `TimetableBloc` 的測試涵蓋：載入下一頁後班次接在後面、載完後沒有下一頁、下一頁失敗時保留已載入的班次、下一頁重試成功、重新查詢時清空
- [x] repository 的測試涵蓋送出的 `page`
- [x] `flutter analyze --no-fatal-infos && flutter test` 通過

## Comments

- 實作：`TimetableState.loaded` 改為持有 `PagingState<int, Train>`，第一頁載入中、無班次、尚未提供、第一頁失敗沿用 02 的狀態；有班次之後的「還有下一頁／已載完／下一頁失敗」由 `PagingState` 的 `hasNextPage`、`error` 表達。新增 `TimetableEvent.loadNextPage()`，`PagedSliverList` 的 `fetchNextPage` 與套件內建的下一頁重試都送這個事件。
- repository 送出 `page` 的測試在 02 已涵蓋（台鐵、高鐵各一），這次沒有新增。
