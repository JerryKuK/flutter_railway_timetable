import '../entity/transfer_station.dart';

abstract class TransferRepository {
  /// 可以轉乘的車站，由北到南。
  Future<List<TransferStation>> getTransferStations();
}
