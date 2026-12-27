package com.example.flutter_railway_timetable.widget.domain.entity

// 選站畫面列出的車站。屬於 domain 層，不依賴 Room／Drift 的結構細節。
data class PickerStation(
    val name: String,
    val stationId: String,
    val system: String,   // "TR" 或 "HSR"
    val sortOrder: Int,
)
