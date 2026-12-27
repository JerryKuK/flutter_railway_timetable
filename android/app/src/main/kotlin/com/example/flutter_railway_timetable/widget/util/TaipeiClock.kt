package com.example.flutter_railway_timetable.widget.util

import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.TimeZone

// 小工具的程式（查詢的操作、GetNextTrainsUseCase）一律用 Asia/Taipei 格式化日期與時間。
// 集中在這裡，SimpleDateFormat 的建立與時區設定只有一處，單元測試也能傳入固定的 `now`。
object TaipeiClock {
    val taipeiTz: TimeZone = TimeZone.getTimeZone("Asia/Taipei")

    fun todayDate(now: Date = Date()): String =
        SimpleDateFormat("yyyy-MM-dd", Locale.US).apply { timeZone = taipeiTz }.format(now)

    fun nowTime(now: Date = Date()): String = hourMinute(now)

    // 班次的出發／到達時刻，以台北時間的 HH:mm 顯示。
    fun trainTime(time: Date): String = hourMinute(time)

    private fun hourMinute(time: Date): String =
        SimpleDateFormat("HH:mm", Locale.US).apply { timeZone = taipeiTz }.format(time)

    // "2026-04-27" → "4/27 週一"。
    fun monthDayWeekday(date: String): String {
        val cal = Calendar.getInstance(taipeiTz).apply {
            time = SimpleDateFormat("yyyy-MM-dd", Locale.US).apply { timeZone = taipeiTz }.parse(date)!!
        }
        val weekday = "日一二三四五六"[cal.get(Calendar.DAY_OF_WEEK) - 1]
        return "${cal.get(Calendar.MONTH) + 1}/${cal.get(Calendar.DAY_OF_MONTH)} 週$weekday"
    }

    fun tomorrowDate(now: Date = Date()): String {
        val cal = Calendar.getInstance(taipeiTz).apply {
            time = now
            add(Calendar.DAY_OF_MONTH, 1)
        }
        return todayDate(cal.time)
    }
}