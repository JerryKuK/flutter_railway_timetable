import 'package:flutter/services.dart';
import '../domain/repository/i_widget_station_repository.dart';
import 'database/widget_station_database.dart';
import 'repository/widget_station_repository_impl.dart';

class WidgetDataService {
  static const _channel = MethodChannel('com.jerry.railwaytimetable/app_group');

  static String? _appGroupDir;
  static IWidgetStationRepository? _stationRepository;

  /// [apiBaseUrl] 交給原生端存起來，桌面小工具更新時 Flutter 引擎不在執行，
  /// 只能從那裡讀到後端網址。原生端沒有實作或寫入失敗時照常啟動。
  static Future<void> init({required String apiBaseUrl}) async {
    try {
      await _channel.invokeMethod<void>('setApiBaseUrl', apiBaseUrl);
    } catch (_) {}
    try {
      _appGroupDir = await _channel.invokeMethod<String>('getAppGroupDir');
    } catch (_) {
      return;
    }
    if (_appGroupDir != null && _appGroupDir!.isNotEmpty) {
      final db = WidgetStationDatabase('$_appGroupDir/widget_stations.db');
      _stationRepository = WidgetStationRepositoryImpl(db);
      await _stationRepository!.initDefaultsIfNeeded();
    }
  }

  static IWidgetStationRepository? get stationRepository => _stationRepository;

  static Future<void> refreshWidget() async {
    try {
      await _channel.invokeMethod<void>('reloadWidget');
    } catch (_) {}
  }
}
