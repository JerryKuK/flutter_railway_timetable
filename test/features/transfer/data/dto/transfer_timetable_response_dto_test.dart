import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/features/transfer/data/dto/transfer_timetable_response_dto.dart';

void main() {
  group('台鐵轉乘高鐵（後端 /api/v1/transfers/tra-to-thsr/timetable 的回應）', () {
    // 後端真實回應的形狀，含 App 用不到的欄位
    const body = '''
{
  "source": "交通部運輸資料流通服務平臺",
  "first_leg_tdx_updated_at": "2026-11-25T07:01:46+08:00",
  "second_leg_tdx_updated_at": null,
  "page": 1,
  "per_page": 20,
  "total": 23,
  "service_date": "2026-12-04",
  "transfer_station": {"tra_station_id": "4340", "thsr_station_id": "1070"},
  "trains": [
    {
      "train_no": "108",
      "service_date": "2026-12-04",
      "starting_station_id": "5050",
      "ending_station_id": "0930",
      "train_type_code": "11",
      "train_type_name_zh": "自強(3000)(EMU3000 型電車)",
      "train_type_name_en": "Tze-Chiang 3000 Express",
      "departure_time": "2026-12-04T05:28:00+08:00",
      "arrival_time": "2026-12-04T06:07:00+08:00",
      "partially_suspended": false,
      "fares": {"adult": 96},
      "second_legs": [
        {
          "train_no": "0108",
          "service_date": "2026-12-04",
          "starting_station_id": "1070",
          "ending_station_id": "0990",
          "departure_time": "2026-12-04T07:55:00+08:00",
          "arrival_time": "2026-12-04T09:29:00+08:00",
          "partially_suspended": false,
          "fares": {"standard": 1490, "business": 2440, "unreserved": 1445},
          "transfer_minutes": 108
        },
        {
          "train_no": "0204",
          "service_date": "2026-12-04",
          "starting_station_id": "1070",
          "ending_station_id": "0990",
          "departure_time": "2026-12-04T08:10:00+08:00",
          "arrival_time": "2026-12-04T09:50:00+08:00",
          "partially_suspended": false,
          "fares": null,
          "transfer_minutes": 123
        }
      ]
    },
    {
      "train_no": "1048",
      "service_date": "2026-12-04",
      "starting_station_id": "5050",
      "ending_station_id": "0930",
      "train_type_code": "6",
      "train_type_name_zh": "區間",
      "train_type_name_en": "Local Train",
      "departure_time": "2026-12-04T23:42:00+08:00",
      "arrival_time": "2026-12-05T00:20:00+08:00",
      "partially_suspended": false,
      "fares": null,
      "second_legs": []
    }
  ]
}
''';

    late TraToThsrTimetableResponseDto dto;
    setUp(() => dto = TraToThsrTimetableResponseDto.fromJson(
        jsonDecode(body) as Map<String, dynamic>));

    test('解析 total 與台鐵的第一段', () {
      expect(dto.total, 23);
      expect(dto.trains, hasLength(2));
      final first = dto.trains.first;
      expect(first.trainNo, '108');
      expect(first.trainTypeNameZh, '自強(3000)(EMU3000 型電車)');
      expect(first.departureTime.toUtc(), DateTime.utc(2026, 12, 3, 21, 28));
      expect(first.arrivalTime.toUtc(), DateTime.utc(2026, 12, 3, 22, 7));
      expect(first.fares?.adult, 96);
    });

    test('解析每個第一段裡的高鐵第二段與轉乘分鐘數', () {
      final secondLegs = dto.trains.first.secondLegs;
      expect(secondLegs, hasLength(2));
      expect(secondLegs.first.trainNo, '0108');
      expect(secondLegs.first.departureTime.toUtc(),
          DateTime.utc(2026, 12, 3, 23, 55));
      expect(secondLegs.first.fares?.unreserved, 1445);
      expect(secondLegs.first.transferMinutes, 108);
    });

    test('second_legs 是空陣列、兩段的 fares 是 null 時照樣解析', () {
      expect(dto.trains.last.secondLegs, isEmpty);
      expect(dto.trains.last.fares, isNull);
      expect(dto.trains.first.secondLegs.last.fares, isNull);
    });
  });

  group('高鐵轉乘台鐵（後端 /api/v1/transfers/thsr-to-tra/timetable 的回應）', () {
    const body = '''
{
  "source": "交通部運輸資料流通服務平臺",
  "first_leg_tdx_updated_at": "2026-11-10T13:52:52+08:00",
  "second_leg_tdx_updated_at": "2026-11-25T07:01:46+08:00",
  "page": 1,
  "per_page": 20,
  "total": 2,
  "service_date": "2026-12-04",
  "transfer_station": {"tra_station_id": "1000", "thsr_station_id": "1000"},
  "trains": [
    {
      "train_no": "0108",
      "service_date": "2026-12-04",
      "starting_station_id": "1070",
      "ending_station_id": "0990",
      "departure_time": "2026-12-04T07:55:00+08:00",
      "arrival_time": "2026-12-04T09:29:00+08:00",
      "partially_suspended": false,
      "fares": {"standard": 1490, "business": 2440, "unreserved": 1445},
      "second_legs": [
        {
          "train_no": "108",
          "service_date": "2026-12-04",
          "starting_station_id": "5050",
          "ending_station_id": "0930",
          "train_type_code": "11",
          "train_type_name_zh": "自強(3000)(EMU3000 型電車)",
          "train_type_name_en": "Tze-Chiang 3000 Express",
          "departure_time": "2026-12-04T10:39:00+08:00",
          "arrival_time": "2026-12-04T10:47:00+08:00",
          "partially_suspended": false,
          "fares": null,
          "transfer_minutes": 70
        }
      ]
    },
    {
      "train_no": "0166",
      "service_date": "2026-12-04",
      "starting_station_id": "1070",
      "ending_station_id": "0990",
      "departure_time": "2026-12-04T22:00:00+08:00",
      "arrival_time": "2026-12-04T23:45:00+08:00",
      "partially_suspended": false,
      "fares": null,
      "second_legs": []
    }
  ]
}
''';

    late ThsrToTraTimetableResponseDto dto;
    setUp(() => dto = ThsrToTraTimetableResponseDto.fromJson(
        jsonDecode(body) as Map<String, dynamic>));

    test('解析 total、高鐵的第一段與台鐵的第二段', () {
      expect(dto.total, 2);
      final first = dto.trains.first;
      expect(first.trainNo, '0108');
      expect(first.fares?.unreserved, 1445);
      final second = first.secondLegs.single;
      expect(second.trainNo, '108');
      expect(second.trainTypeNameZh, '自強(3000)(EMU3000 型電車)');
      expect(second.transferMinutes, 70);
      expect(second.fares, isNull);
    });

    test('second_legs 是空陣列、fares 是 null 時照樣解析', () {
      expect(dto.trains.last.secondLegs, isEmpty);
      expect(dto.trains.last.fares, isNull);
    });
  });
}
