import '../entity/transfer_memory.dart';

abstract class TransferMemoryRepository {
  /// 沒存過時是 null。
  Future<TransferMemory?> getLastSelection();

  /// 只留最後一筆，再存一次就覆寫。
  Future<void> saveLastSelection(TransferMemory memory);
}
