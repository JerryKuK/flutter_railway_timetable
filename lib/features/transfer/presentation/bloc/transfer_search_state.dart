import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../timetable/domain/entity/station.dart';
import '../../domain/entity/transfer_selection.dart';
import '../../domain/entity/transfer_station.dart';

part 'transfer_search_state.freezed.dart';

/// 轉乘站清單的狀態。
enum TransferStationsStatus { loading, loaded, failed }

@freezed
abstract class TransferSearchState with _$TransferSearchState {
  const factory TransferSearchState({
    required TransferSelection selection,
    @Default([]) List<TransferStation> transferStations,
    @Default(TransferStationsStatus.loading)
    TransferStationsStatus transferStationsStatus,
    /// 出發站與到達站的選站視窗用的車站清單。
    @Default([]) List<Station> traStations,
    @Default([]) List<Station> hsrStations,
    @Default(false) bool isLoadingStations,
    String? stationsError,
  }) = _TransferSearchState;
}
