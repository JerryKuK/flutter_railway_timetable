import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_railway_timetable/core/database/app_database.dart';
import 'package:flutter_railway_timetable/features/home/data/repository/drift_recent_search_repository.dart';
import 'package:flutter_railway_timetable/features/timetable/domain/entity/station.dart';
import 'package:flutter_railway_timetable/features/transfer/data/repository/drift_transfer_memory_repository.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_direction.dart';
import 'package:flutter_railway_timetable/features/transfer/domain/entity/transfer_memory.dart';

const _first = TransferMemory(
  direction: TransferDirection.traToHsr,
  departure: Station(stationId: '0990', stationName: '松山'),
  transferTraStationId: '1194',
  transferHsrStationId: '1030',
  arrival: Station(stationId: '1070', stationName: '左營'),
);
const _second = TransferMemory(
  direction: TransferDirection.hsrToTra,
  departure: Station(stationId: '1070', stationName: '左營'),
  arrival: Station(stationId: '0990', stationName: '松山'),
);

void main() {
  late AppDatabase db;
  late DriftTransferMemoryRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftTransferMemoryRepository(db);
  });

  tearDown(() async => db.close());

  test('沒存過時讀到空的', () async {
    expect(await repo.getLastSelection(), isNull);
  });

  test('存一筆讀得回來，欄位齊全', () async {
    await repo.saveLastSelection(_first);

    expect(await repo.getLastSelection(), _first);
  });

  test('再存一次是覆寫，仍然只有一筆；沒有轉乘站也能存', () async {
    await repo.saveLastSelection(_first);
    await repo.saveLastSelection(_second);

    expect(await repo.getLastSelection(), _second);
    expect(await db.select(db.lastTransferSelections).get(), hasLength(1));
  });

  test('跟台鐵、高鐵各自的車站記憶互不影響', () async {
    final stationMemory = DriftRecentSearchRepository(db);
    await stationMemory.saveLastStationSelection(
      railwayType: 'tra',
      departureStation: '板橋',
      departureStationId: '1020',
      arrivalStation: '高雄',
      arrivalStationId: '4400',
    );
    await repo.saveLastSelection(_first);

    final tra = await stationMemory.getLastStationSelection('tra');
    expect(tra!['departureStation'], '板橋');
    expect(await stationMemory.getLastStationSelection('hsr'), isNull);
    expect(await repo.getLastSelection(), _first);
  });

  test('存的是舊寫法的站名時，讀回來一律是「臺」', () async {
    await repo.saveLastSelection(_first.copyWith(
      departure: const Station(stationId: '1000', stationName: '台北'),
      arrival: const Station(stationId: '1040', stationName: '台中'),
    ));

    final memory = await repo.getLastSelection();

    expect(memory!.departure.stationName, '臺北');
    expect(memory.arrival.stationName, '臺中');
  });
}
