import '../../../../core/enums/railway_type.dart';
import '../entity/train_page.dart';
import '../entity/station.dart';

abstract class TimetableRepository {
  /// 查詢 [railwayType] 在 [date] 從 [origin] 到 [destination]、出發時間不早於
  /// [after]（`HH:mm`，null 表示不限）的第 [page] 頁班次（從 1 起）。
  ///
  /// 這個營運日後端沒有資料時丟出 `TimetableDateUnavailableException`；
  /// 其餘的網路失敗丟出 `TimetableQueryException`。
  Future<TrainPage> getDailyTimetable({
    required RailwayType railwayType,
    required String origin,
    required String destination,
    required String date,
    required String? after,
    required int page,
  });

  /// [railwayType] 的車站清單。
  ///
  /// 網路失敗時丟出帶著原因的 `TimetableQueryException`。
  Future<List<Station>> getStations(RailwayType railwayType);
}
