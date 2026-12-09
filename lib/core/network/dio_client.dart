import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'tdx_auth_interceptor.dart';

class DioClient {
  static Dio create({
    required String tdxClientId,
    required String tdxClientSecret,
  }) {
    final dio = _base();
    dio.interceptors.insert(
      0,
      TdxAuthInterceptor(
        clientId: tdxClientId,
        clientSecret: tdxClientSecret,
      ),
    );
    return dio;
  }

  /// 連後端用的 Dio：不帶 TDX 的 token。
  static Dio createBackend({required String baseUrl}) =>
      _base()..options.baseUrl = baseUrl;

  static Dio _base() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    if (kDebugMode) {
      dio.interceptors.add(LogInterceptor(
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: true,
        error: true,
        logPrint: (obj) => debugPrint('[Dio] $obj'),
      ));
    }

    return dio;
  }
}
