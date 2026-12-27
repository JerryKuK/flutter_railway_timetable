package com.example.flutter_railway_timetable.widget.data.prefs

import android.content.Context
import androidx.core.content.edit
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetStation
import org.json.JSONException
import org.json.JSONObject

// 轉乘小工具的狀態，與台鐵、高鐵存在同一個檔案，key 一律以 transfer_widget_ 開頭（ADR-0005）。
object TransferWidgetPrefs {
    private const val KEY_ROUTE = "transfer_widget_route"
    private const val KEY_PICKER_MODE = "transfer_widget_picker_mode"

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun load(context: Context): TransferWidgetState {
        val prefs = prefs(context)
        val pickerMode = prefs.getString(KEY_PICKER_MODE, null)
        return TransferWidgetState(
            route = prefs.getString(KEY_ROUTE, null)?.let(::decodeRoute) ?: TransferRoute(),
            picker = TransferPicker.entries.find { it.name == pickerMode },
        )
    }

    // 所有欄位一次寫入，不會只存下一半。
    fun save(context: Context, state: TransferWidgetState) {
        prefs(context).edit {
            putString(KEY_ROUTE, encodeRoute(state.route))
            putString(KEY_PICKER_MODE, state.picker?.name)
        }
    }

    // JSONObject.put 遇到 null 值不寫入該欄位，讀回時就是還沒選。
    private fun encodeRoute(route: TransferRoute): String = JSONObject()
        .put("direction", route.direction.name)
        .put("from", route.from?.let(::encodeStation))
        .put("transferStation", route.transferStation?.let {
            JSONObject().put("tra", encodeStation(it.tra)).put("thsr", encodeStation(it.thsr))
        })
        .put("to", route.to?.let(::encodeStation))
        .toString()

    private fun encodeStation(station: WidgetStation) =
        JSONObject().put("id", station.id).put("name", station.name)

    private fun decodeRoute(json: String): TransferRoute? = try {
        val obj = JSONObject(json)
        val direction = obj.getString("direction")
        TransferRoute(
            direction = TransferDirection.entries.first { it.name == direction },
            from = obj.optJSONObject("from")?.let(::decodeStation),
            transferStation = obj.optJSONObject("transferStation")?.let {
                TransferStation(
                    tra = decodeStation(it.getJSONObject("tra")),
                    thsr = decodeStation(it.getJSONObject("thsr")),
                )
            },
            to = obj.optJSONObject("to")?.let(::decodeStation),
        )
    } catch (_: JSONException) {
        null
    } catch (_: NoSuchElementException) {
        null
    }

    private fun decodeStation(obj: JSONObject) =
        WidgetStation(id = obj.getString("id"), name = obj.getString("name"))
}
