import '../entity/train_page.dart';
import '../entity/station.dart';

abstract class TimetableRepository {
  /// 查詢 [date] 從 [origin] 到 [destination]、出發時間不早於 [after]（`HH:mm`，
  /// null 表示不限）的第 [page] 頁班次（從 1 起）。
  ///
  /// 這個營運日後端沒有資料時丟出 `TimetableDateUnavailableException`。
  Future<TrainPage> getDailyTimetable({
    required String origin,
    required String destination,
    required String date,
    required String? after,
    required int page,
  });

  Future<List<Station>> getStations();
}
