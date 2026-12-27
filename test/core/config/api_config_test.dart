import 'package:flutter_railway_timetable/core/config/api_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiConfig.resolve', () {
    test('Android 上有覆寫值時用 API_BASE_URL_ANDROID', () {
      final config = ApiConfig.resolve(
        isAndroid: true,
        baseUrl: 'https://localhost:8443',
        androidBaseUrl: 'http://10.0.2.2:8080',
        isRelease: false,
      );

      expect(config.baseUrl, 'http://10.0.2.2:8080');
    });

    test('Android 上覆寫值是空的時用 API_BASE_URL', () {
      final config = ApiConfig.resolve(
        isAndroid: true,
        baseUrl: 'https://api.example.com',
        androidBaseUrl: '',
        isRelease: false,
      );

      expect(config.baseUrl, 'https://api.example.com');
    });

    test('非 Android 時忽略覆寫值', () {
      final config = ApiConfig.resolve(
        isAndroid: false,
        baseUrl: 'https://localhost:8443',
        androidBaseUrl: 'http://10.0.2.2:8080',
        isRelease: false,
      );

      expect(config.baseUrl, 'https://localhost:8443');
    });

    test('後端網址是空的時丟出要求帶 config 檔的錯誤', () {
      expect(
        () => ApiConfig.resolve(
          isAndroid: false,
          baseUrl: '',
          androidBaseUrl: 'http://10.0.2.2:8080',
          isRelease: false,
        ),
        throwsA(isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('--dart-define-from-file'),
        )),
      );
    });

    test('正式版的後端網址不是 https 時丟出錯誤', () {
      expect(
        () => ApiConfig.resolve(
          isAndroid: true,
          baseUrl: 'http://api.example.com',
          androidBaseUrl: '',
          isRelease: true,
        ),
        throwsA(isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('https://'),
        )),
      );
    });

    test('正式版的後端網址是 https 時照常使用', () {
      final config = ApiConfig.resolve(
        isAndroid: true,
        baseUrl: 'https://api.example.com',
        androidBaseUrl: '',
        isRelease: true,
      );

      expect(config.baseUrl, 'https://api.example.com');
    });
  });
}
