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
  /// 首頁載入好的車站清單，用來對出預設車站的代碼。
  const factory TransferSearchEvent.stationsLoaded({
    required List<Station> traStations,
    required List<Station> hsrStations,
  }) = StationsLoaded;
  const factory TransferSearchEvent.selectDepartureStation(Station station) =
      SelectTransferDeparture;
  const factory TransferSearchEvent.selectArrivalStation(Station station) =
      SelectTransferArrival;
  const factory TransferSearchEvent.changeDirection(
      TransferDirection direction) = ChangeDirection;
}
