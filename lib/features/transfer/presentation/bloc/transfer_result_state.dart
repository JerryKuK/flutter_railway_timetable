import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../../domain/entity/transfer_first_leg.dart';

part 'transfer_result_state.freezed.dart';

@freezed
abstract class TransferResultState with _$TransferResultState {
  const factory TransferResultState.initial() = TransferResultInitial;
  const factory TransferResultState.loading() = TransferResultLoading;
  /// 第一頁有第一段之後的狀態。[expandedIndex] 是展開的第一段在整份清單裡的
  /// 位置，都沒展開時是 null。
  const factory TransferResultState.loaded(
    PagingState<int, TransferFirstLeg> paging, {
    int? expandedIndex,
  }) = TransferResultLoaded;
  const factory TransferResultState.empty() = TransferResultEmpty;
  /// 這個營運日的時刻表後端還沒有資料，與「沒有第一段」不同。
  const factory TransferResultState.unavailable() = TransferResultUnavailable;
  const factory TransferResultState.error(String message) =
      TransferResultError;
}
