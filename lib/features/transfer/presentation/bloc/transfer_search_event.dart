import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../timetable/domain/entity/station.dart';
import '../../domain/entity/transfer_direction.dart';
import '../../domain/entity/transfer_station.dart';

part 'transfer_search_event.freezed.dart';

@freezed
abstract class TransferSearchEvent with _$TransferSearchEvent {
  /// 帶回上次的選擇，建立時觸發一次。
  const factory TransferSearchEvent.restoreMemory() = RestoreMemory;
  const factory TransferSearchEvent.loadTransferStations() =
      LoadTransferStations;
  const factory TransferSearchEvent.selectTransferStation(
      TransferStation transferStation) = SelectTransferStation;
  /// 取台鐵與高鐵的車站清單，建立時觸發一次；取失敗後旅客按重試也是它。
  const factory TransferSearchEvent.loadStations() = LoadRailwayStations;
  /// 轉乘查詢畫面出現在畫面上：切到轉乘那一格，或從其他分頁回來。
  const factory TransferSearchEvent.shown() = TransferSearchShown;
  const factory TransferSearchEvent.selectDepartureStation(Station station) =
      SelectTransferDeparture;
  const factory TransferSearchEvent.selectArrivalStation(Station station) =
      SelectTransferArrival;
  const factory TransferSearchEvent.changeDirection(
      TransferDirection direction) = ChangeDirection;
}
