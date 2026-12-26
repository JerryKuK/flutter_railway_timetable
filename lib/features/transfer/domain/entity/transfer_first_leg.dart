import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../timetable/domain/entity/train.dart';

part 'transfer_first_leg.freezed.dart';

/// 第一段的一個班次，以及到轉乘站後接得上的第二段（0 到 3 個）。
@freezed
abstract class TransferFirstLeg with _$TransferFirstLeg {
  const factory TransferFirstLeg({
    required Train train,
    required List<TransferSecondLeg> secondLegs,
  }) = _TransferFirstLeg;
}

/// 第二段的一個班次。
@freezed
abstract class TransferSecondLeg with _$TransferSecondLeg {
  const factory TransferSecondLeg({
    required Train train,
    /// 後端算好的轉乘分鐘數，App 不自己相減。
    required int transferMinutes,
  }) = _TransferSecondLeg;
}
