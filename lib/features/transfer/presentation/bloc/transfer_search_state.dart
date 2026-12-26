import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entity/transfer_direction.dart';
import '../../domain/entity/transfer_station.dart';

part 'transfer_search_state.freezed.dart';

/// 轉乘站清單的狀態。
enum TransferStationsStatus { loading, loaded, failed }

@freezed
abstract class TransferSearchState with _$TransferSearchState {
  const factory TransferSearchState({
    @Default(TransferDirection.traToHsr) TransferDirection direction,
    @Default('松山') String departureStation,
    @Default('左營') String arrivalStation,
    /// 目前選的轉乘站；清單取得之前是 null。
    TransferStation? transferStation,
    @Default([]) List<TransferStation> transferStations,
    @Default(TransferStationsStatus.loading)
    TransferStationsStatus transferStationsStatus,
  }) = _TransferSearchState;
}
