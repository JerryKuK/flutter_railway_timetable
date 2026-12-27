package com.example.flutter_railway_timetable.widget.presentation

import com.example.flutter_railway_timetable.widget.domain.entity.BackendFailure

// 寫進 widget_last_error 的錯誤碼，顯示時由 display 換成字樣（與 iOS 的錯誤碼一致）。
object WidgetErrorText {
    const val ERR_NO_BASE_URL = "ERR_NO_BASE_URL"
    const val ERR_DATE_UNAVAILABLE = "ERR_DATE_UNAVAILABLE"
    const val ERR_QUERY_FAILED = "ERR_QUERY_FAILED"

    // 向後端取資料失敗時要存下的錯誤碼。
    fun code(reason: BackendFailure): String = when (reason) {
        BackendFailure.NO_BASE_URL -> ERR_NO_BASE_URL
        BackendFailure.DATE_UNAVAILABLE -> ERR_DATE_UNAVAILABLE
        BackendFailure.QUERY_FAILED -> ERR_QUERY_FAILED
    }

    // 不認得的值（含舊版直接存的字樣）一律當成查詢失敗。
    fun display(lastError: String): String = when (lastError) {
        ERR_NO_BASE_URL -> "請先開啟 App"
        ERR_DATE_UNAVAILABLE -> "這天的時刻表尚未提供"
        else -> "查詢失敗，請稍後再試"
    }
}
