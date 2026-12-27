import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../core/enums/railway_type.dart';
import '../../../../features/timetable/domain/entity/station.dart';
import '../../../transfer/domain/entity/transfer_selection.dart';
import '../../domain/entity/recent_search.dart';

part 'home_event.freezed.dart';

@freezed
abstract class HomeEvent with _$HomeEvent {
  /// 首頁出現在畫面上：開 App，或從其他分頁回來。
  const factory HomeEvent.shown() = HomeShown;
  const factory HomeEvent.switchRailwayType(RailwayType type) =
      SwitchRailwayType;
  const factory HomeEvent.switchToTransfer() = SwitchToTransfer;
  const factory HomeEvent.swapStations() = SwapStations;
  const factory HomeEvent.updateDate(String date) = UpdateDate;
  const factory HomeEvent.updateTime(String time) = UpdateTime;
  const factory HomeEvent.search() = Search;
  /// 在轉乘查詢按下查詢；[selection] 是旅客選的方向與三個車站。
  const factory HomeEvent.searchTransfer(TransferSelection selection) =
      SearchTransfer;
  const factory HomeEvent.clearHistory({required String railwayType}) =
      ClearHistory;
  const factory HomeEvent.selectRecentSearch(RecentSearch search) =
      SelectRecentSearch;
  const factory HomeEvent.loadRecentSearches() = LoadRecentSearches;
  const factory HomeEvent.loadStations() = LoadStations;
  const factory HomeEvent.selectDepartureStation(Station station) =
      SelectDepartureStation;
  const factory HomeEvent.selectArrivalStation(Station station) =
      SelectArrivalStation;
}
