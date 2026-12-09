import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/exception/timetable_date_unavailable_exception.dart';
import '../../domain/usecase/get_daily_timetable_use_case.dart';
import 'timetable_event.dart';
import 'timetable_state.dart';

@injectable
class TimetableBloc extends Bloc<TimetableEvent, TimetableState> {
  final GetDailyTimetableUseCase _useCase;

  LoadTimetable? _lastQuery;

  TimetableBloc(this._useCase) : super(const TimetableState.initial()) {
    on<LoadTimetable>(_onLoad);
    on<RetryTimetable>(_onRetry);
  }

  Future<void> _onLoad(LoadTimetable event, Emitter<TimetableState> emit) async {
    _lastQuery = event;
    await _fetchTimetable(event, emit);
  }

  Future<void> _onRetry(
      RetryTimetable event, Emitter<TimetableState> emit) async {
    final query = _lastQuery;
    if (query != null) {
      await _fetchTimetable(query, emit);
    }
  }

  Future<void> _fetchTimetable(
      LoadTimetable query, Emitter<TimetableState> emit) async {
    emit(const TimetableState.loading());
    try {
      // 出發時間的篩選與排序由後端負責（after）
      final page = await _useCase(
        origin: query.origin,
        destination: query.destination,
        date: query.date,
        after: query.time,
        page: 1,
      );

      if (page.trains.isEmpty) {
        emit(const TimetableState.empty());
      } else {
        emit(TimetableState.loaded(page.trains));
      }
    } on TimetableDateUnavailableException {
      emit(const TimetableState.unavailable());
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        emit(const TimetableState.error('連線逾時，請檢查網路後重試'));
      } else {
        emit(TimetableState.error(e.message ?? '連線失敗'));
      }
    } catch (e) {
      emit(TimetableState.error(e.toString()));
    }
  }
}
