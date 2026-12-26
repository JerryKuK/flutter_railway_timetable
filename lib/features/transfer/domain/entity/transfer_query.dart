import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../timetable/domain/entity/station.dart';
import 'transfer_direction.dart';
import 'transfer_station.dart';

part 'transfer_query.freezed.dart';

/// 一次轉乘查詢。[departure] 屬於第一段的鐵路系統，[arrival] 屬於第二段的鐵路系統。
@freezed
abstract class TransferQuery with _$TransferQuery {
  const factory TransferQuery({
    required TransferDirection direction,
    required Station departure,
    required TransferStation transferStation,
    required Station arrival,
    /// 營運日，`yyyy-MM-dd`。
    required String date,
    /// 第一段最早的出發時間，`HH:mm`。
    required String time,
  }) = _TransferQuery;
}
