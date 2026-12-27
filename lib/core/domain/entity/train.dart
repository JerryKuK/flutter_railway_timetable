import 'package:freezed_annotation/freezed_annotation.dart';

part 'train.freezed.dart';

@freezed
abstract class Train with _$Train {
  const factory Train({
    required String trainNo,
    required String trainTypeName,
    required String departureTime,
    required String arrivalTime,
    required String travelTime,
    /// 成人票價；後端沒有票價時是 null，畫面不顯示金額。
    int? fare,
  }) = _Train;
}
