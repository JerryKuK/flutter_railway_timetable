package com.example.flutter_railway_timetable

import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.state.updateAppWidgetState
import androidx.lifecycle.lifecycleScope
import com.example.flutter_railway_timetable.widget.data.prefs.ApiBaseUrlPrefs
import com.example.flutter_railway_timetable.widget.presentation.RailwayGlanceWidget
import com.example.flutter_railway_timetable.widget.presentation.TransferRailwayGlanceWidget
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import java.io.File

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // iOS uses an App Group container. Android's widget receiver
                    // shares the same UID as the activity, so "any directory in this
                    // app" works — but Room expects its DB inside <dataDir>/databases/.
                    // We return that exact directory so Flutter's Drift writes land
                    // where Room reads them.
                    "getAppGroupDir" -> {
                        val dbDir = applicationContext
                            .getDatabasePath("widget_stations.db")
                            .parentFile
                            ?: File(applicationContext.filesDir, "databases")
                        dbDir.mkdirs()
                        result.success(dbDir.absolutePath)
                    }

                    // 旅客在首頁查詢後，App 更新了共用車站資料庫裡的順序：改動台鐵與轉乘小工具的
                    // STATIONS_VERSION_KEY，讓選站畫面重讀。高鐵的清單固定由北到南 12 站，刻意不重畫。
                    "reloadWidget" -> {
                        lifecycleScope.launch(Dispatchers.IO) {
                            try {
                                val manager = GlanceAppWidgetManager(applicationContext)
                                val now = System.currentTimeMillis()

                                for (gid in manager.getGlanceIds(RailwayGlanceWidget::class.java)) {
                                    updateAppWidgetState(applicationContext, gid) { prefs ->
                                        prefs[RailwayGlanceWidget.STATIONS_VERSION_KEY] = now
                                    }
                                    RailwayGlanceWidget().update(applicationContext, gid)
                                }

                                for (gid in manager.getGlanceIds(TransferRailwayGlanceWidget::class.java)) {
                                    updateAppWidgetState(applicationContext, gid) { prefs ->
                                        prefs[TransferRailwayGlanceWidget.STATIONS_VERSION_KEY] = now
                                    }
                                    TransferRailwayGlanceWidget().update(applicationContext, gid)
                                }

                                runOnUiThread { result.success(null) }
                            } catch (e: Exception) {
                                runOnUiThread { result.error("RELOAD_FAILED", e.message, null) }
                            }
                        }
                    }

                    "setApiBaseUrl" -> {
                        val url = call.arguments as? String
                        if (url == null) {
                            result.error("INVALID_ARGUMENT", "setApiBaseUrl 需要一個字串", null)
                        } else {
                            ApiBaseUrlPrefs.save(applicationContext, url)
                            result.success(null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    companion object {
        private const val CHANNEL = "com.jerry.railwaytimetable/app_group"
    }
}
