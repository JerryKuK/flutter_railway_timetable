import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import '../../../core/enums/railway_type.dart';
import '../../timetable/domain/entity/station.dart';
import '../domain/repository/i_widget_station_repository.dart';
import '../domain/searched_route_recorder.dart';
import 'database/widget_station_database.dart';
import 'repository/widget_station_repository_impl.dart';

/// App 通往桌面小工具的那一頭：把後端網址交給原生端、管理共用車站資料庫、
/// 記下旅客剛查的路線。
@lazySingleton
class WidgetDataService implements SearchedRouteRecorder {
  static const _channel = MethodChannel('com.jerry.railwaytimetable/app_group');

  final WidgetStationDatabase Function(String path) _openDatabase;

  /// 原生端沒有提供共用目錄、或共用車站資料庫用不了時是 null。
  IWidgetStationRepository? _stationRepository;

  WidgetDataService() : this.withDatabase(WidgetStationDatabase.new);

  /// [openDatabase] 開啟共用車站資料庫，測試時換成 in-memory 的。
  WidgetDataService.withDatabase(this._openDatabase);

  /// [apiBaseUrl] 交給原生端存起來，桌面小工具更新時 Flutter 引擎不在執行，
  /// 只能從那裡讀到後端網址。原生端沒有實作或寫入失敗時照常啟動。
  Future<void> init({required String apiBaseUrl}) async {
    try {
      await _channel.invokeMethod<void>('setApiBaseUrl', apiBaseUrl);
    } catch (_) {}
    final String? appGroupDir;
    try {
      appGroupDir = await _channel.invokeMethod<String>('getAppGroupDir');
    } catch (_) {
      return;
    }
    if (appGroupDir != null && appGroupDir.isNotEmpty) {
      // 開不起來或寫不進去時當成沒有共用目錄：App 照常啟動，只是之後不記路線。
      try {
        final repository = WidgetStationRepositoryImpl(
            _openDatabase('$appGroupDir/widget_stations.db'));
        await repository.initDefaultsIfNeeded();
        _stationRepository = repository;
      } catch (e) {
        if (kDebugMode) print('共用車站資料庫初始化失敗：$e');
      }
    }
  }

  @override
  Future<void> record({
    required RailwayType railwayType,
    required Station departure,
    required Station arrival,
  }) async {
    // 高鐵的清單固定由北到南 12 站，照剛查的路線重排會打亂旅客熟悉的順序。
    if (railwayType != RailwayType.tra) return;
    final repository = _stationRepository;
    if (repository == null) return;
    try {
      await repository.setFront(
        fromName: departure.stationName,
        fromId: departure.stationId,
        toName: arrival.stationName,
        toId: arrival.stationId,
        system: 'TR',
      );
      await _channel.invokeMethod<void>('reloadWidget');
    } catch (_) {}
  }
}
