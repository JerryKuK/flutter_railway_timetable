import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/core/enums/railway_type.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/station_list.dart';

void main() {
  group('站名的正規寫法', () {
    test('「台」一律寫成「臺」，其餘不變', () {
      expect(canonicalStationName('台北'), '臺北');
      expect(canonicalStationName('臺中'), '臺中');
      expect(canonicalStationName('左營'), '左營');
    });
  });

  group('依站名找車站', () {
    const stations = [
      Station(stationId: '1190', stationName: '北新竹'),
      Station(stationId: '1210', stationName: '新竹'),
      Station(stationId: '1000', stationName: '臺北'),
    ];

    test('「臺」「台」視為相同', () {
      expect(stations.findByName('台北')?.stationId, '1000');
      expect(stations.findByName('臺北')?.stationId, '1000');
    });

    test('只認完全相同的站名，不拿站名相近的車站頂替', () {
      expect(stations.findByName('新竹')?.stationId, '1210');
      expect(stations.findByName('竹'), isNull);
      expect(stations.findByName('北新竹站'), isNull);
    });
  });

  group('預設路線', () {
    test('台鐵是臺北到高雄', () {
      final route = defaultRoute(RailwayType.tra);
      expect(route.departure,
          const Station(stationId: '1000', stationName: '臺北'));
      expect(
          route.arrival, const Station(stationId: '4400', stationName: '高雄'));
    });

    test('高鐵是南港到左營', () {
      final route = defaultRoute(RailwayType.hsr);
      expect(route.departure,
          const Station(stationId: '0990', stationName: '南港'));
      expect(
          route.arrival, const Station(stationId: '1070', stationName: '左營'));
    });
  });

  group('搜尋', () {
    const stations = [
      Station(stationId: '0990', stationName: '松山'),
      Station(stationId: '1000', stationName: '臺北'),
      Station(stationId: '1060', stationName: '山佳'),
      Station(stationId: '3300', stationName: '臺中'),
    ];

    List<String> names(String keyword) =>
        stations.matching(keyword).map((s) => s.stationName).toList();

    test('列出站名含關鍵字的車站，順序與清單相同', () {
      expect(names('山'), ['松山', '山佳']);
      expect(names('火星'), isEmpty);
    });

    test('「臺」「台」視為相同', () {
      expect(names('台'), ['臺北', '臺中']);
      expect(names('臺北'), ['臺北']);
    });
  });
}
