import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../timetable/domain/entity/station.dart';
import '../../domain/entity/transfer_direction.dart';
import '../../domain/entity/transfer_selection.dart';
import '../../domain/repository/transfer_repository.dart';
import 'transfer_search_event.dart';
import 'transfer_search_state.dart';

// 預設轉乘站在台鐵那一側的站名
const _defaultTransferStation = '台北';

// 預設車站只寫站名，代碼等車站清單載入後對出來
const _defaultSelection = TransferSelection(
  direction: TransferDirection.traToHsr,
  departure: Station(stationId: '', stationName: '松山'),
  arrival: Station(stationId: '', stationName: '左營'),
);

class TransferSearchBloc
    extends Bloc<TransferSearchEvent, TransferSearchState> {
  final TransferRepository _transferRepository;

  TransferSearchBloc(this._transferRepository)
      : super(const TransferSearchState(selection: _defaultSelection)) {
    on<LoadTransferStations>(_onLoadTransferStations);
    on<SelectTransferStation>(_onSelectTransferStation);
    on<ChangeDirection>(_onChangeDirection);
    on<StationsLoaded>(_onStationsLoaded);
    on<SelectTransferDeparture>(_onSelectDepartureStation);
    on<SelectTransferArrival>(_onSelectArrivalStation);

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
        selection: state.selection.copyWith(
          transferStation: stations
              .where((s) => s.tra.stationName == _defaultTransferStation)
              .firstOrNull,
        ),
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
    _changeSelection(
      state.selection.copyWith(transferStation: event.transferStation),
      emit,
    );
  }

  void _onStationsLoaded(
    StationsLoaded event,
    Emitter<TransferSearchState> emit,
  ) {
    Station resolve(Station station, RailwayType type) {
      if (station.stationId.isNotEmpty) return station;
      final stations =
          type == RailwayType.hsr ? event.hsrStations : event.traStations;
      return stations
              .map(_displayStation)
              .where((s) => s.stationName == station.stationName)
              .firstOrNull ??
          station;
    }

    final selection = state.selection;
    emit(state.copyWith(
      selection: selection.copyWith(
        departure: resolve(selection.departure, selection.direction.firstLeg),
        arrival: resolve(selection.arrival, selection.direction.secondLeg),
      ),
    ));
  }

  void _onSelectDepartureStation(
    SelectTransferDeparture event,
    Emitter<TransferSearchState> emit,
  ) {
    _changeSelection(
      state.selection.copyWith(departure: _displayStation(event.station)),
      emit,
    );
  }

  void _onSelectArrivalStation(
    SelectTransferArrival event,
    Emitter<TransferSearchState> emit,
  ) {
    _changeSelection(
      state.selection.copyWith(arrival: _displayStation(event.station)),
      emit,
    );
  }

  void _onChangeDirection(
    ChangeDirection event,
    Emitter<TransferSearchState> emit,
  ) {
    final selection = state.selection;
    if (event.direction == selection.direction) return;
    _changeSelection(
      selection.copyWith(
        direction: event.direction,
        departure: selection.arrival,
        arrival: selection.departure,
      ),
      emit,
    );
  }

  /// 首頁的車站清單用「臺」，轉乘畫面一律顯示「台」。
  Station _displayStation(Station station) => station.copyWith(
      stationName: station.stationName.replaceAll('臺', '台'));

  /// 旅客每次改選都經過這裡；清單載入與對出預設車站的代碼不算改選。
  void _changeSelection(
    TransferSelection selection,
    Emitter<TransferSearchState> emit,
  ) {
    emit(state.copyWith(selection: selection));
  }
}
