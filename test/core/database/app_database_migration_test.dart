import 'package:drift/drift.dart' show Value;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/core/database/app_database.dart';
import 'package:flutter_railway_timetable/features/home/data/repository/drift_recent_search_repository.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/transfer/data/repository/drift_transfer_memory_repository.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_direction.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_memory.dart';

import 'generated_migrations/schema.dart';
import 'generated_migrations/schema_v1.dart' as v1;

void main() {
  test('從第 1 版升到第 2 版：近期查詢與車站記憶都還在，轉乘的記憶可以存取', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(1);
    final searchedAt = DateTime(2026, 7, 1, 8, 30);

    final oldDb = v1.DatabaseAtV1(schema.newConnection());
    await oldDb.into(oldDb.recentSearches).insert(
          v1.RecentSearchesCompanion.insert(
            departureStation: '臺北',
            arrivalStation: '左營',
            departureStationId: '1000',
            arrivalStationId: '1070',
            railwayType: const Value('hsr'),
            // 第 1 版把時間存成 Unix 秒數
            searchedAt: searchedAt.millisecondsSinceEpoch ~/ 1000,
          ),
        );
    await oldDb.into(oldDb.lastStationSelections).insert(
          v1.LastStationSelectionsCompanion.insert(
            railwayType: 'tra',
            departureStation: '松山',
            arrivalStation: '板橋',
            departureStationId: '0990',
            arrivalStationId: '1020',
          ),
        );
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 2);

    final homeRepo = DriftRecentSearchRepository(db);
    final search = (await homeRepo.getRecentSearches()).single;
    expect(search.departureStation, '臺北');
    expect(search.departureStationId, '1000');
    expect(search.arrivalStation, '左營');
    expect(search.arrivalStationId, '1070');
    expect(search.railwayType, 'hsr');
    expect((await db.select(db.recentSearches).getSingle()).searchedAt,
        searchedAt);
    expect(await homeRepo.getLastStationSelection('tra'), {
      'departureStation': '松山',
      'departureStationId': '0990',
      'arrivalStation': '板橋',
      'arrivalStationId': '1020',
    });

    final transferRepo = DriftTransferMemoryRepository(db);
    expect(await transferRepo.getLastSelection(), isNull);
    const memory = TransferMemory(
      direction: TransferDirection.hsrToTra,
      departure: Station(stationId: '1070', stationName: '左營'),
      transferTraStationId: '1000',
      transferHsrStationId: '1000',
      arrival: Station(stationId: '0990', stationName: '松山'),
    );
    await transferRepo.saveLastSelection(memory);
    expect(await transferRepo.getLastSelection(), memory);
  });
}
