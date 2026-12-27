import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../timetable/domain/entity/station.dart';
import 'transfer_direction.dart';
import 'transfer_query.dart';
import 'transfer_station.dart';

part 'transfer_selection.freezed.dart';

/// 不能查的車站組合，[message] 是給旅客看的原因。
enum TransferSearchBlock {
  departureIsTransferStation('出發站就是轉乘站，請改選出發站或轉乘站'),
  arrivalIsTransferStation('到達站就是轉乘站，不需要第二段，請改選到達站或轉乘站');

  const TransferSearchBlock(this.message);

  final String message;
}

/// 旅客在轉乘查詢選的方向與三個車站。
///
/// [departure] 屬於第一段的鐵路系統，[arrival] 屬於第二段的鐵路系統。
/// 預設車站的代碼還沒從車站清單對出來時，stationId 是空字串。
@freezed
abstract class TransferSelection with _$TransferSelection {
  const TransferSelection._();

  const factory TransferSelection({
    required TransferDirection direction,
    required Station departure,
    /// 轉乘站清單取得之前是 null。
    TransferStation? transferStation,
    required Station arrival,
  }) = _TransferSelection;

  /// 兩個鐵路系統的車站代碼會撞號，所以各自只跟轉乘站同一側的車站比。
  TransferSearchBlock? get searchBlock {
    final transfer = transferStation;
    if (transfer == null) return null;
    if (departure.stationId ==
        transfer.side(direction.firstRailwayType).stationId) {
      return TransferSearchBlock.departureIsTransferStation;
    }
    if (arrival.stationId ==
        transfer.side(direction.secondRailwayType).stationId) {
      return TransferSearchBlock.arrivalIsTransferStation;
    }
    return null;
  }

  /// 出發站與到達站的代碼都已對出來。
  bool get hasStationIds =>
      departure.stationId.isNotEmpty && arrival.stationId.isNotEmpty;

  bool get canSearch =>
      transferStation != null && hasStationIds && searchBlock == null;

  /// 這組選擇在 [date]（`yyyy-MM-dd`）[time]（`HH:mm`）的一次轉乘查詢；不能查時是 null。
  TransferQuery? toQuery({required String date, required String time}) {
    final transfer = transferStation;
    if (transfer == null || !canSearch) return null;
    return TransferQuery(
      direction: direction,
      departure: departure,
      transferStation: transfer,
      arrival: arrival,
      date: date,
      time: time,
    );
  }
}
