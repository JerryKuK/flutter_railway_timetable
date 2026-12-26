import 'package:freezed_annotation/freezed_annotation.dart';
import 'transfer_first_leg.dart';

part 'transfer_page.freezed.dart';

/// 轉乘查詢的一頁：這一頁的第一段，加上符合條件的第一段總數。
@freezed
abstract class TransferPage with _$TransferPage {
  const factory TransferPage({
    required List<TransferFirstLeg> firstLegs,
    required int total,
  }) = _TransferPage;
}
