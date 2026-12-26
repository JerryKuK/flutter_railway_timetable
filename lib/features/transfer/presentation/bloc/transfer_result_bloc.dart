import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../../../timetable/domain/exception/timetable_date_unavailable_exception.dart';
import '../../domain/entity/transfer_first_leg.dart';
import '../../domain/entity/transfer_page.dart';
import '../../domain/entity/transfer_query.dart';
import '../../domain/repository/transfer_repository.dart';
import 'transfer_result_event.dart';
import 'transfer_result_state.dart';

class TransferResultBloc
    extends Bloc<TransferResultEvent, TransferResultState> {
  final TransferRepository _transferRepository;

  TransferQuery? _lastQuery;

  /// 每次從第一頁重新查詢就加一；下一頁的結果回來時代號已變，代表是過期的查詢。
  int _queryId = 0;

  TransferResultBloc(this._transferRepository)
      : super(const TransferResultState.initial()) {
    on<LoadTransferResult>(_onLoad);
    on<LoadNextTransferPage>(_onLoadNextPage);
    on<RetryTransferResult>(_onRetry);
    on<ToggleFirstLeg>(_onToggleFirstLeg);
  }

  Future<void> _onLoad(
      LoadTransferResult event, Emitter<TransferResultState> emit) async {
    _lastQuery = event.query;
    await _fetchFirstPage(event.query, emit);
  }

  Future<void> _onRetry(
      RetryTransferResult event, Emitter<TransferResultState> emit) async {
    final query = _lastQuery;
    if (query != null) {
      await _fetchFirstPage(query, emit);
    }
  }

  Future<void> _onLoadNextPage(
      LoadNextTransferPage event, Emitter<TransferResultState> emit) async {
    final query = _lastQuery;
    final current = state;
    if (query == null || current is! TransferResultLoaded) return;
    final paging = current.paging;
    if (paging.isLoading || !paging.hasNextPage) return;

    emit(current.copyWith(
        paging: paging.copyWith(isLoading: true, error: null)));
    final nextPage = paging.keys!.last + 1;
    final queryId = _queryId;
    try {
      final page =
          await _transferRepository.getTransferTimetable(query, page: nextPage);
      if (queryId != _queryId) return;
      _emitPaging(_appendPage(paging, nextPage, page), emit);
    } catch (e) {
      if (queryId != _queryId) return;
      _emitPaging(paging.copyWith(error: _errorMessage(e)), emit);
    }
  }

  /// 換掉已載入的第一段；展開的是哪一個以現在的狀態為準，載入期間旅客可能改過。
  void _emitPaging(PagingState<int, TransferFirstLeg> paging,
      Emitter<TransferResultState> emit) {
    emit((state as TransferResultLoaded).copyWith(paging: paging));
  }

  void _onToggleFirstLeg(
      ToggleFirstLeg event, Emitter<TransferResultState> emit) {
    final current = state;
    if (current is! TransferResultLoaded) return;
    if (current.paging.items![event.index].secondLegs.isEmpty) return;
    emit(current.copyWith(
      expandedIndex: current.expandedIndex == event.index ? null : event.index,
    ));
  }

  /// 把第 [key] 頁接在 [paging] 後面；已載入的筆數小於 total 時才有下一頁。
  PagingState<int, TransferFirstLeg> _appendPage(
      PagingState<int, TransferFirstLeg> paging, int key, TransferPage page) {
    final pages = [...?paging.pages, page.firstLegs];
    final loadedCount = pages.fold<int>(0, (sum, p) => sum + p.length);
    return paging.copyWith(
      pages: pages,
      keys: [...?paging.keys, key],
      hasNextPage: loadedCount < page.total,
      isLoading: false,
      error: null,
    );
  }

  Future<void> _fetchFirstPage(
      TransferQuery query, Emitter<TransferResultState> emit) async {
    _queryId++;
    emit(const TransferResultState.loading());
    try {
      final page =
          await _transferRepository.getTransferTimetable(query, page: 1);
      final firstLegs = page.firstLegs;

      if (firstLegs.isEmpty) {
        emit(const TransferResultState.empty());
      } else {
        emit(TransferResultState.loaded(
          _appendPage(PagingState<int, TransferFirstLeg>(), 1, page),
          // 沒有第二段的第一段不能展開
          expandedIndex: firstLegs.first.secondLegs.isEmpty ? null : 0,
        ));
      }
    } on TimetableDateUnavailableException {
      emit(const TransferResultState.unavailable());
    } catch (e) {
      emit(TransferResultState.error(_errorMessage(e)));
    }
  }

  /// 字樣與現有時刻表相同。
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
