import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/features/timetable/data/dto/tdx_response_dto.dart';

void main() {
  group('MultilingualName', () {
    test('fromJson 正確解析 Zh_tw 與 En 欄位', () {
      final result = MultilingualName.fromJson({'Zh_tw': '台北', 'En': 'Taipei'});
      expect(result.zhTw, '台北');
      expect(result.en, 'Taipei');
    });

    test('fromJson 缺少欄位時使用預設空字串', () {
      final result = MultilingualName.fromJson({});
      expect(result.zhTw, '');
      expect(result.en, '');
    });
  });

  group('TdxStationDto', () {
    test('fromJson 正確解析車站資訊', () {
      final result = TdxStationDto.fromJson({
        'StationID': '1020',
        'StationName': {'Zh_tw': '台北', 'En': 'Taipei'},
        'LocationCity': '臺北市',
      });
      expect(result.stationId, '1020');
      expect(result.stationName?.zhTw, '台北');
      expect(result.city, '臺北市');
    });

    test('fromJson 缺少 City 時 city 為 null', () {
      final result =
          TdxStationDto.fromJson({'StationID': '1020'});
      expect(result.city, isNull);
    });
  });
}
