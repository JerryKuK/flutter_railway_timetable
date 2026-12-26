import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../timetable/domain/entity/station.dart';
import '../../domain/entity/transfer_direction.dart';
import '../../domain/entity/transfer_memory.dart';
import '../../domain/entity/transfer_selection.dart';
import '../../domain/entity/transfer_station.dart';
import '../../domain/repository/transfer_memory_repository.dart';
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
  final TransferMemoryRepository _memoryRepository;

  /// 記憶讀完（含沒有記憶、讀取失敗）才完成。選轉乘站與存檔都要等它。
  final _memoryRestored = Completer<void>();
  TransferMemory? _memory;
  bool _selectionChanged = false;

  List<Station> _traStations = const [];
  List<Station> _hsrStations = const [];

  TransferSearchBloc(this._transferRepository, this._memoryRepository)
      : super(const TransferSearchState(selection: _defaultSelection)) {
    on<RestoreMemory>(_onRestoreMemory);
    on<LoadTransferStations>(_onLoadTransferStations);
    on<SelectTransferStation>(_onSelectTransferStation);
    on<ChangeDirection>(_onChangeDirection);
    on<StationsLoaded>(_onStationsLoaded);
    on<SelectTransferDeparture>(_onSelectDepartureStation);
    on<SelectTransferArrival>(_onSelectArrivalStation);

    add(const TransferSearchEvent.restoreMemory());
    add(const TransferSearchEvent.loadTransferStations());
  }

  Future<void> _onRestoreMemory(
    RestoreMemory event,
    Emitter<TransferSearchState> emit,
  ) async {
    try {
      _memory = await _memoryRepository.getLastSelection();
    } catch (e) {
      if (kDebugMode) print('getLastSelection failed: $e');
    }
    final memory = _memory;
    // 讀完之前旅客就改選過的話，以畫面上的選擇為準；轉乘站仍從 _memory 帶回
    if (memory != null && !_selectionChanged) {
      emit(state.copyWith(
        selection: _resolveStationIds(state.selection.copyWith(
          direction: memory.direction,
          departure: memory.departure,
          arrival: memory.arrival,
        )),
      ));
    }
    _memoryRestored.complete();
  }

  Future<void> _onLoadTransferStations(
    LoadTransferStations event,
    Emitter<TransferSearchState> emit,
  ) async {
    emit(state.copyWith(
        transferStationsStatus: TransferStationsStatus.loading));
    try {
      final stations = await _transferRepository.getTransferStations();
      await _memoryRestored.future;
      emit(state.copyWith(
        transferStations: stations,
        transferStationsStatus: TransferStationsStatus.loaded,
        selection: state.selection.copyWith(
          transferStation: _pickTransferStation(stations),
        ),
      ));
    } catch (_) {
      emit(state.copyWith(
          transferStationsStatus: TransferStationsStatus.failed));
    }
  }

  /// 已經選的或記住的那一對；不在清單裡就用預設。
  TransferStation? _pickTransferStation(List<TransferStation> stations) {
    final ids = _transferStationIds(state.selection);
    return stations
            .where((s) =>
                s.tra.stationId == ids.tra && s.hsr.stationId == ids.hsr)
            .firstOrNull ??
        stations
            .where((s) => s.tra.stationName == _defaultTransferStation)
            .firstOrNull;
  }

  /// 轉乘站兩側的代碼：已經選的那一對，還沒選時用記住的。
  ({String? tra, String? hsr}) _transferStationIds(
      TransferSelection selection) {
    final chosen = selection.transferStation;
    return (
      tra: chosen?.tra.stationId ?? _memory?.transferTraStationId,
      hsr: chosen?.hsr.stationId ?? _memory?.transferHsrStationId,
    );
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
    _traStations = event.traStations;
    _hsrStations = event.hsrStations;
    emit(state.copyWith(selection: _resolveStationIds(state.selection)));
  }

  /// 還沒有代碼的車站用站名從車站清單對出來，已有代碼的不動。
  TransferSelection _resolveStationIds(TransferSelection selection) {
    Station resolve(Station station, RailwayType type) {
      if (station.stationId.isNotEmpty) return station;
      final stations = type == RailwayType.hsr ? _hsrStations : _traStations;
      return stations
              .map(_displayStation)
              .where((s) => s.stationName == station.stationName)
              .firstOrNull ??
          station;
    }

    return selection.copyWith(
      departure:
          resolve(selection.departure, selection.direction.firstRailwayType),
      arrival:
          resolve(selection.arrival, selection.direction.secondRailwayType),
    );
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
    _selectionChanged = true;
    emit(state.copyWith(selection: selection));
    _saveMemory(selection);
  }

  /// 轉乘站清單還沒取得時沿用原本記住的那一對，不會被清成空的。
  Future<void> _saveMemory(TransferSelection selection) async {
    await _memoryRestored.future;
    final ids = _transferStationIds(selection);
    try {
      await _memoryRepository.saveLastSelection(TransferMemory(
        direction: selection.direction,
        departure: selection.departure,
        transferTraStationId: ids.tra,
        transferHsrStationId: ids.hsr,
        arrival: selection.arrival,
      ));
    } catch (e) {
      if (kDebugMode) print('saveLastSelection failed: $e');
    }
  }
}
