import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/features/timetable/data/dto/timetable_response_dto.dart';

void main() {
  group('TraTimetableResponseDto.fromJson（後端 /api/v1/tra/timetable 的回應）', () {
    // 後端真實回應的形狀，含 App 用不到的欄位
    const body = '''
{
  "source": "TDX",
  "tdx_updated_at": "2026-12-09T03:00:00+08:00",
  "page": 1,
  "per_page": 20,
  "total": 57,
  "service_date": "2026-12-09",
  "trains": [
    {
      "train_no": "171",
      "service_date": "2026-12-09",
      "starting_station_id": "1000",
      "ending_station_id": "4400",
      "train_type_code": "1",
      "train_type_name_zh": "自強(3000)",
      "train_type_name_en": "Tze-Chiang Limited Express(3000)",
      "departure_time": "2026-12-09T08:15:00+08:00",
      "arrival_time": "2026-12-09T11:57:00+08:00",
      "partially_suspended": false,
      "fares": {"adult": 843}
    },
    {
      "train_no": "1",
      "service_date": "2026-12-09",
      "starting_station_id": "1000",
      "ending_station_id": "4400",
      "train_type_code": "6",
      "train_type_name_zh": "區間",
      "train_type_name_en": "Local Train",
      "departure_time": "2026-12-09T23:30:00+08:00",
      "arrival_time": "2026-12-10T00:40:00+08:00",
      "partially_suspended": false,
      "fares": null
    }
  ]
}
''';

    late TraTimetableResponseDto dto;
    setUp(() => dto = TraTimetableResponseDto.fromJson(
        jsonDecode(body) as Map<String, dynamic>));

    test('解析 total 與班次', () {
      expect(dto.total, 57);
      expect(dto.trains, hasLength(2));
      final t = dto.trains.first;
      expect(t.trainNo, '171');
      expect(t.trainTypeNameZh, '自強(3000)');
      expect(t.fares?.adult, 843);
    });

    test('出發與到達時間保留時區，指向同一個時刻', () {
      final t = dto.trains.first;
      expect(t.departureTime.toUtc(), DateTime.utc(2026, 12, 9, 0, 15));
      expect(t.arrivalTime.toUtc(), DateTime.utc(2026, 12, 9, 3, 57));
    });

    test('fares 是 null 時解析為 null', () {
      expect(dto.trains.last.fares, isNull);
    });
  });

  group('ThsrTimetableResponseDto.fromJson（後端 /api/v1/thsr/timetable 的回應）', () {
    const body = '''
{
  "source": "TDX",
  "tdx_updated_at": null,
  "page": 1,
  "per_page": 20,
  "total": 2,
  "service_date": "2026-12-09",
  "trains": [
    {
      "train_no": "0803",
      "service_date": "2026-12-09",
      "starting_station_id": "0990",
      "ending_station_id": "1070",
      "departure_time": "2026-12-09T08:00:00+08:00",
      "arrival_time": "2026-12-09T09:45:00+08:00",
      "partially_suspended": false,
      "fares": {"standard": 1490, "business": 2440, "unreserved": 1445}
    },
    {
      "train_no": "0805",
      "service_date": "2026-12-09",
      "starting_station_id": "0990",
      "ending_station_id": "1070",
      "departure_time": "2026-12-09T08:30:00+08:00",
      "arrival_time": "2026-12-09T10:15:00+08:00",
      "partially_suspended": false,
      "fares": {"standard": 1490, "business": 2440, "unreserved": null}
    }
  ]
}
''';

    late ThsrTimetableResponseDto dto;
    setUp(() => dto = ThsrTimetableResponseDto.fromJson(
        jsonDecode(body) as Map<String, dynamic>));

    test('解析 total、車次、時間與自由座票價', () {
      expect(dto.total, 2);
      final t = dto.trains.first;
      expect(t.trainNo, '0803');
      expect(t.departureTime.toUtc(), DateTime.utc(2026, 12, 9, 0, 0));
      expect(t.arrivalTime.toUtc(), DateTime.utc(2026, 12, 9, 1, 45));
      expect(t.fares?.unreserved, 1445);
    });

    test('unreserved 是 null 時解析為 null', () {
      expect(dto.trains.last.fares, isNotNull);
      expect(dto.trains.last.fares!.unreserved, isNull);
    });
  });
}
