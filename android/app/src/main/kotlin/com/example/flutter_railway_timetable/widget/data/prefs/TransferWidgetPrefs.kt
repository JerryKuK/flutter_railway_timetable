package com.example.flutter_railway_timetable.widget.data.prefs

import android.content.Context
import androidx.core.content.edit
import com.example.flutter_railway_timetable.widget.domain.entity.TransferDirection
import com.example.flutter_railway_timetable.widget.domain.entity.TransferJourney
import com.example.flutter_railway_timetable.widget.domain.entity.TransferNotFound
import com.example.flutter_railway_timetable.widget.domain.entity.TransferPicker
import com.example.flutter_railway_timetable.widget.domain.entity.TransferRoute
import com.example.flutter_railway_timetable.widget.domain.entity.TransferSideStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStation
import com.example.flutter_railway_timetable.widget.domain.entity.TransferStationsError
import com.example.flutter_railway_timetable.widget.domain.entity.TransferWidgetState
import com.example.flutter_railway_timetable.widget.domain.entity.WidgetSchedule
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject
import java.util.UUID

// 向後端發出的請求有兩種：取班次、取轉乘站清單。
enum class TransferRequestKind { JOURNEY, TRANSFER_STATIONS }

// 發出的一次請求：哪一種、編號多少。
data class TransferRequest(val kind: TransferRequestKind, val id: String)

// 轉乘小工具的狀態，與台鐵、高鐵存在同一個檔案，key 一律以 transfer_widget_ 開頭（ADR-0005）。
object TransferWidgetPrefs {
    private const val KEY_ROUTE = "transfer_widget_route"
    private const val KEY_PICKER_MODE = "transfer_widget_picker_mode"
    private const val KEY_TRANSFER_STATIONS = "transfer_widget_transfer_stations"
    private const val KEY_TRANSFER_STATIONS_ERROR = "transfer_widget_transfer_stations_error"
    private const val KEY_JOURNEY = "transfer_widget_journey"
    private const val KEY_NOT_FOUND = "transfer_widget_not_found"
    private const val KEY_LAST_ERROR = "transfer_widget_last_error"
    private const val KEY_UPDATED_AT = "transfer_widget_updated_at"
    private const val KEY_IN_ROUTE_SETUP = "transfer_widget_in_route_setup"

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun load(context: Context): TransferWidgetState {
        val prefs = prefs(context)
        val pickerMode = prefs.getString(KEY_PICKER_MODE, null)
        val stationsError = prefs.getString(KEY_TRANSFER_STATIONS_ERROR, null)
        val notFound = prefs.getString(KEY_NOT_FOUND, null)
        return TransferWidgetState(
            route = prefs.getString(KEY_ROUTE, null)?.let(::decodeRoute) ?: TransferRoute(),
            picker = TransferPicker.entries.find { it.name == pickerMode },
            transferStations = prefs.getString(KEY_TRANSFER_STATIONS, null)
                ?.let(::decodeTransferStations).orEmpty(),
            transferStationsError = TransferStationsError.entries.find { it.name == stationsError },
            result = prefs.getString(KEY_JOURNEY, null)?.let(::decodeJourney)
                ?: TransferNotFound.entries.find { it.name == notFound },
            error = prefs.getString(KEY_LAST_ERROR, null),
            updatedAt = prefs.getString(KEY_UPDATED_AT, null),
            isInRouteSetup = prefs.getBoolean(KEY_IN_ROUTE_SETUP, false),
        )
    }

    // 所有欄位一次寫入，不會只存下一半。
    fun save(context: Context, state: TransferWidgetState) {
        prefs(context).edit {
            putString(KEY_ROUTE, encodeRoute(state.route))
            putString(KEY_PICKER_MODE, state.picker?.name)
            putString(
                KEY_TRANSFER_STATIONS,
                JSONArray(state.transferStations.map(::encodeTransferStation)).toString()
            )
            putString(KEY_TRANSFER_STATIONS_ERROR, state.transferStationsError?.name)
            putString(KEY_JOURNEY, (state.result as? TransferJourney)?.let(::encodeJourney))
            putString(KEY_NOT_FOUND, (state.result as? TransferNotFound)?.name)
            putString(KEY_LAST_ERROR, state.error)
            putString(KEY_UPDATED_AT, state.updatedAt)
            putBoolean(KEY_IN_ROUTE_SETUP, state.isInRouteSetup)
        }
    }

