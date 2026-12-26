import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../timetable/domain/entity/station.dart';
import 'transfer_direction.dart';

part 'transfer_station.freezed.dart';

/// 可以互相轉乘的一對車站。兩個鐵路系統的車站代碼會撞號，比對時要連同是哪一側。
@freezed
abstract class TransferStation with _$TransferStation {
  const TransferStation._();

  const factory TransferStation({
    required Station tra,
    required Station hsr,
  }) = _TransferStation;

  /// 屬於 [type] 那一側的車站。
  Station side(RailwayType type) => type == RailwayType.hsr ? hsr : tra;

  /// 成對的站名，第一段那一側在前，例如「六家 : 新竹」。
  String pairName(TransferDirection direction) =>
      '${side(direction.firstRailwayType).stationName} : '
      '${side(direction.secondRailwayType).stationName}';
}
