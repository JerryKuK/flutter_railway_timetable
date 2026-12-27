import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/enums/railway_type.dart';

part 'timetable_event.freezed.dart';

@freezed
abstract class TimetableEvent with _$TimetableEvent {
  const factory TimetableEvent.load({
    required RailwayType railwayType,
    required String origin,
    required String destination,
    required String date,
    String? time,
  }) = LoadTimetable;
  const factory TimetableEvent.loadNextPage() = LoadNextTimetablePage;
  const factory TimetableEvent.retry() = RetryTimetable;
}
