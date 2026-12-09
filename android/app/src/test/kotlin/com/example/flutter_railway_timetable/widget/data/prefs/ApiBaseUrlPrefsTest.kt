package com.example.flutter_railway_timetable.widget.data.prefs

import android.content.Context
import android.content.SharedPreferences
import io.mockk.every
import io.mockk.mockk
import io.mockk.verify
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Before
import org.junit.Test

class ApiBaseUrlPrefsTest {

    private val context = mockk<Context>()
    private val prefs = mockk<SharedPreferences>(relaxed = true)
    private val editor = mockk<SharedPreferences.Editor>(relaxed = true)

    @Before
    fun setup() {
        every { context.getSharedPreferences(any(), any()) } returns prefs
        every { prefs.edit() } returns editor
        every { editor.putString(any(), any()) } returns editor
    }

    @Test
    fun `save writes api_base_url key without tr or hsr prefix`() {
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")

        verify { editor.putString("api_base_url", "http://10.0.2.2:8080") }
        verify { editor.apply() }
    }

    @Test
    fun `save uses the widget prefs file`() {
        ApiBaseUrlPrefs.save(context, "http://10.0.2.2:8080")

        verify {
            context.getSharedPreferences(
                "com.example.flutter_railway_timetable.widget_prefs",
                Context.MODE_PRIVATE,
            )
        }
    }

    @Test
    fun `load reads api_base_url key`() {
        every { prefs.getString("api_base_url", null) } returns "https://localhost:8443"

        assertEquals("https://localhost:8443", ApiBaseUrlPrefs.load(context))
    }

    @Test
    fun `load returns null when never written`() {
        every { prefs.getString("api_base_url", null) } returns null

        assertNull(ApiBaseUrlPrefs.load(context))
    }
}
