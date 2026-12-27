# 鐵路時刻表

查詢台鐵與高鐵班次的 App，以及在手機主畫面顯示接下來班次的桌面小工具。

## Language

### 鐵路

**鐵路系統**:
提供班次的鐵路業者，本專案有台鐵與高鐵兩個。
_Avoid_: 鐵路類型
_程式碼_: `RailwayType`、`RailwaySystem`

**台鐵**:
臺灣鐵路公司營運的鐵路系統。
_Avoid_: 臺鐵
_程式碼_: `tra`、`TR`、`TRA`

**高鐵**:
台灣高速鐵路公司營運的鐵路系統。
_程式碼_: `hsr`、`HSR`、`THSR`

**車站**:
班次停靠、旅客可以上下車的地點，只屬於一個鐵路系統。App 裡的站名一律用「臺」，例如臺北、臺中；比對與搜尋時「臺」「台」視為相同。
_Avoid_: 站台、站點
_程式碼_: `Station`、`PickerStation`

**縣市**:
車站所在的直轄市、縣或市，一律用「臺」，例如臺北市、新竹縣。
_Avoid_: 城市、地區
_程式碼_: `city`

### 班次

**班次**:
某一天從出發站開往到達站的一班車。
_Avoid_: 列車
_程式碼_: `Train`、`TrainSchedule`、`WidgetSchedule`

**車次**:
鐵路系統給一個班次的編號。
_程式碼_: `trainNo`

**營運日**:
一個班次所屬的日期；跨過午夜才抵達出發站的班次，營運日是旅客查詢那天的前一天。
_程式碼_: `service_date`

**出發站**:
旅客在一次查詢中上車的車站。
_Avoid_: 起站
_程式碼_: `departure`、`from`、`origin`

**到達站**:
旅客在一次查詢中下車的車站。
_Avoid_: 迄站
_程式碼_: `arrival`、`to`、`destination`

**路線**:
同一個鐵路系統內的一組出發站與到達站。
_程式碼_: `WidgetRoute`

### 轉乘

**轉乘**:
在轉乘站從一個鐵路系統換到另一個，一趟只換一次。同一個鐵路系統內的換車不算。
_Avoid_: 轉車、換車、接駁
_程式碼_: `transfer`

**轉乘站**:
可以互相轉乘的一對車站，台鐵一個、高鐵一個，例如台鐵的新烏日與高鐵的臺中。
_Avoid_: 共構站、轉運站
_程式碼_: `transfer_station`、`via`

**轉乘方向**:
一趟轉乘先搭哪個鐵路系統、再搭哪個，只有台鐵轉乘高鐵與高鐵轉乘台鐵兩種。
_Avoid_: 去程、回程
_程式碼_: `TransferDirection`

**第一段**:
轉乘之前搭的班次，從出發站到轉乘站。
_Avoid_: 前段、去程
_程式碼_: `first_leg`

**第二段**:
轉乘之後搭的班次，從轉乘站到到達站。
_Avoid_: 後段、接駁班次
_程式碼_: `second_legs`

### 使用者介面

**近期查詢**:
使用者最近查過的路線。
_Avoid_: 查詢紀錄、最近查詢
_程式碼_: `RecentSearch`

**桌面小工具**:
放在手機主畫面上、顯示某條路線接下來班次的元件。
_Avoid_: 單獨寫 Widget（Flutter 的畫面元件也叫 Widget）
_程式碼_: `RailwayWidget`、`HSRMediumWidget`、`RailwayGlanceWidget`、`HSRRailwayGlanceWidget`

### 資料來源

**後端**:
自家營運、提供車站、班次與票價的服務；App 與桌面小工具只向它取資料。
_Avoid_: 伺服器、API server
_程式碼_: `go_railway_timetable`、`API_BASE_URL`
