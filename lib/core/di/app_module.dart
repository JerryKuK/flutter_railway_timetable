import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../config/api_config.dart';
import '../database/app_database.dart';
import '../env/env.dart';
import '../network/dio_client.dart';
import '../../features/timetable/data/datasource/tdx_tra_api_service.dart';
import '../../features/timetable/data/datasource/tdx_thsr_api_service.dart';
import '../../features/timetable/data/datasource/thsr_api_service.dart';
import '../../features/timetable/data/datasource/tra_api_service.dart';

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
      );

  @lazySingleton
  Dio get dio => DioClient.create(
        tdxClientId: Env.tdxClientId,
        tdxClientSecret: Env.tdxClientSecret,
      );

  @Named('backend')
  @lazySingleton
  Dio backendDio(ApiConfig config) =>
      DioClient.createBackend(baseUrl: config.baseUrl);

  @lazySingleton
  TdxTraApiService tdxTraApiService(Dio dio) => TdxTraApiService(dio);

  @Named('thsr')
  @lazySingleton
  TdxThsrApiService tdxThsrApiService(Dio dio) => TdxThsrApiService(dio);

  @lazySingleton
  TraApiService traApiService(@Named('backend') Dio dio) => TraApiService(dio);

  @lazySingleton
  ThsrApiService thsrApiService(@Named('backend') Dio dio) =>
      ThsrApiService(dio);
}
