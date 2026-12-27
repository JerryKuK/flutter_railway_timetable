import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/core/enums/railway_type.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/widget_config/data/database/widget_station_database.dart';
import 'package:flutter_railway_timetable/features/widget_config/data/repository/widget_station_repository_impl.dart';
import 'package:flutter_railway_timetable/features/widget_config/data/widget_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.jerry.railwaytimetable/app_group');
  const kaohsiung = Station(stationId: '4400', stationName: '高雄');
  const banqiao = Station(stationId: '1020', stationName: '板橋');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> calls;
  late WidgetStationDatabase db;
  late WidgetDataService service;

  setUp(() {
    calls = [];
    db = WidgetStationDatabase.forTesting(NativeDatabase.memory());
    service = WidgetDataService.withDatabase((_) => db);
  });
  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    await db.close();
  });

  group('init', () {
    test('把後端網址以 setApiBaseUrl 交給原生端', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });

      await service.init(apiBaseUrl: 'http://10.0.2.2:8080');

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

      await service.init(apiBaseUrl: 'https://localhost:8443');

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
        service.init(apiBaseUrl: 'https://localhost:8443'),
        completes,
      );
    });
  });

  group('init：共用車站資料庫壞了', () {
    test('用不了時照常完成，之後記路線不丟例外也不通知重畫', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return call.method == 'getAppGroupDir' ? '/shared' : null;
      });
      // 開過再關掉的資料庫：任何讀寫都會失敗。
      await db.customSelect('select 1').get();
      await db.close();

      await expectLater(
        service.init(apiBaseUrl: 'http://10.0.2.2:8080'),
        completes,
      );
      calls.clear();
      await service.record(
        railwayType: RailwayType.tra,
        departure: kaohsiung,
        arrival: banqiao,
      );

      expect(calls, isEmpty);
    });
  });

  group('記下旅客剛查的路線', () {
    /// 原生端有提供共用目錄，並記下收到的呼叫。
    Future<void> initWithSharedDir() async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return call.method == 'getAppGroupDir' ? '/shared' : null;
      });
      await service.init(apiBaseUrl: 'http://10.0.2.2:8080');
      calls.clear();
    }

    /// 共用車站資料庫裡 [system] 的站名，照桌面小工具會看到的順序。
    Future<List<String>> order(String system) async =>
        (await WidgetStationRepositoryImpl(db).getStations(system))
            .map((s) => s.name)
            .toList();

    test('查台鐵：兩站排到最前面，其餘照原本的順序，仍是 10 站', () async {
      await initWithSharedDir();

      await service.record(
        railwayType: RailwayType.tra,
        departure: kaohsiung,
        arrival: banqiao,
      );

      expect(await order('TR'), [
        '高雄', '板橋', '臺北', '桃園', '新竹', '臺中', '臺南', '花蓮', '臺東', '基隆',
      ]);
    });

    test('查台鐵：通知原生端重畫', () async {
      await initWithSharedDir();

      await service.record(
        railwayType: RailwayType.tra,
        departure: kaohsiung,
        arrival: banqiao,
      );

      expect(calls.map((c) => c.method), ['reloadWidget']);
    });

    test('查高鐵：台鐵與高鐵的清單都不動，也不通知重畫', () async {
      await initWithSharedDir();
      final trBefore = await order('TR');
      final hsrBefore = await order('HSR');

      await service.record(
        railwayType: RailwayType.hsr,
        departure: const Station(stationId: '1070', stationName: '左營'),
        arrival: const Station(stationId: '1000', stationName: '臺北'),
      );

      expect(await order('TR'), trBefore);
      expect(await order('HSR'), hsrBefore);
      expect(calls, isEmpty);
    });

    test('原生端沒有提供共用目錄：什麼都不做，不丟例外', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
      await service.init(apiBaseUrl: 'http://10.0.2.2:8080');
      calls.clear();

      await service.record(
        railwayType: RailwayType.tra,
        departure: kaohsiung,
        arrival: banqiao,
      );

      expect(calls, isEmpty);
    });

    test('原生端沒有實作 reloadWidget：不丟例外，順序照樣更新', () async {
      await initWithSharedDir();
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw MissingPluginException();
      });

      await service.record(
        railwayType: RailwayType.tra,
        departure: kaohsiung,
        arrival: banqiao,
      );

      expect((await order('TR')).take(2), ['高雄', '板橋']);
    });

    test('寫資料庫失敗：不丟例外', () async {
      await initWithSharedDir();
      await db.close();

      await expectLater(
        service.record(
          railwayType: RailwayType.tra,
          departure: kaohsiung,
          arrival: banqiao,
        ),
        completes,
      );
      // 沒寫成功就沒有東西要重畫。
      expect(calls, isEmpty);
    });
  });
}
