import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../transfer/domain/entity/transfer_query.dart';

part 'timetable_search.freezed.dart';

/// 時刻表分頁要顯示的一次查詢，也是帶給 `/timetable` 的 `extra`。
@freezed
sealed class TimetableSearch with _$TimetableSearch {
  const TimetableSearch._();

  /// 台鐵或高鐵的時刻表查詢。
  const factory TimetableSearch.singleRailway({
    required RailwayType type,
    required String origin,
    required String destination,
    required String originName,
    required String destinationName,
    /// `yyyy-MM-dd`。
    required String date,
    /// `HH:mm`。
    required String time,
  }) = SingleRailwaySearch;

  const factory TimetableSearch.transfer(TransferQuery query) = TransferSearch;

  /// 分頁列要用的鐵路系統；轉乘是第一段的鐵路系統。
  RailwayType get railwayType => switch (this) {
        SingleRailwaySearch(:final type) => type,
        TransferSearch(:final query) => query.direction.firstRailwayType,
      };
}
