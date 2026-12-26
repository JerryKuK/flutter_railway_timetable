import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repository/transfer_repository.dart';
import 'transfer_search_event.dart';
import 'transfer_search_state.dart';

// 預設轉乘站在台鐵那一側的站名
const _defaultTransferStation = '台北';

class TransferSearchBloc
    extends Bloc<TransferSearchEvent, TransferSearchState> {
  final TransferRepository _transferRepository;

  TransferSearchBloc(this._transferRepository)
      : super(const TransferSearchState()) {
    on<LoadTransferStations>(_onLoadTransferStations);
    on<SelectTransferStation>(_onSelectTransferStation);

    add(const TransferSearchEvent.loadTransferStations());
  }

  Future<void> _onLoadTransferStations(
    LoadTransferStations event,
    Emitter<TransferSearchState> emit,
  ) async {
    emit(state.copyWith(
        transferStationsStatus: TransferStationsStatus.loading));
    try {
      final stations = await _transferRepository.getTransferStations();
      emit(state.copyWith(
        transferStations: stations,
        transferStationsStatus: TransferStationsStatus.loaded,
        transferStation: stations
            .where((s) => s.tra.stationName == _defaultTransferStation)
            .firstOrNull,
      ));
    } catch (_) {
      emit(state.copyWith(
          transferStationsStatus: TransferStationsStatus.failed));
    }
  }

  void _onSelectTransferStation(
    SelectTransferStation event,
    Emitter<TransferSearchState> emit,
  ) {
    emit(state.copyWith(transferStation: event.transferStation));
  }
}
