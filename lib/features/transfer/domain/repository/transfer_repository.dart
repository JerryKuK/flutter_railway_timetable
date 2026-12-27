import '../entity/transfer_page.dart';
import '../entity/transfer_query.dart';
import '../entity/transfer_station.dart';

abstract class TransferRepository {
  /// 可以轉乘的車站，由北到南。
  Future<List<TransferStation>> getTransferStations();

  /// 查詢 [query] 的第 [page] 頁第一段（從 1 起），各自帶著接得上的第二段。
  ///
  /// 車站或這個營運日後端沒有資料時丟出 `TimetableDateUnavailableException`；
  /// 其餘的網路失敗丟出 `TimetableQueryException`。
  Future<TransferPage> getTransferTimetable(
    TransferQuery query, {
    required int page,
  });
}
