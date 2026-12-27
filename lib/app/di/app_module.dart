import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/config/api_config.dart';
import '../../core/database/app_database.dart';
import '../../core/network/dio_client.dart';
import '../../features/timetable/data/datasource/thsr_api_service.dart';
import '../../features/timetable/data/datasource/tra_api_service.dart';
import '../../features/transfer/data/datasource/transfer_api_service.dart';
import '../../features/widget_config/data/widget_data_service.dart';
import '../../features/widget_config/domain/searched_route_recorder.dart';

@module
abstract class AppModule {
  @lazySingleton
  AppDatabase get appDatabase => AppDatabase();

  /// 用 @singleton 讓 DI 初始化時就解析，缺 config 檔時 App 一啟動就報錯。
  @singleton
  ApiConfig get apiConfig => ApiConfig.resolve(
        isAndroid: Platform.isAndroid,
        baseUrl: const String.fromEnvironment('API_BASE_URL'),
        androidBaseUrl: const String.fromEnvironment('API_BASE_URL_ANDROID'),
        isRelease: kReleaseMode,
      );

  @lazySingleton
  Dio dio(ApiConfig config) =>
      DioClient.createBackend(baseUrl: config.baseUrl);

  @lazySingleton
  TraApiService traApiService(Dio dio) => TraApiService(dio);

  @lazySingleton
  ThsrApiService thsrApiService(Dio dio) =>
      ThsrApiService(dio);

  @lazySingleton
  TransferApiService transferApiService(Dio dio) => TransferApiService(dio);

  /// 記路線與啟動時的初始化是同一個實例：共用車站資料庫只開一次。
  @lazySingleton
  SearchedRouteRecorder searchedRouteRecorder(WidgetDataService service) =>
      service;
}
