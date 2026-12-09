import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/features/widget_config/data/widget_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.jerry.railwaytimetable/app_group');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;

  setUp(() => calls = []);
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  group('init', () {
    test('把後端網址以 setApiBaseUrl 交給原生端', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });

      await WidgetDataService.init(apiBaseUrl: 'http://10.0.2.2:8080');

      final sent = calls.where((c) => c.method == 'setApiBaseUrl').toList();
      expect(sent, hasLength(1));
      expect(sent.single.arguments, 'http://10.0.2.2:8080');
    });

    test('原生端沒有實作 setApiBaseUrl 時照常完成並繼續取得 App Group 目錄', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        if (call.method == 'setApiBaseUrl') {
          throw MissingPluginException();
        }
        return null;
      });

      await WidgetDataService.init(apiBaseUrl: 'https://localhost:8443');

      expect(calls.map((c) => c.method), contains('getAppGroupDir'));
    });

    test('原生端寫入失敗時照常完成', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'setApiBaseUrl') {
          throw PlatformException(code: 'WRITE_FAILED');
        }
        return null;
      });

      await expectLater(
        WidgetDataService.init(apiBaseUrl: 'https://localhost:8443'),
        completes,
      );
    });
  });
}
