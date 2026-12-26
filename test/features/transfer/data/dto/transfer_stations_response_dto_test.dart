import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/features/transfer/data/dto/transfer_stations_response_dto.dart';

void main() {
  group('TransferStationsResponseDto.fromJson（後端 /api/v1/transfers/stations 的回應）', () {
    // 後端真實回應的形狀，含 App 用不到的欄位
    const body = '''
{
  "source": "交通部運輸資料流通服務平臺",
  "tra_tdx_updated_at": "2026-12-04T06:57:32+08:00",
  "thsr_tdx_updated_at": null,
  "transfer_stations": [
    {
      "tra": {"station_id": "1000", "name_zh": "臺北", "name_en": "Taipei"},
      "thsr": {"station_id": "1000", "name_zh": "台北", "name_en": "Taipei"}
    },
    {
      "tra": {"station_id": "1194", "name_zh": "六家", "name_en": "Liujia"},
      "thsr": {"station_id": "1030", "name_zh": "新竹", "name_en": "Hsinchu"}
    }
  ]
}
''';

    test('取出每一對轉乘站兩側的車站代碼與中文站名', () {
      final dto = TransferStationsResponseDto.fromJson(
          jsonDecode(body) as Map<String, dynamic>);

      expect(dto.transferStations.length, 2);
      expect(dto.transferStations.first.tra.nameZh, '臺北');
      expect(dto.transferStations.first.thsr.nameZh, '台北');
      expect(dto.transferStations.last.tra.stationId, '1194');
      expect(dto.transferStations.last.tra.nameZh, '六家');
      expect(dto.transferStations.last.thsr.stationId, '1030');
      expect(dto.transferStations.last.thsr.nameZh, '新竹');
    });
  });
}
