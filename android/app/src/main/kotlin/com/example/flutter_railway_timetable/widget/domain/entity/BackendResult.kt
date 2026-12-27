package com.example.flutter_railway_timetable.widget.domain.entity

// 向後端取資料失敗的三種原因。
enum class BackendFailure { NO_BASE_URL, DATE_UNAVAILABLE, QUERY_FAILED }

// 取到的值，或失敗的原因。
sealed interface BackendResult<out T> {
    data class Success<T>(val value: T) : BackendResult<T>
    data class Failure(val reason: BackendFailure) : BackendResult<Nothing>
}
