import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entity/transfer_station.dart';

part 'transfer_search_event.freezed.dart';

@freezed
abstract class TransferSearchEvent with _$TransferSearchEvent {
  const factory TransferSearchEvent.loadTransferStations() =
      LoadTransferStations;
  const factory TransferSearchEvent.selectTransferStation(
      TransferStation transferStation) = SelectTransferStation;
}
