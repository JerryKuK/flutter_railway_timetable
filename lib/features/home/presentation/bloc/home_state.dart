import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../../core/router/timetable_search.dart';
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
    /// 這次開 App 期間旅客改過日期或時間；沒改過時，首頁每次出現都換成當下的。
    @Default(false) bool isDateTimePicked,
    @Default([]) List<RecentSearch> recentSearches,
    /// 這次開 App 期間最後一次送出的查詢，台鐵、高鐵、轉乘共用一筆；還沒查過時是 null。
    TimetableSearch? lastSearch,
    /// 這次開 App 送出查詢的次數。同一筆查詢再送一次也會加一，頁面看到它變了就換頁。
    @Default(0) int searchesSubmitted,
    @Default([]) List<Station> traStations,
    @Default([]) List<Station> hsrStations,
    @Default(false) bool isLoadingStations,
    String? stationsError,
  }) = _HomeState;
}