    // 讀出目前的狀態，改完存回。同步是為了讓等連線回來的結果與旅客的操作不會互相蓋掉。
    @Synchronized
    fun update(context: Context, change: (TransferWidgetState) -> TransferWidgetState) =
        save(context, change(load(context)))

    // 每一種請求各記下最後一次發出的編號；它不屬於狀態，改狀態時不會動到。
    private val TransferRequestKind.key
        get() = when (this) {
            TransferRequestKind.JOURNEY -> "transfer_widget_journey_request"
            TransferRequestKind.TRANSFER_STATIONS -> "transfer_widget_transfer_stations_request"
        }

    // 開始一次向後端的請求：記下它是這一種裡最後發出的。
    @Synchronized
    fun beginRequest(context: Context, kind: TransferRequestKind): TransferRequest {
        val request = TransferRequest(kind, UUID.randomUUID().toString())
        prefs(context).edit { putString(kind.key, request.id) }
        return request
    }

    // 請求回來後改狀態：只有這一種裡最後發出的可以改，晚回來的舊請求什麼都不做。
    @Synchronized
    fun updateIfLatest(
        context: Context,
        request: TransferRequest,
        change: (TransferWidgetState) -> TransferWidgetState,
    ) {
        if (prefs(context).getString(request.kind.key, null) == request.id) update(context, change)
    }

    // JSONObject.put 遇到 null 值不寫入該欄位，讀回時就是還沒選。
    private fun encodeRoute(route: TransferRoute): String = JSONObject()
        .put("direction", route.direction.name)
        .put("from", route.from?.let(::encodeStation))
        .put("transferStation", route.transferStation?.let(::encodeTransferStation))
        .put("to", route.to?.let(::encodeStation))
        .toString()

    private fun encodeTransferStation(pair: TransferStation) =
        JSONObject().put("tra", encodeStation(pair.tra)).put("thsr", encodeStation(pair.thsr))

    private fun encodeStation(station: TransferSideStation) =
        JSONObject().put("id", station.id).put("name", station.name)

    private fun encodeJourney(journey: TransferJourney): String = JSONObject()
        .put("firstLeg", encodeSchedule(journey.firstLeg))
        .put("secondLeg", encodeSchedule(journey.secondLeg))
        .put("transferMinutes", journey.transferMinutes)
        .put("totalMinutes", journey.totalMinutes)
        .put("serviceDate", journey.serviceDate)
        .toString()

    private fun encodeSchedule(schedule: WidgetSchedule) = JSONObject()
        .put("dep", schedule.dep)
        .put("arr", schedule.arr)
        .put("type", schedule.type)
        .put("num", schedule.num)

    private fun decodeRoute(json: String): TransferRoute? = try {
        val obj = JSONObject(json)
        val direction = obj.getString("direction")
        TransferRoute(
            direction = TransferDirection.entries.first { it.name == direction },
            from = obj.optJSONObject("from")?.let(::decodeStation),
            transferStation = obj.optJSONObject("transferStation")?.let(::decodeTransferStation),
            to = obj.optJSONObject("to")?.let(::decodeStation),
        )
    } catch (_: JSONException) {
        null
    } catch (_: NoSuchElementException) {
        null
    }

    private fun decodeTransferStations(json: String): List<TransferStation>? = try {
        val pairs = JSONArray(json)
        (0 until pairs.length()).map { decodeTransferStation(pairs.getJSONObject(it)) }
    } catch (_: JSONException) {
        null
    }

    private fun decodeJourney(json: String): TransferJourney? = try {
        val obj = JSONObject(json)
        TransferJourney(
            firstLeg = decodeSchedule(obj.getJSONObject("firstLeg")),
            secondLeg = decodeSchedule(obj.getJSONObject("secondLeg")),
            transferMinutes = obj.getInt("transferMinutes"),
            totalMinutes = obj.getInt("totalMinutes"),
            serviceDate = obj.getString("serviceDate"),
        )
    } catch (_: JSONException) {
        null
    }

    private fun decodeSchedule(obj: JSONObject) = WidgetSchedule(
        dep = obj.getString("dep"),
        arr = obj.getString("arr"),
        type = obj.getString("type"),
        num = obj.getString("num"),
    )

    private fun decodeTransferStation(obj: JSONObject) = TransferStation(
        tra = decodeStation(obj.getJSONObject("tra")),
        thsr = decodeStation(obj.getJSONObject("thsr")),
    )

    private fun decodeStation(obj: JSONObject) =
        TransferSideStation(id = obj.getString("id"), name = obj.getString("name"))
}
