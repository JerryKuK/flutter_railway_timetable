import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../../../timetable/domain/exception/timetable_date_unavailable_exception.dart';
import '../../domain/entity/transfer_first_leg.dart';
import '../../domain/entity/transfer_query.dart';
import '../../domain/repository/transfer_repository.dart';
import 'transfer_result_event.dart';
import 'transfer_result_state.dart';

class TransferResultBloc
    extends Bloc<TransferResultEvent, TransferResultState> {
  final TransferRepository _transferRepository;

  TransferQuery? _lastQuery;

  TransferResultBloc(this._transferRepository)
      : super(const TransferResultState.initial()) {
    on<LoadTransferResult>(_onLoad);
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

  void _onToggleFirstLeg(
      ToggleFirstLeg event, Emitter<TransferResultState> emit) {
    final current = state;
    if (current is! TransferResultLoaded) return;
    if (current.paging.items![event.index].secondLegs.isEmpty) return;
    emit(current.copyWith(
      expandedIndex: current.expandedIndex == event.index ? null : event.index,
    ));
  }

  Future<void> _fetchFirstPage(
      TransferQuery query, Emitter<TransferResultState> emit) async {
    emit(const TransferResultState.loading());
    try {
      final page =
          await _transferRepository.getTransferTimetable(query, page: 1);
      final firstLegs = page.firstLegs;

      if (firstLegs.isEmpty) {
        emit(const TransferResultState.empty());
      } else {
        emit(TransferResultState.loaded(
          PagingState<int, TransferFirstLeg>(
            pages: [firstLegs],
            keys: const [1],
            hasNextPage: firstLegs.length < page.total,
          ),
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
