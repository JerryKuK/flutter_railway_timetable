import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../../../timetable/presentation/bloc/paged_query.dart';
import '../../domain/entity/transfer_first_leg.dart';
import '../../domain/entity/transfer_query.dart';
import '../../domain/repository/transfer_repository.dart';
import 'transfer_result_event.dart';
import 'transfer_result_state.dart';

class TransferResultBloc
    extends Bloc<TransferResultEvent, TransferResultState> {
  final PagedQuery<TransferQuery, TransferFirstLeg> _pagedQuery;

  TransferResultBloc(TransferRepository transferRepository)
      : _pagedQuery = PagedQuery((query, page) async {
          final transferPage =
              await transferRepository.getTransferTimetable(query, page: page);
          return (items: transferPage.firstLegs, total: transferPage.total);
        }),
        super(const TransferResultState.initial()) {
    on<LoadTransferResult>(_onLoad);
    on<LoadNextTransferPage>(_onLoadNextPage);
    on<RetryTransferResult>(_onRetry);
    on<ToggleFirstLeg>(_onToggleFirstLeg);
  }

  Future<void> _onLoad(
      LoadTransferResult event, Emitter<TransferResultState> emit) async {
    await _fetchFirstPage(event.query, emit);
  }

  Future<void> _onRetry(
      RetryTransferResult event, Emitter<TransferResultState> emit) async {
    final query = _pagedQuery.lastQuery;
    if (query != null) {
      await _fetchFirstPage(query, emit);
    }
  }

  Future<void> _onLoadNextPage(
      LoadNextTransferPage event, Emitter<TransferResultState> emit) async {
    final current = state;
    if (current is! TransferResultLoaded) return;
    // 換掉已載入的第一段；展開的是哪一個以現在的狀態為準，載入期間旅客可能改過。
    // 離開已載入的狀態一定是從第一頁重新查，那會讓這次的結果過期，不會走到轉型。
    await _pagedQuery.loadNextPage(
        current.paging,
        (paging) =>
            emit((state as TransferResultLoaded).copyWith(paging: paging)));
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
    final firstPage = await _pagedQuery.loadFirstPage(query);
    if (firstPage == null) return;
    emit(switch (firstPage) {
      FirstPageLoaded(:final paging) => TransferResultState.loaded(
          paging,
          // 沒有第二段的第一段不能展開
          expandedIndex: paging.items!.first.secondLegs.isEmpty ? null : 0,
        ),
      FirstPageEmpty() => const TransferResultState.empty(),
      FirstPageUnavailable() => const TransferResultState.unavailable(),
      FirstPageError(:final message) => TransferResultState.error(message),
    });
  }
}
