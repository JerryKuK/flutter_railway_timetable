import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/database/app_database.dart';
import '../../../timetable/domain/entity/station.dart';
import '../../../timetable/domain/station_list.dart';
import '../../domain/entity/transfer_direction.dart';
import '../../domain/entity/transfer_memory.dart';
import '../../domain/repository/transfer_memory_repository.dart';

@LazySingleton(as: TransferMemoryRepository)
class DriftTransferMemoryRepository implements TransferMemoryRepository {
  // 固定同一個主鍵，整張表只會有一筆
  static const _rowId = 1;

  final AppDatabase _db;

  DriftTransferMemoryRepository(this._db);

  @override
  Future<TransferMemory?> getLastSelection() async {
    final row =
        await _db.select(_db.lastTransferSelections).getSingleOrNull();
    if (row == null) return null;
    return TransferMemory(
      direction: TransferDirection.values.byName(row.direction),
      departure: Station(
        stationId: row.departureStationId,
        stationName: canonicalStationName(row.departureStation),
      ),
      transferTraStationId: row.transferTraStationId,
      transferHsrStationId: row.transferHsrStationId,
      arrival: Station(
        stationId: row.arrivalStationId,
        stationName: canonicalStationName(row.arrivalStation),
      ),
    );
  }

  @override
  Future<void> saveLastSelection(TransferMemory memory) async {
    await _db.into(_db.lastTransferSelections).insertOnConflictUpdate(
          LastTransferSelectionsCompanion.insert(
            id: const Value(_rowId),
            direction: memory.direction.name,
            departureStation: memory.departure.stationName,
            departureStationId: memory.departure.stationId,
            transferTraStationId: Value(memory.transferTraStationId),
            transferHsrStationId: Value(memory.transferHsrStationId),
            arrivalStation: memory.arrival.stationName,
            arrivalStationId: memory.arrival.stationId,
          ),
        );
  }
}
