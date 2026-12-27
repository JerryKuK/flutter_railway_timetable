package com.example.flutter_railway_timetable.widget.data.network

import com.google.gson.annotations.SerializedName
import retrofit2.Response
import retrofit2.http.GET
import retrofit2.http.Path
import retrofit2.http.Query

// 後端不需要認證；404 代表這個營運日的時刻表後端沒有保存，
// 用 Response<...> 才能把它和其他錯誤分開。
interface BackendApiService {
    // railway：台鐵是 tra、高鐵是 thsr。after 為 null 時 Retrofit 不送這個參數。
    @GET("api/v1/{railway}/timetable")
    suspend fun getTimetable(
        @Path("railway") railway: String,
        @Query("from") from: String,
        @Query("to") to: String,
        @Query("date") date: String,
        @Query("after") after: String?,
        @Query("per_page") perPage: Int,
    ): Response<BackendTimetableResponse>

    // direction：tra-to-thsr 或 thsr-to-tra。via 是轉乘站在第一段那一側的代碼。
    @GET("api/v1/transfers/{direction}/timetable")
    suspend fun getTransferTimetable(
        @Path("direction") direction: String,
        @Query("from") from: String,
        @Query("via") via: String,
        @Query("to") to: String,
        @Query("date") date: String,
        @Query("after") after: String?,
    ): Response<BackendTransferTimetableResponse>

    @GET("api/v1/transfers/stations")
    suspend fun getTransferStations(): Response<BackendTransferStationsResponse>
}

// 只宣告用到的欄位；Gson 不會因多出的欄位失敗。
data class BackendTimetableResponse(
    @SerializedName("trains") val trains: List<BackendTrain>? = null,
)

data class BackendTrain(
    @SerializedName("train_no") val trainNo: String? = null,
    @SerializedName("train_type_name_zh") val trainTypeNameZh: String? = null,
    @SerializedName("departure_time") val departureTime: String? = null,
    @SerializedName("arrival_time") val arrivalTime: String? = null,
)

data class BackendTransferTimetableResponse(
    @SerializedName("trains") val trains: List<BackendTransferTrain>? = null,
)

data class BackendTransferTrain(
    @SerializedName("train_no") val trainNo: String? = null,
    @SerializedName("train_type_name_zh") val trainTypeNameZh: String? = null,
    @SerializedName("departure_time") val departureTime: String? = null,
    @SerializedName("arrival_time") val arrivalTime: String? = null,
    @SerializedName("second_legs") val secondLegs: List<BackendSecondLeg>? = null,
)

data class BackendSecondLeg(
    @SerializedName("train_no") val trainNo: String? = null,
    @SerializedName("train_type_name_zh") val trainTypeNameZh: String? = null,
    @SerializedName("departure_time") val departureTime: String? = null,
    @SerializedName("arrival_time") val arrivalTime: String? = null,
    @SerializedName("transfer_minutes") val transferMinutes: Int? = null,
    @SerializedName("total_minutes") val totalMinutes: Int? = null,
)

data class BackendTransferStationsResponse(
    @SerializedName("transfer_stations") val transferStations: List<BackendTransferStation>? = null,
)

data class BackendTransferStation(
    @SerializedName("tra") val tra: BackendStation? = null,
    @SerializedName("thsr") val thsr: BackendStation? = null,
)

data class BackendStation(
    @SerializedName("station_id") val stationId: String? = null,
    @SerializedName("name_zh") val nameZh: String? = null,
)
