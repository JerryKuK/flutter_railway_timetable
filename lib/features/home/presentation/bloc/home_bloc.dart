import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../../features/timetable/domain/repository/timetable_repository.dart';
import '../../../../features/timetable/domain/station_list.dart';
import '../../domain/entity/recent_search.dart';
import '../../domain/repository/recent_search_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

/// 剛開啟時的首頁：車站是該鐵路系統的預設路線。
HomeState _initialState({
  required String date,
  required String time,
  required RailwayType railwayType,
  required bool isTransfer,
}) {
  final route = defaultRoute(railwayType);
  return HomeState(
    date: date,
    time: time,
    railwayType: railwayType,
    isTransfer: isTransfer,
    departureStation: route.departure.stationName,
    departureStationId: route.departure.stationId,
    arrivalStation: route.arrival.stationName,
    arrivalStationId: route.arrival.stationId,
  );
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final RecentSearchRepository _recentSearchRepository;
  final TimetableRepository _traRepository;
  final TimetableRepository _hsrRepository;

  HomeBloc(
    this._recentSearchRepository,
    this._traRepository,
    this._hsrRepository, {
    required String initialDate,
    required String initialTime,
    RailwayType initialRailwayType = RailwayType.tra,
    bool initialIsTransfer = false,
    /// 這次開 App 期間旅客選過的日期與時間；沒選過時用 [initialDate]、[initialTime]。
    ({String date, String time})? pickedDateTime,
  }) : super(_initialState(
          date: pickedDateTime?.date ?? initialDate,
          time: pickedDateTime?.time ?? initialTime,
          railwayType: initialRailwayType,
          isTransfer: initialIsTransfer,
        )) {
    on<SwitchRailwayType>(_onSwitchRailwayType);
    on<SwitchToTransfer>(_onSwitchToTransfer);
    on<SwapStations>(_onSwapStations);
    on<UpdateDate>(_onUpdateDate);
    on<UpdateTime>(_onUpdateTime);
    on<Search>(_onSearch);
    on<ClearHistory>(_onClearHistory);
    on<SelectRecentSearch>(_onSelectRecentSearch);
    on<LoadRecentSearches>(_onLoadRecentSearches);
    on<LoadStations>(_onLoadStations);
    on<SelectDepartureStation>(_onSelectDepartureStation);
    on<SelectArrivalStation>(_onSelectArrivalStation);

    add(const HomeEvent.loadRecentSearches());
    add(const HomeEvent.loadStations());
  }

  Future<void> _onSwitchRailwayType(
      SwitchRailwayType event, Emitter<HomeState> emit) async {
    _persistCurrentSelection();

    final lastSelection =
        await _recentSearchRepository.getLastStationSelection(event.type.name);

    String depStation, depId, arrStation, arrId;
    if (lastSelection != null) {
      depStation = lastSelection['departureStation']!;
      depId = lastSelection['departureStationId']!;
      arrStation = lastSelection['arrivalStation']!;
      arrId = lastSelection['arrivalStationId']!;
    } else {
      // 車站清單載入後，以清單裡的那一站為準。
      final stations = event.type == RailwayType.hsr
          ? state.hsrStations
          : state.traStations;
      final route = defaultRoute(event.type);
      final dep =
          stations.findByName(route.departure.stationName) ?? route.departure;
      final arr =
          stations.findByName(route.arrival.stationName) ?? route.arrival;
      depStation = dep.stationName;
      depId = dep.stationId;
      arrStation = arr.stationName;
      arrId = arr.stationId;
    }

    emit(state.copyWith(
      railwayType: event.type,
      isTransfer: false,
      departureStation: depStation,
      departureStationId: depId,
      arrivalStation: arrStation,
      arrivalStationId: arrId,
      navigateToTimetable: false,
    ));
  }

  void _onSwitchToTransfer(SwitchToTransfer event, Emitter<HomeState> emit) {
    emit(state.copyWith(isTransfer: true));
  }

  void _onSwapStations(SwapStations event, Emitter<HomeState> emit) {
    emit(state.copyWith(
      departureStation: state.arrivalStation,
      departureStationId: state.arrivalStationId,
      arrivalStation: state.departureStation,
      arrivalStationId: state.departureStationId,
    ));
    _persistCurrentSelection();
  }

  void _onUpdateDate(UpdateDate event, Emitter<HomeState> emit) {
    emit(state.copyWith(date: event.date));
  }

  void _onUpdateTime(UpdateTime event, Emitter<HomeState> emit) {
    emit(state.copyWith(time: event.time));
  }

  Future<void> _onSearch(Search event, Emitter<HomeState> emit) async {
    final search = RecentSearch(
      departureStation: state.departureStation,
      arrivalStation: state.arrivalStation,
      departureStationId: state.departureStationId,
      arrivalStationId: state.arrivalStationId,
      railwayType: state.railwayType.name,
    );
    await _recentSearchRepository.saveSearch(search);
    final updated = await _recentSearchRepository.getRecentSearches();
    emit(state.copyWith(recentSearches: updated, navigateToTimetable: true));
  }

  Future<void> _onClearHistory(
    ClearHistory event,
    Emitter<HomeState> emit,
  ) async {
    await _recentSearchRepository.clearByRailwayType(event.railwayType);
    final updated = await _recentSearchRepository.getRecentSearches();
    emit(state.copyWith(recentSearches: updated));
  }

  void _onSelectRecentSearch(
    SelectRecentSearch event,
    Emitter<HomeState> emit,
  ) {
    emit(state.copyWith(
      departureStation: event.search.departureStation,
      departureStationId: event.search.departureStationId,
      arrivalStation: event.search.arrivalStation,
      arrivalStationId: event.search.arrivalStationId,
    ));
    _persistCurrentSelection();
  }

  Future<void> _onLoadRecentSearches(
    LoadRecentSearches event,
    Emitter<HomeState> emit,
  ) async {
    final searches = await _recentSearchRepository.getRecentSearches();
    final lastSelection = await _recentSearchRepository
        .getLastStationSelection(state.railwayType.name);

    if (lastSelection != null) {
      emit(state.copyWith(
        recentSearches: searches,
        departureStation: lastSelection['departureStation']!,
        departureStationId: lastSelection['departureStationId']!,
        arrivalStation: lastSelection['arrivalStation']!,
        arrivalStationId: lastSelection['arrivalStationId']!,
      ));
    } else {
      emit(state.copyWith(recentSearches: searches));
    }
  }

  Future<void> _onLoadStations(
    LoadStations event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(isLoadingStations: true, stationsError: null));
    try {
      final results = await Future.wait([
        _traRepository.getStations(),
        _hsrRepository.getStations(),
      ]);
      final traStations = results[0];
      final hsrStations = results[1];

      final isHsr = state.railwayType == RailwayType.hsr;
      final list = isHsr ? hsrStations : traStations;
      final depStation = list.findByName(state.departureStation);
      final arrStation = list.findByName(state.arrivalStation);

      emit(state.copyWith(
        traStations: traStations,
        hsrStations: hsrStations,
        isLoadingStations: false,
        departureStation: depStation?.stationName ?? state.departureStation,
        departureStationId: depStation?.stationId ?? state.departureStationId,
        arrivalStation: arrStation?.stationName ?? state.arrivalStation,
        arrivalStationId: arrStation?.stationId ?? state.arrivalStationId,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingStations: false,
        stationsError: e.toString(),
      ));
    }
  }

  void _onSelectDepartureStation(
    SelectDepartureStation event,
    Emitter<HomeState> emit,
  ) {
    emit(state.copyWith(
      departureStation: event.station.stationName,
      departureStationId: event.station.stationId,
    ));
    _persistCurrentSelection();
  }

  void _onSelectArrivalStation(
    SelectArrivalStation event,
    Emitter<HomeState> emit,
  ) {
    emit(state.copyWith(
      arrivalStation: event.station.stationName,
      arrivalStationId: event.station.stationId,
    ));
    _persistCurrentSelection();
  }

  void _persistCurrentSelection() {
    _recentSearchRepository.saveLastStationSelection(
      railwayType: state.railwayType.name,
      departureStation: state.departureStation,
      departureStationId: state.departureStationId,
      arrivalStation: state.arrivalStation,
      arrivalStationId: state.arrivalStationId,
    ).catchError((Object e) {
      if (kDebugMode) print('saveLastStationSelection failed: $e');
    });
  }
}
