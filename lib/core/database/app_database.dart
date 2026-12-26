import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'app_database.steps.dart';

part 'app_database.g.dart';

@DataClassName('RecentSearchRow')
class RecentSearches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get departureStation => text()();
  TextColumn get arrivalStation => text()();
  TextColumn get departureStationId => text()();
  TextColumn get arrivalStationId => text()();
  TextColumn get railwayType => text().withDefault(const Constant('tra'))();
  DateTimeColumn get searchedAt => dateTime()();
}

@DataClassName('LastStationRow')
class LastStationSelections extends Table {
  TextColumn get railwayType => text()();
  TextColumn get departureStation => text()();
  TextColumn get arrivalStation => text()();
  TextColumn get departureStationId => text()();
  TextColumn get arrivalStationId => text()();

  @override
  Set<Column> get primaryKey => {railwayType};
}

/// 上次的轉乘選擇，只有一筆。
@DataClassName('LastTransferSelectionRow')
class LastTransferSelections extends Table {
  IntColumn get id => integer()();
  TextColumn get direction => text()();
  TextColumn get departureStation => text()();
  TextColumn get departureStationId => text()();
  TextColumn get transferTraStationId => text().nullable()();
  TextColumn get transferHsrStationId => text().nullable()();
  TextColumn get arrivalStation => text()();
  TextColumn get arrivalStationId => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
    tables: [RecentSearches, LastStationSelections, LastTransferSelections])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 2;

  // 改資料表結構時：版本加一，再重跑 drift_dev 的
  // schema dump、schema steps 與 schema generate，並補上升級測試。
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: stepByStep(
          from1To2: (m, schema) => m.createTable(schema.lastTransferSelections),
        ),
      );
}

QueryExecutor _openConnection() =>
    driftDatabase(name: 'railway_timetable_db');
