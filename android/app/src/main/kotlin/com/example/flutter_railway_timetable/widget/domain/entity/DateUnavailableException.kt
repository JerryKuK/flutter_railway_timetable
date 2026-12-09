package com.example.flutter_railway_timetable.widget.domain.entity

// 後端沒有保存這個營運日的時刻表（班次查詢回 404）；與「當天沒有班次」不同。
class DateUnavailableException(date: String) : Exception("timetable for $date is not available")
