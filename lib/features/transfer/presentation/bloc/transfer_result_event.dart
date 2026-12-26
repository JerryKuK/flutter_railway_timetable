import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entity/transfer_query.dart';

part 'transfer_result_event.freezed.dart';

@freezed
abstract class TransferResultEvent with _$TransferResultEvent {
  const factory TransferResultEvent.load(TransferQuery query) =
      LoadTransferResult;
  const factory TransferResultEvent.loadNextPage() = LoadNextTransferPage;
  const factory TransferResultEvent.retry() = RetryTransferResult;
  /// 展開清單裡第 [index] 個第一段（從 0 起）；已經展開時收起。
  const factory TransferResultEvent.toggleFirstLeg(int index) = ToggleFirstLeg;
}
