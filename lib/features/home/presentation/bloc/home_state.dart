import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../../features/timetable/domain/entity/station.dart';
import '../../domain/entity/recent_search.dart';

part 'home_state.freezed.dart';

@freezed
abstract class HomeState with _$HomeState {
  const factory HomeState({
    @Default(RailwayType.tra) RailwayType railwayType,
    /// 切換列目前是不是在「轉乘」；轉乘不是鐵路系統，[railwayType] 維持原值。
    @Default(false) bool isTransfer,
    required String departureStation,
    required String departureStationId,
    required String arrivalStation,
    required String arrivalStationId,
    required String date,
    required String time,
    @Default([]) List<RecentSearch> recentSearches,
    @Default(false) bool navigateToTimetable,
    @Default([]) List<Station> traStations,
    @Default([]) List<Station> hsrStations,
    @Default(false) bool isLoadingStations,
    String? stationsError,
  }) = _HomeState;
}
