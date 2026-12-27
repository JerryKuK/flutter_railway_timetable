import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../../../../core/domain/entity/train.dart';

part 'timetable_state.freezed.dart';

@freezed
abstract class TimetableState with _$TimetableState {
  const factory TimetableState.initial() = TimetableInitial;
  const factory TimetableState.loading() = TimetableLoading;
  /// 第一頁有班次之後的狀態；下一頁載入中、已載完、下一頁失敗都由 [paging] 表達。
  const factory TimetableState.loaded(PagingState<int, Train> paging) =
      TimetableLoaded;
  const factory TimetableState.empty() = TimetableEmpty;
  /// 這個營運日的時刻表後端還沒有資料，與「當天沒有班次」不同。
  const factory TimetableState.unavailable() = TimetableUnavailable;
  const factory TimetableState.error(String message) = TimetableError;
}
