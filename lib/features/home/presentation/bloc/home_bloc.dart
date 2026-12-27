import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../../core/router/timetable_search.dart';
import '../../../../features/timetable/domain/entity/station.dart';
import '../../../../features/timetable/domain/repository/timetable_repository.dart';
import '../../../../features/timetable/domain/station_list.dart';
import '../../../../features/timetable/presentation/bloc/query_failure_message.dart';
import '../../../../features/widget_config/domain/searched_route_recorder.dart';
import '../../domain/entity/recent_search.dart';
import '../../domain/repository/recent_search_repository.dart';
import 'home_event.dart';
import 'home_state.dart';

final _dateFormat = DateFormat('yyyy/MM/dd');
final _timeFormat = DateFormat('HH:mm');

/// 剛開 App 時的首頁：停在台鐵，車站是台鐵的預設路線，日期與時間是 [now]。
HomeState _initialState(DateTime now) {
  final route = defaultRoute(RailwayType.tra);
  return HomeState(
    date: _dateFormat.format(now),
    time: _timeFormat.format(now),
    departureStation: route.departure.stationName,
    departureStationId: route.departure.stationId,
    arrivalStation: route.arrival.stationName,
    arrivalStationId: route.arrival.stationId,
  );
}

/// 首頁顯示的日期是 `yyyy/MM/dd`，查詢用的是 `yyyy-MM-dd`。
String _queryDate(String date) => date.replaceAll('/', '-');

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final RecentSearchRepository _recentSearchRepository;
  final TimetableRepository _timetableRepository;
  final SearchedRouteRecorder _searchedRouteRecorder;
  final DateTime Function() _now;

  /// 旅客在台鐵、高鐵、轉乘之間切換的次數，用來認出「讀車站的時候又切走了」。
  int _formSwitches = 0;

  /// 最後一次切到台鐵或高鐵是第幾次切換。
  int _lastRailwaySwitch = 0;

  /// 由殼層提供，這次開 App 期間只有一個。[now] 取得現在的時間，測試時換成固定的時鐘。
  HomeBloc(
    this._recentSearchRepository,
    this._timetableRepository,
    this._searchedRouteRecorder, {
    DateTime Function() now = DateTime.now,
  })  : _now = now,
        super(_initialState(now())) {
    on<HomeShown>(_onShown);
    on<SwitchRailwayType>(_onSwitchRailwayType);
    on<SwitchToTransfer>(_onSwitchToTransfer);
    on<SwapStations>(_onSwapStations);
    on<UpdateDate>(_onUpdateDate);
    on<UpdateTime>(_onUpdateTime);
    on<Search>(_onSearch);
    on<SearchTransfer>(_onSearchTransfer);
    on<ClearHistory>(_onClearHistory);
    on<SelectRecentSearch>(_onSelectRecentSearch);
    on<LoadRecentSearches>(_onLoadRecentSearches);
    on<LoadStations>(_onLoadStations);
    on<SelectDepartureStation>(_onSelectDepartureStation);
    on<SelectArrivalStation>(_onSelectArrivalStation);

    add(const HomeEvent.loadRecentSearches());
    add(const HomeEvent.loadStations());
  }

  void _onShown(HomeShown event, Emitter<HomeState> emit) {
    if (!state.isDateTimePicked) {
      final now = _now();
      emit(state.copyWith(
        date: _dateFormat.format(now),
        time: _timeFormat.format(now),
      ));
    }
    if (state.stationsError != null) add(const HomeEvent.loadStations());
  }

  Future<void> _onSwitchRailwayType(
      SwitchRailwayType event, Emitter<HomeState> emit) async {
    final thisSwitch = ++_formSwitches;
    _lastRailwaySwitch = thisSwitch;
    _persistCurrentSelection();

    final lastSelection = await _lastStationSelection(event.type);
    // 讀車站的時候旅客又點了台鐵或高鐵：後點的算數，這次的結果丟掉。
    if (thisSwitch != _lastRailwaySwitch) return;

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
      // 讀車站的時候旅客又切到轉乘：最後點的算數，不拉回單一鐵路系統的表單。
      isTransfer: thisSwitch == _formSwitches ? false : state.isTransfer,
      departureStation: depStation,
      departureStationId: depId,
      arrivalStation: arrStation,
      arrivalStationId: arrId,
    ));
  }

  void _onSwitchToTransfer(SwitchToTransfer event, Emitter<HomeState> emit) {
    _formSwitches++;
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
    if (event.date == state.date) return;
    emit(state.copyWith(date: event.date, isDateTimePicked: true));
  }

  void _onUpdateTime(UpdateTime event, Emitter<HomeState> emit) {
    if (event.time == state.time) return;
    emit(state.copyWith(time: event.time, isDateTimePicked: true));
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
    emit(_submitted(
      state.copyWith(recentSearches: updated),
      TimetableSearch.singleRailway(
        type: state.railwayType,
        origin: state.departureStationId,
        destination: state.arrivalStationId,
        originName: state.departureStation,
        destinationName: state.arrivalStation,
        date: _queryDate(state.date),
        time: state.time,
      ),
    ));
    // 不等它做完：桌面小工具的車站順序慢一點更新，不該拖住換頁。
    unawaited(_searchedRouteRecorder.record(
      railwayType: state.railwayType,
      departure: Station(
        stationId: state.departureStationId,
        stationName: state.departureStation,
      ),
      arrival: Station(
        stationId: state.arrivalStationId,
        stationName: state.arrivalStation,
      ),
    ));
  }

  void _onSearchTransfer(SearchTransfer event, Emitter<HomeState> emit) {
    final query = event.selection
        .toQuery(date: _queryDate(state.date), time: state.time);
    if (query == null) return;
    emit(_submitted(state, TimetableSearch.transfer(query)));
  }

  /// 送出了一筆查詢：記成最後一次查詢，次數加一讓頁面換頁。
  HomeState _submitted(HomeState state, TimetableSearch search) =>
      state.copyWith(
        lastSearch: search,
        searchesSubmitted: state.searchesSubmitted + 1,
      );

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

  /// 這個鐵路系統上次選的車站；沒選過或讀不到都是 null。
  Future<Map<String, String>?> _lastStationSelection(RailwayType type) async {
    try {
      return await _recentSearchRepository.getLastStationSelection(type.name);
    } catch (_) {
      return null;
    }
  }

  Future<void> _onLoadRecentSearches(
    LoadRecentSearches event,
    Emitter<HomeState> emit,
  ) async {
    final searches = await _recentSearchRepository.getRecentSearches();
    final lastSelection = await _lastStationSelection(state.railwayType);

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
        _timetableRepository.getStations(RailwayType.tra),
        _timetableRepository.getStations(RailwayType.hsr),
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
        stationsError: queryFailureMessage(e),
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
