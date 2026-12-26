import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../timetable/domain/entity/station.dart';
import 'transfer_direction.dart';

part 'transfer_memory.freezed.dart';

/// App 記住的上次轉乘選擇。
///
/// 轉乘站只記兩側的代碼，站名從轉乘站清單對出來。清單從沒取得過就改選時，
/// 還沒有轉乘站可以記，兩側的代碼都是 null。
@freezed
abstract class TransferMemory with _$TransferMemory {
  const factory TransferMemory({
    required TransferDirection direction,
    required Station departure,
    String? transferTraStationId,
    String? transferHsrStationId,
    required Station arrival,
  }) = _TransferMemory;
}
