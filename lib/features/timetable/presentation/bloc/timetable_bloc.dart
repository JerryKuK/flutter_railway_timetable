import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/domain/entity/train.dart';
import '../../domain/repository/timetable_repository.dart';
import 'paged_query.dart';
import 'timetable_event.dart';
import 'timetable_state.dart';

@injectable
class TimetableBloc extends Bloc<TimetableEvent, TimetableState> {
  final PagedQuery<LoadTimetable, Train> _pagedQuery;

  TimetableBloc(TimetableRepository repository)
      : _pagedQuery = PagedQuery((query, page) async {
          // 出發時間的篩選與排序由後端負責（after）
          final trainPage = await repository.getDailyTimetable(
            railwayType: query.railwayType,
            origin: query.origin,
            destination: query.destination,
            date: query.date,
            after: query.time,
            page: page,
          );
          return (items: trainPage.trains, total: trainPage.total);
        }),
        super(const TimetableState.initial()) {
    on<LoadTimetable>(_onLoad);
    on<LoadNextTimetablePage>(_onLoadNextPage);
    on<RetryTimetable>(_onRetry);
  }

  Future<void> _onLoad(LoadTimetable event, Emitter<TimetableState> emit) async {
    await _fetchTimetable(event, emit);
  }

  Future<void> _onRetry(
      RetryTimetable event, Emitter<TimetableState> emit) async {
    final query = _pagedQuery.lastQuery;
    if (query != null) {
      await _fetchTimetable(query, emit);
    }
  }

  Future<void> _onLoadNextPage(
      LoadNextTimetablePage event, Emitter<TimetableState> emit) async {
    final current = state;
    if (current is! TimetableLoaded) return;
    await _pagedQuery.loadNextPage(
        current.paging, (paging) => emit(TimetableState.loaded(paging)));
  }

  Future<void> _fetchTimetable(
      LoadTimetable query, Emitter<TimetableState> emit) async {
    emit(const TimetableState.loading());
    final firstPage = await _pagedQuery.loadFirstPage(query);
    if (firstPage == null) return;
    emit(switch (firstPage) {
      FirstPageLoaded(:final paging) => TimetableState.loaded(paging),
      FirstPageEmpty() => const TimetableState.empty(),
      FirstPageUnavailable() => const TimetableState.unavailable(),
      FirstPageError(:final message) => TimetableState.error(message),
    });
  }
}
