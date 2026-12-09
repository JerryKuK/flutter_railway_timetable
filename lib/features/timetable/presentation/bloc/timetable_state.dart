import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entity/train.dart';

part 'timetable_state.freezed.dart';

@freezed
abstract class TimetableState with _$TimetableState {
  const factory TimetableState.initial() = TimetableInitial;
  const factory TimetableState.loading() = TimetableLoading;
  const factory TimetableState.loaded(List<Train> trains) = TimetableLoaded;
  const factory TimetableState.empty() = TimetableEmpty;
  /// 這個營運日的時刻表後端還沒有資料，與「當天沒有班次」不同。
  const factory TimetableState.unavailable() = TimetableUnavailable;
  const factory TimetableState.error(String message) = TimetableError;
}
