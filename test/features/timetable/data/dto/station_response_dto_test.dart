import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/features/timetable/data/dto/station_response_dto.dart';

void main() {
  group('TraStationsResponseDto.fromJson（後端 /api/v1/tra/stations 的回應）', () {
    // 後端真實回應的形狀，含 App 用不到的欄位
    const body = '''
{
  "source": "交通部運輸資料流通服務平臺",
  "tdx_updated_at": "2026-12-09T03:00:00+08:00",
  "stations": [
    {
      "station_id": "1000",
      "name_zh": "臺北",
      "name_en": "Taipei",
      "latitude": 25.04728,
      "longitude": 121.51766,
      "station_class": "0",
      "city": "臺北市"
    },
    {
      "station_id": "9999",
      "name_zh": "某站",
      "name_en": "Somewhere",
      "latitude": 0,
      "longitude": 0,
      "station_class": "4",
      "city": ""
    }
  ]
}
''';

    test('取出車站代碼、中文站名與縣市', () {
      final dto = TraStationsResponseDto.fromJson(
          jsonDecode(body) as Map<String, dynamic>);

      expect(dto.stations.length, 2);
      expect(dto.stations.first.stationId, '1000');
      expect(dto.stations.first.nameZh, '臺北');
      expect(dto.stations.first.city, '臺北市');
    });

    test('縣市是空字串時保留空字串', () {
      final dto = TraStationsResponseDto.fromJson(
          jsonDecode(body) as Map<String, dynamic>);

      expect(dto.stations.last.city, '');
    });
  });

  group('ThsrStationsResponseDto.fromJson（後端 /api/v1/thsr/stations 的回應）', () {
    const body = '''
{
  "source": "交通部運輸資料流通服務平臺",
  "tdx_updated_at": null,
  "stations": [
    {
      "station_id": "1000",
      "name_zh": "台北",
      "name_en": "Taipei",
      "latitude": 25.0477,
      "longitude": 121.5170,
      "booking_code": "TPE",
      "city": "臺北市"
    }
  ]
}
''';

    test('取出車站代碼、中文站名與縣市', () {
      final dto = ThsrStationsResponseDto.fromJson(
          jsonDecode(body) as Map<String, dynamic>);

      expect(dto.stations.single.stationId, '1000');
      expect(dto.stations.single.nameZh, '台北');
      expect(dto.stations.single.city, '臺北市');
    });

    test('後端還沒提供縣市時，縣市是空字串', () {
      final dto = ThsrStationsResponseDto.fromJson({
        'stations': [
          {'station_id': '1000', 'name_zh': '台北'},
        ],
      });

      expect(dto.stations.single.city, '');
    });
  });
}
