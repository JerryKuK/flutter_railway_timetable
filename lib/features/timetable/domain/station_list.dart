import '../../../core/enums/railway_type.dart';
import 'entity/station.dart';

/// 站名的正規寫法：一律用「臺」，例如後端給的「台北」寫成「臺北」。
String canonicalStationName(String name) => name.replaceAll('台', '臺');

/// 沒有車站記憶時的預設路線。
({Station departure, Station arrival}) defaultRoute(RailwayType type) =>
    switch (type) {
      RailwayType.tra => (
          departure: const Station(stationId: '1000', stationName: '臺北'),
          arrival: const Station(stationId: '4400', stationName: '高雄'),
        ),
      RailwayType.hsr => (
          departure: const Station(stationId: '0990', stationName: '南港'),
          arrival: const Station(stationId: '1070', stationName: '左營'),
        ),
    };

extension StationList on List<Station> {
  /// 依站名找車站；「臺」「台」視為相同，其餘要完全相同。
  Station? findByName(String name) {
    final target = canonicalStationName(name);
    return where((s) => canonicalStationName(s.stationName) == target)
        .firstOrNull;
  }

  /// 站名含關鍵字的車站，順序與清單相同；「臺」「台」視為相同。
  List<Station> matching(String keyword) {
    final target = canonicalStationName(keyword);
    return where((s) => canonicalStationName(s.stationName).contains(target))
        .toList();
  }
}
