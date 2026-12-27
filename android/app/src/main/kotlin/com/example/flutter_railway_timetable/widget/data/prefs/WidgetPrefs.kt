package com.example.flutter_railway_timetable.widget.data.prefs

import android.content.Context
import androidx.core.content.edit
import com.example.flutter_railway_timetable.widget.domain.entity.RailwayWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.StationPickerMode
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetRoute
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

internal const val PREFS_NAME = "com.example.flutter_railway_timetable.widget_prefs"

// 選站模式存進去的字串；關著是 home。
private const val PICKER_FROM = "from"
private const val PICKER_TO = "to"
private const val PICKER_CLOSED = "home"

// 台鐵與高鐵小工具共用一個 SharedPreferences 檔，key 用前綴分開。
// 底下兩個單例各自是一個小工具的存取入口，呼叫時不必每次帶前綴，也就不會帶錯。
//   - WidgetPrefsTR ：key 是 widget_route / widget_schedules / ...
//   - WidgetPrefsHSR：key 是 hsr_widget_route / hsr_widget_schedules / ...
abstract class WidgetPrefsBase(private val keyPrefix: String) {

    private fun keyRoute() = "${keyPrefix}widget_route"
    private fun keySchedules() = "${keyPrefix}widget_schedules"
    private fun keyLastError() = "${keyPrefix}widget_last_error"
    private fun keyLastUpdate() = "${keyPrefix}widget_last_update"
    private fun keyPickerMode() = "${keyPrefix}widget_picker_mode"
    private fun keyQueryRequest() = "${keyPrefix}widget_query_request"

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    // 沒存過或認不得的選站模式都算選站畫面關著。
    fun load(context: Context): RailwayWidgetState = RailwayWidgetState(
        route = loadRoute(context),
        picker = when (prefs(context).getString(keyPickerMode(), null)) {
            PICKER_FROM -> StationPickerMode.FROM
            PICKER_TO -> StationPickerMode.TO
            else -> null
        },
        schedules = loadSchedules(context),
        lastError = prefs(context).getString(keyLastError(), null),
        lastUpdate = prefs(context).getString(keyLastUpdate(), null)?.takeIf { it.isNotEmpty() },
    )

    // 讀出目前的狀態、改完，把有變的 key 在一次寫入裡存回去。
    // 同一個鐵路系統的操作一次只進行一個（@Synchronized），不會拿舊的狀態蓋掉別人剛寫的。
    @Synchronized
    fun update(context: Context, change: (RailwayWidgetState) -> RailwayWidgetState) {
        val before = load(context)
        val state = change(before)
        prefs(context).edit {
            if (state.route != before.route) {
                state.route?.let { putString(keyRoute(), encodeRoute(it)) } ?: remove(keyRoute())
            }
            if (state.picker != before.picker) {
                putString(
                    keyPickerMode(),
                    when (state.picker) {
                        StationPickerMode.FROM -> PICKER_FROM
                        StationPickerMode.TO -> PICKER_TO
                        null -> PICKER_CLOSED
                    },
                )
            }
            if (state.schedules != before.schedules) {
                putString(keySchedules(), encodeSchedules(state.schedules))
            }
            if (state.lastError != before.lastError) {
                state.lastError?.let { putString(keyLastError(), it) } ?: remove(keyLastError())
            }
            if (state.lastUpdate != before.lastUpdate) {
                state.lastUpdate?.let { putString(keyLastUpdate(), it) } ?: remove(keyLastUpdate())
            }
        }
    }

    // 開始一次查詢：記下它是最後發出的，回傳它的編號。
    @Synchronized
    fun beginQuery(context: Context): String {
        val id = UUID.randomUUID().toString()
        prefs(context).edit { putString(keyQueryRequest(), id) }
        return id
    }

    // 查詢回來後改狀態：只有最後發出的那次可以改，晚回來的舊查詢什麼都不做。
    @Synchronized
    fun updateIfLatestQuery(context: Context, queryId: String, change: (RailwayWidgetState) -> RailwayWidgetState) {
        if (prefs(context).getString(keyQueryRequest(), null) == queryId) update(context, change)
    }

    private fun encodeRoute(route: WidgetRoute): String = JSONObject().apply {
        put("fromName", route.fromName)
        put("fromId", route.fromId)
        put("toName", route.toName)
        put("toId", route.toId)
        put("system", route.system)
    }.toString()

    private fun encodeSchedules(schedules: List<WidgetSchedule>): String = JSONArray().apply {
        schedules.forEach { s ->
            put(JSONObject().apply {
                put("dep", s.dep)
                put("arr", s.arr)
                put("type", s.type)
                put("num", s.num)
            })
        }
    }.toString()

    private fun loadRoute(context: Context): WidgetRoute? {
        val json = prefs(context).getString(keyRoute(), null) ?: return null
        return try {
            val obj = JSONObject(json)
            WidgetRoute(
                fromName = obj.getString("fromName"),
                fromId = obj.getString("fromId"),
                toName = obj.getString("toName"),
                toId = obj.getString("toId"),
                system = obj.getString("system")
            )
        } catch (e: Exception) { null }
    }

    private fun loadSchedules(context: Context): List<WidgetSchedule> {
        val json = prefs(context).getString(keySchedules(), null) ?: return emptyList()
        return try {
            val arr = JSONArray(json)
            (0 until arr.length()).mapNotNull { i ->
                val obj = arr.getJSONObject(i)
                WidgetSchedule(
                    dep = obj.optString("dep"),
                    arr = obj.optString("arr"),
                    type = obj.optString("type"),
                    num = obj.optString("num")
                )
            }
        } catch (e: Exception) { emptyList() }
    }
}

object WidgetPrefsTR : WidgetPrefsBase("")
object WidgetPrefsHSR : WidgetPrefsBase("hsr_")

// 後端網址由 App 啟動時經 MethodChannel 寫入，台鐵與高鐵小工具共用，
// 所以 key 不加 tr_/hsr_ 前綴，也不屬於 WidgetPrefsBase 的各小工具狀態。
object ApiBaseUrlPrefs {
    private const val KEY = "api_base_url"

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun save(context: Context, url: String) {
        prefs(context).edit { putString(KEY, url) }
    }

    fun load(context: Context): String? = prefs(context).getString(KEY, null)
}
