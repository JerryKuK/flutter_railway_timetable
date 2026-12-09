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
    fun `ERR_QUERY_FAILED 顯示查詢失敗字樣`() {
        assertEquals("查詢失敗，請稍後再試", WidgetErrorText.display("ERR_QUERY_FAILED"))
    }

    @Test
    fun `不認得的值（含舊版直接存的字樣）一律顯示查詢失敗，與 iOS 一致`() {
        assertEquals("查詢失敗，請稍後再試", WidgetErrorText.display("查詢失敗，請稍後再試"))
        assertEquals("查詢失敗，請稍後再試", WidgetErrorText.display("ERR_SOMETHING_NEW"))
    }
}
