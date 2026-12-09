package com.example.flutter_railway_timetable.widget.presentation

import org.junit.Assert.assertEquals
import org.junit.Test

class WidgetErrorTextTest {

    @Test
    fun `ERR_NO_BASE_URL 顯示請先開啟 App`() {
        assertEquals("請先開啟 App", WidgetErrorText.display("ERR_NO_BASE_URL"))
    }

    @Test
    fun `ERR_DATE_UNAVAILABLE 顯示這天的時刻表尚未提供`() {
        assertEquals("這天的時刻表尚未提供", WidgetErrorText.display("ERR_DATE_UNAVAILABLE"))
    }

    @Test
    fun `查詢失敗字樣原樣顯示`() {
        assertEquals("查詢失敗，請稍後再試", WidgetErrorText.display("查詢失敗，請稍後再試"))
    }
}
