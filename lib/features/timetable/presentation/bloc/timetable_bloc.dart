import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entity/train.dart';
import '../../domain/entity/train_page.dart';
import '../../domain/exception/timetable_date_unavailable_exception.dart';
import '../../domain/repository/timetable_repository.dart';
import 'timetable_event.dart';
import 'timetable_state.dart';

@injectable
class TimetableBloc extends Bloc<TimetableEvent, TimetableState> {
  final TimetableRepository _repository;

  LoadTimetable? _lastQuery;

  /// 每次從第一頁重新查詢就加一；下一頁的結果回來時代號已變，代表是過期的查詢。
  int _queryId = 0;

  TimetableBloc(this._repository) : super(const TimetableState.initial()) {
    on<LoadTimetable>(_onLoad);
    on<LoadNextTimetablePage>(_onLoadNextPage);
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

  Future<void> _onLoadNextPage(
      LoadNextTimetablePage event, Emitter<TimetableState> emit) async {
    final query = _lastQuery;
    final current = state;
    if (query == null || current is! TimetableLoaded) return;
    final paging = current.paging;
    if (paging.isLoading || !paging.hasNextPage) return;

    emit(TimetableState.loaded(paging.copyWith(isLoading: true, error: null)));
    final nextPage = paging.keys!.last + 1;
    final queryId = _queryId;
    try {
      final page = await _fetchPage(query, nextPage);
      if (queryId != _queryId) return;
      emit(TimetableState.loaded(_appendPage(paging, nextPage, page)));
    } catch (e) {
      if (queryId != _queryId) return;
      emit(TimetableState.loaded(paging.copyWith(error: _errorMessage(e))));
    }
  }

  Future<TrainPage> _fetchPage(LoadTimetable query, int page) {
    // 出發時間的篩選與排序由後端負責（after）
    return _repository.getDailyTimetable(
      railwayType: query.railwayType,
      origin: query.origin,
      destination: query.destination,
      date: query.date,
      after: query.time,
      page: page,
    );
  }

  /// 把第 [key] 頁接在 [paging] 後面；已載入的筆數小於 total 時才有下一頁。
  PagingState<int, Train> _appendPage(
      PagingState<int, Train> paging, int key, TrainPage page) {
    final pages = [...?paging.pages, page.trains];
    final loadedCount = pages.fold<int>(0, (sum, p) => sum + p.length);
    return paging.copyWith(
      pages: pages,
      keys: [...?paging.keys, key],
      hasNextPage: loadedCount < page.total,
      isLoading: false,
      error: null,
    );
  }

  Future<void> _fetchTimetable(
      LoadTimetable query, Emitter<TimetableState> emit) async {
    _queryId++;
    emit(const TimetableState.loading());
    try {
      final page = await _fetchPage(query, 1);

      if (page.trains.isEmpty) {
        emit(const TimetableState.empty());
      } else {
        emit(TimetableState.loaded(
            _appendPage(PagingState<int, Train>(), 1, page)));
      }
    } on TimetableDateUnavailableException {
      emit(const TimetableState.unavailable());
    } catch (e) {
      emit(TimetableState.error(_errorMessage(e)));
    }
  }

  /// 第一頁與下一頁失敗共用的錯誤字樣。
  String _errorMessage(Object e) {
    if (e is DioException) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        return '連線逾時，請檢查網路後重試';
      }
      return e.message ?? '連線失敗';
    }
    return e.toString();
  }
}
